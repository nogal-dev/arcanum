"""The Saltmarsh (docs/zona-marisma.md): firm land, a tidal marsh and the sea, from one plan in squares.

The ground is one field of heights and the tide only says where the water stops, so it is painted dry: the game lays the water over it
(world/tide.gd), and over the water what stands out of it, which is a picture of its own.

Usage: python tools/carto/marsh.py <cartografo.html> [column-row...]   draws the zone in tiles -> godot/assets/maps/marsh/<column>-<row>.webp and over/
       python tools/carto/marsh.py <cartografo.html> data              only its data -> godot/zones/marsh.json, godot/assets/maps/marsh/ground.png
       python tools/carto/marsh.py plan                                a quick look -> test/marsh/plan.png
"""
import json, math, os, random, sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np, land, town as T
from town import ob, path, doc, inside
from PIL import Image, ImageDraw, ImageFilter
land.FAR = 5.0
from land import *
from travel import Field
W, H, TW, TH = 210, 190, 35, 38                                # the zone, and one of its tiles, in squares
R = 5                                                          # samples of the field in a square
LOW, HIGH = .16, .52                                           # where the water stops; once the Archive is quiet it never comes this high again (data/tide_data.gd)
BIG = T.BIG; U = lambda v: round(v * T.T, 1); BAND = 1.38      # a band of cliff, in squares: one for each level it stands

# ---- the field of heights: under LOW there is always water; up to HIGH, mud that the tide covers; over it, dry land
yy, xx = np.mgrid[0:H * R, 0:W * R].astype(np.float32) / R
def noise(cell, seed):
    g = np.random.default_rng(seed).random((int(H / cell) + 4, int(W / cell) + 4)).astype(np.float32); a = np.asarray(Image.fromarray(g).resize((int(g.shape[1] * cell * R) + 1, int(g.shape[0] * cell * R) + 1), Image.BICUBIC)); o = int(cell * R); return a[o:o + H * R, o:o + W * R] * 2 - 1
def fbm(cell, seed, n=4): return sum(noise(cell / 2 ** i, seed + i) * .55 ** i for i in range(n))
def dist(pts, n=6):
    s = smooth(pts, n); best = np.full(xx.shape, 1e9, np.float32); at = np.zeros(xx.shape, np.float32)
    for i, ((x1, y1), (x2, y2)) in enumerate(zip(s, s[1:])):
        dx, dy = x2 - x1, y2 - y1; L = dx * dx + dy * dy
        if L < 1e-6: continue
        t = np.clip(((xx - x1) * dx + (yy - y1) * dy) / L, 0, 1); d = np.hypot(xx - x1 - t * dx, yy - y1 - t * dy); m = d < best; best = np.where(m, d, best); at = np.where(m, (i + t) / (len(s) - 1), at)
    return best, at
def filled(poly): m = Image.new('L', (W * R, H * R), 0); ImageDraw.Draw(m).polygon([(x * R, y * R) for x, y in poly], fill=255); return np.asarray(m) > 0
def hump(cx, cy, rx, ry, k=2): return np.exp(-(((xx - cx) / rx) ** 2 + ((yy - cy) / ry) ** 2) ** (k / 2))
def soft(a, n=2):
    for _ in range(n): q = np.pad(a, 1, mode='edge'); q = (q[:-2] + 2 * q[1:-1] + q[2:]) / 4; a = (q[:, :-2] + 2 * q[:, 1:-1] + q[:, 2:]) / 4
    return a
GREAT = [(0, 88), (24, 82), (46, 78), (66, 74), (84, 78), (100, 76), (118, 70), (136, 74), (152, 84), (168, 86), (186, 92)]      # the great channel, to the sea
SOUTH = [(98, 77), (92, 92), (80, 104), (66, 112), (58, 124), (64, 136), (80, 143), (98, 150), (117, 158)]                       # through the reeds to the south
CHANNELS = [(GREAT, 2.2, 5.2, 1.5), (SOUTH, 1.8, 3.8, 1.2), ([(136, 74), (146, 60), (160, 52), (178, 50), (200, 54)], 1.4, 3.6, 1.1), ([(80, 104), (98, 112), (112, 124), (124, 138), (134, 152)], 1.1, 3.0, .8), ([(66, 112), (52, 101), (36, 97), (22, 104), (15, 117)], 1.0, 1.5, .7),
            ([(118, 70), (112, 54), (100, 44), (96, 32)], .8, 1.8, .7), ([(46, 78), (40, 92), (44, 104)], .8, 1.4, .6), ([(152, 84), (150, 100), (142, 112), (146, 128)], .8, 2.4, .7), ([(58, 124), (46, 129), (34, 134), (25, 146)], .8, 1.4, .6),
            # three creeks of their own under the stretches that go if she dies (v0.126): deep at any tide, and you can only walk round them by the south, at low water
            *[([(x + 1.6, 77), (x + .8, 82), (x, 86.6), (x - 1, 91), (x - 3.4, 95)], 1.7, 1.5, 1.0) for x in (109.3, 121.4, 133.8)],
            ([(151, 97.4), (147.4, 97.8), (144.6, 99.6), (143.2, 102.6), (143, 107)], 1.7, 2.1, .85)]      # the last: under the stretch of the causeway that falls, which is why it does
SPIT = [(142.6, 88), (145.4, 84.6), (148.4, 80), (151.4, 76), (154, 73)]              # a spit of mud from the drowned wood to the lighthouse's flats: only at low water (v0.127)
OLD = [(116, 96), (126, 104), (138, 111), (152, 115), (166, 118), (174, 119)]      # the old paved causeway
BAR = [(124, 168), (138, 163), (154, 159), (168, 150), (178, 141)]                 # the sandbank
PANS = [(118, 14), (164, 4), (174, 34), (128, 45)]                                # the salt pans' corners
ROCK, HEAD = (98, 139), (197, 66)                                                 # the hermitage's rock, the lighthouse's headland
RIVER = (5, 60)                                                                   # where the great channel is a river with firm banks: magic crosses it
def field():
    """The ground, and what the drawing needs to know of it besides: how near the sandbank and the sea are."""
    f = 'test/marsh/field.npz'; src = open(__file__, encoding='utf8').read(); key = str(hash_(src[src.index('# ---- the field'):src.index('\n# ---- the plan')]))
    if os.path.exists(f):
        z = np.load(f)
        if str(z['key']) == key: return z['e'], z['bar'], z['sd'], [tuple(p) for p in z['edge']]
    coast = [(216, 40), (196, 52), (186, 70), (176, 92), (166, 112), (150, 132), (130, 146), (114, 156), (107, 172), (102, 200)]
    d, _ = dist(coast); sea = filled(smooth(coast) + [(230, 220), (230, 20)]); sd = np.where(sea, -d, d) + fbm(26, 3) * 7; e = np.where(sd > 0, np.clip(sd / 100, 0, 1.2) ** .62, sd / 26)
    e = np.clip(e, -1.4, 1.15) + fbm(17, 11) * .13; e += .55 * hump(38, 10, 46, 30) - .32 * hump(36, 112, 46, 30) - .5 * hump(60, 41, 7, 5)      # firm land; the reeds lie low
    fl = np.clip(hump(134, 116, 34, 17, 4) + .7 * hump(118, 102, 18, 12, 4), 0, 1); e = e * (1 - fl) + (.33 + fbm(14, 91, 3) * .07) * fl          # the flats: mud at low water, sea at high
    for pts, w0, w1, dep in CHANNELS: d, t = dist(pts); w = w0 + (w1 - w0) * t; e -= dep * np.exp(-(d / (w * 1.25)) ** 2)
    d, _ = dist(GREAT); k = np.clip(np.minimum(xx - RIVER[0] + 9, RIVER[1] + 6 - xx) / 5, 0, 1) * np.clip((d - 2.9) / .7, 0, 1) * np.clip((8 - d) / 3, 0, 1); e = np.where(k > 0, np.maximum(e, e * (1 - k) + .66 * k), e)      # (its banks, there)
    rl = np.abs(fbm(9, 40, 3)); e -= np.where((e > .1) & (e < .62), .2 * np.exp(-(rl / .07) ** 2), 0)      # little creeks in the mud
    def up(e, cx, cy, rx, ry, top, k=3): m = hump(cx, cy, rx, ry, k); return e * (1 - m) + top * m
    e = up(up(up(e, *ROCK, 8, 7, 1.15), *HEAD, 10, 8, .95), 184, 119, 13, 11, .02); e = up(e, 39, 113, 8, 8, .64, 6)      # hermitage rock, headland, the Archive's shoal; the camp's dry ground
    bar = np.maximum(0, dist(BAR)[0] + fbm(12, 60, 3) * 1.6); m = np.exp(-(bar / 4.6) ** 4); e = e * (1 - m) + .74 * m
    m = np.exp(-(dist(OLD)[0] / 2.4) ** 4); e = np.where(m > .02, np.maximum(e, e * (1 - m) + .3 * m), e)      # the old causeway: dry only at low water
    m = np.exp(-(dist(SPIT)[0] / 2.6) ** 4); e = np.where(m > .02, np.maximum(e, e * (1 - m) + .24 * m), e)
    # the hill of the south climbs from the west and ends all at once over the channel's mouth and the sea: its foot is the bank
    riv = [q for q in smooth(SOUTH, 10)]; bank = []
    for (x0, y0), (x1, y1) in zip(riv, riv[1:]):
        if y0 < 127.5 or x0 > 100: continue
        L = math.dist((x0, y0), (x1, y1)); nx, ny = -(y1 - y0) / L, (x1 - x0) / L; g = 0
        while g < 12 and e[int((y0 + ny * g) * R), int((x0 + nx * g) * R)] < LOW + .03: g += .1
        bank.append((x0, y0, nx, ny, g))
    rise = lambda k: BAND * (min(1, k / 9) + min(1, max(0, (k - 14) / 9)) + min(1, max(0, (k - 24) / 9))); edge = []
    for k, (x, y, nx, ny, g) in enumerate(bank): n_ = [q[4] for q in bank[max(0, k - 3):k + 4]]; g = sum(n_) / len(n_) + rise(k) - .3; edge.append((x + nx * g, y + ny * g))
    edge = edge[::3]; edge = smooth([q for q in edge if q[0] < 95] + [(103, 165), (107, 175), (105, 185), (101, 198)], 5)
    hill, h2, h3 = tiers(edge); hm = filled(hill); e = np.where(hm, 1.15, e); foot = np.zeros(xx.shape, bool); de, te = dist(edge, 1); xe = np.interp(te, np.linspace(0, 1, len(edge)), range(len(edge)))
    wall = BAND * (1 + (xe >= cut(edge, 66)) + (xe >= cut(edge, 84))); e = np.where(~hm & (de < wall - .8), np.maximum(e, 1.0), e)      # (what the face of the cliff stands on)
    k = np.clip((wall + 3.6 - de) / 1.4, 0, 1) * np.clip(xe / 4, 0, 1) * (de > wall - .8) * ~hm; e = np.where(k > 0, e * (1 - k) + np.minimum(e, -.4) * k, e)      # (nobody can land at its foot: the water comes up to the rock)
    m = np.exp(-(np.hypot(xx - 112, (yy - 176) * .5) / 3.6) ** 4) * ~hm; e = np.where(m > .02, np.maximum(e, e * (1 - m) + .34 * m), e); e = up(e, 112, 183.6, 2.6, 2.4, .9, 6)      # the beach that shows at the cave's mouth, and the ledge the steps come down to
    pm = filled(PANS); e = np.where(pm, .8, e); e = soft(e.astype(np.float32), 3) + fbm(3, 77, 3).astype(np.float32) * .022
    np.savez(f, e=e, bar=bar, sd=sd.astype(np.float32), edge=np.array(edge), key=key); return e, bar, sd, edge
def hash_(s): import hashlib; return hashlib.sha1(s.encode()).hexdigest()
def cut(edge, x): return next(i for i, q in enumerate(edge) if q[0] >= x)
def tiers(edge):
    """The hill's three levels: each from somewhere along the cliff, and round by its gentle side."""
    t = lambda i0, back: edge[i0:] + smooth(back, 6); return t(0, [(40, 198), (30, 186), (28, 170), (31, 153), (40, 141), (48, 135), edge[0]]), t(cut(edge, 66), [(66, 198), (58, 184), (55, 168), (58, 154), edge[cut(edge, 66)]]), t(cut(edge, 84), [(88, 198), (80, 184), (76, 170), (78, 158), edge[cut(edge, 84)]])

# ---- the plan
os.makedirs('test/marsh', exist_ok=True); E, SANDY, SD, EDGE = field(); T1, T2, T3 = tiers(EDGE); I2, I3 = cut(EDGE, 66), cut(EDGE, 84)
def at_(a, x, y): return float(a[min(H * R - 1, max(0, int(y * R))), min(W * R - 1, max(0, int(x * R)))])
def ground(x, y): return at_(E, x, y)
def level(p): return inside(p, T1) + inside(p, T2) + inside(p, T3)
ROAD = [(46, -2), (46, 14), (52, 28), (66, 40)]; WAYS = [(ROAD, 2.6, 'road'), ([(50, 24), (34, 38), (18, 52), (-2, 60)], 1.7, 'trail'), ([(66, 40), (84, 34), (100, 30), (112, 29)], 1.8, 'road'), ([(172, 22), (182, 32), (188, 42)], 1.5, 'trail'),
    ([(84, 86.4), (76, 90), (62, 96), (50, 104), (41, 110)], 1.2, 'trail'), ([(38, 116), (30, 126), (20, 142), (15, 164), (18, 192)], 1.1, 'trail'), ([(41, 116), (48, 120), (51, 125)], 1.2, 'trail'), ([(51, 131), (49, 144), (47, 154), (54, 164), (66, 162), (72, 172), (84, 178), (90, 175.4)], 1.3, 'trail'), ([(84, 178), (94, 184), (103, 183.8)], 1.1, 'trail')]
CAUSEWAY = [(66, 40), (80, 52), (92, 66), (98, 76), (106, 84), (116, 88), (128, 86), (140, 90), (146, 100), (150, 112)]
# what is made of planks: (points, how wide). You walk on it whatever the water does
PLANKS = [(CAUSEWAY, 2.2), ([(188, 42), (189.4, 45), (190.6, 48.4)], 1.8), ([(192.8, 56), (193.4, 58), (194, 61)], 1.8), ([(51, 124.4), (51, 131)], 1.6), ([(56.3, 99.5), (50.4, 103.7)], 1.6), ([(92.2, 66.4), (100, 63.9)], 1.5), ([(105.4, 83.4), (100, 88)], 1.5), ([(103.6, 81.6), (106.6, 74)], 1.5), ([(99, 77.4), (92, 83)], 1.5), ([(106.6, 84.4), (110, 91)], 1.5), ([(199.6, 71), (202, 76), (203.4, 80.6)], 1.8), ([(90.4, 64.2), (87, 67.6)], 1.5)]
QUAY = [(112.6, 86.4), (113.6, 81), (114.4, 73.2)]; PLANKS.append((QUAY, 1.7))      # where the village's boats are tied
WOODEN = lambda c, a=0: dict(rmat='shingle', rkind='gable'); SLATE = dict(rmat='slate', rkind='gable')
def home(name, x, y, w, h, turn, front, roof, wall='z', chim=None, **k): return T.stand(x, y, turn, w, h, front, name=name, doors=T.door(front, w, h), wall=wall, parts=[((0, 0, w, h), dict(roof, **(dict(chim='yes', chx=chim[0], chy=chim[1]) if chim else {}), **k), '4')], tall=1, rr=[[0, 0, w, h]])
SH = dict(rmat='shingle', rkind='gable'); STILTS = [home('v0', 86, 68.6, 6, 5, 34, 'e', SH, chim=(1, 1)), home('v1', 92, 58.6, 6, 5, 36, 's', SLATE, chim=(5, 1)), home('v2', 102.4, 63.2, 6, 5, -8, 'w', SH, chim=(5, 1)), home('v3', 107.6, 71, 6, 5, 30, 's', SH), home('v4', 89.6, 85, 6, 5, -36, 'e', SLATE, chim=(1, 1)), home('v5', 97.6, 90.4, 7, 5, 34, 'n', SH, chim=(1, 1)), home('v6', 111.6, 93.4, 6, 5, -18, 'n', SLATE), home('v7', 74.6, 55.6, 5, 5, 40, 'n', SH)]
PLANKS.append(([(76.4, 53), (79, 51)], 1.5))
FIRM = [home('salt0', 114.6, 23.4, 7, 5, -12, 's', SH, chim=(1, 1)), home('salt1', 113.4, 35, 6, 5, -12, 'n', SLATE), home('keeper', 190.6, 71.4, 6, 5, 20, 'n', SH, 'p', chim=(1, 1)), home('monks', 96, 135.6, 9, 6, -8, 's', dict(SLATE), 'p', chim=(1, 1)), home('cells', 104, 140.4, 5, 5, 10, 'w', SLATE, 'p'), home('witch', 94.6, 171.4, 6, 5, 28, 's', SLATE, 'p', chim=(5, 1))]
SUNK = [home('tower', 141.8, 103.4, 5, 5, -5, 's', dict(rmat='slate', rkind='hip'), 'p'), home('ark0', 182.6, 109.6, 12, 6, 0, 's', SLATE, 'p', rskl='yes'), home('ark1', 182.6, 128.4, 12, 6, 0, 'n', SLATE, 'p', rskl='yes'), home('ark2', 194.6, 119, 7, 18, 0, 'w', SLATE, 'p', rskl='yes'), home('dome', 184, 119, 8, 8, 0, 'w', dict(rmat='slate', rkind='hip'), 'p')]
HOMES = STILTS + FIRM + SUNK
# hers (v0.126) is the one you go into: her bed and her hearth, the table with the plan of the causeway, and along the north wall the shelf (the game lays what is on both)
T.ROOMS['m-witch'] = T.holds('p', '2', [[0, 0, 6, 5]], 6, 5, {('w', 3), ('e', 3), ('n', 5)}, [('rugRound', 2, 2, 0, dict(col='#5f7f9a')), ('tsq', 2, 2, 0), ('chair', 1, 2, 1), ('bed', 0, 0, 0), ('fireplace', 5, 1, 1), ('bookPile', 0, 3, 0), ('chest', 0, 2, 3), ('barrel', 5, 4, 0), ('candStand', 4, 0, 0)])
# the lighthouse keeper's (v0.127): his table, where somebody else sits now, and salt put by along the walls
T.ROOMS['m-keeper'] = T.holds('p', '2', [[0, 0, 6, 5]], 6, 5, {('w', 3), ('e', 1), ('s', 3)}, [('rugRound', 2, 2, 0, dict(col='#4a5f86')), ('tsq', 2, 2, 0), ('chair', 1, 2, 1), ('chair', 3, 2, 3), ('bed', 5, 3, 0), ('fireplace', 0, 1, 3), ('barrel', 0, 4, 0), ('barrel', 1, 4, 0), ('crate', 5, 0, 0), ('crate', 4, 0, 0), ('chest', 4, 4, 2), ('candStand', 0, 3, 0)])
for h in HOMES:
    if h['name'] in ('witch', 'keeper'): h.update(room='m-' + h['name'], id=h['name'])
WRECK = (160, 157.6, 62); CAMP, BOSS, CART = (39, 113), (168.6, 121), (61.6, 38.4); BELLS = [(103.6, 79), (149.4, 114.2), (200.6, 72.4)]; LAMPS = [tuple(p) for p in smooth(CAUSEWAY, 3)[1::3]]
ICE = smooth(blob(*BOSS, 9.2, 10, 13, 22, .12), 6, True); SILL = [(175, 116.4), (180, 116.4), (180, 121.6), (175, 121.6)]      # her ring of ice; the ledge under the Archive's window
BLOW = (85.6, 165.4); MOUTH = (109.4, 172); STEPS = [(112.2, 183.8), (105, 183.6)]
NAVE = [(128.8, 101.4), (139.4, 100.4), (139.9, 107), (129.3, 108)]
REEDY = np.clip(hump(34, 107, 40, 24, 5) + .9 * hump(84, 121, 13, 15, 4) + .9 * hump(24, 92, 26, 10, 4) + .9 * hump(12, 160, 13, 34, 4), 0, 1)
REED_WAYS = [w for w in WAYS[4:7]] + [([(38, 113), (22, 106), (17, 104)], 1.0, 'trail')]
PACKS = [(30, 26, 0), (76, 30, 0), (28, 70, 0), (56, 60, 0), (72, 97, 1), (24, 118, 1), (28, 130, 1), CAMP + (0,), (56, 158, 1), (70, 182, 1), (122, 106, 2), (112, 132, 2), (131, 81, 2), (163, 72, 3), (150, 65, 3), (126, 132, 3), (142, 121, 3), (158, 110, 4), (150, 94, 3), (176, 56, 3)]

# ---- what stands on it: drawn by the Cartographer, at any quarter turn
THINGS, taken = [], []; OFF = 3
def put(t, x, y, r=0, **k): THINGS.append(ob(t, x + OFF, y + OFF, r, **k)); return THINGS[-1]
def big(x, y, r): taken.append((x, y, r))
way_lines = [(smooth(p, 8), w1 * 1.7) for p, _, w1, _ in CHANNELS] + [(smooth(p, 8), w) for p, w, _ in WAYS] + [(smooth(p, 8), w) for p, w in PLANKS]
for h in HOMES: big(h['x'], h['y'], math.hypot(h['w'], h['h']) / 2 + 1)
for x, y, *_ in PACKS + [CAMP + (0,)] * 1: big(x, y, 3)
for x, y, r in ((*CART, 4), (*CAMP, 7), (*BOSS, 11), (*BLOW, 6), (*MOUTH, 3), (112, 183.6, 3), (177.6, 119, 4), *((x, y, 1.6) for x, y in BELLS), (197.6, 65.8, 2.6), (195.8, 68.6, 1.6), (46, 3, 4), (3, 59, 4), (18, 187, 3)): big(x, y, r)
def free(p, r):
    if any(math.dist(p, q[:2]) < r + q[2] for q in taken) or any(near(p, l) < r + w / 2 + .5 for l, w in way_lines) or inside(p, PANS) or near(p, PANS, True) < r + 1: return False
    return near(p, EDGE) > r + BAND * 3 + .6 if inside(p, T1) is False and 50 < p[0] < 116 and p[1] > 120 else near(p, EDGE) > r + .7
def scatter(t, n, where, lo=.6, hi=9, w=1, h=1, r=.5, seed=0, turn=True, **k):
    """n of them round (x, y, rx, ry), where the ground is between two heights."""
    g = random.Random(f'{t}{n}{where}{seed}'); done = 0
    for _ in range(n * 50):
        if done >= n: return
        a, d = g.uniform(0, math.tau), math.sqrt(g.random()); p = (where[0] + math.cos(a) * d * where[2], where[1] + math.sin(a) * d * where[3])
        if not (1 < p[0] < W - 1 and 1 < p[1] < H - 1) or not lo <= ground(*p) < hi or not free(p, r): continue
        big(*p, r); done += 1; put(t, p[0] - w / 2, p[1] - h / 2, g.randrange(4) if turn else 0, **(dict(w=w, h=h) if (w, h) != (1, 1) else {}), **k)
def furnish():
    FIRMLY = (52, 30, 60, 40)
    for q in ((14, 14, 13, 13, 16), (26, 38, 12, 9, 9), (72, 12, 18, 9, 14), (96, 14, 9, 9, 7), (30, 12, 8, 8, 7), (12, 34, 8, 9, 7)): scatter('willowTop', q[4] // 4, q[:4], .66, w=3, h=3, r=1.4); scatter('treeA', q[4], q[:4], .66, w=2, h=2, r=.95)
    scatter('willowTop', 6, (62, 62, 26, 12), .66, w=3, h=3, r=1.4); scatter('treeA', 7, (50, 60, 40, 16), .7, w=2, h=2, r=1); scatter('treeA', 9, (56, 176, 20, 14), .7, w=2, h=2, r=1); scatter('bush', 30, (56, 170, 28, 24), .7, r=.5); scatter('bush', 46, (50, 34, 50, 36), .62, r=.5)
    scatter('bareTreeA', 60, (146, 78, 28, 19), -.12, .74, 2, 2, r=.9); scatter('bareLobed', 24, (146, 78, 28, 19), -.12, .74, 2, 2, r=.9, seed=2); scatter('bareTreeA', 10, (162, 66, 16, 9), .2, .8, 2, 2, r=.9, seed=3); scatter('stump', 12, (146, 82, 28, 20), .1, .74, r=.45); scatter('hollowLog', 7, (140, 90, 34, 22), .1, .74, 3, 1, r=1.4)
    scatter('rock', 40, (100, 100, 104, 90), .2, r=.45); scatter('bigRockA', 9, (60, 172, 34, 22), .9, w=2, h=2, r=1); scatter('bigRockA', 6, (193, 62, 13, 11), .5, w=2, h=2, r=1); scatter('rock', 16, (98, 140, 10, 9), .8, r=.45); scatter('rock', 14, (196, 66, 12, 10), .6, r=.45)
    scatter('tallGrass', 190, FIRMLY, .6, r=.35, turn=False); scatter('tallGrass', 90, (60, 170, 36, 24), .7, r=.35, turn=False); scatter('tallGrass', 60, (140, 45, 60, 14), .56, r=.35, turn=False); scatter('grassTuft', 90, (100, 60, 100, 50), .56, r=.3, turn=False); scatter('pebbles', 60, (150, 154, 34, 20), .5, r=.3); scatter('bones', 8, (130, 112, 40, 24), .2, .5, r=.5); scatter('lilyPads', 26, (40, 104, 40, 24), -.6, .14, r=.6); scatter('reeds', 70, (110, 96, 90, 60), .3, .62, r=.4)
    for t, x, y, r, w, h, k in (('ptNetDry', 78.4, 84.2, 0, 3, 1, 1.4), ('ptLobsterPots', 95.6, 86.4, 0, 1, 1, .7), ('ptBoatBeached', 77, 63, 1, 2, 4, 2.4), ('ptNetDry', 78.6, 66.4, 1, 3, 1, 1.4), ('barrel', 105.4, 88.6, 0, 1, 1, .6), ('ptBarrelsRope', 112, 19, 0, 2, 1, 1.2), ('sacks', 110.4, 27, 0, 1, 1, .7), ('sacks', 111.6, 27.4, 1, 1, 1, .7), ('wheelbarrow', 116.4, 30, 0, 1, 1, .8), ('trFarmCart', 108, 21, 1, 2, 3, 2),
            ('crate', 196, 72.4, 0, 1, 1, .6), ('crate', 197.2, 73.4, 1, 1, 1, .6), ('crate', 195.4, 73.8, 0, 1, 1, .6), ('ptBarrelsRope', 193, 75, 0, 2, 1, 1.2), ('ptLobsterPots', 101.4, 144.4, 0, 1, 1, .6), ('well', 91.6, 140.4, 0, 2, 2, 1.4), ('bench', 97, 141.4, 0, 2, 1, 1), ('anchor', 148, 158, 0, 1, 1, .7), ('barrel', 152, 160.4, 0, 1, 1, .6), ('driftwood', 0, 0, 0, 1, 1, .1)): (put(t, x, y, r), big(x + w / 2, y + h / 2, k))
    THINGS.pop()
    for i, (x, y) in enumerate(LAMPS): put('mineLamp', x - .5 + (1.3 if i % 2 else -1.3), y - .5 - .3, 0, mnl='lit')
    put('churchBell', BELLS[0][0] - .5, BELLS[0][1] - .5); put('churchBell', BELLS[1][0] - .5, BELLS[1][1] - .5); put('churchBell', BELLS[2][0] - .5, BELLS[2][1] - .5)
    g = random.Random(15)
    for i in range(15):
        a = i / 15 * math.tau; r = g.uniform(8.6, 10); x, y = BOSS[0] + math.cos(a) * r, BOSS[1] + math.sin(a) * r * 1.05
        if min(abs(y - 119), abs(x - 170)) > 2.6 and not (x < 163 and 112 < y < 121): put('iceSpire', x - 1, y - 1, g.randrange(4), w=2, h=2)
def walk(pts, step):
    s = smooth(pts); acc = 0; out = []
    for a, b in zip(s, s[1:]):
        L = math.dist(a, b)
        while acc < L and L > 0: t = acc / L; out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t, (b[0] - a[0]) / L, (b[1] - a[1]) / L)); acc += step
        acc -= L
    return out
furnish()
# where a company of travellers can stop, by the salt road (v0.149)
FIELD = Field(WAYS[2][0], (69.6, 38.8), (97, 30.6), -1, (7.4, 8.8, 9.6, 9, 7.4), seed=22); FIELD.clear(THINGS)
PACKS[:] = [{(76, 30): (80, 11)}.get(p[:2], p[:2]) + p[2:] for p in PACKS]      # (these two or three stood where the field is, or by it: moved once all is scattered, so that nothing else moves)
APP = next((a for a in sys.argv[1:] if a.endswith('.html')), ''); OUT = 'godot/assets/maps/marsh/'; FLOORS = 'üedcvska'

# ---- the game's data, from the same plan
KNOTS = [[0, 27, 227, 255], [-1.4, -.1, .62, 1.2]]              # how the picture of the ground tells a height: finest where the tide comes and goes
def OPENED(turned_, circles, block_, X):
    """The walls of the houses you can go into, and what is in them."""
    import city, homes; m = homes.M; hs = [h for h in HOMES if h['room']]
    for h, f in zip(hs, T.draw(APP, [dict(doc=homes.docs(h)[0], solids=True) for h in hs])):
        for a, b, c, d in city.hall_walls(h): block_(*T.place(h, a + c / 2, b + d / 2), c, d, h['turn'], 0)
        for o in json.load(open(f, encoding='utf8'))['objects']:
            k = 0 if o['kind'] == 'tall' else 1
            if o.get('shape') == 'circle': circles.append([*X(T.place(h, o['cx'] - m, o['cy'] - m)), U(o['r']), k])
            elif 'w' in o: block_(*T.place(h, o['x'] - m + o['w'] / 2, o['y'] - m + o['h'] / 2), o['w'], o['h'], h['turn'], k)
def witch():
    """Her house: its roof, and what is left of it if she burns it, with a cold fire: black walls and beams, and frost on them that never melts."""
    import homes; h = next(h for h in HOMES if h['name'] == 'witch'); f = T.draw(APP, [dict(doc=d, opt=dict(px=BIG, bg='none')) for d in homes.docs(h)]); e = (homes.M - 1) * BIG; size = ((h['w'] + 2) * PX, (h['h'] + 2) * PX)
    low, top = (Image.open(p).convert('RGBA').crop((e, e, e + (h['w'] + 2) * BIG, e + (h['h'] + 2) * BIG)) for p in f[:2]); os.makedirs('test/marsh', exist_ok=True); low.save('test/marsh/witch-room.png')
    top.resize(size, Image.LANCZOS).save('godot/assets/marsh/roof-witch.webp', 'WEBP', quality=90, method=4)
    a = np.asarray(low).astype(np.float32).copy(); g = a[..., :3].mean(-1, keepdims=True); r = np.random.default_rng(4); n = np.asarray(Image.fromarray((r.random((9, 10)) * 255).astype('uint8')).resize(low.size, Image.BICUBIC)).astype(np.float32)[..., None] / 255
    a[..., :3] = g * (.2 + .16 * n) * np.array([.92, .98, 1.1]) + 8; a[..., 3] *= 0; b0, b1 = int(.86 * BIG), 1.14; a[b0:int((h['h'] + b1) * BIG), b0:int((h['w'] + b1) * BIG), 3] = 255; im = Image.fromarray(a.clip(0, 255).astype('uint8')); g = random.Random(6); S = BIG
    # (its roof, down over everything: the Cartographer's beams, posts and ash, v0.131)
    st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, **o)); L = [('witchAsh', dict(w=4, h=3), 2.6, 2.4, 0), ('witchAsh', dict(w=3, h=2), 5.4, 4.6, 40), ('witchBeam', dict(length=5, seed=1), 3.2, 3.5, -4), ('witchBeam', dict(length=4, stage='broken', seed=2), 2.4, 2.9, 84), ('witchBeam', dict(length=4, seed=3), 5.4, 2.6, 58), ('witchBeam', dict(length=5, stage='broken', seed=4), 5.9, 3.9, 108), ('witchBeam', dict(length=3, seed=5), 2.3, 5.0, -30), ('witchPost', dict(seed=1), 1.5, 1.6, 0), ('witchPost', dict(seed=2), 6.4, 5.4, 0)]
    for (_, _, x, y, t), f in zip(L, T.draw(APP, [st(p, **o) for p, o, *_ in L])): q = Image.open(f).convert('RGBA').rotate(-t, Image.BICUBIC, expand=True); im.alpha_composite(q, (max(0, round(x * S - q.width / 2)), max(0, round(y * S - q.height / 2))))
    im.resize(size, Image.LANCZOS).save('godot/assets/marsh/burnt-witch.webp', 'WEBP', quality=90, method=4); im.save('test/marsh/witch-burnt.png')
def keeper():
    """The keeper's roof."""
    import homes; h = next(h for h in HOMES if h['name'] == 'keeper'); f = T.draw(APP, [dict(doc=d, opt=dict(px=BIG, bg='none')) for d in homes.docs(h)]); e = (homes.M - 1) * BIG; low, top = (Image.open(p).convert('RGBA').crop((e, e, e + (h['w'] + 2) * BIG, e + (h['h'] + 2) * BIG)) for p in f[:2])
    top.resize(((h['w'] + 2) * PX, (h['h'] + 2) * PX), Image.LANCZOS).save('godot/assets/marsh/roof-keeper.webp', 'WEBP', quality=90, method=4); os.makedirs('test/marsh', exist_ok=True); low.save('test/marsh/keeper-room.png')
def ship():
    """The salt ship, that comes up to the village once the lighthouse burns (v0.127)."""
    f = T.draw(APP, [dict(doc=doc(8, 11, objs=[ob('btSloop', 3, 3, 0)], nols=1), opt=dict(px=BIG, bg='none'))]); im = Image.open(f[0]).convert('RGBA'); im = im.crop(im.getbbox()); im = im.resize((round(im.width * 620 / im.height), 620), Image.LANCZOS); im.save('godot/assets/marsh/ship.webp', 'WEBP', quality=92, method=4)
def dark(im):
    """The lighthouse with its lamp out: no glow round it, and grey glass (the game lights it)."""
    a = np.asarray(im.convert('RGBA')).astype(np.float32).copy(); n = a.shape[0]; Y, X = np.mgrid[0:n, 0:n]; c = (n - 1) / 2; al = a[..., 3] > 250; ys, xs = np.nonzero(al); c_ = ((xs.min() + xs.max()) / 2, (ys.min() + ys.max()) / 2); r = np.hypot(X - c_[0], Y - c_[1]) / ((xs.max() - xs.min()) / 2)
    out = (r > 1.02) & (a[..., 0] > a[..., 2] * 1.25); a[..., 3][out] = 0; ring = (r > .55) & (r < .73) & (a[..., 0] > a[..., 2] * 1.25); g = a[..., :3].mean(-1); a[..., :3][ring] = (g[..., None] * np.array([.60, .66, .70]))[ring]; edge = (r <= 1.02) & (r >= .73) & (a[..., 0] > a[..., 2] * 1.35); a[..., :3][edge] = (g[..., None] * np.array([1.0, .97, .92]))[edge]
    return Image.fromarray(a.clip(0, 255).astype('uint8'))
def data():
    turned_, circles, tris = [], [], []; X = lambda p: [U(p[0]), U(p[1])]; import shapes, homes, reach, re
    block_ = lambda x, y, w, l, turn, k: turned_.append([*X((x, y)), U(w), U(l), round(turn % 360, 2), k])
    ours = set(shapes.SHAPE); told = json.load(open(T.draw(APP, [dict(doc=doc(W + 2 * OFF, H + 2 * OFF, objs=[o for o in THINGS if o['t'] not in ours]), solids=True)])[0], encoding='utf8'))['objects']
    for o in THINGS:
        if o['t'] in ours: circles.extend([*X((x - OFF, y - OFF)), U(r), k] for x, y, r, k in shapes.circles(o))
    for o in told:
        k = 0 if o['kind'] == 'tall' else 1
        if o.get('shape') == 'circle': circles.append([*X((o['cx'] - OFF, o['cy'] - OFF)), U(o['r']), k])
        elif 'w' in o: block_(o['x'] - OFF + o['w'] / 2, o['y'] - OFF + o['h'] / 2, o['w'], o['h'], 0, k)
    for h in HOMES:
        if not h['room']: [block_(*T.place(h, a + c / 2, b + d / 2), c + .3, d + .3, h['turn'], 0) for a, b, c, d in T.wings(h)]
    OPENED(turned_, circles, block_, X)
    for p in HEAPS: circles.append([*X(p), U(1.1), 1])
    circles += [[*X((197.6, 65.8)), U(2.2), 0], [*X(BLOW), U(1.1), 1]]
    # the water's side of it: how high the ground is, where there is something to stand on over the water, and what stops a boat
    n = lambda pts: [(x * R * 4, y * R * 4) for x, y in pts]; deck, stop = (Image.new('L', (W * R * 4, H * R * 4), 0) for _ in range(2)); d, e = ImageDraw.Draw(deck), ImageDraw.Draw(stop)
    for p, w in PLANKS:
        l = smooth(p, 8); d.line(n(l), fill=255, width=int((w + .1) * R * 4), joint='curve')
    for h in STILTS: d.polygon(n(PLAT(h)), fill=255)
    d.polygon(n(ICE), fill=255); d.polygon(n(SILL), fill=255); d.line(n(STEPS), fill=255, width=int(2.2 * R * 4))
    for h in HOMES: e.polygon(n(T.corners(h, .2)), fill=255)
    e.polygon(n(ICE), fill=255); e.polygon(n(SILL), fill=255); e.polygon(n(T1), fill=255); e.line(n(EDGE), fill=255, width=int(BAND * 2 * R * 4)); e.line(n(EDGE[I2:]), fill=255, width=int(BAND * 4 * R * 4)); e.line(n(EDGE[I3:]), fill=255, width=int(BAND * 6 * R * 4))
    for x, y, r, k in circles: e.ellipse([(x / 48 - r / 48) * R * 4, (y / 48 - r / 48) * R * 4, (x / 48 + r / 48) * R * 4, (y / 48 + r / 48) * R * 4], fill=255)
    small = lambda im: im.resize((W * R, H * R), Image.BOX); im = Image.merge('RGB', [Image.fromarray(np.interp(E, KNOTS[1], KNOTS[0]).round().astype('uint8')), small(deck), small(stop)]); os.makedirs(OUT, exist_ok=True); im.save(OUT + 'ground.png', optimize=True)
    # the river's shore, for the light while you conjure (as shores.py does): how far, and how far along its middle
    x0, x1, y0, y1 = 0, 64, 66, 96; px = 6; f = lambda a: np.asarray(Image.fromarray(a).resize(((x1 - x0) * px, (y1 - y0) * px), Image.BICUBIC, box=(x0 * R, y0 * R, x1 * R, y1 * R))); dg, ag = dist([q for q in smooth(GREAT, 6) if q[0] <= 66], 1); half = np.interp(xx, *zip(*WIDTH())); near_ = np.clip(128 + (half - dg) * 48 / 160 * 127, 0, 255).astype(np.float32)
    os.makedirs('godot/assets/shores', exist_ok=True); Image.fromarray(np.dstack([f(near_).clip(0, 255).round().astype('uint8'), (f(ag.astype(np.float32)).clip(0, 1) * 255).round().astype('uint8'), np.zeros(((y1 - y0) * px, (x1 - x0) * px), 'uint8')])).save('godot/assets/shores/marsh.png')
    over = sorted(f[:-5] for f in os.listdir(OUT + 'over') if f.endswith('.webp'))
    pts = lambda q: [c for p in q for c in X(p)]; hill = lambda q, i0, k: dict(pts=pts(q), wall=U(BAND * k - .2), up=True, hard=len(EDGE) - i0 - 1)
    out = dict(name='marsh', tiles=dict(dir='res://assets/maps/marsh/', w=TW * T.T, h=TH * T.T, cols=math.ceil(W / TW), rows=math.ceil(H / TH)), over=over, w=W * T.T, h=H * T.T, rects=[], circles=circles, turned=turned_, tris=tris, places=[], roadEnds=[], exits=[], layout=None, houses=[dict(id=h['id'], roof=f"res://assets/marsh/roof-{h['id']}.webp", x=U(h['x'] - h['w'] / 2), y=U(h['y'] - h['h'] / 2), w=U(h['w']), h=U(h['h']), margin=T.T, turn=round(h['turn'], 2), wings=[[U(h['x'] - h['w'] / 2 + a), U(h['y'] - h['h'] / 2 + b), U(c), U(d)] for a, b, c, d in T.wings(h)],
                          doors=[dict(zip('xy', X(T.place(h, x, y))), rot=round({'s': 0, 'w': 90, 'n': 180, 'e': -90}[s] + h['turn'], 2)) for s, x, y in h['doors']]) for h in HOMES if h['room']],
               water=dict(img=OUT.replace('godot/', 'res://') + 'ground.png', knots=KNOTS, high=HIGH, low=LOW, deep=.09, boats=[X((116.3, 74)), X((112.4, 74.2)), X((205.4, 78.4))]), heights=dict(w=W, h=H, top=0, cuts=[hill(T1, 0, 1), hill(T2, I2, 2), hill(T3, I3, 3)], ways=[[*X((112.2, 183.8)), *X((104.6, 183.6)), U(2)]]))
    out['field'] = FIELD.data(U)
    out['quest'] = dict(route=[c for p in smooth(CAUSEWAY, 8) for c in X(p)], gives=[U(g) for g in GIVES], second=[U(g) for g in SECOND], lost=[[U(a), U(b)] for a, b in LOST], lost_at=[[*map(math.floor, lost_box(k)[:2]), *lost_box(k)[2:]] for k in LOST])      # the causeway, for whoever walks it, and the stretch that falls
    out['heights']['links'] = reach.links(out); json.dump(out, open('godot/zones/marsh.json', 'w')); print(len(turned_), 'turned', len(circles), 'circles', len(over), 'over')
    q = [p for p in smooth(GREAT, 3) if RIVER[0] <= p[0] <= RIVER[1]]; print('river', [[round(c * 48) for c in p] for p in q], 'width', U(2 * max(w for _, w in zip(*zip(*WIDTH())))))
    print(json.dumps(dict(packs=[(*map(U, p[:2]), p[2]) for p in PACKS], boss=X(BOSS), cart=X(CART), bells=[X(b) for b in BELLS], ledge=X(MOUTH), blow=X(BLOW))))
def WIDTH():
    """How wide the river is along the part magic crosses: [(x, half its width at low water)]."""
    out = []
    for x, y, ux, uy in walk([q for q in smooth(GREAT, 6) if q[0] <= 66], 1.0):
        g = 0
        while g < 8 and min(ground(x - uy * g, y + ux * g), ground(x + uy * g, y - ux * g)) < LOW: g += .1
        out.append((x, g))
    return out

# ---- the pictures
def jobs(only=None):
    j, at = [], {}; ask = lambda k, x: (at.__setitem__(k, len(j)), j.append(x)); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o)); import homes
    for f in FLOORS: ask(('floor', f), dict(doc=doc(T.SHEET + 2, T.SHEET + 2, t=f * (T.SHEET + 2) ** 2), opt=dict(px=PX, area=dict(x=1, y=1, w=T.SHEET, h=T.SHEET))))
    for i in range(4): ask(('wall', i), st('quarryWall', face='rough', len=40, drop=3, cover='none', seed=3 + i * 4))
    [ask(('home', i, k), dict(doc=d, opt=dict(px=BIG, bg='none'))) for i, h in enumerate(HOMES) for k, d in enumerate(homes.docs(h))]
    one = lambda t, n, w=2, h=2, **k: dict(doc=doc(n + 4, n + 4, objs=[dict(ob(t, (n + 4 - w) / 2, (n + 4 - h) / 2, 0), **k)], nols=1)      # (in the very middle: it is laid by its middle)
   , opt=dict(px=BIG, bg='none'))
    ask('light', one('ptLighthouse', 6, 3, 3)); ask('wreck', one('btSloop', 8, 2, 5)); ask('cart', one('trFarmCart', 3))
    for k in ('small', 'big'): ask(('spike', k), st('witchIceSpike', size=k, stage='whole'))
    everything = doc(W + 2 * OFF, H + 2 * OFF, objs=[o for o in THINGS if o['t'] != 'iceSpire'])
    for x, y, w, h in tiles(W, H, TW, TH):
        if only is None or f'{x // TW}-{y // TH}' in only: ask(('things', x, y), dict(doc=everything, opt=dict(px=PX, bg='none', area=dict(x=x + OFF, y=y + OFF, w=w, h=h))))
    return j, at
def pan(u, v): a, b = ([PANS[p][i] + (PANS[q][i] - PANS[p][i]) * u for i in (0, 1)] for p, q in ((0, 1), (3, 2))); return a[0] + (b[0] - a[0]) * v, a[1] + (b[1] - a[1]) * v
NX, NY = 8, 5; HEAPS = [pan(i / NX + .06, (j + 1) / NY) for i, j in ((1, 0), (2, 0), (3, 0), (4, 0), (5, 0), (6, 0), (3, 3), (4, 3), (5, 3), (6, 3))]
SPIRES = [q for i, q in enumerate((BOSS[0] + math.cos(i / 15 * math.tau) * r, BOSS[1] + math.sin(i / 15 * math.tau) * r * 1.05) for i, r in ((i, 9.2) for i in range(15)))]
def tufts():
    g = random.Random(3); out = []; lines = [(smooth(p, 8), w) for p, w, _ in REED_WAYS]; hm = filled(T1); spots = {}
    path_ = np.minimum.reduce([dist(p)[0] - w / 2 for p, w, _ in REED_WAYS])
    for _ in range(34000):
        x, y = g.uniform(0, 106), g.uniform(80, H); a, b = min(H * R - 1, int(y * R)), min(W * R - 1, int(x * R))
        if g.random() < REEDY[a, b] * .95 and path_[a, b] > .7 and E[a, b] > -.02 and not hm[a, b] and math.dist((x, y), CAMP) > 6.6 and math.dist((x, y), (18, 187)) > 2 and not any(math.dist((x, y), q[:2]) < 2.4 for q in PACKS) and not any(near((x, y), l) < w / 2 + .5 for l, w in ((smooth(p, 3), w) for p, w in PLANKS[1:5] + PLANKS[:1] if min(math.dist((x, y), k) for k in p) < 8)) and all(math.dist((x, y), (h['x'], h['y'])) > 5.4 for h in STILTS): out.append((y, x, g.randrange(24), g.random()))
    return sorted(out)
def tuft_pics():
    out = []; Z = 4
    for i in range(24):
        g = random.Random(i); n = int(1.9 * PX * Z); im = Image.new('RGBA', (n, n), (0, 0, 0, 0)); d = ImageDraw.Draw(im); c = n / 2; pal = [(176, 168, 92), (158, 158, 80), (194, 178, 108), (134, 146, 72), (112, 130, 62)]
        for k in range(g.randrange(13, 19)):
            a = g.uniform(0, math.tau); L = g.uniform(.34, .74) * PX * Z; ux, uy = math.cos(a) + .28, math.sin(a) + .22; q = [(c + ux * L * t + (-uy) * math.sin(t * 2.4) * L * .12 * g.choice((-1, 1)), c + uy * L * t) for t in (0, .4, .75, 1)]; col = g.choice(pal); w = g.uniform(.055, .085) * PX * Z
            d.line([(x + 5, y + 7) for x, y in q], fill=(38, 44, 22, 90), width=int(w)); d.line(q, fill=(58, 62, 30, 255), width=int(w + 5), joint='curve'); d.line(q, fill=(*col, 255), width=int(w), joint='curve')
            if k % 4 == 0: x, y = q[-1]; d.ellipse([x - w * .9, y - w * .9, x + w * .9, y + w * .9], fill=(122, 82, 48, 255), outline=(62, 40, 24, 255), width=3)
        out.append(im.resize((n // Z, n // Z), Image.LANCZOS))
    return out
class Over(T.Picture):
    """What stands out of the water: a picture one can see through."""
    def __init__(s, w, h, o): T.Picture.__init__(s, Image.new('RGBA', (w, h), (0, 0, 0, 0)), o, None)
    def put(s, im, X, Y):
        a, b = max(0, -X), max(0, -Y); c, d = min(im.width, s.W - X), min(im.height, s.H - Y)
        if a < c and b < d: s.im.alpha_composite(im.crop((a, b, c, d)), (X + a, Y + b))
    def lay(s, pic, x, y, turn, cut=None, cast=0, scale=1):
        if cut:
            k = Image.new('L', pic.size, 0); e = ImageDraw.Draw(k)
            for a, b, c, d in cut: e.rectangle([a * BIG, b * BIG, (a + c) * BIG - 1, (b + d) * BIG - 1], fill=255)
            pic = Image.composite(pic, Image.new('RGBA', pic.size, (0, 0, 0, 0)), k)
        q = pic.rotate(-turn, Image.BICUBIC, expand=True); q = q.resize((round(q.width * PX / BIG * scale), round(q.height * PX / BIG * scale)), Image.LANCZOS); X, Y = s.P((x, y)); X, Y = round(X - q.width / 2), round(Y - q.height / 2)
        if X >= s.W or Y >= s.H or X + q.width <= 0 or Y + q.height <= 0: return
        if cast: n = round(cast * PX); a = q.getchannel('A').point(lambda v: 255 if v > 90 else 0); m = Image.new('L', (q.width + n + 12, q.height + n + 12), 0); [m.paste(255, (i, i), a) for i in range(0, n + 1, max(3, n // 14))]; s.dark(m.filter(ImageFilter.GaussianBlur(2.2)).point(lambda v: v * 95 // 255), X, Y)
        s.put(q, X, Y)
    def dark(s, m, X=0, Y=0): l = Image.new('RGBA', m.size, (10, 12, 20, 0)); l.putalpha(m); s.put(l, X, Y)
    def cast(s, shapes):
        m = Image.new('L', s.im.size, 0); d = ImageDraw.Draw(m)
        for q, v in shapes:
            if not s.box(q, 90): continue
            for a, b in zip(q, q[1:] + q[:1]): d.polygon([s.P(p) for p in (a, b, (b[0] + v, b[1] + v), (a[0] + v, a[1] + v))], fill=95)
            d.polygon([s.P((x + v, y + v)) for x, y in q], fill=95)
        s.dark(m.filter(ImageFilter.GaussianBlur(2.5)))
    def fine(s, f):
        """Something drawn twice as big, and brought down."""
        l = Image.new('RGBA', (s.W * 2, s.H * 2), (0, 0, 0, 0)); f(ImageDraw.Draw(l), lambda p: s.P(p, 2), PX * 2); s.im.alpha_composite(l.resize((s.W, s.H), Image.BOX))
    def sees(s, pts, g=80): return s.box(pts, g) is not None
def boards(d, P, Z, quads, seed, tone=(166, 122, 74)):
    """One board after another, each of its own tone, with its grain and its nails."""
    g = random.Random(seed)
    for q in quads:
        t = g.uniform(-16, 14); c = tuple(int(v + t) for v in tone); p = [P(k) for k in q]; d.polygon(p, fill=c, outline=(58, 38, 22, 255)); m = lambda a, b, k: (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k)
        for _ in range(2): k = g.uniform(.25, .75); u, v = sorted((g.random(), g.random())); a, b = m(p[0], p[3], k), m(p[1], p[2], k); d.line([m(a, b, u), m(a, b, v)], fill=tuple(int(v * .84) for v in c), width=2)
        for k in (.09, .91): x, y = m(m(p[0], p[1], k), m(p[3], p[2], k), .5); d.ellipse([x - 2, y - 2, x + 2, y + 2], fill=(52, 38, 28))
def deck_quads(pts, w, wide=.36):
    """The boards along a line: each edge square to the way there, so that they fan out round a bend without gaps."""
    l = [(x, y, ux, uy) for x, y, ux, uy in walk(pts, wide)]; e = []
    for i, (x, y, *_) in enumerate(l):
        a, b = l[max(0, i - 1)], l[min(len(l) - 1, i + 1)]; ux, uy = b[0] - a[0], b[1] - a[1]; n = math.hypot(ux, uy) or 1; e.append(((x - uy / n * w / 2, y + ux / n * w / 2), (x + uy / n * w / 2, y - ux / n * w / 2)))
    m = lambda a, b: (a[0] + (b[0] - a[0]) * .94, a[1] + (b[1] - a[1]) * .94)
    return [[a, b, m(b, d), m(a, c)] for (a, b), (c, d) in zip(e, e[1:])]
def plat_quads(h):
    W_, L_ = h['w'] + 2.3, h['h'] + 2.3; pl = lambda a, b: T.place(h, a - 1.15, b - 1.15); n = int(L_ / .4)
    return [[pl(a0, L_ * i / n), pl(a1, L_ * i / n), pl(a1, L_ * (i + 1) / n), pl(a0, L_ * (i + 1) / n)] for i in range(n) for a0, a1 in ((0, W_ * (.3 + .4 * (i % 2))), (W_ * (.3 + .4 * (i % 2)), W_))]
# the stretch of the causeway that gives way (v0.123): from where to where along it, in squares, and how much of that beginning can
# go too. The tiles are drawn without them, and each comes apart as a picture of its own ('stretch'): the game lays them there while they hold
GIVES = (101.0, 103.2, 109.6)
def walked(q): l = smooth(CAUSEWAY, 8); return min((dist_(q, a, b), s + max(0, min(1, ((q[0] - a[0]) * (b[0] - a[0]) + (q[1] - a[1]) * (b[1] - a[1])) / (math.dist(a, b) ** 2 or 1))) * math.dist(a, b)) for a, b, s in zip(l, l[1:], np.cumsum([0] + [math.dist(a, b) for a, b in zip(l, l[1:])])))[1]
def dist_(q, a, b): k = max(0, min(1, ((q[0] - a[0]) * (b[0] - a[0]) + (q[1] - a[1]) * (b[1] - a[1])) / (math.dist(a, b) ** 2 or 1))); return math.dist(q, (a[0] + (b[0] - a[0]) * k, a[1] + (b[1] - a[1]) * k))
SECOND = (51.5, 55.7)      # and the one that goes on the way home from the reeds (v0.124)
LOST = ((61.0, 66.0), (73.0, 79.0), (86.0, 91.5))      # and those that go if whoever froze its piles dies (v0.126)
def STAYS(q): s = walked(q); return not any(a <= s <= b for a, b in ((GIVES[0], GIVES[2]), SECOND, *LOST))
def lost_box(k):
    """The squares that hold one of those stretches."""
    q = [p for p in smooth(CAUSEWAY, 8) if k[0] - 2 <= walked(p) <= k[1] + 2]; x, y = math.floor(min(p[0] for p in q)) - 2, math.floor(min(p[1] for p in q)) - 2; return x, y, math.ceil(max(p[0] for p in q)) + 2 - x, math.ceil(max(p[1] for p in q)) + 2 - y
def alone(o, a, b):
    """A piece's own shadow falls on the water, never on the boards it is joined to: those are cleared out of its picture."""
    m = Image.new('L', (o.im.width * 2, o.im.height * 2), 255); d = ImageDraw.Draw(m)
    for q in deck_quads(PLANKS[0][0], PLANKS[0][1] + .1, .37):
        if not a <= walked(((q[0][0] + q[2][0]) / 2, (q[0][1] + q[2][1]) / 2)) <= b: d.polygon([o.P(p, 2) for p in q], fill=0)
    k = np.asarray(m.resize(o.im.size, Image.BOX)).astype(float) / 255; px = np.asarray(o.im).copy(); px[..., 3] = (px[..., 3] * k).astype('uint8'); o.im = Image.fromarray(px)
def decking(o, seen, keep=None, only=None):
    """All that is made of planks, as one piece of work: the causeway first, then the houses' platforms, then what branches off. Whatever comes
    to a deck already there stops at its edge, against a beam; no post and no shadow lies on another's boards."""
    ways = [(smooth(p, 8), w, i) for i, (p, w) in enumerate(PLANKS)]
    on = lambda q, k, g: near(q, k[0]) < k[1] / 2 + g if isinstance(k, tuple) else inside(q, T.box(k, (0, 0, k['w'], k['h']), 1.15 + g))
    every = [ways[0]] + STILTS + ways[1:]; mine = [k for k in every if seen(k[0] if isinstance(k, tuple) else PLAT(k))]; keep = keep or STAYS; cut = lambda k: isinstance(k, tuple) and k[2] == 0
    if only: mine = [ways[0]]
    if not mine: return
    size = (o.W * 2, o.H * 2); Z = PX * 2; P = lambda p: o.P(p, 2); made = Image.new('L', size, 0); out = Image.new('RGBA', size, (0, 0, 0, 0)); shade = Image.new('L', o.im.size, 0); sd = ImageDraw.Draw(shade); d = ImageDraw.Draw(out)
    for k in mine:
        if cut(k): [sd.polygon([o.P((a + v, b + v)) for a, b in q], fill=105) for q in deck_quads(PLANKS[0][0], k[1] + .1, .37) if keep(((q[0][0] + q[2][0]) / 2, (q[0][1] + q[2][1]) / 2)) for v in (.2, .45)]
        elif isinstance(k, tuple): [sd.line([o.P((a + v, b + v)) for a, b in k[0]], fill=105, width=int(k[1] * PX), joint='curve') for v in (.2, .45)]
        else: [sd.polygon([o.P((a + v, b + v)) for a, b in PLAT(k)], fill=105) for v in (.2, .5)]
    o.dark(shade.filter(ImageFilter.GaussianBlur(5)))
    for k in mine:
        if isinstance(k, tuple): posts = [(a - uy * sg * (k[1] / 2 + .06), b + ux * sg * (k[1] / 2 + .06)) for a, b, ux, uy in walk(PLANKS[k[2]][0], 2.7) for sg in (-1, 1)]
        else: W_, L_ = k['w'] + 2.3, k['h'] + 2.3; posts = [T.place(k, a - 1.15, b - 1.15) for a in (0, W_ / 2, W_) for b in (0, L_)]
        for q in posts:
            if any(on(q, e, .22) for e in every if e is not k) or (cut(k) and not keep(q)): continue
            cx, cy = P(q); r = .18 * Z; d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(92, 62, 38), outline=(34, 24, 16), width=4); d.ellipse([cx - r * .5, cy - r * .5, cx + r * .4, cy + r * .4], fill=(128, 92, 60))
    for k in mine:
        way = isinstance(k, tuple); quads = deck_quads(PLANKS[k[2]][0], k[1]) if way else plat_quads(k); runs = [quads]; pts = [P(p) for q in quads for p in q]
        x0, y0, x1, y1 = max(0, int(min(p[0] for p in pts)) - 8), max(0, int(min(p[1] for p in pts)) - 8), min(size[0], int(max(p[0] for p in pts)) + 8), min(size[1], int(max(p[1] for p in pts)) + 8)
        if x1 <= x0 or y1 <= y0: continue
        Q = lambda p: (P(p)[0] - x0, P(p)[1] - y0); l = Image.new('RGBA', (x1 - x0, y1 - y0), (0, 0, 0, 0)); e = ImageDraw.Draw(l); foot = Image.new('L', l.size, 0); f = ImageDraw.Draw(foot)
        if cut(k):
            runs = [[]]
            for q in quads: runs[-1].append(q) if keep(((q[0][0] + q[2][0]) / 2, (q[0][1] + q[2][1]) / 2)) else runs.append([])
            runs = [r for r in runs if len(r) > 1]; quads = [q for r in runs for q in r]
        if way:
            for i in (0, 1):
              for run in runs: e.line([Q(((q[0][0] * (.93 - .86 * i) + q[1][0] * (.07 + .86 * i)), (q[0][1] * (.93 - .86 * i) + q[1][1] * (.07 + .86 * i)))) for q in run], fill=(70, 46, 28), width=int(.16 * Z), joint='curve')
        [f.polygon([Q(p) for p in q], fill=255) for q in quads]; [f.line([Q(((q[0][0] + q[1][0]) / 2, (q[0][1] + q[1][1]) / 2)) for q in run], fill=255, width=int((k[1] - .1) * Z), joint='curve') for run in runs] if way else None
        boards(e, Q, Z, quads, 90 + k[2] if way else k['name'], (166, 122, 74) if way else (150, 108, 66)); there = made.crop((x0, y0, x1, y1))
        if there.getextrema()[1] > 0:      # it meets another: a beam along the edge, and nothing beyond it
            t = np.asarray(there); b = np.asarray(there.filter(ImageFilter.GaussianBlur(20))).astype(int); a = np.array(l); m = np.asarray(foot) > 0
            for lo, hi, c in ((34, 256, (54, 36, 22)), (40, 118, (128, 88, 52)), (74, 118, (140, 98, 58))): z = m & (b >= lo) & (b < hi); a[z] = (*c, 255)
            a[t > 0] = 0; l = Image.fromarray(a)
        out.alpha_composite(l, (x0, y0)); made.paste(255, (x0, y0), foot)
    o.im.alpha_composite(out.resize((o.W, o.H), Image.BOX))
PLAT = lambda h: T.box(h, (0, 0, h['w'], h['h']), 1.15)
def compose(files, at, tile):
    t0 = time.time(); x, y, w, h = tile; get = lambda k: Image.open(files[at[k]]).convert('RGBA'); s = Window(W, H, x, y, w, h, {f: sheet(files[at[('floor', f)]]) for f in FLOORS}); F_ = lambda size, seed: s.field(size, seed) - .5
    big_ = lambda a: np.asarray(Image.fromarray(np.ascontiguousarray(a.astype(np.float32))).resize((s.pw, s.ph), Image.BICUBIC, box=(x * R, y * R, (x + w) * R, (y + h) * R))); v = big_(E); X, Y = s.X[None, :], s.Y[:, None]; step = lambda a, b: np.clip((v - a) / (b - a), 0, 1); n1, n2 = F_(2.2, 21), F_(.5, 22)
    # the bed, the mud, what grows on it, the grass
    s.im = s.spread(('d', (96, 86, 68), .55), 1); s.over(('d', (118, 104, 80), .7), step(-.1, .16), 2); s.over(('d', (133, 117, 89), .8), step(.16, .42), 3); s.patches(('v', (92, 84, 62), .6), 4, .34, 5, step(.02, .2) * (1 - step(.5, .6)) * .7, 7)
    s.over(('e', (128, 130, 78), .8), np.clip((v + n1 * .22 + n2 * .06 - .47) * 14, 0, 1) * .92, 7); s.patches(('e', (138, 118, 112), .75), 5, .26, 8, step(.42, .52) * (1 - step(.62, .76)) * .75, 6); s.over(('e', (104, 128, 62), .9), np.clip((v + n1 * .2 - .66) * 7, 0, 1), 10); s.patches(('\u00fc', (138, 134, 78), .8), 8, .3, 12, step(.66, .8) * .8, 5); s.patches(('e', (92, 120, 58), .9), 7, .3, 14, step(.74, .9) * .7, 5)
    salty = np.clip((X + Y - 84) / 70, 0, 1) * (1 - np.asarray(s.mask(T1), np.float32) / 255); s.over(('\u00fc', (134, 134, 82), .85), salty * np.clip((s.field(5, 15) + .14 * n2 - .40) * 4, 0, 1) * .62 * step(.5, .6), 29); s.patches(('e', (134, 116, 118), .8), 4, .22, 30, salty * step(.5, .6) * .6, 6)
    # sand, rock, snow
    b = np.exp(-(big_(SANDY) / 5.2) ** 4); beach = np.exp(-(np.hypot(X - 112, (Y - 176) * .5) / 3.4) ** 4) * (X > 106)
    if max(b.max(), beach.max()) > .02: k = np.clip((np.maximum(b, beach) + n1 * .3 - .25) * 3, 0, 1); s.over(('k', (226, 204, 154), .8), k * .96, 16); s.over(('k', (188, 166, 124), .8), k * (1 - step(.2, .5)) * .7, 17)
    for (cx, cy), rx, ry in ((ROCK, 8.6, 7.6), (HEAD, 10, 8)):
        d = 1 - np.hypot((X - cx) / rx, (Y - cy) / ry)
        if d.max() > -.3: s.over(('c', (146, 137, 120)), np.clip((d + .1 + n1 * .3) * 9, 0, 1), 18); s.over(('e', (112, 128, 70), .8), np.clip((d - .16 + n1 * 1.1) * 6, 0, 1) * .8, 19)
    if x < 40 and y < 100: k = np.clip((20 - X + F_(5, 23) * 22) / 5, 0, 1) * np.clip((84 - Y) / 14, 0, 1) * step(.5, .62); s.over(('s', (232, 238, 244)), k * .95, 24)
    s.light(1 + F_(13, 50) * .14 + F_(3.4, 51) * .07); gy, gx = np.gradient(v, 1 / PX); s.light(np.clip(1 + (gx + gy) * 1.15, .72, 1.2) * (1 - .10 * np.exp(-((v - HIGH - .02) / .02) ** 2)))      # (lit from the north-west; a dark line where the high tide leaves off)
    # the salt pans
    pic = T.Picture(Image.new('RGB', (s.pw, s.ph)), (-x, -y), None)
    if pic.box(PANS, 60):
        m = np.asarray(s.mask(PANS, 2), np.float32) / 255; s.over(('d', (186, 164, 118), .7), m, 26); g = random.Random(5)
        for i in range(NX):
            for j in range(NY):
                c = [(138, 190, 184), (196, 192, 184), (228, 186, 178), (226, 158, 160), (214, 128, 142), (240, 226, 220)][min(5, max(0, int(i / NX * 5 + g.uniform(-.4, 1.4))))] if i else (112, 172, 170); e_ = .075; q = [pan((i + a) / NX, (j + b_) / NY) for a, b_ in ((e_, e_), (1 - e_, e_), (1 - e_, 1 - e_), (e_, 1 - e_))]
                if not pic.box(q, 20): continue
                d = s.inward(q); k = np.clip(d * 18 + .5, 0, 1); s.light(1 - .3 * np.clip(1 + d / .3, 0, 1) * (d < 0) * ((X - (q[0][0] + q[2][0]) / 2) + (Y - (q[0][1] + q[2][1]) / 2) < 0)); s.tint(c, k * (.93 + n2 * .1)); s.tint((255, 252, 246), k * np.clip(1 - d / .34 + n2 * 1.6, 0, 1) * .8); s.tint(tuple(int(a * .8) for a in c), k * np.clip(d / 2 - .1, 0, 1) * .5 * np.clip((s.field(1.6, 27 + i * j) - .3) * 3, 0, 1)); s.light(1 + .10 * k * np.clip((s.field(2.4, 28) - .55) * 6, 0, 1))
    # the ways, and the flagstones of the old one
    FIELD.paint(s, ('d', (148, 124, 84)), ('e', (138, 150, 84)))      # the travellers' field: trodden ground, ruts, and a fire gone cold
    for i, (p, wide, kind) in enumerate(WAYS):
        l = smooth(p, 8)
        if any(x - 5 < a < x + w + 5 and y - 5 < b_ < y + h + 5 for a, b_ in l): s.way(l, wide, ('d', (156, 130, 92), .6), 200 + i * 10, kind == 'road', .95 if kind == 'road' else .85)
    l = smooth(OLD, 8); d = s.distance(l, False)[0]
    if d.min() < 3: k = np.clip((1.75 - d + F_(1.8, 60) * 1.1) * 9, 0, 1) * np.clip((s.field(2.6, 61) + .25 * F_(.5, 62) - .30) * 9, 0, 1); s.light(1 - .3 * np.clip(1 - np.abs(d - 1.8) / .3, 0, 1) * (k < .1)); s.over(('a', (158, 152, 136)), k, 63); s.patches(('v', (104, 98, 72), .6), 2.2, .3, 64, k * .7, 8)
    show = lambda: Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')); pic.im = show()
    # what is left of the church, under its tower
    if pic.box(NAVE, 60):
        g = random.Random(8); s.over(('a', (138, 132, 116)), np.asarray(s.mask(NAVE, 2), np.float32) / 255 * np.clip((s.field(2, 65) - .3) * 6, 0, 1), 66); pic.im = show()
        for a, b_, c in ((0, 1, 1), (1, 2, 0), (2, 3, 1), (3, 0, 0)):
            p, q = NAVE[a], NAVE[b_]; L = math.dist(p, q); u = 0
            while u < L - .4:
                n = min(L - u, g.uniform(1.4, 3.4))
                if g.random() < .74: at2 = lambda t: (p[0] + (q[0] - p[0]) * t / L, p[1] + (q[1] - p[1]) * t / L); pic.mason(T.quad(at2(u), at2(u + n), .62), a * 7 + int(u))
                u += n + .1
        s.im = np.asarray(pic.im).astype(np.float32)
    # the hill, and its cliff in as many bands as levels it stands
    walls_ = strip(*(files[at[('wall', i)]] for i in range(4)))
    for q, i0, far_ in ((T1, 0, 1.3), (T2, I2, 1.5), (T3, I3, 2.2)):
        if s.inward(q).max() > -FAR:
            soft_ = q[len(EDGE) - i0:]; d = s.distance(soft_, False)[0]; ins = np.asarray(s.mask(q)) > 0; s.light(1 + .12 * np.clip(1 - d / 2.6, 0, 1) * np.where(ins, 1, -.7)); s.dusk(EDGE[i0:] + [(EDGE[-1][0] - 3, EDGE[-1][1]), (EDGE[i0][0] - 2, EDGE[i0][1] + 4)], far_, True, .34)
    if s.inward(T1).max() > -FAR:
        n = len(EDGE)
        for k, i0 in ((2, I3), (1, I2), (0, 0)): s.face(T1, 3, walls_, hill=True, seed=40 + k, dark=(1.02, .94, .84)[k], tone=(1.06, 1, .9), part=(i0, n), shift=k * BAND)
    # the blowhole at the bottom of its hollow; the cave's mouth; the steps to the ledge
    d = np.hypot(X - BLOW[0], (Y - BLOW[1]) * 1.12)
    if d.min() < 8: k = np.clip(1 - np.abs(d - 3.6) / 2.6, 0, 1); s.light(1 - .17 * k * ((X - BLOW[0]) + (Y - BLOW[1])) / (d + .3) * -1); s.over(('c', (128, 118, 100)), np.clip((2.5 - d + n1 * 1.6) * 3, 0, 1), 68); s.light(1 - .3 * np.clip((2.2 - d) / 1.4, 0, 1)); s.tint((10, 9, 11), np.clip((1.05 - d + n1 * .5) * 10, 0, 1)); s.tint((206, 196, 170), np.clip(1 - np.abs(d - 1.16 - n1 * .5) / .09, 0, 1) * .5)
    d = np.hypot((X - MOUTH[0]) / 1.5, (Y - MOUTH[1]) / 1.25)
    if d.min() < 2: s.light(1 - .35 * np.clip((1.5 - d) * 2, 0, 1)); s.tint((9, 8, 11), np.clip((1 - d + n1 * .3) * 12, 0, 1))
    pic.im = show(); (ax, ay), (bx, by) = STEPS
    if pic.box(STEPS, 90):
        for i in range(12): u = i / 11; cx, cy = ax + (bx - ax) * u, ay + (by - ay) * u; t = (196 - 7 * (11 - i), 184 - 7 * (11 - i), 160 - 6 * (11 - i)); q = [(cx - .34, cy - 1), (cx + .34, cy - 1), (cx + .34, cy + 1), (cx - .34, cy + 1)]; b2 = pic.box(q, 2); ImageDraw.Draw(pic.im).polygon([pic.P(p) for p in q], fill=t, outline=(52, 44, 36))
    FIELD.stones(pic)
    os.makedirs(OUT + 'over', exist_ok=True); name = f'{x // TW}-{y // TH}'; pic.im.save(f'{OUT}{name}.webp', 'WEBP', quality=82, method=2)
    # ---- and what stands out of the water
    import homes; o = Over(s.pw, s.ph, (-x, -y)); inside_ = lambda q, g=3: any(x - g < a < x + w + g and y - g < b_ < y + h + g for a, b_ in q)
    if inside_(ICE):
        k = np.clip(s.inward(ICE) * 20 + .5, 0, 1); sn = s.spread(('s', (206, 228, 240)), 70); cr = s.field(3, 71, ((1, 1),)); cr2 = s.field(1.3, 72, ((1, 1),)); sn = sn * (1 - .13 * np.exp(-((cr - .5) / .012) ** 2) - .08 * np.exp(-((cr2 - .5) / .012) ** 2))[..., None]; rim = np.clip(1 - np.abs(s.inward(ICE) - .12) / .12, 0, 1)[..., None]; sn = sn * (1 - rim * .35) + np.array([120, 178, 206]) * rim * .35; l = Image.fromarray(np.dstack([np.clip(sn, 0, 255), k * 244]).astype('uint8'), 'RGBA'); o.dark(l.getchannel('A').filter(ImageFilter.GaussianBlur(5)).point(lambda q: q // 3), 12, 12); o.im.alpha_composite(l)
    decking(o, inside_)
    if inside_(SILL):
        q = [o.P(p) for p in SILL]; l = Image.fromarray(np.clip(s.spread(('a', (134, 146, 146)), 73), 0, 255).astype('uint8')).convert('RGBA'); m = Image.new('L', o.im.size, 0); ImageDraw.Draw(m).polygon(q, fill=255); l.putalpha(m); o.cast([(SILL, .5)]); o.im.alpha_composite(l); ImageDraw.Draw(o.im).line(q + q[:1], fill=(30, 34, 36), width=4)
    # reeds
    pics = tuft_pics(); mine = [t for t in TUFTS if x - 2 < t[1] < x + w + 2 and y - 2 < t[0] < y + h + 2]
    if mine:
        m = Image.new('L', (o.W // 4, o.H // 4), 0); d = ImageDraw.Draw(m); [d.ellipse([((b_ - x) * PX - 34) / 4, ((a - y) * PX - 34) / 4, ((b_ - x) * PX + 46) / 4, ((a - y) * PX + 46) / 4], fill=120) for a, b_, *_ in mine]; l = Image.new('RGBA', o.im.size, (62, 66, 32, 0)); l.putalpha(m.filter(ImageFilter.GaussianBlur(3)).resize(o.im.size, Image.BICUBIC)); o.im.alpha_composite(l)
        for a, b_, i, k in mine: p = pics[i]; o.put(p, int((b_ - x) * PX - p.width / 2), int((a - y) * PX - p.height / 2))
    o.im.alpha_composite(get(('things', x, y)))
    for i, q in enumerate(o_ for o_ in THINGS if o_['t'] == 'iceSpire'):      # her fence: spikes that lie pointing out of the ring (the Cartographer's, v0.131), root where the thing stands
        a, b_ = q['x'] - OFF + 1, q['y'] - OFF + 1; t = math.atan2(b_ - BOSS[1], a - BOSS[0]) + (i * 37 % 11 - 5) * .05; big = i % 3 != 1; k = .55 if big else .4
        if inside_([(a, b_)]) or -4 < a - x < w + 4 and -4 < b_ - y < h + 4: o.lay(get(('spike', 'big' if big else 'small')), a + math.cos(t) * k, b_ + math.sin(t) * k, math.degrees(t) + 90, cast=.12)
    for i, (a, b_) in enumerate(HEAPS):                        # salt, raked up to dry
        if not inside_([(a, b_)]): continue
        def heap(d, P, Z, a=a, b_=b_, i=i):
            g = random.Random(i); r = 1.25; R_ = [(a + math.cos(t / 22 * math.tau) * r * g.uniform(.93, 1.05), b_ + math.sin(t / 22 * math.tau) * r * g.uniform(.93, 1.05)) for t in range(22)]; d.polygon([P((p + .34, q + .38)) for p, q in R_], fill=(20, 20, 26, 90)); d.polygon([P(p) for p in R_], fill=(214, 212, 216), outline=(92, 88, 92)); 
            for k, c in ((.84, (232, 231, 233)), (.6, (246, 245, 245)), (.3, (255, 255, 255))): e = (1 - k) * .5; d.polygon([P((a - e * .5 + (p - a) * k, b_ - e * .5 + (q - b_) * k)) for p, q in R_], fill=c)
        o.fine(heap)
    o.cast([(q, 1.0 if h_ in FIRM or h_ in STILTS else 1.6) for h_ in HOMES for q in homes.outline(h_)])
    for i, h_ in enumerate(HOMES): o.lay(get(('home', i, 0)), h_['x'], h_['y'], h_['turn'], cut=homes.cuts(h_))
    o.lay(dark(get('light')), 197.6, 65.8, 0, cast=2.4, scale=1.5)
    if o.im.getchannel('A').getextrema()[1] > 0: o.im.save(f'{OUT}over/{name}.webp', 'WEBP', quality=86, alpha_quality=88, method=2)
    return name, round(time.time() - t0)
# the reeds one by one, for whoever hides in them (v0.124: they are drawn again over people), and the bed once it has burnt: from the
# channel to where the ground is too wet for it, never across the water
BURN = [(19, 106), (24, 102.4), (30, 99.6), (38, 98.2), (41.4, 99), (42, 105), (45.6, 104.8), (45.8, 99.6), (52, 102.6), (57.6, 107.6), (60.6, 111), (57.4, 117), (55, 123), (49, 127), (41, 130), (34, 131.6), (27, 131), (21, 126), (17.4, 119), (17.6, 112)]
def reeds():
    os.makedirs('godot/assets/marsh', exist_ok=True); tu = tufts(); pics = tuft_pics(); n = pics[0].width; sheet_ = Image.new('RGBA', (n * 6, n * 4), (0, 0, 0, 0)); [sheet_.paste(p, (i % 6 * n, i // 6 * n)) for i, p in enumerate(pics)]; sheet_.save('godot/assets/marsh/tufts.png')
    x, y, w_, h_ = 14, 95, 50, 40; hot = [t for t in tu if inside((t[1], t[0]), BURN)]
    json.dump(dict(side=n, burnt=[x, y, w_, h_], burn=[c for p in BURN for c in p], at=[c for a, b, i, _ in tu for c in (round(b * 100), round(a * 100), i)]), open('godot/assets/marsh/tufts.json', 'w'), separators=(',', ':'))
    size = (w_ * PX, h_ * PX); g = random.Random(12); m = Image.new('L', (size[0] // 2, size[1] // 2), 0); d = ImageDraw.Draw(m)
    for a, b, *_ in hot: r = g.uniform(.84, 1.02) * PX / 2; cx, cy = (b - x) * PX / 2, (a - y) * PX / 2; d.ellipse([cx - r + 2, cy - r + 2, cx + r + 2, cy + r + 2], fill=255)
    m = m.filter(ImageFilter.GaussianBlur(3.4)).resize(size, Image.BICUBIC); k = np.asarray(m, np.float32) / 255
    ch = [(f'{k}-{v}', dict(stamp='burnedReeds', opt=dict(px=BIG, variant=v, stage=k))) for k in ('standing', 'fallen') for v in (1, 2, 3, 4)]; f = T.draw(APP, [dict(stamp='burnedReedBed', opt=dict(px=PX, w=w_, h=h_, x=x, y=y))] + [q for _, q in ch])
    im = Image.open(f[0]).convert('RGBA').resize(size, Image.LANCZOS); im.putalpha(Image.fromarray((k * np.asarray(im.getchannel('A'), np.float32)).astype('uint8'))); left = [Image.open(q).convert('RGBA') for q in f[1:]]; big_ = Image.new('RGBA', (size[0] * 2, size[1] * 2), (0, 0, 0, 0)); Z = PX * 2
    for a, b, i, _ in hot:      # what is left standing of each tuft (the Cartographer's, v0.131)
        if g.random() < .55: q = g.choice(left).rotate(g.uniform(-25, 25), Image.BICUBIC, expand=True); q = q.resize((round(q.width * Z / BIG), round(q.height * Z / BIG)), Image.LANCZOS); big_.alpha_composite(q, (max(0, round((b - x) * Z - q.width / 2)), max(0, round((a - y) * Z - q.height / 2))))
    im.alpha_composite(big_.resize(size, Image.BOX)); im.save('godot/assets/marsh/burnt.webp', 'WEBP', quality=84, alpha_quality=88); print(len(tu), 'tufts,', len(hot), 'that burn')
# the wreck on the sandbank, in two (v0.130: the hull is towed; the prow is what the cave's hermit crab wears): drawn bow up, and parted across the
# fore deck by a jagged line. Where the hull lies is in godot/data/hermit_data.gd; the map has none of it.
def hull():
    j, at = jobs([]); f = T.draw(APP, [j[at['wreck']]]); im = Image.open(f[0]).convert('RGBA'); k = PX / BIG * 2.2; im = im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS); im = im.crop(im.getbbox()); g = random.Random(5); w, h = im.size
    cut = [(x, h * .30 + g.uniform(-.045, .045) * h) for x in np.linspace(0, w, 15)]
    for name, up in (('prow', True), ('hull', False)):
        m = Image.new('L', im.size, 0); ImageDraw.Draw(m).polygon(cut + ([(w, 0), (0, 0)] if up else [(w, h), (0, h)]), fill=255); q = Image.composite(im, Image.new('RGBA', im.size, (0, 0, 0, 0)), m); d = ImageDraw.Draw(q)
        a = im.getchannel('A')
        for (x0, y0), (x1, y1) in zip(cut, cut[1:]):
            if a.getpixel((min(w - 1, int((x0 + x1) / 2)), int((y0 + y1) / 2))) > 90: d.line([(x0, y0), (x1, y1)], fill=(38, 24, 14, 255), width=7); d.line([(x0, y0 + (-5 if up else 5)), (x1, y1 + (-5 if up else 5))], fill=(206, 164, 104, 255), width=4)
        q = q.crop(q.getbbox()); q.save(f'godot/assets/marsh/{name}.webp', 'WEBP', quality=90); print(name, q.size)
    print('whole', im.size); nohome()
# the village without one of its houses, for the day it walks off: only what changes, over the ground as it is
def nohome():
    global HOMES, OUT, TUFTS
    box = (96, 57, 13, 13); names = ('2-1', '3-1'); was, keep = OUT, HOMES; TUFTS = tufts()
    look = lambda d: (lambda s: ([s.paste(q, ((int(n[0]) * TW - box[0]) * PX, (int(n[2]) * TH - box[1]) * PX)) for n in names for q in [Image.alpha_composite(Image.open(f'{d}{n}.webp').convert('RGBA'), Image.open(f'{d}over/{n}.webp').convert('RGBA'))]], s)[1])(Image.new('RGBA', (box[2] * PX, box[3] * PX)))
    HOMES = [h for h in HOMES if math.dist((h['x'], h['y']), (102.4, 63.2)) > 3]; assert len(HOMES) == len(keep) - 1; OUT = 'test/nohome/'; os.makedirs(OUT + 'over', exist_ok=True); j, at = jobs(names); files = T.draw(APP, j)
    for t in tiles(W, H, TW, TH):
        if f'{t[0] // TW}-{t[1] // TH}' in names: compose(files, at, t)
    a, b = look(was), look(OUT); m = Image.fromarray((np.abs(np.asarray(a, np.int16) - np.asarray(b, np.int16)).max(2) > 14).astype('uint8') * 255).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(3)); b.putalpha(m); b.save('godot/assets/marsh/nohome.webp', 'WEBP', quality=88); HOMES, OUT = keep, was; print('nohome at', box)
TUFTS = []
def one_tile(a):
    global TUFTS
    files, at, tile, TUFTS = a; return compose(files, at, tile)
if __name__ == '__main__':
    if 'data' in sys.argv: data()
    elif 'stretch' in sys.argv:
        x, y, w_, h_ = 140, 90, 10, 14; os.makedirs('godot/assets/marsh', exist_ok=True)
        for n, a, b in (('near', GIVES[0], GIVES[1]), ('far', GIVES[1], GIVES[2])): o = Over(w_ * PX, h_ * PX, (-x, -y)); decking(o, lambda q: True, lambda q: a <= walked(q) <= b, True); alone(o, a, b); o.im.save(f'godot/assets/marsh/stretch-{n}.webp', 'WEBP', quality=90)
        print('at', x, y, w_, h_)
        x, y, w_, h_ = 97, 75, 9, 9; o = Over(w_ * PX, h_ * PX, (-x, -y)); decking(o, lambda q: True, lambda q: SECOND[0] <= walked(q) <= SECOND[1], True); alone(o, *SECOND); o.im.save('godot/assets/marsh/stretch-second.webp', 'WEBP', quality=90)
        for i, k in enumerate(LOST): x, y, w_, h_ = lost_box(k); o = Over(w_ * PX, h_ * PX, (-x, -y)); decking(o, lambda q: True, lambda q: k[0] <= walked(q) <= k[1], True); alone(o, *k); o.im.save(f'godot/assets/marsh/stretch-lost{i}.webp', 'WEBP', quality=90); print('lost', i, x, y, w_, h_)
    elif 'witch' in sys.argv: witch()
    elif 'keeper' in sys.argv: keeper()
    elif 'ship' in sys.argv: ship()
    elif 'reeds' in sys.argv: reeds()
    elif 'hull' in sys.argv: hull()
    else:
        only = [a for a in sys.argv[2:] if '-' in a and a[0].isdigit()] or None; j, at = jobs(only); files = T.draw(APP, j); tl = [t for t in tiles(W, H, TW, TH) if not only or f'{t[0] // TW}-{t[1] // TH}' in only]; tu = tufts(); print(len(tu), 'tufts', flush=True)
        with ProcessPoolExecutor(min(6, len(tl))) as ex: print(*ex.map(one_tile, [(files, at, t, tu) for t in tl]), flush=True)

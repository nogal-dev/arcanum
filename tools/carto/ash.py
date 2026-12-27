"""The Cinder Road (docs/zona-ceniza.md, docs/zonas/ceniza-plano-2.png): a long valley under the great range, green in the west and black
in the east, where the volcano overflows. From one plan, in squares.

Usage: python tools/carto/ash.py <cartografo.html> [tile...]  draws the zone, in tiles -> godot/assets/maps/cinder/<column>-<row>.webp, and writes its data
       python tools/carto/ash.py <cartografo.html> data        only its data -> godot/zones/cinder.json, the lava's picture and its shore
       python tools/carto/ash.py <cartografo.html> bits        what the game lays on it: the river's bridge -> godot/assets/cinder/
       python tools/carto/ash.py spill      only the great night's two beds (v0.137) -> the zone's data and godot/assets/cinder/spill-*.png
"""
import json, math, os, random, re, sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np, town as T
from town import ob, doc, inside
from land import *
W, H, TW, TH, R = 250, 112, 25, 28, 6                      # the zone and its tiles, in squares (they must fit it exactly: the game gives them all one size); R: pixels a square in what is worked out for all of it at once
BIG = T.BIG; U = lambda v: round(v * T.T, 1)

# ---- where things run
ROAD = [(-3, 60), (14, 62), (30, 58), (46, 60), (62, 66), (80, 60), (98, 64), (116, 70), (134, 72), (150, 66), (166, 68), (178, 73.4), (192, 78), (206, 80), (218, 76), (229, 74)]
RIVER = [(230.4, 50), (222, 50.6), (214, 51.6), (204, 46), (192, 40), (181, 46), (176, 58), (178, 72), (174, 86), (167, 97)]; WIDE = 4.2
CROSSED = [p for p in smooth(RIVER, 2) if p[1] < 90 and p[0] < 228]      # as much of it as magic crosses (data/cross_data.gd)
LAKE = smooth(blob(166, 99, 8.4, 4.6, 7, 12, .12), 6, True)    # where the river of lava ends
BED = [(181, 45), (168, 40), (154, 44), (140, 48), (126, 46), (114, 44)]      # the way the lava comes down the valley when it spills over, and its two ends
TOCAMP, TOFARM = [(114, 44), (104, 37), (94, 31), (87, 28.6)], [(114, 44), (102, 48), (86, 48), (70, 50), (56, 49), (47.6, 50.6)]
# where what comes down can be led aside, by the farm (v0.133): three old hollows, each with its short bed, [the way, how wide it fills]; and, past the wall, the way it takes if nobody does
SIDES = [([(96, 47.9), (95.6, 51), (93.8, 54.8)], 3.0), ([(70.2, 49.9), (70.8, 46.4), (70.6, 41.8)], 2.8), ([(57, 48.9), (57.8, 52.4), (58.6, 55.2)], 2.8)]
TAIL = [(47.6, 50.6), (43, 53), (39.5, 55.4), (35, 56), (31, 54.4), (28.2, 52.2), (26, 50.6), (23.2, 49.8), (21.4, 46.4), (19.6, 42)]
FLOWS = [[(222, 58), (206, 66), (190, 60), (170, 54), (158, 60)], [(214, 44), (196, 30), (178, 26), (164, 28)], [(212, 90), (196, 94), (184, 84), (168, 78)], [(202, 20), (186, 32), (170, 48)]]      # old ones, one over another
WAYS = [(ROAD, 2.4, True), ([(80, 60), (84, 48), (86, 38), (84, 31)], 1.4, False), ([(98, 64), (102, 71), (103.4, 76)], 1.4, False), ([(152, 66.4), (159, 58), (167, 47), (173, 34), (182, 24), (189, 14), (190, -3)], 1.9, True),
        ([(193, 78.4), (201, 88), (207, 94), (216, 94), (227, 90.4)], 1.3, False), ([(206, 93), (207, 102), (207, 115)], 1.5, False)]
way_lines = [(smooth(p, 8), w) for p, w, _ in WAYS]
# ---- the valley: the range to the north, which nobody crosses; the volcano's foot, with its three doors; to the south only old flows, low
def rough(pts, seed, n=4, k=.5):
    r = random.Random(seed); return [(x + r.uniform(-k, k), y + r.uniform(-k, k)) for x, y in smooth(pts, n)]
NORTH = rough([(-8, 22), (18, 26), (36, 20), (54, 24), (70, 12), (96, 11), (118, 20), (134, 12), (158, 9), (178, 15), (184, 9), (185, -8)], 1) + rough([(195, -8), (196, 8), (202, 14), (214, 22), (222, 30), (227, 40), (229, 46)], 2)
EAST = [(229, 47), (229, 53), (231, 57), (231.6, 64), (229, 70.6), (229, 77.4), (231, 81), (230.5, 86.4), (230.5, 93.6)]
DOOR_EDGE = EAST[4:6]
SOUTH = rough([(229, 98), (219, 101), (214, 108), (213, 120)], 3) + rough([(201, 120), (200, 109), (196, 103), (184, 106), (162, 108), (151, 100), (138, 92), (120, 98), (98, 107), (76, 104), (52, 107), (34, 98), (16, 88), (-8, 92)], 4)
VALE = NORTH + EAST + SOUTH; NE = len(NORTH) + len(EAST)
def grow(pts, d, closed=True, seed=0, wob=0):
    """An outline moved out, so many squares."""
    r = random.Random(seed); n = len(pts); out = []; s = 1 if turned(pts) else -1
    for i, p in enumerate(pts):
        a, b = (pts[i - 1], pts[(i + 1) % n]) if closed else (pts[max(0, i - 1)], pts[min(n - 1, i + 1)]); L = math.dist(a, b) or 1; k = d + r.uniform(-wob, wob); out.append((p[0] + (b[1] - a[1]) / L * k * s, p[1] - (b[0] - a[0]) / L * k * s))
    return out
def step_back(d, seed):
    """A higher step of the range, so far behind the first."""
    r = random.Random(seed); b = [(232 + d * .2, 34), (237 + d * .5, 46), (235 + d, 60), (233 + d, 76), (236 + d, 92), (244 + d, 104), (250 + d, 122)]
    a = [(x, y - d * r.uniform(.75, 1.25)) for x, y in ((-10, 21), (6, 24), (20, 26), (36, 20), (52, 23), (68, 13), (84, 10), (100, 11), (118, 19), (132, 13), (150, 9), (168, 11))] + [(181 - d * .25, 3 - d * .4), (183 - d * .2, -10)]
    e = [(197 + d * .2, -10), (199 + d * .3, 6), (206 + d * .4, 13 - d * .2), (219 + d * .4, 22 - d * .3)] + b; q = rough(a, seed, 4, .35) + rough(e, seed + 1, 4, .35); return q + [(290, 140), (-30, 140)], len(q) - 1
BACK = [step_back(6.6, 5), step_back(13.4, 6)]
GATE, DOOR, DRAIN = (229, 50), (229, 74), (230.5, 90)
# ---- the springs, on two steps; the ledge of the missing stake; a piece of the valley as it was, behind its ravine; the goats' rock, in the lava
S1 = smooth([(90, 82), (98, 77.4), (110, 78), (118, 83), (119, 91), (110, 97), (96, 97), (88, 91)], 5, True); S2 = smooth([(95, 86), (101, 82.4), (110, 83), (114, 88), (108, 93), (98, 93)], 5, True)
LEDGE = smooth([(196.6, 15.4), (203, 13.6), (210, 17.4), (208, 21), (201, 20.4)], 4, True)
MESA = smooth([(140, 27), (146, 21), (156, 19), (163.6, 23), (163, 30), (155, 34), (145, 33.4)], 5, True); RAVINE = grow(MESA, 2.7)
ROCK = smooth([(184, 90), (188, 86.4), (193, 87.4), (194.6, 91.4), (190, 94.4), (185.4, 93.6)], 5, True); MOAT = grow(ROCK, 1.7); ARM = [(176.6, 80), (180.4, 83.4), (184, 87)]
STAIRS = [((103.6, 76), (103.6, 78.8), 2.6), ((93.2, 88.6), (96.8, 88.4), 2.4)]      # up to each step of the springs: foot, top, wide
POOLS = [(100, 86.8, 1.5, 'a'), (109.6, 87.8, 1.8, 'b'), (116.8, 87.4, 1.2, 'a'), (92.6, 84.6, 1.4, 'c'), (100.8, 95.3, .8, 'b'), (113.4, 93, .9, 'c')]
VENTS = [(104.6, 87.6, 1.3), (98.6, 80.6, .62), (110.8, 80.8, .62), (106.4, 95, .62), (90.8, 89.6, .68), (95.2, 93.4, .62), (203.4, 24.4, .66)]      # the great one, three that keep their time, the one that won't have you near, the fourth of the small ones, and the one that throws you up to the ledge
TREE = (69, 79); SPRING = (29.6, 87); ROOTS = [(68, 81), (60, 88), (50, 95), (40, 90), (31.6, 87.4)]
BOSS = (213, 79); BRIDGE = (178.1, 73.3, 22); FOUNT = (133, 76)
CAMPED = (71, 56.4)                                               # beside the road, where three or four wagons fit round a fire: whoever travels stops here
WALL = [[(45, 34), (46.2, 39.4), (46.4, 45)], [(46.8, 53), (46.4, 56.6)]]
EDGE = [WALL[0] + [(46.55, 45.8)], [(46.6, 52.5)] + WALL[1]]      # (as it is drawn: up to the very gap)
STAKES = []
for x, y, ux, uy in (lambda s: [(a[0], a[1], (b[0] - a[0]), (b[1] - a[1])) for a, b in zip(s, s[1:])])(smooth(ROAD, 6)):
    if 47 < x < 141 and (not STAKES or math.dist((x, y), STAKES[-1][:2]) > 1.9) and min(abs(x - 80), abs(x - 98)) > 1.6: L = math.hypot(ux, uy); STAKES.append((x + uy / L * 2.2, y - ux / L * 2.2, x))
SHINGLE, SLATE = dict(rmat='shingle', rkind='gable'), dict(rmat='slate', rkind='gable')
def home(name, x, y, w, h, turn, front, roof, chim): return T.stand(x, y, turn, w, h, front, name=name, doors=T.door(front, w, h), wall='p', parts=[((0, 0, w, h), dict(roof, chim='yes', chx=chim[0], chy=chim[1]), '4')], tall=1, rr=[[0, 0, w, h]])
HOMES = [home('b0', 128, 64.4, 7, 5, 8, 's', SHINGLE, (5, 1)), home('b1', 138, 62.4, 6, 5, -6, 's', SLATE, (1, 1)), home('b2', 146.6, 58.4, 6, 5, 14, 's', SHINGLE, (4, 1)), home('b3', 126, 80, 6, 5, -10, 'n', SLATE, (1, 1)), home('b4', 136, 82.6, 7, 5, 4, 'n', SHINGLE, (5, 3)), home('b5', 145.6, 78.6, 6, 5, 12, 'n', SLATE, (4, 1)), home('b6', 154, 73.4, 5, 5, 60, 'n', SHINGLE, (1, 1)), home('b7', 118.4, 77, 5, 5, 30, 'n', SLATE, (3, 1))]
SMOKE = T.place(HOMES[5], 4.5, 1.5)
TENTS = [(78, 24, 'tent', 8, None), (84.6, 20.6, 'tentRound', 0, (150, 116, 168)), (75.6, 30.6, 'desertTent', -24, None), (88, 26.4, 'tent', 62, (176, 96, 74)), (80.6, 31.6, 'tentRound', 40, (118, 146, 138))]
HEAPS = [(187.4, 4.4, 8, 4, 1), (192.4, 3.2, 96, 4, 2), (189.6, 1.2, 40, 4, 1), (227.6, 88.4, 60, 4, 2), (228.4, 91.6, 10, 4, 1), (230.2, 89.8, 96, 4, 2), (226.4, 91.2, 140, 3, 1)]      # what shuts the diggers' old road, and the drain (north, and south-east)
SLAG = [(204.4, 109.6, 2.4), (207.4, 110.6, 2.8), (210.4, 109.8, 2.4), (201.8, 111, 2.4), (212.6, 111, 2)]      # and the way on to the sea
PACKS = [(58, 58, 1), (74, 71, 1), (94, 54, 1), (110, 60, 2), (120, 57, 2), (124, 26, 2), (131, 34, 2), (165, 57, 3), (160, 80, 3), (190, 68, 3), (203, 34, 3), (175, 19, 3), (208, 61, 4), (194, 54, 4), (199, 72, 4), (216, 38, 4)]

# ---- worked out for the whole zone at once
yy, xx = (v.astype(np.float32) for v in np.mgrid[0:H * R, 0:W * R]); xx, yy = (xx + .5) / R, (yy + .5) / R
def dist(pts, closed=False):
    """How far every point is from a line, how far along it (0 to 1) and which way it goes there."""
    s = pts if closed else smooth(pts, 6); q = list(zip(s, s[1:] + (s[:1] if closed else []))); L = [math.dist(a, b) for a, b in q]; tot = sum(L) or 1; best = np.full(xx.shape, 1e9, np.float32); al, dx, dy = (np.zeros(xx.shape, np.float32) for _ in range(3)); run = 0
    for (a, b), l in zip(q, L):
        if l > 0:
            ux, uy = (b[0] - a[0]) / l, (b[1] - a[1]) / l; u = np.clip((xx - a[0]) * ux + (yy - a[1]) * uy, 0, l); g = np.hypot(xx - a[0] - ux * u, yy - a[1] - uy * u); m = g < best; best[m] = g[m]; al[m] = (run + u[m]) / tot; dx[m] = ux; dy[m] = uy
        run += l
    return best, al, dx, dy
def signed(poly):
    m = Image.new('L', (W * R, H * R), 0); ImageDraw.Draw(m).polygon([(x * R, y * R) for x, y in poly], fill=1); d, _, dx, dy = dist(poly, True); return np.where(np.asarray(m) > 0, d, -d), dx, dy
class Far: pass
def far_():
    """Distances that go further than a window's: the lava's edge (more than nothing inside), the flows', the beds'."""
    o = Far(); r = dist(RIVER); c = dist(CROSSED); arm = dist(ARM); lake, *_ = signed(LAKE); m, mx, my = signed(MOAT); k, *_ = signed(ROCK); ring_ = np.minimum(m, -k - face_depth(1))
    o.river = np.maximum(WIDE / 2 - r[0], lake); o.lava = np.maximum.reduce([o.river, 1.0 - arm[0], ring_]); o.along = c[1]; still = np.clip(1 - (lake + 1.5) / 3, 0, 1); o.dx, o.dy = r[2] * still, r[3] * still
    p = (1 - arm[0] > WIDE / 2 - r[0]) & (ring_ <= 0); o.dx[p], o.dy[p] = arm[2][p] * .6, arm[3][p] * .6; p = ring_ > 0; o.dx[p], o.dy[p] = mx[p] * .35, my[p] * .35
    # (where one stream meets another it turns little by little, or its plates would tear; and nothing of it beyond the gate it comes out by)
    soft = lambda a: np.asarray(Image.fromarray((np.clip(a * .5 + .5, 0, 1) * 255).astype('uint8')).filter(ImageFilter.BoxBlur(9)).filter(ImageFilter.BoxBlur(9))).astype(np.float32) / 127.5 - 1; inn = (o.lava > -.4).astype(np.float32); k = np.maximum(soft(inn), .02); o.dx, o.dy = soft(o.dx * inn) / k, soft(o.dy * inn) / k
    o.lava = np.where(xx > GATE[0] - 1.5, -9, o.lava)
    o.flows = [dist(q)[0] for q in FLOWS]; o.bed = np.minimum(dist(BED)[0], dist(TOFARM)[0] + .6); o.bed2 = dist(TOCAMP)[0] + .8; o.side = np.minimum.reduce([np.minimum(dist(q)[0], np.hypot(xx - q[-1][0], yy - q[-1][1]) - r + 1.7) for q, r in SIDES]); return o

# ---- what stands on it
THINGS, taken = [], []; OFF = 3
def put(t, x, y, r=0, **k): THINGS.append(ob(t, x + OFF, y + OFF, r, **k)); return THINGS[-1]
def big(x, y, r): taken.append((x, y, r))
for h in HOMES: big(h['x'], h['y'], math.hypot(h['w'], h['h']) / 2 + .8)
for x, y, *_ in TENTS: big(x, y, 2)
for x, y, *_ in HEAPS: big(x, y, 2.2)
for x, y, r in SLAG: big(x, y, r / 2 + .4)
for x, y, _ in PACKS: big(x, y, 3)
for x, y, _ in STAKES: big(x, y, .8)
for x, y in [(21 + i * 2, 43 + j * 2.6) for i in range(12) for j in range(5)]: big(x, y, 1.7)
for x, y, r in ((*BOSS, 8.6), (*TREE, 3.4), (*SPRING, 3), (*FOUNT, 2.4), (*CAMPED, 5.2), (*BRIDGE[:2], 5), (226, 74, 5), (225, 90, 4), (226, 50, 4), (190, 5, 4), (207, 110, 5), (171, 36, 3), (55, 36, 3), (4, 60, 4), *((x, y, .4) for x, y in smooth(ROOTS, 6))): big(x, y, r)
for q in WALL: [big(x, y, 1.1) for x, y in smooth(q, 5)]
beds = [(smooth(q, 4), 5.4) for q in (BED, TOFARM, TOCAMP)]; hot = [(smooth(RIVER, 4), WIDE + 1), (smooth(ARM, 4), 3)]; walls = [VALE, S1, S2, LEDGE]; closed = [RAVINE, MOAT, LAKE, S1]
def free(p, r, wall=1.6):
    if not inside(p, VALE) or any(math.dist(p, q[:2]) < r + q[2] for q in taken) or any(near(p, l) < r + w / 2 + .4 for l, w in way_lines + beds + hot): return False
    return not any(near(p, q, True) < r + wall for q in walls) and not any(inside(p, q) or near(p, q, True) < r + .6 for q in closed) and not inside(p, LEDGE)
def scatter(t, n, where, w=1, h=1, r=.5, seed=0, turn=True, wall=1.6, **k):
    """n of them in a box (x0, y0, x1, y1)."""
    g = random.Random(f'{t}{n}{where}{seed}'); done = 0
    for _ in range(n * 40):
        if done >= n: return
        p = (g.uniform(where[0], where[2]), g.uniform(where[1], where[3]))
        if not (1 < p[0] < W - 1 and 1 < p[1] < H - 1) or not free(p, r, wall): continue
        big(*p, r); done += 1; put(t, p[0] - w / 2, p[1] - h / 2, g.randrange(4) if turn else 0, **(dict(w=w, h=h) if (w, h) != (1, 1) else {}), **k)
def furnish():
    put('treeA', TREE[0] - 2.5, TREE[1] - 2.5, 1, w=5, h=5)
    for t, x, y, r, w, h in ([('beehive', 17 + i * 1.7, 41 + i % 2 * .5, 0, 1, 1) for i in range(4)] + [('trough', 24, 56.6, 0, 2, 1), ('haybale', 23, 51.4, 0, 1, 1), ('haybale', 24.1, 51.8, 1, 1, 1), ('trFarmCart', 20, 52, 0, 2, 3), ('well', 35.6, 53.6, 0, 1, 1),
            ('glSled', 90.4, 22.6, 1, 1, 2), ('glSled', 72.6, 25, 0, 1, 2), ('glSled', 84.4, 34, 1, 1, 2), ('sacks', 81.4, 21.4, 0, 1, 1), ('sacks', 82.4, 22, 1, 1, 1), ('sacks', 90.6, 29.4, 2, 1, 1), ('barrel', 74, 27.4, 0, 1, 1), ('tools', 79, 28, 0, 1, 1), ('sacks', 106.6, 73.8, 0, 1, 1), ('embers', 82.6, 26, 0, 1, 1), ('trBurnedWagon', 158, 70.4, 1, 2, 3)]): put(t, x, y, r); big(x + w / 2, y + h / 2, max(w, h) * .6)
    GREEN = (1, 16, 43, 96); g = random.Random(4); up_ = []      # and what grows on the range, out of reach
    for _ in range(4000):
        p = (g.uniform(-1, 122), g.uniform(-1, 27)); t = 'pine' if p[0] < 62 and g.random() < .75 else 'bigRockA'
        if inside(p, VALE) or near(p, NORTH) < 2.6 or any(near(p, q[:n]) < 2.6 for q, n in BACK) or any(math.dist(p, o) < (2 if t == 'pine' else 5) for o in up_) or t != 'pine' and g.random() < .8 or p[0] > 45 and t == 'pine' and g.random() < .7: continue
        up_.append(p); put(t, p[0] - 1, p[1] - 1, g.randrange(4), w=2, h=2)
        if len(up_) > 95: break
    scatter('treeA', 52, (1, 24, 42, 42), 2, 2, 1.0); scatter('treeA', 56, (1, 62, 42, 94), 2, 2, 1.0); scatter('treeA', 9, (1, 40, 20, 60), 2, 2, 1.0); scatter('treeA', 6, (42, 24, 58, 46), 2, 2, 1.1); scatter('bush', 60, GREEN); scatter('tallGrass', 150, (1, 16, 50, 98), r=.35, turn=False, wall=1.0); scatter('grassTuft', 60, (36, 16, 74, 104), r=.3, turn=False, wall=1.0); scatter('stump', 6, (36, 28, 62, 92))
    scatter('bareTreeA', 16, (48, 14, 104, 104), 2, 2, 1.0); scatter('barePineTop', 9, (54, 14, 124, 104), 2, 2, 1.0); scatter('bareTreeA', 14, (104, 14, 176, 98), 2, 2, 1.0, seed=2); scatter('hollowLog', 5, (60, 16, 150, 100), 3, 1, 1.4)
    scatter('rock', 26, (44, 12, 130, 104), r=.45); scatter('bigRockA', 9, (50, 12, 150, 104), 2, 2, 1.0); scatter('pebbles', 60, (46, 12, 170, 104), r=.3); scatter('bones', 9, (60, 14, 200, 100)); scatter('bigRockA', 16, (150, 10, 228, 106), 2, 2, 1.0, seed=2); scatter('rock', 44, (140, 8, 228, 106), r=.45, seed=2)
    scatter('sfObsidian', 34, (146, 8, 228, 106), r=.45); scatter('embers', 40, (158, 10, 228, 106), r=.4); scatter('ruRubbleBig', 6, (120, 54, 158, 86), 2, 2, 1.0)
    put('treeA', 145, 24, 1, w=2, h=2); put('treeA', 157, 21.8, 0, w=2, h=2); put('treeA', 159, 27.6, 2, w=2, h=2); put('treeA', 146.6, 29.8, 3, w=2, h=2); put('lobedA', 154, 28.8, 0, w=3, h=3); put('bench', 150, 27.4, 0)
    for x, y in ((149, 23), (152, 30.6), (150.6, 24), (158, 26), (143.4, 27.6), (155, 24.4)): put('tallGrass', x, y)
furnish()
THINGS[:] = [o for o in THINGS if not any(near((o['x'] - OFF + o.get('w', 1) / 2, o['y'] - OFF + o.get('h', 1) / 2), smooth(q, 4)) < 2.2 or math.dist((o['x'] - OFF + o.get('w', 1) / 2, o['y'] - OFF + o.get('h', 1) / 2), q[-1]) < r + .8 for q, r in SIDES)]
APP = next((a for a in sys.argv[1:] if a.endswith('.html')), ''); OUT = 'godot/assets/maps/cinder/'; FLOORS = 'e\u00fcdSucyqhl'

# ---- the pictures
def part(x, y, w, h, g=11, only=lambda o: True):
    """What stands in a piece of the zone, as a map of its own (the Cartographer's are 240 squares wide at most)."""
    return doc(w + 2 * g, h + 2 * g, objs=[dict(o, x=round(o['x'] - OFF - x + g, 3), y=round(o['y'] - OFF - y + g, 3)) for o in THINGS if only(o) and x - g + .5 < o['x'] - OFF and o['x'] - OFF + o.get('w', 3) < x + w + g and y - g + .5 < o['y'] - OFF and o['y'] - OFF + o.get('h', 3) < y + h + g])
def jobs():
    import homes
    j, at = [], {}; ask = lambda k, x: (at.__setitem__(k, len(j)), j.append(x)); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o)); one = lambda t, n, w=2, h=2: dict(doc=doc(n + 4, n + 4, objs=[ob(t, (n + 4 - w) / 2, (n + 4 - h) / 2, 0)], nols=1), opt=dict(px=BIG, bg='none'))
    for f in FLOORS: ask(('floor', f), dict(doc=doc(T.SHEET + 2, T.SHEET + 2, t=f * (T.SHEET + 2) ** 2), opt=dict(px=PX, area=dict(x=1, y=1, w=T.SHEET, h=T.SHEET))))
    for d in (1, 2, 3):
        for i in range(4): ask(('wall', d, i), st('quarryWall', face='rough', len=40, drop=d, cover='none', seed=3 + i * 4))
    ask('hole', st('quarryBurrow', width=3, drop=3, face='rough', stage='open', seed=4)); ask('pillar', st('forgePillar')); ask('slabs', dict(stamp='forgeSlabs', opt=dict(px=BIG, w=10, h=9, seed=3))); ask('fountain', one('fountain', 3))
    for v in (1, 2, 3): ask(('slag', v), st('slagHeap', size=3, stage=str(v)))
    for s in (3, 4):
        for v in (1, 2): ask(('heap', s, v), st('rubbleHeap', size=f'{s}x3', variant=v, seed=s + v))
    for t in ('tent', 'tentRound', 'desertTent'): ask(t, one(t, 3))
    for k, f in enumerate(('1', '2', '3')): ask(('vent', k), st('ashVent', stage=f))
    ask('ventbig', st('ashVentBig')); ask('spring', st('ashSpring', stage='cracked'))
    for k in ('new', 'old'):
        for i in range(3): ask(('stake', k, i), dict(stamp='ashStake', opt=dict(px=BIG, stage=k, seed=i + 1)))
    for i, q in enumerate(EDGE): ask(('edge', i), dict(strip='ashDryWall', opt=dict(px=BIG, path=q, seed=i + 2)))
    ask('roots', dict(strip='ashRoots', opt=dict(px=BIG, path=ROOTS, seed=3)))
    [ask(('home', i, k), dict(doc=d, opt=dict(px=BIG, bg='none'))) for i, h in enumerate(HOMES) for k, d in enumerate(homes.docs(h))]
    for x, y, w, h in tiles(W, H, TW, TH): ask(('things', x, y), dict(doc=part(x, y, w, h), opt=dict(px=PX, bg='none', area=dict(x=11, y=11, w=w, h=h))))
    return j, at
tinted = lambda im, k: Image.merge('RGBA', [*(c.point(lambda v, a=a: min(255, int(v * a))) for c, a in zip(im.split()[:3], k)), im.split()[3]])
sized = lambda im, k: im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS)
dark = lambda x: max(0, min(1, (x - 120) / 70))                # how black the rock is by there
def recolour(im, c):
    a = np.asarray(im).astype(np.float32).copy(); g = a[..., :3].mean(-1, keepdims=True) / 150; m = (a[..., 0] > a[..., 2] * 1.25)[..., None] | (c is None); a[..., :3] = np.where(m, np.clip(g * np.array(c or (128, 118, 112)), 0, 255), a[..., :3]); return Image.fromarray(a.astype('uint8'))
def compose(files, at, tile, F):
    import homes
    t0 = time.time(); x, y, w, h = tile; get = lambda k: Image.open(files[at[k]]).convert('RGBA'); s = Window(W, H, x, y, w, h, {f: sheet(files[at[('floor', f)]]) for f in FLOORS}); F_ = lambda size, seed: s.field(size, seed) - .5
    up = lambda a: np.asarray(Image.fromarray(np.ascontiguousarray(a.astype(np.float32))).resize((s.pw, s.ph), Image.BICUBIC, box=(x * R, y * R, (x + w) * R, (y + h) * R))); X, Y = s.X[None, :], s.Y[:, None]; n1, n2 = F_(2.2, 21), F_(.5, 22); seen = lambda q, g=5: any(x - g < a < x + w + g and y - g < b < y + h + g for a, b in q)
    v = X + F_(16, 3) * 34 + n1 * 7 + n2 * 2 + np.abs(Y - 60) * .12; run = lambda a, b: np.clip((v - a) / (b - a), 0, 1)
    # green, then dry, then ash, warm and pale at first and darker the nearer the volcano
    s.im = s.spread(('e', (106, 138, 60), .9), 1); s.patches(('e', (88, 122, 50), .9), 7, .4, 2, .8, 5); s.patches(('\u00fc', (148, 146, 82), .8), 6, .3, 4, .7, 5); s.over(('\u00fc', (152, 142, 92), .8), run(38, 48), 6)
    if v.max() > 44:
        s.over(('S', (180, 166, 154), .75), run(48, 57), 7); s.patches(('d', (190, 172, 156), .45), 9, .4, 8, run(52, 62) * .75, 4); s.patches(('q', (150, 138, 130), .8), 5, .25, 10, run(56, 70) * .7, 8); s.over(('S', (140, 129, 124), .9), run(84, 130) * .92, 11); s.patches(('y', (120, 110, 106), .9), 7, .3, 12, run(110, 130) * .7, 7)
        s.over(('S', (92, 84, 83), 1), run(128, 160), 13); s.over(('u', (66, 60, 63), 1), run(156, 182), 14); s.patches(('c', (74, 69, 74), 1), 6, .4, 15, run(150, 175) * .8, 8)
        # what the wind does with the ash: long low ripples, here and there
        rip = np.sin((Y * 3.1 + X * 1.1 + F_(6, 17) * 26 + n1 * 3)); s.light(1 + .055 * rip * np.clip((s.field(8, 18) - .42) * 5, 0, 1) * run(54, 66) * (1 - run(150, 170)))
        s.patches(('\u00fc', (138, 132, 84), .8), 4, .2, 19, run(46, 52) * (1 - run(62, 84)) * .8, 9)
    # old flows, one over another, each with its lip and its ropes
    if x + w > 144:
        for i, q in enumerate(F.flows):
            d = up(q) + F_(7, 60 + i) * 9 + n1 * 1.6; m = np.clip((7.4 - d) * 5, 0, 1) * run(140, 150)
            lip = np.clip(1 - np.abs(d - 7.9) / .7, 0, 1) * (d > 7.4) * run(136, 146)      # (it falls past the flow's own edge, so a tile may have only that)
            if m.max() <= 0 and lip.max() <= 0: continue
            s.light(1 - .35 * lip); c = [(62, 58, 64), (47, 44, 51), (69, 62, 65), (53, 49, 58)][i]; s.over(('u' if i % 2 else 'c', c, .9), m, 70 + i); ropes = np.sin(d * 5.2 + F_(3, 80 + i) * 9 + n1 * 3); s.light(1 + m * (.13 * ropes * np.clip((s.field(6, 90 + i) - .3) * 4, 0, 1))); s.tint((112, 116, 140), m * np.clip(ropes - .72, 0, 1) * .55); s.light(1 + .22 * np.clip(1 - np.abs(d - 7.2) / .3, 0, 1) * m)
    # the beds the lava came down before: sunk, crusted over
    for q, wide, much in ((F.side, 1.7, .62), (F.bed, 2.6, .9), (F.bed2, 2.3, .65)):
        d = up(q) + n1 * 1.5 + n2 * .3
        if d.min() < wide + 1: m = np.clip((wide - d) * 5, 0, 1) * much; s.light(1 - .3 * np.clip(1 - np.abs(d - wide - .1) / .45, 0, 1) * much); s.over(('u', (74, 68, 68), .95), m, 100); s.light(1 + m * .11 * np.sin(d * 6 + F_(3, 101) * 9)); s.patches(('S', (142, 131, 125), .9), 3, .3, 102, m * .7, 7)
    # they are trenches (v0.140): a bank all round them, in shadow on the side the light comes from and lit on the other, open where a hollow's own bed leaves it
    d = np.minimum.reduce([up(F.bed) - 2.6, up(F.bed2) - 2.3, up(F.side) - 1.7])
    if d.min() < 1.6:
        gy_, gx_ = np.gradient(d, 1 / PX); g_ = np.hypot(gx_, gy_) + 1e-4; lit = (gx_ * .5 + gy_ * .86) / g_; d = d + n1 * 1.1 + n2 * .35; face = np.clip((d + .95) * 5, 0, 1) * np.clip(-d * 7, 0, 1); teeth = np.sin(X * 6.3 + Y * 5.1 + F_(1.1, 104) * 14)
        s.over(('S', (112, 98, 88), .9), face * .92, 103); s.light(1 + face * (lit * .34 - .14 + .10 * teeth * np.clip((s.field(.9, 105) - .3) * 4, 0, 1)))
        s.light(1 - .42 * np.clip(1 - np.abs(d + 1.0) / .22, 0, 1)); s.light(1 - .40 * np.clip((d + 2.1) / 1.2, 0, 1) * (d < -.95) * np.clip(-lit, 0, 1))      # its foot, and the shadow it throws on the bed
        s.light(1 + .22 * np.clip(1 - np.abs(d - .08) / .16, 0, 1)); s.light(1 - .12 * np.clip(1 - d / 1.1, 0, 1) * (d > .24))
    # the springs' stone: cream, with rings of colour round each pool
    d1 = s.inward(S1)
    if d1.max() > -FAR:
        d2 = s.inward(S2); s.over(('l', (210, 194, 160), .32), np.clip((d1 + 2.2 + n1 * 3) * 1.6, 0, 1) * .95, 110); s.over(('c', (226, 212, 180), .45), np.clip(d1 * 20 + .5, 0, 1), 111); s.over(('c', (238, 226, 198), .4), np.clip(d2 * 20 + .5, 0, 1), 112); s.tint((214, 150, 84), np.clip((d1 + 1.4 + n1 * 2) * 2, 0, 1) * np.clip((s.field(3, 113) - .52) * 5, 0, 1) * .3)
        for i, (a, b, r, c) in enumerate(POOLS):
            d = r - np.hypot(X - a, (Y - b) * 1.15) + n1 * .7 + F_(1, 120 + i) * .25
            if d.max() < -2: continue
            for r0, c0, k in ((.95, (226, 176, 92), .55), (.6, (222, 122, 52), .75), (.28, (240, 222, 150), .8)): s.tint(c0, np.clip((d + r0 + n2 * .3) * 6, 0, 1) * (d < .05) * k)
            s.water(d, ('c', dict(a=(64, 176, 176), b=(104, 190, 160), c=(206, 170, 74))[c], .35), 130 + i, dict(a=(16, 104, 130), b=(36, 130, 120), c=(150, 98, 30))[c], (250, 240, 214))
    for i, (a, b, r) in enumerate(VENTS):
        g = np.hypot(X - a, Y - b) + n1 * .35      # (one of them is far from here, at the foot of the volcano)
        if g.min() < 5: s.tint((250, 244, 226), np.clip((r + .75 - g) * 4, 0, 1) * .85)
    s.light(1 + F_(13, 50) * .15 + F_(3.4, 51) * .07)
    # a spring that dried, and the roots that still go to it
    g = np.hypot(X - SPRING[0], (Y - SPRING[1]) * 1.1) + n1
    if g.min() < 4: s.over(('l', (146, 118, 82), .8), np.clip((2.3 - g) * 3, 0, 1), 140); s.light(1 - .2 * np.clip((1.9 - g) / 1.4, 0, 1) - .2 * np.clip(1 - np.abs(g - 2.3) / .3, 0, 1))
    if seen([BOSS], 12): d = np.hypot(X - BOSS[0], Y - BOSS[1]) + n1 * 2; s.over(('S', (104, 95, 92), .8), np.clip((8.2 - d) * 1.4, 0, 1) * .8, 141); s.light(1 - .16 * np.clip(1 - np.abs(d - 7.6) / .4, 0, 1))
    # where the travellers camp: trodden ground, the wagons' ruts coming in and turning, and a fire gone cold
    g = np.hypot(X - CAMPED[0], (Y - CAMPED[1]) * 1.1) + n1 * 2.4
    if g.min() < 7:
        s.over(('d', (158, 142, 124), .6), np.clip((4.5 - g) * 1.2, 0, 1) * .75, 142); s.light(1 - .07 * np.clip((4.6 - g) * 2, 0, 1))
        for q in ([(66.6, 63.6), (67.4, 59.4), (69.4, 54.4), (73.4, 53.2)], [(76.4, 61.2), (75, 58.4), (74.6, 55.6)], [(68.6, 63.8), (68, 60.4), (67.6, 57.4)]):
            d, *_ = s.distance(smooth(q, 8), False); s.light(1 - .26 * np.clip(1 - np.abs(np.abs(d - .5) + n2 * .1) / .1, 0, 1) * np.clip((s.field(1.6, 143) - .25) * 5, 0, 1))
        k = np.hypot(X - CAMPED[0], Y - CAMPED[1]) + n1 * .6; s.tint((52, 47, 46), np.clip((.95 - k) * 3, 0, 1) * .8); s.tint((176, 168, 162), np.clip((.55 - k) * 4, 0, 1) * .75)
    # the ways
    for i, (p, wide, ruts) in enumerate(WAYS):
        l = way_lines[i][0]
        if not seen(l): continue
        west, mid = 1 - np.clip((X - 44) / 18, 0, 1), np.clip((X - 44) / 18, 0, 1) * (1 - np.clip((X - 140) / 26, 0, 1))
        for c, m in (((164, 134, 92), west), ((166, 146, 122), mid), ((112, 100, 92), 1 - west - mid)):
            if m.max() > 0: s.way(l, wide, ('d', c, .55), 200 + i * 10, ruts, .93 if i != 3 else .8, m * np.ones_like(s.im[..., 0]))
    # behind the ravine, the valley as it was
    dm = s.inward(MESA)
    if s.inward(RAVINE).max() > -FAR: dr = s.inward(RAVINE); s.over(('u', (30, 26, 28), .8), np.clip(dr * 20 + .5, 0, 1), 150); s.tint((8, 7, 9), np.clip(dr / 1.5, 0, 1) * .75); s.over(('e', (104, 144, 58), .95), np.clip(dm * 20 + .5, 0, 1), 151); s.patches(('e', (128, 158, 70), .9), 3, .35, 152, np.clip(dm * 20, 0, 1) * .7, 6)
    dk = s.inward(ROCK)
    # the lava, as it is under what the game moves over it: its light on the ground, its black lip
    L = up(F.lava) + n1 * .5 + n2 * .12
    if L.max() > -4:
        s.tint((214, 84, 34), np.exp(-np.clip(-L, 0, 9) / 1.1) * .34 * (dk < 0)); s.over(('u', (44, 36, 37), .9), np.clip((L + .75 + n2 * .5) * 8, 0, 1), 160); s.light(1 + .3 * np.clip(1 - np.abs(L + .62) / .14, 0, 1)); s.over('h', np.clip(L * 16 + .5, 0, 1), 161); s.tint((92, 22, 12), np.clip(1 - np.abs(L - .05) / .2, 0, 1) * (L > -.1) * .8)
    if dk.max() > -FAR: s.over(('c', (108, 98, 94), .9), np.clip(dk * 20 + .5, 0, 1), 162); s.patches(('\u00fc', (124, 122, 78), .8), 2.4, .3, 163, np.clip(dk * 8 - 3, 0, 1) * .8, 7)
    de = s.inward(LEDGE)
    if de.max() > -FAR: s.over(('c', (92, 84, 84), .9), np.clip(de * 20 + .5, 0, 1), 164)
    # the steps in the ground
    walls_ = lambda d: strip(*(files[at[('wall', d, i)]] for i in range(4))); black = (.44, .41, .45)
    if s.inward(RAVINE).max() > -FAR: s.dusk(RAVINE, 1.5, False, .5); s.face(RAVINE, 2, walls_(2), seed=21, tone=(.6, .55, .55)); s.face(MESA, 2, walls_(2), hill=True, seed=22, tone=(.72, .64, .58))
    if dk.max() > -FAR: s.face(ROCK, 1, walls_(1), hill=True, seed=23, tone=(.62, .54, .54))
    if de.max() > -FAR: s.dusk(LEDGE, .8, True); s.face(LEDGE, 1, walls_(1), hill=True, seed=24, tone=black)
    for q, k in ((S1, 25), (S2, 26)):
        if s.inward(q).max() > -FAR: s.dusk(q, .6, True, .3); s.face(q, 1, walls_(1), hill=True, seed=k, tone=(1.22, 1.12, .9))
    # the range over it all, the volcano's foot, and the low black flows to the south
    dv = s.inward(VALE)
    if dv.min() < FAR:
        out = np.clip(.5 - dv * 20, 0, 1); south = np.clip((Y - (93 + n1 * 2)) / 3, 0, 1) if y + h > 84 else np.zeros_like(dv); G = np.clip((X - 105 + F_(9, 170) * 30) / 75, 0, 1)
        s.over(('c', (132, 121, 108), .95), out, 171); s.over(('c', (72, 62, 64), .95), out * G, 172); s.over(('u', (62, 56, 60), .95), out * south * np.clip((X - 26) / 30, 0, 1), 173); s.over(('e', (104, 122, 62), .85), out * np.clip((s.field(5, 174) + .2 * n2 - .4) * 5, 0, 1) * np.clip((-dv - .9) * 3, 0, 1) * np.clip((56 - X) / 22, 0, 1), 175)
        rope = np.sin(Y * 4 + X * .8 + F_(5, 176) * 30); s.light(1 + out * south * .1 * rope)
        g_ = np.ones(3) + G[..., None] * (np.array(black) * 1.15 - 1); keep = s.im.copy()
        for q, n in BACK:                                      # (each step further back stands higher)
            dq = s.inward(q)
            if dq.min() < FAR: o2 = np.clip(.5 - dq * 20, 0, 1); s.over(('c', (146, 134, 119), .95), o2, 177 + n); s.over(('c', (80, 66, 66), .95), o2 * G, 178 + n); s.dusk(q, 2.2); s.face(q, 3, walls_(3), seed=30 + n % 7, part=(0, n))
        s.dusk(VALE, 2.5); s.face(VALE, 3, walls_(3), seed=40, part=(0, NE)); s.face(VALE, 1, walls_(1), seed=41, part=(NE, len(VALE)), tone=(.62, .57, .59))
        north = (np.clip((1.5 - dv) * 6, 0, 1) * np.maximum(1 - south, np.clip((X - 219 + n1 * 3) / 9, 0, 1)))[..., None]; s.im = s.im * (1 - north) + s.im * g_ * north      # (its rock is blacker toward the volcano)
        l = [(231, 90), (236, 95), (243, 103), (252, 115)]     # the drain's channel, down the other side
        if seen(l): d = s.distance(smooth(l, 6), False)[0] + n1 * .5; s.light(1 - .5 * np.clip(1 - np.abs(d - 1.9) / .4, 0, 1)); s.over(('u', (30, 25, 26), .9), np.clip((1.8 - d) * 8, 0, 1), 180); s.tint((8, 7, 8), np.clip((1.5 - d) / 1.2, 0, 1) * .6)
    pic = T.Picture(Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')), (-x, -y), None); dr_ = lambda f: f(ImageDraw.Draw(pic.im))
    # what is laid on it: the steps to the springs, the doors in the rock, what shuts them
    for (ax, ay), (bx, by), wide in STAIRS:
        L_ = math.dist((ax, ay), (bx, by)); ux, uy = (bx - ax) / L_, (by - ay) / L_
        if pic.box([(ax, ay), (bx, by)], 90):
            for i in range(7): t = (i + .5) / 7 * L_; cx, cy = ax + ux * t, ay + uy * t; k = 196 + i * 7; e = L_ / 14; q = [(cx + ux * a * e - uy * b * wide / 2, cy + uy * a * e + ux * b * wide / 2) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]; dr_(lambda d: d.polygon([pic.P(p) for p in q], fill=(k, k - 14, k - 44), outline=(96, 78, 56)))
    if seen([DOOR], 12):
        a = np.asarray(get('slabs')).copy(); hh, ww = a.shape[:2]; r = np.random.default_rng(2); nz = np.asarray(Image.fromarray((r.random((9, 10)) * 255).astype('uint8')).resize((ww, hh), Image.BICUBIC)) / 255.; u = np.linspace(0, 1, ww)[None, :]; e = np.abs(np.linspace(-1, 1, hh))[:, None]; a[..., 3] = (np.clip((u * 1.5 - e * .8 + nz * .8 - .45) * 9, 0, 1) * 255).astype('uint8'); pic.lay(Image.fromarray(a), 224.2, 74, 0)
    for (a, b), k in ((GATE, 1.75), (DOOR, 1.35), (DRAIN, 1.35)):
        if seen([(a, b)], 8):
            im = tinted(sized(get('hole'), k), (.55, .5, .52)); pic.lay(im, a - k * 1.0, b, 90)
            if (a, b) == DOOR: [pic.lay(get('pillar'), a - 1.2, b + v_, 0, cast=.8) for v_ in (-2.3 * k + .2, 2.3 * k - .2)]      # (the valley's gate is laid by the game, over the lava: Vale)
    for a, b, t, z, c in HEAPS: k = dark(a); pic.lay(tinted(get(('heap', z, c)), tuple(1 - k * (1 - v_) for v_ in black)), a, b, t, cast=.4)
    for i, (a, b, z) in enumerate(SLAG): pic.lay(sized(get(('slag', i % 3 + 1)), z / 3), a, b, i * 77, cast=.4)
    if seen([CAMPED]):
        g = random.Random(6)
        for i in range(11): a = i / 11 * math.tau + g.uniform(-.1, .1); c = (CAMPED[0] + math.cos(a) * .95, CAMPED[1] + math.sin(a) * .95); k = g.randrange(104, 140); q = [pic.P((c[0] + math.cos(b) * .2 * g.uniform(.8, 1.15), c[1] + math.sin(b) * .17)) for b in [j * 1.05 for j in range(6)]]; dr_(lambda d: d.polygon(q, fill=(k, k - 6, k - 10), outline=(48, 42, 40)))
        for a, l in ((.5, .8), (2.1, .6), (4.2, .7)): dr_(lambda d: d.line([pic.P((CAMPED[0] + math.cos(a) * .1, CAMPED[1] + math.sin(a) * .1)), pic.P((CAMPED[0] + math.cos(a) * l, CAMPED[1] + math.sin(a) * l))], fill=(30, 25, 24), width=9))
    # the family's wall, the stakes, the roots, the camp, the spouts' mouths and the dry spring
    def along_line(k, q): im = get(k); pic.lay(im, math.floor(min(p[0] for p in q) - 1) + im.width / BIG / 2, math.floor(min(p[1] for p in q) - 1) + im.height / BIG / 2, 0)
    for i, (a, b, r) in enumerate(VENTS):
        if seen([(a, b)], 6): pic.lay(tinted(sized(get('ventbig'), r / .62) if r > 1 else sized(get(('vent', i % 3)), r / (.24, .22, .26)[i % 3]), (1, .95, .83) if i < 6 else (.8, .72, .68)), a, b, 0)
    if seen([SPRING], 6): pic.lay(sized(get('spring'), 2.1 / 1.32), *SPRING, 0)
    for q in WALL:
        l = smooth(q, 3)
        if seen(l): along_line(('edge', WALL.index(q)), EDGE[WALL.index(q)])
    for i, (a, b, u) in enumerate(STAKES):
        if not pic.box([(a, b)], 40): continue
        k = max(0, min(1, (u - 47) / 80)); pic.lay(tinted(sized(get(('stake', 'old' if k > .45 else 'new', i % 3)), 1.45), (1 - .16 * k,) * 3), a, b, random.Random(i).uniform(-7, 7))      # (the older, the greyer)
    if seen(ROOTS, 4):
        along_line('roots', ROOTS)
    for a, b, t, r, c in TENTS: im = get(t); pic.lay(sized(recolour(im, c) if c else im, 1.7), a, b, r, cast=.7)
    if seen([FOUNT]): pic.lay(sized(tinted(recolour(get('fountain'), None), (.95, .9, .86)), 1.4), *FOUNT, 12)
    # the buried village: its roofs, and the ash over half of each
    pic.shadows([(q, .5) for h_ in HOMES for q in homes.outline(h_)])
    for i, h_ in enumerate(HOMES): pic.lay(tinted(get(('home', i, 0)), (.86, .82, .8)), h_['x'], h_['y'], h_['turn'], cut=homes.cuts(h_))
    s.im = np.asarray(pic.im).astype(np.float32)
    for i, h_ in enumerate(HOMES):
        if not seen([(h_['x'], h_['y'])], 8): continue
        g = random.Random(i); a = math.radians(h_['turn']); u = (X - h_['x']) * math.cos(a) + (Y - h_['y']) * math.sin(a); v_ = -(X - h_['x']) * math.sin(a) + (Y - h_['y']) * math.cos(a); hw, hh = h_['w'] / 2, h_['h'] / 2; side = g.choice((-1, 1))
        out = np.maximum(np.abs(u) - hw, np.abs(v_) - hh); lo = v_ - hh * .28 + side * u * .22 + n1 * 2.6 + n2 * .7; m = np.clip(np.minimum(lo * 3, (1.7 - out + n1 * 1.6) * 1.4), 0, 1); rim = np.clip(np.minimum((out + .55 + n1 * .8 + n2 * .4) * 3, (1.3 - out + n1 * 1.6) * 1.4), 0, 1); m = np.maximum(m, rim * .96)
        if i == 5: q = T.place(h_, 4.5, 1.5); m = m * np.clip((np.hypot(X - q[0], Y - q[1]) - 1) * 2, 0, 1)
        s.light(1 - .28 * np.clip(1 - np.abs(lo + .15) / .35, 0, 1) * (out < 0)); s.over(('S', (150, 138, 131), .8), m, 300 + i); s.light(1 + .1 * m * np.clip(1 - np.abs(lo - .35) / .4, 0, 1))
    pic.im = Image.fromarray(np.clip(s.im, 0, 255).astype('uint8'))
    t = np.asarray(get(('things', x, y))).astype(np.float32).copy(); k = np.clip((X - 110) / 70, 0, 1)[..., None] * (1 - np.clip(dm * 4 + 1, 0, 1))[..., None]; warm = (t[..., :1] > 175) & (t[..., 1:2] < 170); t[..., :3] *= np.where(warm, 1, 1 - k * np.array([.45, .48, .44])); pic.over(Image.fromarray(np.clip(t, 0, 255).astype('uint8')))
    os.makedirs(OUT, exist_ok=True); pic.im.save(f'{OUT}{x // TW}-{y // TH}.webp', 'WEBP', quality=82, method=2); return f'{x // TW}-{y // TH}', round(time.time() - t0)

# ---- the game's data, from the same plan
def data(F):
    turned_, circles, tris = [], [], []; X = lambda p: [U(p[0]), U(p[1])]; import shapes, reach
    block_ = lambda x, y, w, l, turn, k: turned_.append([*X((x, y)), U(w), U(l), round(turn % 360, 2), k]); shape = lambda q, k: tris.extend([[c for p in t for c in X(p)] + [k] for t in triangles(q)])
    ours = {t for t in shapes.SHAPE if t != 'well'}; told = []; halves = [(0, 125), (125, 125)]
    for o in THINGS:
        if o['t'] in ours: circles.extend([*X((a - OFF, b - OFF)), U(r), k] for a, b, r, k in shapes.circles(o))
    for (x0, w0), f in zip(halves, T.draw(APP, [dict(doc=part(a, 0, w, H, 6, lambda o, a=a, w=w: o['t'] not in ours and a <= o['x'] - OFF < a + w), solids=True) for a, w in halves])):
        for o in json.load(open(f, encoding='utf8'))['objects']: told.append({**o, **{k: o[k] + x0 - 6 + OFF for k in ('x', 'cx') if k in o}, **{k: o[k] - 6 + OFF for k in ('y', 'cy') if k in o}})
    for o in told:
        k = 0 if o['kind'] == 'tall' else 1
        if o.get('shape') == 'circle': circles.append([*X((o['cx'] - OFF, o['cy'] - OFF)), U(o['r']), k])
        elif 'w' in o: block_(o['x'] - OFF + o['w'] / 2, o['y'] - OFF + o['h'] / 2, o['w'], o['h'], 0, k)
    for h in HOMES: [block_(*T.place(h, a + c / 2, b + d / 2), c + .3, d + .3, h['turn'], 0) for a, b, c, d in T.wings(h)]
    # the range, the volcano and the low flows, with the face each shows
    n = len(NORTH); shape(NORTH + [(264, 46), (264, -20), (-20, -20)], 0); shape(EAST + [(264, 93.6), (264, 47)], 0); j = next(i for i, p in enumerate(SOUTH) if p[0] < 206); shape(SOUTH[:j] + [(264, 124), (264, 98)], 1); shape(SOUTH[j:] + [(-20, 124), (200, 124)], 1)
    for i, (a, b) in enumerate(zip(VALE, VALE[1:])):
        l = math.dist(a, b); high = i < NE; f = face_depth(3 if high else 1)
        if l < .05 or min(a[1], b[1]) < -4 or max(a[1], b[1]) > H + 4: continue
        m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); nx, ny = -(b[1] - a[1]) / l, (b[0] - a[0]) / l
        if not inside((m[0] + nx * .1, m[1] + ny * .1), VALE): nx, ny = -nx, -ny
        if a == DOOR_EDGE[0] and b == DOOR_EDGE[1]:            # (the Forge's door: a hole you go into)
            for y0, y1 in ((a[1], DOOR[1] - 1.5), (DOOR[1] + 1.5, b[1])): block_(a[0] - f / 2, (y0 + y1) / 2, f, y1 - y0, 0, 0)
            continue
        block_(m[0] + nx * f / 2, m[1] + ny * f / 2, l, f, math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])), 0 if high else 1); circles.append([*X(a), U(f - .1), 0 if high else 1])
    for a, b in (GATE, DOOR):
        for k in (-1, 1): circles.append([*X((a - 1.2, b + k * (3.8 if b < 60 else 2.9))), U(.8), 0])
    for q in WALL: l = smooth(q, 3); [block_((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, math.dist(a, b), .8, math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])), 1) for a, b in zip(l, l[1:])]
    for a, b, t, z, _ in HEAPS: block_(a, b, z - 1.2, 2.1, t, 0)
    for a, b, z in SLAG: circles.append([*X((a, b)), U(z / 2 - .1), 1])
    for a, b, *_ in TENTS: circles.append([*X((a, b)), U(1.35), 0])
    for a, b, r, _ in POOLS: circles.append([*X((a, b)), U(r - .2), 1])
    for a, b, r in VENTS: circles.append([*X((a, b)), U(r - .1), 1])
    circles.append([*X(FOUNT), U(1.25), 1])
    for i in range(len(MESA)): a, b, c, d = MESA[i], MESA[(i + 1) % len(MESA)], RAVINE[(i + 1) % len(MESA)], RAVINE[i]; tris.append([*X(a), *X(b), *X(c), 1]); tris.append([*X(a), *X(c), *X(d), 1])
    for i in range(len(ROCK)): a, b, c, d = ROCK[i], ROCK[(i + 1) % len(ROCK)], MOAT[(i + 1) % len(ROCK)], MOAT[i]; tris.append([*X(a), *X(b), *X(c), 2]); tris.append([*X(a), *X(c), *X(d), 2])
    # the lava: circles along the river's middle, which a crossing can cut, small ones on both sides of the bridge, and the lake
    def along(q, step, as_is=False):
        s = list(q) if as_is else smooth(q, 8); acc = 0; out = []
        for a, b in zip(s, s[1:]):
            L = math.dist(a, b)
            while acc < L: t = acc / L; out.append((a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)); acc += step
            acc -= L
        return out
    bx, by, ba = BRIDGE; ca, sa = math.cos(math.radians(ba)), math.sin(math.radians(ba)); off = lambda p: abs(-(p[0] - bx) * sa + (p[1] - by) * ca); PATH = CROSSED
    r0 = WIDE * .47; [circles.append([*X(p), U(r0), 2]) for p in along(CROSSED, .8, True) if math.dist(p, (bx, by)) > 9 or off(p) > r0 + 1.35]
    for i in range(-14, 15):
        for k in range(-7, 8):
            p = (bx + i * .35, by + k * .35 * 1.6); g = min(H * R - 1, int(p[1] * R)), min(W * R - 1, int(p[0] * R)); e = float(min(F.river[g], off(p) - 1.35))
            if e > .3: circles.append([*X(p), U(min(e, 1.2)), 2])
    for p in ((227.4, 50.1), (225.8, 50.3), (175.2, 84.6), (174, 86.6), (172.8, 88.6), (171.4, 90.6), (170, 92.6), (168.6, 94.6)): circles.append([*X(p), U(1.9), 2])      # what magic doesn't cross: by the gate, and into the lake
    for p in along(ARM, .6)[1:]: circles.append([*X(p), U(.95), 2])
    shape(LAKE[::2], 2)
    steps = lambda q, w: dict(pts=[c for p in q for c in X(p)], wall=U(face_depth(1)), up=True); ways = [[*X(a), *X(b), U(w)] for a, b, w in STAIRS]
    out = dict(name='cinder', tiles=dict(dir='res://assets/maps/cinder/', w=TW * T.T, h=TH * T.T, cols=math.ceil(W / TW), rows=math.ceil(H / TH)), w=W * T.T, h=H * T.T, rects=[], circles=circles, turned=turned_, tris=tris, places=[], roadEnds=[], exits=[], layout=None, heights=dict(w=W, h=H, top=0, cuts=[steps(S1, 1), steps(S2, 1), steps(LEDGE, 1)], ways=ways))
    # what the game draws moving over it (world/ash_valley.gd), and what its missions will go by
    x0, y0, x1, y1 = LBOX; cut = (slice(y0 * R, y1 * R), slice(x0 * R, x1 * R)); enc = lambda a: np.clip(a * 127 + 128, 0, 255).round().astype('uint8'); Image.fromarray(np.dstack([enc(F.dx[cut]), enc(F.dy[cut]), enc(F.lava[cut] / 2.5)])).save('godot/assets/cinder/lava.png'); os.makedirs('godot/assets/shores', exist_ok=True)
    Image.fromarray(np.dstack([np.clip(128 + F.river[cut] * 48 / 160 * 127, 0, 255).round().astype('uint8'), (F.along[cut].clip(0, 1) * 255).round().astype('uint8'), np.zeros(F.along[cut].shape, 'uint8')])).save('godot/assets/shores/cinder.png')
    out['ash'] = dict(camped=X(CAMPED), lava=[*X((x0, y0)), U(x1 - x0), U(y1 - y0)], lake=[*X((166, 99)), U(8.4)], bridge=[*X((bx, by)), ba], vents=[[*X((a, b)), r] for a, b, r in VENTS], pools=[[*X((a, b)), r] for a, b, r, _ in POOLS], smoke=X(SMOKE), stakes=[c for a, b, _ in STAKES for c in X((a, b))], beds=dict(main=[c for p in smooth(BED, 6) for c in X(p)], camp=[c for p in smooth(TOCAMP, 6) for c in X(p)], farm=[c for p in smooth(TOFARM, 6) for c in X(p)]))
    out['ash']['flow'] = flow(); out['ash']['spill'] = spill()
    out['heights']['links'] = reach.links(out); json.dump(out, open('godot/zones/cinder.json', 'w')); print(len(turned_), 'turned', len(circles), 'circles', len(tris), 'triangles')
    print('path', [[round(c * 48) for c in p] for p in PATH], 'w', WIDE * 48, 'wood', X((bx, by)), 'box', [round(v * 48) for v in (x0, y0, x1 - x0, y1 - y0)])
    print(json.dumps(dict(packs=[(*map(U, p[:2]), p[2]) for p in PACKS], boss=X(BOSS), door=X(DOOR), drain=X(DRAIN))))
LBOX = (150, 34, 234, 108)
FBOX = (15, 37, 186, 62)
def flow():
    """The way the lava takes down the valley (world/flow.gd): for every point near it, how far along it is and how far from its middle, and which way it goes. flow-main: along, in two bytes, and how far; flow-side: the same for the three hollows' beds; flow-way: the direction."""
    x0, y0, x1, y1 = FBOX; gy, gx = (v.astype(np.float32) for v in np.mgrid[0:(y1 - y0) * R, 0:(x1 - x0) * R]); gx, gy = x0 + (gx + .5) / R, y0 + (gy + .5) / R
    def way(s):
        best = np.full(gx.shape, 1e9, np.float32); al, dx, dy = (np.zeros(gx.shape, np.float32) for _ in range(3)); run = 0
        for (a, b) in zip(s, s[1:]):
            l = math.dist(a, b); ux, uy = (b[0] - a[0]) / l, (b[1] - a[1]) / l; u = np.clip((gx - a[0]) * ux + (gy - a[1]) * uy, 0, l); g = np.hypot(gx - a[0] - ux * u, gy - a[1] - uy * u); m = g < best; best[m] = g[m]; al[m] = run + u[m]; dx[m] = ux; dy[m] = uy; run += l
        return best, al, dx, dy
    line = [p for i, p in enumerate(smooth(BED + TOFARM[1:] + TAIL[1:], 6))]; line = [p for i, p in enumerate(line) if not i or math.dist(p, line[i - 1]) > 1e-6]; m = way(line); arms = [smooth(q, 6) for q, _ in SIDES]; arms = [[p for i, p in enumerate(q) if not i or math.dist(p, q[i - 1]) > 1e-6] for q in arms]; each = [way(q) for q in arms]; k = np.argmin([e[0] for e in each], 0); pick = lambda i: np.choose(k, [e[i] for e in each]); b = lambda a: np.clip(a, 0, 255).round().astype('uint8'); os.makedirs('godot/assets/cinder', exist_ok=True)
    v = np.clip(m[1] * 256, 0, 65535).astype(int); Image.fromarray(np.dstack([b(v // 256), b(v % 256), b(m[0] / 6 * 255)])).save('godot/assets/cinder/flow-main.png'); Image.fromarray(np.dstack([b(pick(1) / 16 * 255), b(k * 60), b(pick(0) / 6 * 255)])).save('godot/assets/cinder/flow-side.png')
    near_ = pick(0) < m[0]; Image.fromarray(np.dstack([b(np.where(near_, pick(i), m[i]) * 127 + 128) for i in (2, 3)] + [b(near_ * 255)])).save('godot/assets/cinder/flow-way.png')
    acc = [0]; [acc.append(acc[-1] + math.dist(a, c)) for a, c in zip(line, line[1:])]; along_ = lambda p: round(min(zip(line, acc), key=lambda z: math.dist(z[0], p))[1], 2); flat = lambda q: [c for p in q for c in (U(p[0]), U(p[1]))]
    return dict(box=[U(x0), U(y0), U(x1 - x0), U(y1 - y0)], main=flat(line), sides=[flat(q) for q in arms], pools=[[U(q[-1][0]), U(q[-1][1]), U(r)] for q, r in SIDES] + [[U(TAIL[-1][0]), U(TAIL[-1][1]), U(3.3)]], at=[along_(q[0]) for q, _ in SIDES], stops=dict(held=along_((48.6, 50.3)), door=along_((28.9, 52.8)), shed=along_((22.8, 49.4)), hives=round(acc[-1], 2)))
def bits():
    f = T.draw(APP, [dict(stamp='castBridge', opt=dict(px=BIG, shadow=False))]); im = Image.open(f[0]).convert('RGBA'); im = im.crop(im.getbbox()); im = sized(im, PX * 1.22 / BIG * 1.5); im.save('godot/assets/cinder/bridge.webp', 'WEBP', quality=92); print('bridge', im.size)
def tents():
    """The tents the ash gatherers put up again elsewhere, after the great night (SpillData.NEW_TENTS)."""
    f = T.draw(APP, [dict(doc=doc(7, 7, objs=[ob('tent', 2.5, 2.5, 0, w=2, h=2)], nols=1), opt=dict(px=BIG, bg='none'))]); im = Image.open(f[0]).convert('RGBA'); im = sized(im.crop(im.getbbox()), 48 * 1.7 / BIG)
    for n, c in (('c9a24a', (201, 162, 74)), ('b0604a', (176, 96, 74)), ('76928a', (118, 146, 138)), ('b8a47c', (184, 164, 124))): recolour(im, c).save(f'godot/assets/cinder/tent-{n}.webp', 'WEBP', quality=92)
    print('tents', im.size)
def young():
    """The young tree that comes up by each root of the stubborn one (v0.139)."""
    f = T.draw(APP, [dict(doc=doc(6, 6, objs=[ob('treeA', 2, 2, 0, w=2, h=2)], nols=1), opt=dict(px=BIG, bg='none'))]); im = Image.open(f[0]).convert('RGBA'); im = sized(im.crop(im.getbbox()), 48 * 1.15 / BIG); im.save('godot/assets/cinder/young.webp', 'WEBP', quality=92); print('young', im.size)
def dug():
    """The house they dig out of Vegahonda once the river has gone out (v0.138): HOMES[0] clean of ash, at the bottom of its pit."""
    import homes
    h = HOMES[0]; f = T.draw(APP, [dict(doc=d, opt=dict(px=BIG, bg='none')) for d in homes.docs(h)[:1]]); n = 15; q = PX; im = Image.open(f[0]).convert('RGBA'); im = im.resize((round(im.width * PX / BIG), round(im.height * PX / BIG)), Image.LANCZOS)
    y, x = np.mgrid[0:n * q, 0:n * q]; x = (x + .5) / q - n / 2; y = (y + .5) / q - n / 2; a = math.radians(h['turn']); u = x * math.cos(a) + y * math.sin(a); v = -x * math.sin(a) + y * math.cos(a); r = np.random.default_rng(8); nz = lambda s, k: np.asarray(Image.fromarray((np.random.default_rng(k).random((s, s)) * 255).astype('uint8')).resize((n * q, n * q), Image.BICUBIC)) / 255. - .5
    wob = nz(14, 1) * .7 + nz(40, 2) * .25; du = np.abs(u) - h['w'] / 2; dv = np.abs(v) - h['h'] / 2; out = np.where((du > 0) & (dv > 0), np.hypot(np.maximum(du, 0), np.maximum(dv, 0)), np.maximum(du, dv)) + wob
    c = np.zeros((n * q, n * q, 4), np.float32); g = nz(90, 3) * 26 + r.normal(0, 4, x.shape)
    def put(col, m): c[..., :3] = c[..., :3] * (1 - m[..., None]) + (np.array(col) + g[..., None]) * m[..., None]; c[..., 3] = np.maximum(c[..., 3], m)
    put((150, 139, 133), np.clip((2.35 - out) * 3, 0, 1) * np.clip((out - 1.0) * 3, 0, 1))      # what they have thrown up round it
    put((176, 165, 158), np.clip((1.95 - out) * 3, 0, 1) * np.clip((out - 1.5) * 4, 0, 1))
    put((58, 50, 50), np.clip((1.25 - out) * 6, 0, 1)); put((104, 93, 86), np.clip((.95 - out) * 3, 0, 1))
    step = np.clip((.95 - np.abs(u - .4)) * 6, 0, 1) * np.clip((v - h['h'] / 2) * 6, 0, 1) * np.clip((h['h'] / 2 + 2.5 - v) * 4, 0, 1); put((132, 120, 111), step); c[..., :3] *= (1 - .3 * step * (np.sin(v * 9) > .6))[..., None]      # the way down to its door
    p = Image.fromarray(np.dstack([np.clip(c[..., :3], 0, 255), c[..., 3] * 255]).astype('uint8')); t = im.rotate(-h['turn'], Image.BICUBIC, expand=True); s_ = Image.new('RGBA', t.size, (0, 0, 0, 0)); s_.putalpha(t.getchannel('A').point(lambda k: int(k * .45))); at_ = ((p.width - t.width) // 2, (p.height - t.height) // 2)
    p.alpha_composite(s_, (at_[0] + 10, at_[1] + 14)); p.alpha_composite(t, at_); p = p.resize((round(p.width * 48 / PX), round(p.height * 48 / PX)), Image.LANCZOS); p.save('godot/assets/cinder/dug.webp', 'WEBP', quality=92); print('dug', p.size)
SBOX = (10, 14, 190, 64)
SPILLS = dict(camp=(TOCAMP[1:-1] + [(86.6, 29), (82, 26.4)], (81.6, 26, 9.4)), farm=(TOFARM[1:-1] + [(47, 49.6), (40, 48.6), (30, 47)], (29.6, 47, 10)))
def spill():
    """The great night's lava (world/spill.gd), on either of its two ways from the fork: one picture for each, how far along (two bytes) and how far from its middle (in tenths of 10 squares), and one with where it goes."""
    x0, y0, x1, y1 = SBOX; gy, gx = (v.astype(np.float32) for v in np.mgrid[0:(y1 - y0) * R, 0:(x1 - x0) * R]); gx, gy = x0 + (gx + .5) / R, y0 + (gy + .5) / R; b = lambda a: np.clip(a, 0, 255).round().astype('uint8'); out = dict(box=[U(x0), U(y0), U(x1 - x0), U(y1 - y0)], ways={}, long={}, pools={})
    for name, (rest, pool) in SPILLS.items():
        s = smooth(BED + rest, 6); s = [p for i, p in enumerate(s) if not i or math.dist(p, s[i - 1]) > 1e-6]; best = np.full(gx.shape, 1e9, np.float32); al, dx, dy = (np.zeros(gx.shape, np.float32) for _ in range(3)); run = 0; acc = [0]
        for p, q in zip(s, s[1:]):
            l = math.dist(p, q); ux, uy = (q[0] - p[0]) / l, (q[1] - p[1]) / l; u = np.clip((gx - p[0]) * ux + (gy - p[1]) * uy, 0, l); g = np.hypot(gx - p[0] - ux * u, gy - p[1] - uy * u); m = g < best; best[m] = g[m]; al[m] = run + u[m]; dx[m] = ux; dy[m] = uy; run += l; acc.append(run)
        v = np.clip(al * 256, 0, 65535).astype(int); Image.fromarray(np.dstack([b(v // 256), b(v % 256), b(best / 10 * 255)])).save(f'godot/assets/cinder/spill-{name}.png'); Image.fromarray(np.dstack([b(dx * 127 + 128), b(dy * 127 + 128), np.zeros(dx.shape, 'uint8')])).resize((gx.shape[1] // 2, gx.shape[0] // 2)).save(f'godot/assets/cinder/spill-{name}-way.png')
        near_ = lambda p: round(min(zip(s, acc), key=lambda z: math.dist(z[0], p))[1], 2); out['ways'][name] = [c for p in s for c in (U(p[0]), U(p[1]))]; out['long'][name] = round(run, 2); out['pools'][name] = [U(c) for c in pool]; out['fork'] = near_(BED[-1])
        if name == 'farm': out['wall'] = near_((47, 49.6))
    return out
def one(a): return compose(*a)
if __name__ == '__main__':
    os.makedirs('godot/assets/cinder', exist_ok=True)
    if 'bits' in sys.argv: bits(); sys.exit()
    if 'dug' in sys.argv: dug(); sys.exit()
    if 'tents' in sys.argv: tents(); sys.exit()
    if 'young' in sys.argv: young(); sys.exit()
    if 'spill' in sys.argv: o = json.load(open('godot/zones/cinder.json')); o['ash']['spill'] = spill(); json.dump(o, open('godot/zones/cinder.json', 'w')); sys.exit()
    F = far_(); data(F)
    if 'data' in sys.argv: sys.exit()
    j, at = jobs(); files = T.draw(APP, j); print('drawn', flush=True); want = [a for a in sys.argv[1:] if re.fullmatch(r'\d-\d', a)]; todo = [t for t in tiles(W, H, TW, TH) if not want or f'{t[0] // TW}-{t[1] // TH}' in want]
    with ProcessPoolExecutor(min(6, len(todo))) as pool:
        for r in pool.map(one, [(files, at, t, F) for t in todo]): print(*r, flush=True)

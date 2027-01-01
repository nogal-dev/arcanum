"""Rimewater (docs/zona-rimewater.md, v0.154): a valley that a flood from the glacier came down thirty years ago, and froze as it fell. 200 by
144 squares, from one plan in squares, like the other zones outside (land.py): you come in by the green and go toward the white.

Usage: python tools/carto/rime.py <cartografo.html> [tile...]  draws it, in tiles -> godot/assets/maps/rime/<column>-<row>.webp, and writes its data
       python tools/carto/rime.py <cartografo.html> data       only its data -> godot/zones/rime.json
       python tools/carto/rime.py plan                         a quick look at the plan -> test/rime-plan.png
"""
import json, math, os, random, re, sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np, shapes, town as T, homes
from PIL import Image, ImageDraw, ImageFilter
from town import ob, doc, inside
from land import *
from travel import Field
W, H, TW, TH = 200, 144, 25, 24
BIG = T.BIG; U = lambda v: round(v * T.T, 1); ONE = 2; OUT = 'godot/assets/maps/rime/'
lip = lambda n: n - face_depth(ONE)
def jag(pts, seed, step=7, k=1.1):
    """A line with bends of its own between its points."""
    r = random.Random(seed); out = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        n = max(1, round(math.dist(a, b) / step)); l = math.dist(a, b) or 1; u = (-(b[1] - a[1]) / l, (b[0] - a[0]) / l)
        for i in range(1, n): t = (i + r.uniform(-.25, .25)) / n; v = r.uniform(-k, k); out.append((a[0] + (b[0] - a[0]) * t + u[0] * v, a[1] + (b[1] - a[1]) * t + u[1] * v))
        out.append(b)
    return out

# ---- the shape of the valley
NORTH = jag([(-6, 45.5), (3, 45), (22, 41), (40, 30), (54, 23), (66, 21), (68, 12), (70, 3.4), (84, 2.4), (100, 3), (107, -1), (110, -8)], 1) + [(-6, -8)]
SOUTH = jag([(-6, 82), (3, 81), (14, 84), (28, 92.5), (42, 106), (62, 121), (84, 129), (112, 134), (140, 138.6), (156, 150)], 2) + [(-6, 150)]
back_ = lambda q, dx, dy, n: [(x + dx, y + dy) for x, y in q[:-n]] + list(q[-n:])
HILLS = [NORTH, SOUTH, back_(NORTH, -6, -7, 1), back_(SOUTH, -5, 7, 1), back_(NORTH, -13, -14, 1), back_(SOUTH, -11, 14, 1)]
# the rock beside the wall, in three steps, with the lookout on top
RAMPS = [dict(lv=1, c=(88, 23), w=3.6, len=5.4), dict(lv=2, c=(80, 16.2), w=3.4, len=5), dict(lv=3, c=(86, 10), w=3.2, len=4.6)]
def flight(pts, i, seed):
    """A line with the straight stretch its stairs need."""
    q = RAMPS[i]; x, y = q['c']; h = q['w'] / 2 + 1.2; return jag([p for p in pts if p[0] < x - h - 1] + [(x - h, y)], seed, 6, .7) + jag([(x + h, y)] + [p for p in pts if p[0] > x + h + 1], seed + 50, 6, .7)
step = lambda q, lv: dict(q=q if turned(q) else q[::-1], lv=lv)
STEPS = [step(flight([(63, 22.4), (74, 22.4), (96, 22), (100.6, 17)], 0, 5) + jag([(102.6, 11), (101, -8)], 6, 6, .8) + [(63, -8)], 1),
         step(flight([(64, 15.4), (74, 16), (91, 15.6), (95.4, 12)], 1, 7) + jag([(96.4, 7), (95, -8)], 8, 6, .8) + [(64, -8)], 2),
         step(flight([(65, 9.6), (76, 10), (89.4, 9.6)], 2, 9) + [(91, 6), (90.4, -8), (65, -8)], 3)]
LOOK = (75, 6.8)
def level(p):
    n = 0
    for s in STEPS:
        if inside(p, s['q']): n = s['lv']
    return n
def edge_walls(s):
    q = s['q']; out = []; cw = turned(q)
    for a, b in zip(q, q[1:] + q[:1]):
        l = math.dist(a, b) or 1; n = ((b[1] - a[1]) / l * (1 if cw else -1), -(b[0] - a[0]) / l * (1 if cw else -1)); m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); o = (m[0] + n[0] * .3, m[1] + n[1] * .3)
        out.append(0 if not (0 <= m[0] <= W and 0 <= m[1] <= H) or inside(o, NORTH) else max(0, s['lv'] - level(o)))
    return out
for s in STEPS: s['walls'] = edge_walls(s)
DEEP = lambda n: min(2.6, face_depth(ONE) + .8 * (n - 1))
# the frozen flood: its foot, from the north rock to the southern mountain, with Ragna's cut in it; and behind, up to the waterfall it came down
CUT = [(80.6, 29.4), (75.4, 30), (75.6, 35.2), (81.6, 35.8)]
_f = jag([(72, 21.6), (78.4, 25), (80.2, 29)], 11, 5, .5); _g = jag([(82, 36.4), (83.6, 48), (82.4, 60), (84.6, 74), (85, 94), (81, 107), (74.6, 115)], 12, 6, .8)
_f, _g = smooth(_f, 3), smooth(_g, 3); FRONT = _f + CUT + _g; REST = jag([(74.6, 115), (62, 109.6), (50, 99.6), (40, 90.8), (30, 82), (20, 76), (13.4, 72.4)], 13, 6, .8)[1:] + [(13, 50)] + jag([(13, 47), (22, 38), (40, 27), (54, 20), (66, 18)], 14, 7, .6)[1:]
REST = smooth(REST, 3)[1:-1]; FLOOD = FRONT + REST; HEART = (71, 61.4)
FALLS = [(14.4, 0), (10.2, 1), (6, 2), (1.6, 3)]              # the waterfall it came down, step above step: how far east each one's lip is
FALL = [(-6, 47), (15, 47.4), (15.4, 60), (14.6, 73), (8, 73.4), (-6, 71.6)]
LAKE = jag([(82, 96), (84, 86), (92, 78.6), (104, 75.4), (117, 76.6), (129, 81.6), (136.4, 89), (137.4, 101), (131, 109), (119, 114.6), (105, 115.4), (92, 112), (84, 104.6)], 15, 8, .7); LAKE = smooth(LAKE, 4, True)
RIVER = smooth([(130, 95), (140, 96), (152, 95), (164, 94), (178, 96), (192, 95.4), (207, 94)], 8); WIDE = 9.2
MELT = 170                                                      # from here on the river runs: its beat hardly reaches
CLEFT = [(45.6, 92), (43.8, 97), (41, 101.4), (39.4, 107.4), (41.4, 108.6), (43.6, 102.6), (46.4, 98), (48.4, 93.8)]      # what shuts the way up to the waterfall
off_ = lambda l, d: [(p[0] - (b[1] - a[1]) / math.dist(a, b) * d, p[1] + (b[0] - a[0]) / math.dist(a, b) * d) for p, a, b in zip(l, [l[0]] + l[:-1], l[1:] + [l[-1]])]
_o = lambda l, s_: [(p[0] + s_ * (b[1] - a[1]) / math.dist(a, b) * h_(p[0]), p[1] - s_ * (b[0] - a[0]) / math.dist(a, b) * h_(p[0])) for p, a, b in zip(l, [l[0]] + l[:-1], l[1:] + [l[-1]])]; h_ = lambda x: WIDE / 2 + 5.4 * max(0, min(1, (147 - x) / 13)) ** 2      # (it opens into the lake)
BED = _o(RIVER, 1) + _o(RIVER, -1)[::-1]
RUN = [p for p in RIVER if p[0] > MELT - 1]; k_ = lambda p: 3.9 * max(0, min(1, (p[0] - MELT) / 18)) ** .6
RUNS = [(p[0], p[1] - k_(p)) for p in RUN] + [(p[0], p[1] + k_(p)) for p in RUN[::-1]]
WAYS = [([(206, 63.6), (186, 64.4), (165, 63.4), (146, 65), (129, 61.4), (118, 57.6), (111, 56.6)], 2.4), ([(135, -4), (134.6, 6), (131, 20), (123, 33), (115.6, 45), (111, 55.4)], 2.2), ([(111, 56.6), (100, 56), (87, 55.4)], 2.2),
        ([(110.6, 58), (111, 67), (109.6, 76)], 1.7), ([(97.4, 55.6), (94, 46.6), (90, 38), (88, 30.6), (88, 20), (84, 19), (80, 19.6), (80, 13.4), (83, 13.4), (86, 13), (86, 7), (80, 6.8), (75.4, 6.8)], 1.3), ([(89, 32), (84, 32.4), (78, 32.6)], 1.2),
        ([(112, 118.4), (99, 119.6), (88, 118.6), (77, 118.6), (62, 114.6), (52, 107.4), (46, 100.6), (38.6, 97.4), (28, 87), (18, 79), (8, 76.6), (-2, 76.6)], 1.1)]
way_lines = [(smooth(p, 8), w) for p, w in WAYS]
SWEPT = [(x + 1.6, y) for x, y in _g if 46 < y < 70]           # they sweep the snow off the foot of the wall every morning
# the hamlet: the houses you can go into are the game's own (settle_data.gd); here, the belfry and the house the flood cut in two
HOUSES = [('house-snow', 91, 50.2), ('cottage-snow', 100.6, 50.6), ('house-snow', 107, 44.6), ('cottage-snow', 119.4, 51), ('house-snow', 91.4, 62), ('cottage-snow', 100, 63.4), ('house-snow', 120, 65.4), ('woodShed-snow', 96, 49.8), ('woodShed-snow', 104.6, 62.8), ('woodShed-snow', 124, 50.4)]
SH = dict(rmat='shingle', rkind='gable', rsnow='some')
def home(name, x, y, w, h, turn, front, roof): return T.stand(x, y, turn, w, h, front, name=name, doors=T.door(front, w, h), wall='z', parts=[((0, 0, w, h), roof, '4')], tall=1, rr=[[0, 0, w, h]])
HOMES = [home('belfry', 105.4, 53, 4, 4, 0, 's', dict(SH, rkind='hip')), home('halved', 85, 66.8, 6, 4, 6, 's', SH)]
WELL = (111.4, 54.2)                                           # (its frozen self is drawn by the game while Ilse needs help)
SUNK = [(69, 42, 5, 4, 28), (62, 49.6, 5, 4, 64), (72, 53.4, 5, 4, -38), (61, 61.8, 5, 4, -22), (70.4, 68.4, 6, 4, 17), (56, 70, 5, 4, 9), (62, 76, 5, 4, -56), (71.6, 82, 6, 4, 50), (70, 96, 5, 4, 27), (50, 58, 5, 4, 75)]      # what it took: middle, size, turned
DROWNED = [('cart', 76, 47, 40), ('barrel', 78.6, 57, 0), ('bench', 77.4, 63, 70), ('treeA', 66, 57, 0), ('pine', 58, 84, 0), ('treeA', 74.6, 90, 0), ('ladder', 77.6, 76.6, 25), ('crate', 74.6, 60, 20), ('barrel', 65.6, 73, 0), ('pine', 52, 47, 0), ('treeA', 45, 66, 0), ('log', 68, 104, 30), ('cart', 66, 88, -20)]

# ---- what stands on it
BIGONE = (108.4, 28.6); GLASS = (94, 6, 126, 41); DEN = (163, 119); SPAWN = (196, 63.7)
PACKS = [(151, 22, 3, 0), (177, 22, 3, 0), (150, 80, 3, 0), (171, 84, 3, 0), (188, 108, 3, 0), (160, 108, 4, 1), (146, 122, 4, 1), (124, 20, 4, 1), (124, 88, 4, 1), (178, 128, 4, 2), (146, 40, 4, 2), (108, 14, 4, 2), (118, 122, 4, 2), (100, 104, 5, 3), (90, 122, 5, 3), (68, 117.6, 5, 3), (30, 88.4, 5, 3)]
THINGS, CLEAR, taken = [], [], []; OFF = 3
def big(x, y, r): taken.append((x, y, r))
for q in RAMPS: big(*q['c'], q['len'] * .8)
for p in PACKS: big(*p[:2], 2.4)
for n, x, y in HOUSES: big(x, y, 3.1)
for h in HOMES: big(h['x'], h['y'], 3.6)
big(*WELL, 3); big(*LOOK, 2.6); big(*SPAWN, 2); big(135, 3, 2); big(*DEN, 3.4); big(87.4, 84, 2); big(88, 30, 4.6); big(98, 29, 2); big(116.6, 60.4, 1.4)
rows = [(l, w / 2 + .4) for l, w in way_lines]
def free(p, r):
    if any(math.dist(p, q[:2]) < r + q[2] for q in taken) or any(near(p, l) < r + w for l, w in rows): return False
    if any(inside(p, q) or near(p, q, True) < r + k for q, k in ((HILLS[0], 4.4), (HILLS[1], 4.4), (FLOOD, 1.6), (FALL, 1), (LAKE, .8), (CLEFT, .8), (BED, .8))): return False
    return not any(n and T.far(p, a, b) < r + (.5 if inside(p, s['q']) else DEEP(n) + .4) for s in STEPS for a, b, n in zip(s['q'], s['q'][1:] + s['q'][:1], s['walls']))
def scatter(t, n, r=.5, turn=True, seed=0, where=None, keep=None, out=None, wide=0, **k):
    g = random.Random(f'{t}{n}{seed}'); done = 0; w, h = (wide, wide) if wide else shapes.FOOT.get(t, (1, 1))
    for _ in range(n * 60):
        if done >= n: return
        x0, y0, x1, y1 = where or (.8, .8, W - .8, H - .8); p = (g.uniform(x0, x1), g.uniform(y0, y1))
        if keep and not keep(*p) or not free(p, r): continue
        big(*p, r); done += 1; (THINGS if out is None else out).append(ob(t, p[0] - w / 2 + OFF, p[1] - h / 2 + OFF, g.randrange(4) if turn else 0, **(dict(w=w, h=h) if (w, h) != (1, 1) else {}), **k))
warm = lambda x, y: (x - 138 + 7 * math.sin(y * .09) + 5 * math.sin(y * .23 + 1)) / 26                  # 0 where the snow begins, 1 where nothing is left of it
clump = lambda x, y: math.sin(x * .21 + y * .16) + math.sin(x * .13 - y * .23) > -.2
CLEAR.append(ob('treeA', BIGONE[0] - 2 + OFF, BIGONE[1] - 2 + OFF, 0, w=4, h=4)); big(*BIGONE, 3)
scatter('barePineTop', 34, .95, where=GLASS, out=CLEAR); scatter('treeA', 22, 1, where=GLASS, seed=2, out=CLEAR); scatter('bareTree', 12, .95, where=GLASS, seed=3, out=CLEAR)
scatter('pine', 62, .85, keep=lambda x, y: warm(x, y) > .75 and clump(x, y)); scatter('treeA', 44, .9, keep=lambda x, y: warm(x, y) > .9 and clump(x, y), seed=1); scatter('pine', 34, .85, keep=lambda x, y: -.6 < warm(x, y) <= .75 and clump(x, y), seed=2, rsnow='some'); scatter('pine', 26, .85, keep=lambda x, y: warm(x, y) <= -.4 and x > 84 and clump(x, y), seed=3, rsnow='lots')
scatter('bigRockA', 12, 1, keep=lambda x, y: warm(x, y) > .4); scatter('snowRock', 18, 1, keep=lambda x, y: warm(x, y) <= .4, seed=1, wide=2); scatter('iceSpire', 7, 1, keep=lambda x, y: x < 104 and y > 74); scatter('iceSpikes', 14, .6, keep=lambda x, y: x < 100)
scatter('rock', 26, .45, keep=lambda x, y: warm(x, y) > .3); scatter('snowRock', 40, .45, keep=lambda x, y: warm(x, y) <= .3); scatter('stump', 8, .45, keep=lambda x, y: 60 < x < 150 and 36 < y < 80); scatter('frostedBush', 40, .5, keep=lambda x, y: -.9 < warm(x, y) < .5); scatter('bush', 40, .5, keep=lambda x, y: warm(x, y) > .7)
scatter('tallGrass', 90, .35, turn=False, keep=lambda x, y: warm(x, y) > .55); scatter('grassTuft', 50, .3, turn=False, keep=lambda x, y: .1 < warm(x, y) < .8); scatter('pebbles', 40, .3); scatter('snowMound', 60, .5, keep=lambda x, y: warm(x, y) < 0); scatter('snowDrift', 30, .8, keep=lambda x, y: warm(x, y) < -.2); scatter('snowPatch', 26, .6, keep=lambda x, y: .3 < warm(x, y) < 1)
FIELD = Field(WAYS[0][0], (184, 64), (150, 64), 1, (8, 9.6, 10.2, 9.4, 7.6), seed=31); FIELD.clear(THINGS, OFF)
THINGS += [ob('fallenPine', DEN[0] - 1 + OFF, DEN[1] - 1 + OFF, 0, w=2, h=2), ob('snowman', 113.8 + OFF, 58.6 + OFF, 0), ob('sled', 93 + OFF, 31 + OFF, 1), ob('signpost', 116.2 + OFF, 59.8 + OFF, 0), ob('iceHole', 112 + OFF, 82 + OFF, 0), ob('iceHole', 121 + OFF, 99 + OFF, 1), ob('stump', 104 + OFF, 57.6 + OFF, 0), ob('log', 121 + OFF, 48 + OFF, 0, w=3, h=1)]
SEEN_ONLY = ('bush', 'tallGrass', 'grassTuft', 'pebbles', 'snowPatch', 'frostedBush', 'snowMound', 'snowDrift', 'sled', 'snowman')
if not all(o['t'] in shapes.SHAPE or o['t'] in SEEN_ONLY for o in THINGS + CLEAR): sys.exit(f"the game would walk through {set(o['t'] for o in THINGS if o['t'] not in shapes.SHAPE and o['t'] not in SEEN_ONLY)}")
BLOCKS = [(85, 27.6, 1.8, 1.4, 8), (90.8, 26.2, 1.5, 1.5, -14), (91, 28.8, 2, 1.4, 20), (86, 34.6, 1.5, 1.2, -8), (79.6, 31.2, 1.6, 1.6, 4), (92.4, 34.2, 1.7, 1.3, 30)]      # what Ragna has sawn

# ---- the pictures
APP = next((a for a in sys.argv[1:] if a.endswith('.html')), ''); FLOORS = 'üecsdtπá'
def part(l, x, y, w, h, g=11): return doc(w + 2 * g, h + 2 * g, objs=[dict(o, x=o['x'] - OFF - x + g, y=o['y'] - OFF - y + g) for o in l if x - g + 1 < o['x'] - OFF < x + w + g - 4 and y - g + 1 < o['y'] - OFF < y + h + g - 4])
def jobs():
    j, at = [], {}; ask = lambda k, x: (at.__setitem__(k, len(j)), j.append(x)); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o))
    for f in FLOORS: ask(('floor', f), dict(doc=doc(T.SHEET + 2, T.SHEET + 2, t=f * (T.SHEET + 2) ** 2), opt=dict(px=PX, area=dict(x=1, y=1, w=T.SHEET, h=T.SHEET))))
    for d in (2, 3):
        for i in range(4): ask(('wall', d, i), st('quarryWall', face='rough', len=40, drop=d, cover='none', seed=3 + i * 4))
    for i, q in enumerate(RAMPS): ask(('ramp', i), st('quarryRamp', width=q['w'], len=q['len'], drop=ONE, rails='none', seed=i + 2))
    for i, h in enumerate(HOMES): [ask(('home', i, k), dict(doc=d, opt=dict(px=BIG, bg='none'))) for k, d in enumerate(homes.docs(h))]
    for i, (x, y, w, h, a) in enumerate(SUNK): ask(('sunk', i), dict(doc=homes.docs(dict(home(f's{i}', x, y, w, h, a, 's', dict(rmat='shingle', rkind='gable')), n=i))[0], opt=dict(px=BIG, bg='none', shadow='floor')))
    for x, y, w, h in tiles(W, H, TW, TH):
        for k, l in (('things', THINGS), ('clear', CLEAR), ('drowned', [ob(t, a - shapes.FOOT.get(t, (1, 1))[0] / 2 + OFF, b - shapes.FOOT.get(t, (1, 1))[1] / 2 + OFF, round(r / 90) % 4, **(dict(w=shapes.FOOT[t][0], h=shapes.FOOT[t][1]) if t in shapes.FOOT else {})) for t, a, b, r in DROWNED])):
            ask((k, x, y), dict(doc=part(l, x, y, w, h), opt=dict(px=PX, bg='none', area=dict(x=11, y=11, w=w, h=h))))
    return j, at
def away(s, line, closed=False, z=8):
    """How far every pixel is from a line, however far (Window.distance only tells it close by)."""
    pw, ph = s.w * z + 2, s.h * z + 2; X = ((np.arange(pw, dtype=np.float32) - .5) / z + s.x)[None, :]; Y = ((np.arange(ph, dtype=np.float32) - .5) / z + s.y)[:, None]; best = np.full((ph, pw), 1e9, np.float32)
    for a, b in zip(line, line[1:] + (line[:1] if closed else [])):
        l = (b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2
        if l < 1e-9: continue
        u = np.clip(((X - a[0]) * (b[0] - a[0]) + (Y - a[1]) * (b[1] - a[1])) / l, 0, 1); best = np.minimum(best, (X - a[0] - (b[0] - a[0]) * u) ** 2 + (Y - a[1] - (b[1] - a[1]) * u) ** 2)
    return np.asarray(Image.fromarray(np.sqrt(best)).resize((s.pw, s.ph), Image.BILINEAR, box=(1, 1, pw - 1, ph - 1)))
def grain(u, v, seed, n=512):
    """Lumps told by any two measures of a place, so that they can follow the way the water went."""
    g = np.random.default_rng(seed).random((n, n)).astype(np.float32); a, b = np.floor(u), np.floor(v); f, h = u - a, v - b; f, h = f * f * (3 - 2 * f), h * h * (3 - 2 * h); i, j = a.astype(np.int64) % n, b.astype(np.int64) % n; k, l = (i + 1) % n, (j + 1) % n
    return (g[j, i] * (1 - f) + g[j, k] * f) * (1 - h) + (g[l, i] * (1 - f) + g[l, k] * f) * h
def mix(s, c, k): k = np.clip(k, 0, 1)[..., None].astype(np.float32); s.im = s.im * (1 - k) + c * k
ramp_ = lambda v, a, b: np.clip((v - a) / (b - a), 0, 1)
def blend(c0, c1, k): return np.array(c0, np.float32) * (1 - k[..., None]) + np.array(c1, np.float32) * k[..., None]
def cracks(s, seed, n, where, tone=(214, 236, 246), k=.75):
    """Fine white cracks, each a line that forks, over a box."""
    g = random.Random(seed); z = 2; m = Image.new('L', (s.pw * z, s.ph * z), 0); d = ImageDraw.Draw(m); P = lambda p: ((p[0] - s.x) * PX * z, (p[1] - s.y) * PX * z)
    def run(p, a, l, w):
        while l > 0: q = (p[0] + math.cos(a) * .7, p[1] + math.sin(a) * .7); d.line([P(p), P(q)], fill=int(255 * min(1, .35 + l / 9)), width=w); p = q; a += g.uniform(-.42, .42); l -= .7; l > 2 and g.random() < .13 and run(p, a + g.choice((-1, 1)) * g.uniform(.6, 1.2), l * .55, max(2, w - 1))
    for _ in range(n): run((g.uniform(where[0], where[2]), g.uniform(where[1], where[3])), g.uniform(0, math.tau), g.uniform(2.5, 9), 4)
    return np.asarray(m.resize((s.pw, s.ph), Image.BOX), np.float32) / 255 * k
def ice(s, m, seed, dark=1.):
    """The lake's: dark and smooth, with what lies deep under it showing through, dusted with snow in places."""
    if m.max() <= 0: return
    deep = s.field(9, seed); c = blend((54, 92, 116), (112, 158, 178), ramp_(deep + .12 * (s.field(1.8, seed + 1) - .5), .3, .75)) * dark; mix(s, c, m); s.over(('π', (92, 142, 168), 1), m * .30, seed + 2)
    mix(s, np.array((226, 243, 250), np.float32), m * cracks(s, seed + 3, 150, (78, 70, 206, 120))); mix(s, np.array((236, 243, 249), np.float32), m * ramp_(s.field(6, seed + 4) + .10 * (s.field(1.1, seed + 5) - .5), .62, .78) * .7)
def flood(s, get, at):
    """The water that stopped. Its foot is the outline; its face leans a little; then the crest, curled and white; and behind, the long back of
    it, with what it took showing through."""
    X, Y = np.meshgrid(s.X, s.Y); fr = away(s, FRONT); allr = away(s, FLOOD + FLOOD[:1]); ins = np.asarray(s.mask(FLOOD, 2), np.float32) / 255; d = np.where(ins > .5, allr, -allr); fall = np.asarray(s.mask(FALL, 2), np.float32) / 255
    m = np.clip(d * 20 + .5, 0, 1) * (ins > .02)
    if m.max() <= 0 and fall.max() <= 0: return
    n1 = grain(fr / 9 + 40, Y / 1.05 + 9, 900); n2 = grain(fr / 3.4 + 7, Y / .42 + 3, 901); n3 = grain(X / 5 + 9, Y / 5 + 2, 902); wav = fr + (n3 - .5) * 5 + 1.1 * np.sin(Y * .21 + 1)
    body = blend((116, 184, 198), (52, 118, 142), ramp_(fr + (n3 - .5) * 12, 3, 34)); body = body * (1 - ramp_(fr, 40, 66)[..., None] * .10); mix(s, body, m); s.over(('t', (84, 152, 172), .9), m * .25, 903)
    # what it took, each at its own depth
    pic = T.Picture(Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')), (-s.x, -s.y), None)
    for i, (x, y, w, h, a) in enumerate(SUNK):
        q = get(('sunk', i)); k = (.62, .5, .42)[i % 3]; q.putalpha(q.getchannel('A').point(lambda v: int(v * k))); pic.lay(q, x, y, a, cut=[[homes.M - .16, homes.M - .16, w + .32, h + .32]])
    q = get(('drowned', s.x, s.y)); q.putalpha(q.getchannel('A').point(lambda v: int(v * .5))); pic.over(q); s.im = np.asarray(pic.im).astype(np.float32).copy()
    # the way it was going: long veins, bubbles pulled out by the fall, and the slow waves behind the crest
    w1 = np.sin(wav * .62); s.im *= (1 + (m * .10 * w1)[..., None]); mix(s, np.array((206, 238, 244), np.float32), m * ramp_(w1, .82, 1) * .34 * ramp_(fr, 3, 8)); mix(s, np.array((26, 78, 104), np.float32), m * ramp_(-w1, .7, 1) * .26 * ramp_(fr, 3, 8))
    mix(s, np.array((214, 242, 247), np.float32), m * ramp_(n1 * .7 + n2 * .3, .60, .80) * .42); mix(s, np.array((30, 86, 112), np.float32), m * ramp_(n1 * .7 + n2 * .3, .36, .18) * .34)
    b = grain(fr / .55 + 5, Y / .16 + 1, 905); mix(s, np.array((236, 250, 252), np.float32), m * ramp_(b, .90, .97) * ramp_(n3, .45, .62) * .7); mix(s, np.array((228, 246, 251), np.float32), m * cracks(s, 906, 90, (14, 18, 86, 116)) * .8)
    mix(s, np.array((238, 244, 250), np.float32), m * ramp_(s.field(7, 907) + .10 * (s.field(1.1, 908) - .5), .68, .82) * ramp_(fr, 8, 18) * .8)      # (snow that has settled on its back)
    side = m * np.clip(1 - (d - .1) / 1.5, 0, 1) * ramp_(fr, 1, 3); mix(s, np.array((36, 92, 116), np.float32), side * .45)
    # its face, and the crest over it
    f = np.where(d > 0, fr, 9); al = s.distance(FRONT, False)[1]; e = grain(al / .3, f / 2.2 + 4, 910); face = m * (f < 1.9); mix(s, blend((46, 108, 132), (150, 212, 222), ramp_(f, .1, 1.7)), face * .92); mix(s, np.array((226, 246, 250), np.float32), face * ramp_(e, .58, .82) * .6); mix(s, np.array((24, 70, 94), np.float32), face * ramp_(e, .38, .2) * .5); s.light(1 - .4 * face * np.clip(1 - f / .28, 0, 1))
    r = grain(al / 1.5, f * 0, 911); lace = grain(Y / .7 + 3, fr / .9, 912); top = 1.35 + r * .7; c = m * ramp_(f, top - .06, top + .06) * ramp_(f, top + 3.6 + lace * 2.6 - 1, top + 1.6 + lace * 1.4 - 1)
    c = c * (1 - .55 * ramp_(lace, .62, .8) * ramp_(f, top + .5, top + 1.6)); mix(s, blend((250, 254, 255), (206, 236, 244), ramp_(f, top, top + 3)), c); s.light(1 - .38 * m * np.clip(1 - np.abs(f - top + .1) / .13, 0, 1))
    # icicles from its lip, down over the face
    g = random.Random(5); z = 2; ic = Image.new('RGBA', (s.pw * z, s.ph * z), (0, 0, 0, 0)); dr = ImageDraw.Draw(ic); P = lambda p: ((p[0] - s.x) * PX * z, (p[1] - s.y) * PX * z)
    for a, b_ in zip(FRONT, FRONT[1:]):
        l = math.dist(a, b_); nx, ny = -(b_[1] - a[1]) / l, (b_[0] - a[0]) / l; u = g.uniform(0, .5)      # (inward is to the right of the way it goes)
        while u < l:
            q = (a[0] + (b_[0] - a[0]) * u / l, a[1] + (b_[1] - a[1]) * u / l); k = g.uniform(.07, .16); lo = g.uniform(-.25, .9); t_ = 1.85; w_ = ((b_[0] - a[0]) / l * k, (b_[1] - a[1]) / l * k); A, B, C = (q[0] + nx * t_ - w_[0], q[1] + ny * t_ - w_[1]), (q[0] + nx * t_ + w_[0], q[1] + ny * t_ + w_[1]), (q[0] + nx * lo, q[1] + ny * lo)
            if s.x - 3 < q[0] < s.x + s.w + 3 and s.y - 3 < q[1] < s.y + s.h + 3: dr.polygon([P(A), P(B), P(C)], fill=(222, 244, 250, 225)); dr.line([P(B), P(C)], fill=(60, 118, 142, 220), width=3)
            u += g.uniform(.25, .75)
    ic = np.asarray(ic.resize((s.pw, s.ph), Image.LANCZOS), np.float32); mix(s, ic[..., :3], ic[..., 3] / 255 * m)
    # the waterfall: hung jets, one step over another
    if fall.max() > 0:
        v = grain(X / 6 + 3, Y / .5 + 7, 920); v2 = grain(X / 2 + 3, Y / .23 + 7, 921); wob = (grain(X * 0 + 1, Y / 2.2 + 5, 922) - .5) * 2.4 + 1.2 * np.cos((Y - 60) * .15); mix(s, blend((52, 118, 144), (128, 194, 208), v), fall); mix(s, np.array((224, 245, 250), np.float32), fall * ramp_(v * .6 + v2 * .4, .56, .74) * .75); mix(s, np.array((28, 80, 106), np.float32), fall * ramp_(v * .6 + v2 * .4, .40, .24) * .6)
        for x, i in FALLS: q = X - x - wob; mix(s, np.array((250, 254, 255), np.float32), fall * ramp_(q, -1.7 - v2 * 1.2, -.4) * (q < 0) * .85); s.light(1 - .5 * fall * (q >= 0) * np.clip(1 - q / 1.5, 0, 1))
def compose(files, at, tile):
    t0 = time.time(); x, y, w, h = tile; get = lambda k: Image.open(files[at[k]]).convert('RGBA'); s = Window(W, H, x, y, w, h, {f: sheet(files[at[('floor', f)]]) for f in FLOORS}); F_ = lambda size, seed: s.field(size, seed) - .5; X, Y = np.meshgrid(s.X, s.Y); n1, n2 = F_(2.2, 21), F_(.5, 22)
    # the ground: grass in the east, paler as it goes, and then snow
    k = (X - 138 + 7 * np.sin(Y * .09) + 5 * np.sin(Y * .23 + 1)) / 26 + F_(9, 30) * .9 + n1 * .35 + n2 * .12; yes = np.ones((s.ph, s.pw), np.float32)
    s.over(('ü', (132, 146, 72), .9), yes, 1); s.over(('e', (112, 134, 62), .85), ramp_(s.field(8, 3) + .1 * n2, .48, .62) * .8, 4); s.over(('ü', (168, 164, 118), .8), ramp_(-k, -1.15, -.45) * .85, 5); s.over(('c', (150, 142, 124), .9), ramp_(s.field(4, 6) + .12 * n2, .66, .74) * ramp_(-k, -1.3, -.3) * .7, 7)
    s.over(('s', (229, 236, 244), .85), ramp_(-k + .55 * (s.field(3.2, 8) - .5), -.42, -.24), 9); s.light(1 + F_(13, 50) * .11 + F_(3.4, 51) * .05); mix(s, np.array((196, 212, 232), np.float32), ramp_(-k, .1, .5) * ramp_(s.field(7, 52), .55, .8) * .35)
    FIELD.paint(s, ('d', (150, 130, 94)), ('ü', (176, 168, 112)))
    for i, q in enumerate(STEPS):
        d = s.inward(q['q'])
        if d.max() <= -FAR: continue
        m = np.clip(d * 20 + .5, 0, 1); s.over(('c', (146, 150, 158)), m, 20 + i * 4); s.over(('s', (232, 238, 246), .8), m * ramp_(s.field(5, 21 + i * 4) + .14 * n2, .34, .44), 22 + i * 4); s.light(1 + .10 * np.clip(1 - np.abs(d - .22) / .2, 0, 1))
    # the ways: trodden snow in the white, earth in the green
    cold = ramp_(-k, -.5, .1)
    for i, (l, wide) in enumerate(way_lines):
        if any(x - 6 < a < x + w + 6 and y - 6 < b < y + h + 6 for a, b in l): s.way(l, wide, ('d', (152, 130, 96), .6), 200 + i * 10, wide > 1.6, (.92 - .62 * cold) if i < 4 else .34); g = s.distance(l, False)[0]; mix(s, np.array((190, 200, 214), np.float32), np.clip((wide / 2 + .15 - g + n1 * .5) * 3, 0, 1) * cold * .38)
    g = s.distance(SWEPT, False)[0]; s.over(('c', (128, 128, 132), .9), np.clip((1.5 - g + n1 * .9) * 2.2, 0, 1) * .75, 260)
    g = np.hypot(X - 111, Y - 56.6) + n1 * 2.4; s.over(('d', (156, 140, 114), .6), np.clip((4.6 - g) * .8, 0, 1) * .55, 262)
    # the lake and the river that leaves it: broken plates at the edge, then the ice
    d = np.maximum(s.inward(LAKE), s.inward(BED) - np.clip(132 - X, 0, 9))
    if d.max() > -1.4:
        d = d + n2 * .16; mix(s, np.array((150, 168, 186), np.float32), np.clip(1 + d / 1.1, 0, 1) * (d < 0) * .5); m = np.clip(d * 24 + .5, 0, 1); ice(s, m, 300); e = grain(X / .8 + Y / 2.2, Y / .8 - X / 2.2, 310); mix(s, np.array((240, 247, 251), np.float32), ramp_(d, -.35, -.2) * ramp_(d, .75, .35) * ramp_(e, .3, .42) * .9); s.light(1 - .3 * np.clip(1 - np.abs(d - .02) / .07, 0, 1)); mix(s, np.array((24, 52, 74), np.float32), m * np.clip(1 - (d - .5) / 1.1, 0, 1) * (d > .5) * .3)
        dr = s.inward(RUNS) + n1 * .5
        if dr.max() > -1: m = np.clip(dr * 22 + .5, 0, 1); mix(s, np.array((233, 244, 250), np.float32), np.clip(1 - np.abs(dr + .12) / .28, 0, 1) * .85); s.over('á', m, 330); v = grain(X / 4, Y / .4, 331); mix(s, np.array((150, 190, 206), np.float32), m * ramp_(v, .7, .9) * .4); s.light(1 - .3 * m * np.clip(1 - dr / .5, 0, 1))
    walls_ = {d_: strip(*(files[at[('wall', d_, i)]] for i in range(4))) for d_ in (2, 3)}
    d = s.inward(CLEFT)
    if d.max() > -FAR: m = np.clip(d * 20 + .5, 0, 1); mix(s, np.array((92, 158, 184), np.float32), m); s.dusk(CLEFT, 1.3, False, .4); mix(s, np.array((8, 26, 44), np.float32), m * ramp_(d, .1, .75) * .95); mix(s, np.array((226, 243, 250), np.float32), np.clip(1 - np.abs(d) / .13, 0, 1) * .9)
    for i, q in enumerate(STEPS):
        if s.inward(q['q']).max() <= -FAR: continue
        gaps = [(r['c'], 90, (r['w'] + 2) / 2) for r in RAMPS if r['lv'] == q['lv']]; n = len(q['q']); a = 0
        while a < n:
            v = q['walls'][a]; e = a
            while e < n and q['walls'][e] == v: e += 1
            if v:
                s.dusk(q['q'], 1.4, True, .3)
                for b in range(v - 1, -1, -1): s.face(q['q'], ONE if b == 0 else 3, walls_[2 if b == 0 else 3], gaps, hill=True, seed=30 + i + b * 5, dark=(1, .93, .86)[b], tone=(.86, .93, 1.06), part=(a, e), shift=b * .8)
            a = e
    # what nobody climbs, on both sides of the valley, with more snow the farther west
    for i, q in enumerate(HILLS):
        d = s.inward(q)
        if d.max() <= -FAR: continue
        m = np.clip(d * 20 + .5, 0, 1); white = ramp_(150 - X + F_(8, 700) * 40, 0, 60); s.over(('c', [(118, 118, 126), (128, 129, 138), (140, 142, 152)][i // 2]), m, 700 + i); s.over(('s', (230, 237, 246), .8), m * ramp_(s.field(4.4, 740 + i) + .16 * n2, .62 - .16 * (i // 2) - .1 * white.mean(), .72 - .16 * (i // 2)) * (.35 + .65 * white), 750 + i); s.dusk(q, 2.4, True, .36); s.face(q, 3, walls_[3], hill=True, seed=60 + i, tone=(.80, .88, 1.02)); [s.face(q, 3, walls_[3], hill=True, seed=64 + i + b, dark=(1, .9, .82)[b], tone=(.80, .88, 1.02), shift=b * .8) for b in (2, 1)] if i < 2 else None; s.face(q, 3, walls_[3], hill=True, seed=60 + i, tone=(.80, .88, 1.02)) if i < 2 else None
    pic = T.Picture(Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')), (-x, -y), None)
    for i, q in enumerate(RAMPS): d = q['len'] / 2 - lip(q['len']); pic.lay(Image.merge('RGBA', [c.point(lambda v, a=a: min(255, int(v * a))) for c, a in zip(get(('ramp', i)).split(), (.84, .92, 1.08, 1))]), q['c'][0], q['c'][1] + d, 0)
    pic.shadows([(q, .9 if h_['name'] == 'halved' else 2) for h_ in HOMES for q in homes.outline(h_)])
    hv = HOMES[1]; pic.lay(get(('home', 1, 0)), hv['x'], hv['y'], hv['turn'], cut=homes.cuts(hv)); s.im = np.asarray(pic.im).astype(np.float32).copy()
    [s.dusk(FLOOD, 1.2 + 1.1 * i, True, .105) for i in range(6)]; flood(s, get, at)
    pic.im = Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')); FIELD.stones(pic); hb = HOMES[0]; pic.lay(get(('home', 0, 0)), hb['x'], hb['y'], hb['turn'], cut=homes.cuts(hb))
    for bx, by, bw, bh, a in BLOCKS:                           # sawn blocks, of the flood's own ice
        c, z = math.cos(math.radians(a)), math.sin(math.radians(a)); q = [(bx + u * c - v * z, by + u * z + v * c) for u, v in ((-bw / 2, -bh / 2), (bw / 2, -bh / 2), (bw / 2, bh / 2), (-bw / 2, bh / 2))]; box = pic.box(q, 60)
        if not box: continue
        o = Image.new('RGBA', (pic.im.width * 2, pic.im.height * 2) if False else ((box[2] - box[0]) * 3, (box[3] - box[1]) * 3), (0, 0, 0, 0)); g = ImageDraw.Draw(o); P = lambda p: ((pic.P(p)[0] - box[0]) * 3, (pic.P(p)[1] - box[1]) * 3); sh = [(p[0] + .5, p[1] + .5) for p in q]
        for r1, r2 in zip(q, q[1:] + q[:1]): g.polygon([P(r1), P(r2), P((r2[0] + .5, r2[1] + .5)), P((r1[0] + .5, r1[1] + .5))], fill=(20, 40, 60, 80))
        g.polygon([P(p) for p in q], fill=(128, 194, 208, 255), outline=(30, 70, 92, 255), width=5); q2 = [(bx + (p[0] - bx) * .82 - .04, by + (p[1] - by) * .78 - .05) for p in q]; g.polygon([P(p) for p in q2], fill=(168, 220, 228, 255)); g.line([P((q2[0][0] * .7 + q2[1][0] * .3, q2[0][1] * .7 + q2[1][1] * .3)), P((q2[3][0] * .5 + q2[2][0] * .5, q2[3][1] * .5 + q2[2][1] * .5))], fill=(232, 248, 251, 255), width=6)
        o = o.resize((box[2] - box[0], box[3] - box[1]), Image.LANCZOS); pic.im.paste(o, box[:2], o)
    # the trees the spray caught, sheathed in ice
    t = np.asarray(get(('clear', x, y))).astype(np.float32).copy(); on = t[..., 3] > 150; l = t[..., :3].mean(-1); c = blend((70, 128, 160), (240, 250, 254), ramp_(l, 22, 128)); t[..., :3] = np.where(on[..., None], c * .86 + t[..., :3] * .14, t[..., :3]); halo = Image.fromarray((on * 255).astype('uint8')); g = np.asarray(halo.filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1)), np.float32); s.im = np.asarray(pic.im).astype(np.float32).copy(); mix(s, np.array((232, 247, 252), np.float32), g / 255 * .8); pic.im = Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')); pic.over(Image.fromarray(t.astype('uint8')))
    pic.over(get(('things', x, y))); os.makedirs(OUT, exist_ok=True); pic.im.save(f'{OUT}{x // TW}-{y // TH}.webp', 'WEBP', quality=84, method=2); return f'{x // TW}-{y // TH}', round(time.time() - t0)

# ---- the game's data, from the same plan
def shown():
    """The crevasse, only as far as it is seen: between the foot of the mountain's wall and the flood."""
    from PIL import ImageDraw as D
    m = Image.new('1', (W * 10, H * 10), 1); d = D.Draw(m); S = lambda q: [(a * 10, b * 10) for a, b in q]
    for q in HILLS[:2]: d.polygon(S(q), fill=0); d.line(S(q + q[:1]), fill=0, width=int(2.55 * 20))
    d.polygon(S(FLOOD), fill=0); out = []
    for side in (CLEFT[:4], CLEFT[:3:-1]):
        l = [(a[0] + (b[0] - a[0]) * i / 40, a[1] + (b[1] - a[1]) * i / 40) for a, b in zip(side, side[1:]) for i in range(40)]
        l = [p for p in l if m.getpixel((int(p[0] * 10), int(p[1] * 10)))]; p, q = l[0], l[4]; out.append([(p[0] * 2 - q[0], p[1] * 2 - q[1])] + l[::6] + l[-1:])      # (and a little under the flood's edge)
    return out[0] + out[1][::-1]
def data():
    X = lambda p: [U(p[0]), U(p[1])]; turned_, circles, tris = [], [], []; shape = lambda q, k: tris.extend([[c for p in t for c in X(p)] + [k] for t in triangles(q)]); block_ = lambda x, y, w, l, turn, k: turned_.append([*X((x, y)), U(w), U(l), round(turn % 360, 2), k])
    for o in THINGS + CLEAR:
        if o['t'] in shapes.SHAPE: circles.extend([*X((x - OFF, y - OFF)), U(r * (1.3 if o.get('w') == 4 else 2 if o['t'] == 'snowRock' and o.get('w') == 2 else 1)), k] for x, y, r, k in shapes.circles(o))
    for q in HILLS[:2]:                                        # with the ground their walls take up
        shape(q, 0); o = 1 if turned(q) else -1
        for a, b in zip(q, q[1:]):
            if not (-6 < a[0] < W + 6 and -6 < a[1] < H + 6): continue
            l = math.dist(a, b); n = ((b[1] - a[1]) / l * o * 2.3, -(b[0] - a[0]) / l * o * 2.3); shape([a, b, (b[0] + n[0], b[1] + n[1]), (a[0] + n[0], a[1] + n[1])], 0); circles.append([*X(b), U(2.3), 0])
    shape(FLOOD, 0); shape(FALL, 0); shape(CLEFT, 1); shape(RUNS, 1); shape(LAKE, 3); shape([p for p in BED if p[0] > 134], 3)
    for h in HOMES: block_(h['x'], h['y'], h['w'] + .3, h['h'] + .3, h['turn'], 0)
    for x, y, w, h, a in BLOCKS: block_(x, y, w, h, a, 1)
    circles.append([*X((113.8 + .5, 58.6 + .5)), U(.4), 1]); circles.append([WELL[0] * T.T, WELL[1] * T.T, 50, 1]); ways = []
    for q in RAMPS:
        x, y = q['c']; l = lip(q['len']); e = q['len'] - l; w = q['w'] / 2
        for s in (-1, 1): shape([(x + s * w, y - l), (x + s * w, y + e), (x + s * (w + 1), y + e)], 1)
        ways.append([*X((x, y + e)), *X((x, y - l)), U(q['w'])])
    out = dict(name='rime', tiles=dict(dir='res://' + OUT[6:], w=TW * T.T, h=TH * T.T, cols=math.ceil(W / TW), rows=math.ceil(H / TH)), w=W * T.T, h=H * T.T, rects=[], circles=circles, turned=turned_, tris=tris, places=[], roadEnds=[], exits=[], layout=None,
               heights=dict(w=W, h=H, top=0, ways=ways, cuts=[dict(pts=[c for p in q['q'] for c in X(p)], up=True, lv=q['lv'], wall=0, walls=[U(DEEP(n)) if n else 0 for n in q['walls']]) for q in STEPS]))
    out['field'] = FIELD.data(U); out['pulse'] = dict(heart=X(HEART), lake=[c for p in LAKE[::2] for c in X(p)], cleft=[c for p in CLEFT for c in X(p)], shown=[c for p in shown() for c in X(p)], drip=[X(p) for p in _g[::1] if 40 < p[1] < 80])
    import reach; out['heights']['links'] = reach.links(out); json.dump(out, open('godot/zones/rime.json', 'w')); print(len(turned_), 'turned', len(circles), 'circles', len(tris), 'triangles')
    print('spawns', json.dumps([dict(x=round(U(a)), y=round(U(b)), n=n, types=[['rimeling'], ['rimeling', 'wisp'], ['rimeling', 'archer'], ['glacier', 'rimeling', 'archer']][k]) for a, b, n, k in PACKS])); print('houses', json.dumps([dict(p=n, x=round(U(a)), y=round(U(b))) for n, a, b in HOUSES]))
def plan():
    z = 8; im = Image.new('RGB', (W * z, H * z), '#e4ebf2'); d = ImageDraw.Draw(im); P = lambda q: [(a * z, b * z) for a, b in q]
    for a in range(0, W, 2):
        for b in range(0, H, 2): warm(a, b) > .3 and d.rectangle([a * z, b * z, a * z + 15, b * z + 15], fill='#a3ab62')
    for q in STEPS:
        d.polygon(P(q['q']), fill=('#b9bfc8', '#cbd1da', '#dde3ea')[q['lv'] - 1])
        for a, b, v in zip(q['q'], q['q'][1:] + q['q'][:1], q['walls']): v and d.line(P([a, b]), fill='#33302a', width=1 + 2 * v)
    d.polygon(P(BED), fill='#7fb0cc'); d.polygon(P(LAKE), fill='#7fb0cc'); d.polygon(P(RUNS), fill='#234f70')
    for l, w in way_lines: d.line(P(l), fill='#c8b080', width=int(w * z))
    d.polygon(P(FIELD.poly), outline='#a06020', width=3)
    for q in HILLS[1::-1]: d.polygon(P(q), fill='#5a5664')
    d.polygon(P(FLOOD), fill='#4a94b0'); d.polygon(P(FALL), fill='#6ab0c8'); d.line(P(FRONT), fill='#fff', width=6); d.polygon(P(CLEFT), fill='#0a1c30')
    for q in RAMPS: x, y = q['c']; d.rectangle([(x - q['w'] / 2) * z, (y - lip(q['len'])) * z, (x + q['w'] / 2) * z, (y + face_depth(ONE)) * z], fill='#ffe08a')
    for h in HOMES: d.polygon(P(T.corners(h)), fill='#a33')
    for n, x, y in HOUSES: a, b = dict(h=(4, 3), c=(3, 3), w=(2, 2))[n[0]]; d.rectangle([(x - a / 2) * z, (y - b / 2) * z, (x + a / 2) * z, (y + b / 2) * z], fill='#c84')
    for x, y, r in taken: d.ellipse([(x - r) * z, (y - r) * z, (x + r) * z, (y + r) * z], outline='#d33')
    for o in THINGS + CLEAR:
        if o['t'] in shapes.SHAPE: x, y = o['x'] - OFF + .5, o['y'] - OFF + .5; d.ellipse([(x - .5) * z, (y - .5) * z, (x + .5) * z, (y + .5) * z], fill='#8df' if o in CLEAR else '#264')
    im.save('test/rime-plan.png'); print(len(THINGS), len(CLEAR), 'things')
if __name__ == '__main__':
    if 'plan' in sys.argv: plan(); sys.exit()
    want = [a for a in sys.argv[1:] if re.fullmatch(r'\d-\d', a)]
    if not want: data()
    if 'data' in sys.argv: sys.exit()
    j, at = jobs(); files = T.draw(APP, j); print('drawn', flush=True); todo = [t for t in tiles(W, H, TW, TH) if not want or f'{t[0] // TW}-{t[1] // TH}' in want]
    with ProcessPoolExecutor(min(6, len(todo))) as pool:
        for r in pool.map(compose, [files] * len(todo), [at] * len(todo), todo): print(*r, flush=True)

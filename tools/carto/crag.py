"""The Galecrag (docs/zona-stormcrag.md, v0.142): a mountain you climb from a meadow to above the clouds, 140 by 224 squares and ten heights, from
one plan in squares, like the other zones outside (land.py). The small one it was tried on (v0.141) was this same script.

Usage: python tools/carto/crag.py <cartografo.html> [tile...]  draws it, in tiles -> godot/assets/maps/crag/<column>-<row>.webp, and writes its data
       python tools/carto/crag.py <cartografo.html> data       only its data -> godot/zones/crag.json, where the cloud lies -> godot/assets/maps/crag/cloud.png, and the chasm's shore
       python tools/carto/crag.py plan                         a quick look at the plan -> test/crag-plan.png
"""
import json, math, os, random, re, sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np, shapes, town as T, homes
from town import ob, doc, inside
from land import *
from travel import Field
W, H, TW, TH = 140, 224, 28, 32
BIG = T.BIG; U = lambda v: round(v * T.T, 1); BAND = .8; ONE = 2       # a height is drawn as a wall two of the Cartographer's drops high; BAND: what each one more adds, in squares
DEEP = lambda n: min(2.6, face_depth(ONE) + BAND * (n - 1))             # how much ground the wall of n heights takes up
OUT = 'godot/assets/maps/crag/'
def jag(pts, seed, step=7, k=1.1, keep=()):
    """A line with bends of its own between its points; none where stairs come down."""
    r = random.Random(seed); out = [pts[0]]
    for a, b in zip(pts, pts[1:]):
        n = max(1, round(math.dist(a, b) / step)); l = math.dist(a, b) or 1; u = (-(b[1] - a[1]) / l, (b[0] - a[0]) / l)
        for i in range(1, n): t = (i + r.uniform(-.25, .25)) / n; v = r.uniform(-k, k); p = (a[0] + (b[0] - a[0]) * t + u[0] * v, a[1] + (b[1] - a[1]) * t + u[1] * v); out += [p] if not any(math.dist(p, c) < d for c, d in keep) else []
        out.append(b)
    return out

# ---- the shape. A terrace is a line from west to east, and up is north. In the east, over the paved road, they all end in a ridge nobody climbs
RAMPS = [dict(lv=1, c=(78, 175.4), w=4, len=6), dict(lv=2, c=(48.2, 159.6), w=4, len=6), dict(lv=3, c=(46.5, 125.6), w=3.6, len=6), dict(lv=4, c=(81, 107), w=3.6, len=6), dict(lv=5, c=(66, 96), w=3.6, len=5), dict(lv=8, c=(51, 33.6), w=3.4, len=5), dict(lv=9, c=(60, 27.4), w=3.2, len=4.6)]
def flight(pts, i, seed):
    """A line with the straight stretch its stairs need."""
    q = RAMPS[i]; x, y = q['c']; h = q['w'] / 2 + 1.3; l = [p for p in pts if p[0] < x - h - 1] + [(x - h, y), (x + h, y)] + [p for p in pts if p[0] > x + h + 1]; k = next(j for j, p in enumerate(l) if p == (x - h, y)); return jag(l[:k + 1], seed) + jag(l[k + 1:], seed + 50)
EAST = jag([(104.8, 175), (106, 160), (102.6, 140), (106.6, 120), (103.4, 100), (107.4, 80), (104, 60), (106.6, 48)], 3, 8, .8); EASTN = jag([(106.6, 48), (107.4, 38), (104.4, 20), (106.6, 6), (106, -5)], 4, 8, .8)
INNER = jag([(97.4, 175), (96.6, 156), (95, 140), (97.6, 122), (95, 104), (96.6, 86), (94.6, 66), (97, 48.6)], 5, 8, .8)
S1 = flight([(-4, 182), (12, 180.6), (26, 177), (50, 181), (90, 176), (101, 174.6)], 0, 10)
S2 = flight([(-4, 164), (12, 163), (26, 166.4), (72, 162.6), (101, 157)], 1, 11)
S3 = flight([(6.6, 126), (12, 127.4), (28, 123.6), (62, 124.6), (74, 121), (101, 121.6)], 2, 12)
S4 = flight([(12, 110.6), (28, 108), (46, 112), (62, 109.6), (101, 107.6)], 3, 13)
S5 = flight([(16.4, 100.6), (34, 95.4), (48, 98), (80, 91), (101, 92)], 4, 14)
BACK = jag([(101, 85.4), (82, 85), (66, 87), (48, 86), (30, 88.6), (19, 89)], 15)
SEVEN = [p for p in jag([(17.4, 44.4), (32, 48.4), (48, 44.6), (62, 48.4), (80, 44.6), (104, 48.4)], 16)] + EASTN + [(14.6, -5)] + jag([(14.4, 6), (12.4, 20), (13.4, 34)], 17)
EIGHT = flight([(17, 30.4), (34, 35), (70, 36), (97, 32)], 5, 18) + jag([(98.6, 20), (96.6, 8), (97, -5)], 19) + [(19.6, -5)] + jag([(20, 6), (17.4, 18)], 20)
NEST = (66, 17.4); NINE = straighten(blob(*NEST, 17, 10.4, 3, 18, .06), RAMPS[6]['c'], 90, 2.9); VIGIL, HAWK = (6.6, 39.6), (89, 56.6)
ISLES = dict(west=(30.4, 72.4, 9.2, 5.9, 2), plaza=(57.6, 73.2, 13.8, 6.7, 1), east=(84, 70, 7.6, 4.6, 4), far=(20, 58.4, 7.4, 4.2, 5), mid=(46, 58.8, 8.8, 4.4, 6), top=(70, 58, 7.6, 4.2, 8), hawk=(*HAWK, 3.4, 2.9, 10))
VOID = [(-6, -6), (100.5, -6), (100.5, 88), (30, 92.6), (13, 120), (-6, 120)]
def step(q, lv, **k): q = q if turned(q) else q[::-1]; return dict(q=q, lv=lv, **k)
STEPS = [step(S1 + [(101, 60), (-4, 60)], 1), step(S2 + [(101, 60), (-4, 60)], 2), dict(q=VOID, lv=-1, void=True),
         step(S3 + [(101, 90), (24, 100)] + jag([(14.6, 101), (9, 104), (7, 114)], 21), 3), step(S4 + [(101, 89), (24, 96)] + [(15.4, 97.6), (12.6, 103)], 4), step(S5 + BACK + [(16.4, 94)], 5)]
STEPS += [step(blob(cx, cy, rx, ry, s, 15, .08), 6) for cx, cy, rx, ry, s in ISLES.values()] + [step(SEVEN, 7), step(EIGHT, 8), step(NINE, 9)]
# what nobody climbs: the ridge over the paved road, with the sled's gully down it (v0.148), and the ranges round it all
GULLY = [(100.6, 44.6), (100.8, 50), (99.8, 60), (100.8, 76), (99.2, 92), (101.2, 108), (100, 124), (98.8, 136), (99.8, 150), (101, 162), (100.6, 178)]; SLIDE = 2.8      # (how wide it is to each side)
def slope(y, off=0):
    """A point of the gully at this height of the map, so far to one side of its middle."""
    l = smooth(GULLY, 8); a, b = next((a, b) for a, b in zip(l, l[1:]) if a[1] <= y <= b[1]); return (a[0] + (b[0] - a[0]) * (y - a[1]) / (b[1] - a[1]) + off, y)
BOULDERS = [slope(y, o) for y, o in ((58, -1.3), (65, 1.4), (72, -.2), (83, 1.7), (84.4, -1.9), (92, .5), (99, -1.5), (101, 1.9), (107, .1), (119, -1.9), (120, .4), (127, 1.7), (133, -1.2), (139, .9), (144, -2), (145, 1.9), (157, -.3), (163, 1.6), (164, -1.8))]      # what the sled has to go round
WEST = jag([(9, 230), (7, 206), (4.4, 190), (2.4, 176), (5, 160), (2.4, 146), (6, 132), (8.6, 125.6), (7.4, 118.6)], 6) + [(4, 116.6), (-6, 116.6)]
SOUTH = jag([(37, 230), (40, 214), (60, 211), (86, 214), (112, 210), (126, 213), (146, 207)], 7); RANGE = jag([(146, 184), (133, 178), (135, 160), (130.4, 142), (135.6, 122), (132, 104), (136, 84), (132, 62), (135.4, 42), (131, 22), (134.6, -6)], 8)
ridge = lambda d: [(x + d, y) for x, y in INNER][1 if d else 0:] + ([(97 + d, 47)] if not d else []) + [(x - d, y) for x, y in EAST[::-1]][:-1 if d else None]
HILLS = [step(INNER + [(97.2, 47), (106.8, 47)] + EAST[::-1], 0)['q']]
for d in (0, 5.4, 11): HILLS += [step([(x - d, y) for x, y in WEST] + [(-40, 116.6), (-40, 230)], 0)['q'], step([(x, y + d) for x, y in SOUTH] + [(160, 207), (160, 270), (37, 270)], 0)['q'], step([(x + d, y) for x, y in RANGE] + [(170, -6), (170, 184)], 0)['q']]
# the chasm across the second height, and the old hanging bridge over it (whole until its quest is made, v0.144)
CHASM, WIDE = [(-4, 149), (14, 145.4), (34, 149), (57.5, 143.4), (78, 146), (92, 139.6), (102, 140)], 4.6
CROSS = ((57.4, 146.9), (57.6, 139.9))                         # the hanging bridge: from the south bank to the north one
line = smooth(CHASM, 8); gap = lambda l, d: [(p[0] - (q[1] - p[1]) / math.dist(p, q) * d, p[1] + (q[0] - p[0]) / math.dist(p, q) * d) for p, q in zip(l, l[1:] + [(2 * l[-1][0] - l[-2][0], 2 * l[-1][1] - l[-2][1])])]
_r = random.Random(4); RIFT = [(x + _r.uniform(-.35, .35), y + _r.uniform(-.3, .3)) for x, y in gap(line, -WIDE / 2)[::2]] + [(x + _r.uniform(-.35, .35), y + _r.uniform(-.3, .3)) for x, y in gap(line, WIDE / 2)[::2]][::-1]
GLEN = blob(116, 202, 14, 2.5, 12, 18, .2)                    # a crack beside the road, where Odo's caravan nearly goes in the fog
def level(p):
    n = 0
    for s in STEPS:
        if inside(p, s['q']): n = s['lv']
    return n
def edge_walls(s):
    """How many heights each edge of a step falls (0 where nobody gets to it)."""
    q = s['q']; out = []; cw = turned(q)
    for a, b in zip(q, q[1:] + q[:1]):
        l = math.dist(a, b) or 1; n = ((b[1] - a[1]) / l * (1 if cw else -1), -(b[0] - a[0]) / l * (1 if cw else -1)); m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); o = (m[0] + n[0] * .3, m[1] + n[1] * .3); i = (m[0] - n[0] * .3, m[1] - n[1] * .3)
        lo = level(o); out.append(0 if not (0 <= m[0] <= W and 0 <= m[1] <= H) or level(i) != s['lv'] else 3 if lo < 0 else max(0, s['lv'] - lo))
    return out
for s in STEPS: s['walls'] = [] if s.get('void') else edge_walls(s)
BRIDGES = [((60.6, 87.4), (60, 78.9)), ((70, 73), (77.8, 71)), ((38.2, 72.6), (45.4, 73.6)), ((27.6, 68.2), (23.4, 61.4)), ((36, 68), (41.4, 62)), ((53.6, 59), (63.6, 58.4)), ((75, 61), (80.6, 67)), ((65.6, 55.2), (62.6, 47.2))]      # from the lower end to the higher
BW = 1.5
WAYS = [([(144, 196), (128, 194), (112, 192), (96, 193)], 2.6), ([(96, 193), (76, 198), (54, 197), (36, 201), (26, 210), (23, 228)], 1.9),
        ([(96, 193), (86, 187), (79.6, 182), (78, 177), (78, 169.6), (66, 168.4), (53, 167), (48.4, 162), (48.2, 153.6), (53, 151), (57.4, 146.4)], 1.5),
        ([(57.6, 140.4), (54, 134), (48, 130), (46.5, 126.6), (46.5, 119.6), (56, 118.4), (70, 116.4), (80, 112), (81, 108), (81, 101.2), (76, 100.4), (68, 100), (66, 97), (66, 91.4), (62.6, 89.4), (60.7, 87.9)], 1.5),
        ([(60, 78.4), (58.6, 74), (64, 72.4), (69.6, 73)], 1), ([(46, 73.7), (52, 75), (58, 74)], 1), ([(78.2, 71), (82, 70), (80.8, 67.4)], .9), ([(37.6, 72.5), (32, 71.2), (28.6, 70.4), (27.8, 68.6)], .9), ([(32, 71.2), (35.6, 68.6)], .9), ([(23.2, 61), (19, 59.6), (15.6, 58.4)], .9), ([(41.6, 61.6), (46, 61.6), (53, 59.2)], .9), ([(64, 58.4), (69, 59.8), (74.6, 60.6)], .9), ([(67, 58.8), (65.8, 55.8)], .9),
        ([(62.4, 46.6), (57, 42), (52, 39.4), (51, 35), (51, 28.8), (55, 29.4), (59.2, 31), (60, 28.6), (60, 23), (61, 21)], 1.3), ([(51, 28.8), (42, 28), (34.4, 28), (31.2, 26.4)], 1.2)]
way_lines = [(smooth(p, 8), w) for p, w in WAYS]
PAVED = [(112.7, 190.6), (119, 178), (121, 158), (117.4, 138), (122.6, 118), (117.4, 98), (122, 78), (118, 56), (122.6, 34), (118.4, 14), (119.6, -4)]; paved = smooth(PAVED, 8)
def home(name, x, y, w, h, turn, front, roof, tint): return T.stand(x, y, turn, w, h, front, name=name, doors=T.door(front, w, h), wall='z', parts=[((0, 0, w, h), roof, '4')], tall=1, rr=[[0, 0, w, h]], tint=tint)
SH = dict(rmat='shingle', rkind='gable'); RED, TEAL, BLUE, OCHRE, PLUM = (1.35, .72, .6), (.72, 1.18, 1.14), (.78, 1.08, 1.75), (1.35, 1.02, .55), (1, .74, 1.12)
HOMES = [home('c0', 26.8, 73.6, 5, 4, -10, 's', SH, RED), home('c1', 33.8, 75, 5, 4, 14, 'n', SH, TEAL), home('c2', 51, 71, 6, 4, -8, 's', SH, RED), home('c3', 64.2, 70, 6, 4, 6, 's', SH, BLUE), home('c4', 53.6, 76.6, 5, 4, 10, 'n', SH, OCHRE), home('c5', 87, 70.6, 5, 4, 12, 'w', SH, OCHRE), home('c6', 46.4, 58, 5, 4, 4, 's', SH, PLUM), home('c7', 71.4, 56.8, 5, 4, -6, 's', SH, RED)]
SPIRE = (31, 16.4, 7.6)                                        # the Spire seen from outside: its middle, how wide, and its door to the south
SPAWN = (137, 195.6); LANDS = [(24, 104.6), (40, 104), (56, 103.6), (70, 104.4), (90, 101)]      # where whoever goes over the drop comes out of the cloud, below
CLEARING = (100.6, 184.6); FOG = (116, 192.5)
PACKS = [(66, 190), (40, 191), (127, 152), (18, 172), (32, 171.6), (90, 168), (113, 112), (84, 151.4), (28, 156), (72, 134), (22, 137), (126, 84), (112, 42), (60, 116), (24, 117), (90, 113.4), (32, 102.4), (80, 97), (44, 91.4), (26, 40.4), (82, 40.4), (88, 16)]

# ---- what stands on it
THINGS, taken = [], []; OFF = 3
def big(x, y, r): taken.append((x, y, r))
for q in RAMPS: big(*q['c'], q['len'] * .8)
for a, b in BRIDGES + [CROSS]: big(*a, 1.8); big(*b, 1.8)
for x, y in PACKS: big(x, y, 2.4)
for h in HOMES: big(h['x'], h['y'], math.hypot(h['w'], h['h']) / 2 + .6)
for p in LANDS + [SPAWN]: big(*p, 1.5)
for x, y in ((89, 183), (58, 172), (88, 160.6), (36, 132), (85, 113)): big(x, y, 2)      # the five mirrors' rocks (v0.143)
for x, y in ((22, 98.4), (18.6, 108), (19, 117)): big(x, y, 1.6)                       # the three basins (v0.148)
big(*NEST, 9); big(*SPIRE[:2], SPIRE[2] + 1); big(31, 27, 2.4); big(*CLEARING, 4.4); big(*FOG, 5); big(118, 195.6, 1.6); big(12.6, 119.4, 1.6); big(*VIGIL, 3); big(*HAWK, 3)
rows = [(l, w / 2 + .4) for l, w in way_lines] + [(paved, 1.9), (line, WIDE / 2 + 1)]
def free(p, r, edge=.5):
    if any(math.dist(p, q[:2]) < r + q[2] for q in taken) or any(near(p, l) < r + w for l, w in rows if min(a[0] for a in l) - 5 < p[0] < max(a[0] for a in l) + 5 and min(a[1] for a in l) - 5 < p[1] < max(a[1] for a in l) + 5): return False
    if any(inside(p, q) for q in HILLS[:4]) or any(near(p, q, True) < r + 1.6 for q in HILLS[:4] + [GLEN]) or inside(p, GLEN): return False
    return not any(n and T.far(p, a, b) < r + (edge if inside(p, s['q']) else DEEP(min(n, 3)) + .4) for s in STEPS for a, b, n in zip(s['q'], s['q'][1:] + s['q'][:1], s['walls'] or [0] * 999))
def scatter(t, n, lev, r=.5, turn=True, seed=0, where=None, keep=None, **k):
    g = random.Random(f'{t}{n}{lev}{seed}'); done = 0; w, h = shapes.FOOT.get(t, (1, 1))
    for _ in range(n * 60):
        if done >= n: return
        x0, y0, x1, y1 = where or (.8, .8, W - .8, H - .8); p = (g.uniform(x0, x1), g.uniform(y0, y1))
        if level(p) not in lev or keep and not keep(*p) or not free(p, r): continue
        big(*p, r); done += 1; THINGS.append(ob(t, p[0] - w / 2 + OFF, p[1] - h / 2 + OFF, g.randrange(4) if turn else 0, **(dict(w=w, h=h) if (w, h) != (1, 1) else {}), **k))
WOOD = (4, 128, 100, 182); LOW = (4, 176, 138, 210); EASTV = (106, 0, 136, 184)
clump = lambda x, y: math.sin(x * .21 + y * .16) + math.sin(x * .13 - y * .23) > -.35
scatter('pine', 120, (1, 2), .85, where=WOOD, keep=clump); scatter('treeA', 64, (1, 2), .9, where=WOOD, keep=clump, seed=2, col='#cfa03a'); scatter('pine', 14, (0,), .85, where=LOW, seed=3); scatter('treeA', 14, (0,), .9, where=LOW, seed=4, col='#cfa03a')
scatter('pine', 34, (0,), .85, where=EASTV, seed=5); scatter('treeA', 18, (0,), .9, where=(106, 70, 136, 184), seed=6, col='#c9a244'); scatter('barePineTop', 26, (2, 3, 4), .85, where=(8, 92, 98, 138)); scatter('barePineTop', 5, (5,), .8, seed=2)
scatter('bigRockA', 10, (0,), 1, where=EASTV); scatter('bigRockA', 6, (0,), 1, where=LOW, seed=1); scatter('bigRockA', 13, (1, 2), 1, where=WOOD); scatter('bigRockA', 16, (3, 4), 1, where=(8, 92, 98, 128)); scatter('bigRockA', 5, (5,), .95); scatter('bigRockA', 13, (7, 8), .95, where=(13, 2, 104, 48), rsnow='lots'); scatter('bigRockA', 3, (6,), .8)
scatter('rock', 60, (0, 1, 2), .45); scatter('rock', 34, (3, 4, 5), .45, seed=1); scatter('snowRock', 26, (7, 8), .45); scatter('iceSpikes', 8, (7, 8), .6); scatter('cairn', 9, (3, 4), .4, turn=False); scatter('bush', 60, (0, 1, 2), .5); scatter('bush', 16, (5, 6), .45, seed=3); scatter('bush', 20, (3, 4), .5, seed=4)
scatter('tallGrass', 230, (0, 1, 2), .35, turn=False); scatter('grassTuft', 130, (3, 4, 5, 6), .3, turn=False); scatter('pebbles', 170, (0, 1, 2, 3, 4, 5, 6, 7), .3); scatter('snowPatch', 22, (5, 6), .6); scatter('snowPatch', 10, (0,), .6, seed=2, where=(108, 0, 132, 34))
# where a company of travellers can stop, in the meadow at the foot (v0.149)
FIELD = Field(WAYS[1][0], (81, 197), (46, 198), 1, (7.6, 8.8, 9.4, 9.2, 8), seed=24); FIELD.clear(THINGS, OFF)
PACKS[:] = [{(66, 190): (61, 205), (40, 191): (30, 189)}.get(p[:2], p[:2]) + p[2:] for p in PACKS]      # (these two or three stood where the field is, or by it: moved once all is scattered, so that nothing else moves)
for x, y in BOULDERS: THINGS.append(ob('bigRockA', x - 1 + OFF, y - 1 + OFF, round(y) % 4, w=2, h=2, rsnow='lots'))
SEEN_ONLY = ('bush', 'tallGrass', 'grassTuft', 'pebbles', 'snowPatch')
if not all(o['t'] in shapes.SHAPE or o['t'] in SEEN_ONLY for o in THINGS): sys.exit(f"the game would walk through {set(o['t'] for o in THINGS if o['t'] not in shapes.SHAPE and o['t'] not in SEEN_ONLY)}")

# ---- the pictures
APP = next((a for a in sys.argv[1:] if a.endswith('.html')), ''); FLOORS = 'üecqydsu'
def tinted(im, k, roof=False):
    """A picture in another colour; roof: all but its walls, which are pale and of no colour."""
    a = np.asarray(im.convert('RGBA')).astype(np.float32); c = np.clip(a[..., :3] * np.array(k, np.float32), 0, 255)
    if roof: hi, lo = a[..., :3].max(-1), a[..., :3].min(-1); w = (np.clip((hi - 130) / 25, 0, 1) * np.clip((40 - hi + lo) / 15, 0, 1))[..., None]; c = c * (1 - w) + a[..., :3] * w
    return Image.fromarray(np.dstack([c, a[..., 3]]).astype('uint8'), 'RGBA')
def part(x, y, w, h, g=11): return doc(w + 2 * g, h + 2 * g, objs=[dict(o, x=o['x'] - OFF - x + g, y=o['y'] - OFF - y + g) for o in THINGS if x - g + 1 < o['x'] - OFF < x + w + g - 3 and y - g + 1 < o['y'] - OFF < y + h + g - 3])
def jobs():
    j, at = [], {}; ask = lambda k, x: (at.__setitem__(k, len(j)), j.append(x)); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o))
    for f in FLOORS: ask(('floor', f), dict(doc=doc(T.SHEET + 2, T.SHEET + 2, t=f * (T.SHEET + 2) ** 2), opt=dict(px=PX, area=dict(x=1, y=1, w=T.SHEET, h=T.SHEET))))
    for d, c, t in ((2, 'none', 'mountainWall'), (2, 'snow', 'mountainWall'), (3, 'none', 'mountainWall'), (3, 'snow', 'mountainWall'), (3, 'fade', 'mountainWallFade')):      # (v0.220: its own wall, which comes undone where it goes down into the cloud)
        for i in range(4): ask(('wall', d, c, i), st(t, len=40, drop=d, cover='none' if c == 'fade' else c, seed=3 + i * 4))
    for i, q in enumerate(RAMPS): ask(('ramp', i), st('mountainRamp', width=q['w'], len=q['len'], drop=ONE, cover='snow' if q['lv'] >= 8 else 'none', seed=i + 2))
    [ask(('home', i, k), dict(doc=d, opt=dict(px=BIG, bg='none'))) for i, h in enumerate(HOMES) for k, d in enumerate(homes.docs(h))]
    road = [doc(44, 146, objs=[T.path('paved', 3, [(x - 97, y + 3 - o) for x, y in paved[::2] if o - 2 < y < o + 142], sm=1)]) for o in (0, 90)]      # (in two halves: the app's maps are no longer than 150)
    for x, y, w, h in tiles(W, H, TW, TH):
        ask(('things', x, y), dict(doc=part(x, y, w, h), opt=dict(px=PX, bg='none', area=dict(x=11, y=11, w=w, h=h))))
        if x + w > 108 and y < 196: ask(('paved', x, y), dict(doc=road[y >= 96], opt=dict(px=PX, bg='none', area=dict(x=max(x, 100) - 97, y=y + 3 - (90 if y >= 96 else 0), w=x + w - max(x, 100), h=h))))
    return j, at
TONE = {0: (1, 1, 1), 1: (1, 1, 1), 2: (1, .99, .96), 3: (.98, .97, .94), 4: (.99, .98, .97), 5: (1.06, 1.04, 1), 6: (1.08, 1.05, 1), 7: (1.08, 1.08, 1.1), 8: (1.08, 1.1, 1.14), 9: (1.1, 1.12, 1.16)}      # each height's rock: warmer and paler the higher, and cold at the top
def compose(files, at, tile):
    t0 = time.time(); x, y, w, h = tile; get = lambda k: Image.open(files[at[k]]).convert('RGBA'); s = Window(W, H, x, y, w, h, {f: sheet(files[at[('floor', f)]]) for f in FLOORS}); F_ = lambda size, seed: s.field(size, seed) - .5; X, Y = s.X[None, :], s.Y[:, None]; n1, n2 = F_(2.2, 21), F_(.5, 22)
    yes = np.ones((s.ph, s.pw), np.float32); seen = lambda q, g=5: any(x - g < a < x + w + g and y - g < b < y + h + g for a, b in q)
    def ground(lv, m, i):
        """What each height is covered with: golden meadow, pine wood, damp rock with moss, bare rock, snow."""
        if lv <= 2: c = ((160, 146, 74), (142, 134, 70), (130, 124, 68))[lv]; s.over(('ü', c, .85), m, 1 + i); s.over(('e', (118, 124, 60), .8), m * np.clip((s.field(9, 3 + i) + .1 * F_(.6, 4) - .52 - .03 * lv) * 5, 0, 1) * .8, 5 + i); s.over(('c', (140, 130, 108)), m * np.clip((s.field(6, 7 + i) + .1 * F_(.6, 8) - .8 + .09 * lv) * 8, 0, 1), 9 + i)
        elif lv <= 4: s.over(('c', (124, 122, 112)), m, 1 + i); s.over(('q', (112, 112, 104), .9), m * np.clip((s.field(5, 3 + i) - .55) * 9, 0, 1) * .8, 5 + i); s.over(('e', (96, 112, 66), .75), m * np.clip((s.field(5, 7 + i) + .12 * F_(.6, 8) - .5) * 6, 0, 1) * .85, 9 + i)
        elif lv <= 6: s.over(('c', (168, 156, 130)), m, 1 + i); s.over(('ü', (166, 148, 80), .85), m * np.clip((s.field(5, 7 + i) + .12 * F_(.6, 8) - (.36 if lv == 6 else .5)) * 6, 0, 1) * .95, 9 + i); s.over(('y', (150, 140, 118)), m * np.clip((s.field(6, 11 + i) - .66) * 9, 0, 1) * .7, 13 + i)
        else: s.over(('c', (138, 140, 146)), m, 1 + i); s.over(('s', (232, 238, 245), .7), m * np.clip((s.field(6, 7 + i) + .14 * F_(.6, 8) - (.56, .42, .28)[lv - 7]) * 7, 0, 1), 9 + i)
    ground(0, yes, 0)
    if x + w > 100:                                            # the valley of the paved road goes pale and cold as it climbs north; the south-west begins to be Rimewater's
        k = np.clip((74 - Y + F_(9, 40) * 40) / 60, 0, 1) * yes; s.over(('c', (140, 140, 132)), k * np.clip((s.field(6, 41) - .42) * 6, 0, 1) * .8, 42); s.over(('ü', (140, 142, 116), .8), k * .7 * np.clip((.6 - s.field(6, 41)) * 6, 0, 1), 43); s.over(('s', (230, 236, 243), .7), np.clip((k - .55) * 3, 0, 1) * np.clip((s.field(5, 44) + .14 * n2 - .5) * 7, 0, 1), 45)
    if x < 56 and y + h > 184: s.over(('s', (230, 236, 243), .7), np.clip((36 - X + F_(9, 46) * 26) / 7, 0, 1) * np.clip((Y - 199 + F_(8, 47) * 20) / 5, 0, 1), 48)
    for i, q in enumerate(STEPS):
        d = s.inward(q['q'])
        if d.max() <= -FAR: continue
        m = np.clip(d * 20 + .5, 0, 1)
        if q.get('void'): s.over(('c', (86, 90, 98)), m, 500)     # (rock far below, that nobody sees through the cloud)
        else: ground(q['lv'], m, 20 * i + 20); s.light(1 + .10 * np.clip(1 - np.abs(d - .22) / .2, 0, 1))
    s.light(1 + F_(13, 50) * .14 + F_(3.4, 51) * .07)
    # the travellers' field: trodden ground, ruts, and a fire gone cold
    FIELD.paint(s, ('d', (154, 130, 88)), ('ü', (178, 162, 96)))
    g = np.hypot(X - NEST[0], (Y - NEST[1]) * 1.4) + n1 * 2
    if g.min() < 11: s.light(1 - .10 * np.clip(9 - g, 0, 1)); s.over(('c', (120, 120, 126)), np.clip(7.6 - g, 0, 1) * .6, 144)      # (where she lies; her nest comes with her, v0.145)
    if ('paved', x, y) in at: p = np.zeros((s.ph, s.pw, 4), np.float32); q = np.asarray(get(('paved', x, y))).astype(np.float32); p[:, -q.shape[1]:] = q; k = p[..., 3:] / 255 * np.clip((s.field(1.6, 61) + .3 * F_(.4, 62) - .2) * 6, .3, 1)[..., None]; s.im = s.im * (1 - k) + np.clip(p[..., :3] * np.array([1.42, 1.36, 1.24], np.float32), 0, 255) * k
    for i, (l, wide) in enumerate(way_lines):
        if seen(l): high = np.clip((92 - Y) / 6, 0, 1); snow = np.clip((50 - Y) / 3, 0, 1); s.way(l, wide, ('d', (162, 134, 90), .55), 200 + i * 10, wide > 1.3, .9 * (1 - snow * .5) * (1 - .25 * high))
    walls_ = {(d, c): strip(*(files[at[('wall', d, c, i)]] for i in range(4))) for d, c in ((2, 'none'), (2, 'snow'), (3, 'none'), (3, 'snow'), (3, 'fade'))}
    for i, q in enumerate(STEPS):
        if q.get('void') or s.inward(q['q']).min() >= FAR or s.inward(q['q']).max() <= -FAR: continue
        n = len(q['q']); gaps = [(r['c'], 90, (round(r['w']) + 2) / 2) for r in RAMPS if r['lv'] == q['lv']]
        k = 0
        while k < n:                                           # stretch by stretch, as high as each one stands
            v = q['walls'][k]; e = k
            while e < n and q['walls'][e] == v: e += 1
            if v:
                bands = max(1, min(4, v))
                x1, y1 = [(q['q'][k][c] + q['q'][(k + 1) % n][c]) / 2 for c in (0, 1)]; fog = v == 3 and q['lv'] >= 5 and not any(level((x1 + math.cos(t) * 1.2, y1 + math.sin(t) * 1.2)) == q['lv'] - 3 for t in (0, .8, 1.6, 2.4, 3.2, 4, 4.8, 5.6))      # (under it there is only the drop)
                if v < 4: s.dusk(q['q'], 1.1 + .35 * v, True, .34)
                for b in range(bands - 1, -1, -1):              # (from the lowest up; each one comes undone over the next, so that a high cliff is one wall)
                    last = b == bands - 1; snow = q['lv'] >= 7 and b == 0; f = (1.1, 1.55) if last and fog else None if last else (.85, 1.3)
                    s.face(q['q'], ONE if last and b == 0 else 3, walls_[(3, 'fade') if last and fog else (2 if last and b == 0 else 3, 'snow' if snow else 'none')], gaps, hill=True, seed=30 + i + b * 5, dark=(1, .84, .66)[b] if fog else (1, .93, .86, .8)[b], tone=TONE[q['lv']], part=(k, e), shift=b * BAND, fade=f)
            k = e
    for q, low in ((RIFT, .85), (GLEN, .7)):                   # the chasm and the crack by the road: their near walls, and then the dark
        d = s.inward(q)
        if d.max() <= -FAR: continue
        m = np.clip(d * 20 + .5, 0, 1); s.over(('c', (74, 72, 76)), m, 520); s.dusk(q, 1.6, False, .5); s.face(q, 3, walls_[3, 'none'], seed=77, tone=(.86, .84, .84)); s.tint((9, 10, 18), m * np.clip((d - .7) / 1.1, 0, 1) * low + m * np.clip(d / .8, 0, 1) * .25)
    # what nobody climbs, each step further back standing higher, with snow to the north
    for i, q in enumerate(HILLS):
        d = s.inward(q)
        if d.max() <= -FAR: continue
        m = np.clip(d * 20 + .5, 0, 1); cold = np.clip((64 - Y + F_(8, 700) * 26) / 26, 0, 1); far_ = (i + 2) // 3; s.over(('c', [(134, 126, 112), (140, 131, 116), (150, 141, 126), (160, 152, 138)][min(3, far_)]), m, 700 + i); s.over(('e', (112, 118, 62), .8), m * np.clip((s.field(5, 720 + i) - .55) * 6, 0, 1) * .7 * (1 - cold), 730 + i); s.over(('s', (232, 238, 245), .7), m * cold * np.clip((s.field(4, 740 + i) + .15 * n2 - .36) * 7, 0, 1), 750 + i)
        s.dusk(q, 2.4, True); s.face(q, 3, walls_[3, 'none'], hill=True, seed=60 + i)
        if i == 0:                                             # its east side stands over the valley all the way down
            e0 = len(INNER) + 2 if q == INNER + [(97.2, 47), (106.8, 47)] + EAST[::-1] else 0; e1 = e0 + len(EAST) - 1
            for b in (3, 2, 1, 0): s.face(q, 3, walls_[3, 'none'], hill=True, seed=60 + b * 5, dark=(1, .93, .86, .8)[b], part=(e0, e1), shift=b * BAND, fade=None if b == 3 else (.85, 1.3), till=(None, 175.6, 173.4, 171.2)[b])
            g = smooth(GULLY, 8); dg, *_ = s.distance(g, False); mo = np.maximum(m, np.abs(X - 100.6) < 5); mg = np.clip((SLIDE - dg + n1 * .7 + n2 * .3) * 4, 0, 1) * mo * np.clip((177.4 - Y + n1 * 2) * 1.2, 0, 1); s.light(1 - .3 * np.clip(1 - np.abs(dg - SLIDE - .15) / .4, 0, 1) * m); s.over(('s', (232, 239, 247), .6), mg, 760); s.tint((150, 172, 205), mg * np.clip((dg - SLIDE + 1) / 1.1, 0, 1) * .35)
    pic = T.Picture(Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')), (-x, -y), None)
    for i, q in enumerate(RAMPS): d = q['len'] / 2 - lip(q['len']); pic.lay(tinted(get(('ramp', i)), TONE[q['lv']]), q['c'][0], q['c'][1] + d, 0)
    if seen([SPIRE[:2]], 14): s.im = np.asarray(pic.im).astype(np.float32); spire(s, X, Y, n1, n2); pic.im = Image.fromarray(np.clip(s.im, 0, 255).astype('uint8'))
    pic.shadows([(q, .9) for h_ in HOMES for q in homes.outline(h_)])
    FIELD.stones(pic)
    for i, h_ in enumerate(HOMES): pic.lay(tinted(get(('home', i, 0)), h_['tint'], True), h_['x'], h_['y'], h_['turn'], cut=homes.cuts(h_))
    t = np.asarray(get(('things', x, y))).astype(np.float32).copy(); r_, g_, b_ = t[..., 0], t[..., 1], t[..., 2]; larch = np.clip(np.minimum((g_ - r_ * 1.12) / 14, (g_ - b_ * 1.45) / 14), 0, 1) * np.clip((g_ - 66) / 20, 0, 1)      # (its broad trees are larches here, golden in autumn)
    t[..., :3] = t[..., :3] * (1 - larch[..., None]) + np.clip(g_[..., None] * np.array([1.16, .86, .30]), 0, 255) * larch[..., None]; pic.over(Image.fromarray(t.astype('uint8'))); os.makedirs(OUT, exist_ok=True); pic.im.save(f'{OUT}{x // TW}-{y // TH}.webp', 'WEBP', quality=84, method=2); return f'{x // TW}-{y // TH}', round(time.time() - t0)
lip = lambda n: n - face_depth(ONE)
def spire(s, X, Y, n1, n2):
    """The Sky Spire from outside and above: three rings of old stone, one inside the other, eight ribs, and the wind that turns in its shaft."""
    cx, cy, r = SPIRE; dx, dy = X - cx, Y - cy; d = np.hypot(dx, dy); a = np.arctan2(dy, dx); lit = -(dx + dy) / (np.sqrt(2) * np.maximum(d, .1)); on = lambda k, soft=20: np.clip((k - d) * soft + .5, 0, 1)
    sh = np.clip((r + .4 - np.hypot(dx - np.clip((dx + dy) / 2, 0, 3.4), dy - np.clip((dx + dy) / 2, 0, 3.4))) * 2, 0, 1); s.tint((14, 16, 28), sh * (d > r) * .45)
    rib = np.minimum.reduce([np.maximum(np.abs(-dx * math.sin(k) + dy * math.cos(k)) - .62, np.abs(dx * math.cos(k) + dy * math.sin(k) - r) - .9) for k in (math.pi / 8 + i * math.pi / 4 for i in range(8))])
    s.over(('c', (150, 152, 160), .5), np.clip(-rib * 20 + .5, 0, 1), 900); s.light(1 - .5 * np.clip(1 - np.abs(rib) / .07, 0, 1))
    for i, (k, wide, c) in enumerate(((r, 1.5, (168, 168, 174)), (r - 1.5, 1.7, (150, 151, 160)), (r - 3.2, 1.4, (176, 176, 180)))):
        m = on(k); s.over(('c', c, .45), m, 901 + i); n = round(k * 5.4); course = np.floor((k - d) / .75); joint = np.minimum(np.abs(((a / math.tau * n + course * .5) % 1) - .5) * math.tau * k / n, 9); ring_ = (d < k) & (d > k - wide)
        s.light(1 - .28 * ring_ * np.maximum(np.clip(1 - np.abs(joint - math.pi * k / n * 1.0) / .05, 0, 1), np.clip(1 - (((k - d) / .75) % 1) / .08, 0, 1))); s.light(1 + ring_ * (.05 + lit * (.12 if i != 1 else -.16))); s.light(1 - .55 * np.clip(1 - np.abs(d - k) / .08, 0, 1))
    k = r - 4.6; m = on(k); s.tint((26, 32, 52), m * .96); swirl = np.sin(a * 3 + d * 3.4 + n1 * 2); s.tint((150, 186, 224), m * np.clip(swirl - .35, 0, 1) * np.clip((k - d) / .5, 0, 1) * .55); s.light(1 - .5 * np.clip(1 - np.abs(d - k) / .12, 0, 1))
    u, v = np.abs(dx), dy - r; door = np.clip(np.minimum(1.25 - u, np.minimum(v + 1.5, .5 - v)) * 20 + .5, 0, 1); s.tint((16, 16, 26), door * .96); frame = np.abs(np.maximum(u - 1.45, np.abs(v + .5) - 1.15)); s.tint((198, 196, 192), np.clip((.2 - frame) * 20, 0, 1) * (v < .7) * .9)
    for i in range(3): t = np.clip(np.minimum(1.9 + i * .25 - u, .27 - np.abs(v - .8 - i * .5)) * 20 + .5, 0, 1); s.over(('c', (190 - i * 12, 188 - i * 12, 186 - i * 10), .4), t, 910 + i); s.light(1 - .3 * t * (v - .8 - i * .5 > .18))

# ---- the game's data, from the same plan
def data():
    X = lambda p: [U(p[0]), U(p[1])]; turned_, circles, tris = [], [], []; shape = lambda q, k: tris.extend([[c for p in t for c in X(p)] + [k] for t in triangles(q)])
    block_ = lambda x, y, w, l, turn, k: turned_.append([*X((x, y)), U(w), U(l), round(turn % 360, 2), k])
    def bank(a, b, w, k=1):                                    # the two ropes that keep you on a bridge
        l = math.dist(a, b); n = (-(b[1] - a[1]) / l, (b[0] - a[0]) / l); m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
        for s in (-1, 1): block_(m[0] + n[0] * s * (w / 2 + .1), m[1] + n[1] * s * (w / 2 + .1), l + .5, .2, math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])), k)
    for o in THINGS:
        if o['t'] in shapes.SHAPE: circles.extend([*X((x - OFF, y - OFF)), U(r), k] for x, y, r, k in shapes.circles(o))
    for q in HILLS[:4]: shape(q, 0)
    for h in HOMES: block_(h['x'], h['y'], h['w'] + .3, h['h'] + .3, h['turn'], 0)
    n = 24; cx, cy, r = SPIRE; gap_ = 1.35                      # the Spire, all but its door
    for i in range(n):
        a = math.tau * i / n
        if abs(math.cos(a) * r) > gap_ + .3 or math.sin(a) < 0: circles.append([*X((cx + math.cos(a) * (r - 1), cy + math.sin(a) * (r - 1))), U(1.05), 0])
    circles.append([*X((cx, cy)), U(r - 1.8), 0])
    # the chasm: pieces along its middle that a crossing can cut, all but where the old bridge hangs
    l = [(p, q) for p, q in zip(line, line[1:]) if p[0] < 101]; up_, dn = gap(line, -WIDE / 2 + .25), gap(line, WIDE / 2 - .25); bx = (CROSS[0][0] + CROSS[1][0]) / 2; g_ = BW / 2 + .1
    for i in range(len(line) - 1):
        q = [up_[i], up_[i + 1], dn[i + 1], dn[i]]; x0, x1 = min(p[0] for p in q), max(p[0] for p in q)
        if x1 < bx - g_ or x0 > bx + g_: shape(q, 1); continue
        at_ = lambda a, b, x: (x, a[1] + (b[1] - a[1]) * (x - a[0]) / ((b[0] - a[0]) or 1))
        if x0 < bx - g_ - .1: shape([up_[i], at_(up_[i], up_[i + 1], bx - g_), at_(dn[i], dn[i + 1], bx - g_), dn[i]], 1)
        if x1 > bx + g_ + .1: shape([at_(up_[i], up_[i + 1], bx + g_), up_[i + 1], dn[i + 1], at_(dn[i], dn[i + 1], bx + g_)], 1)
    bank(*CROSS, BW); shape(GLEN, 1)
    ways = []
    for q in RAMPS:                                            # its two banks, and the way itself
        x, y = q['c']; l = lip(q['len']); e = q['len'] - l; w = q['w'] / 2
        for s in (-1, 1): shape([(x + s * w, y - l), (x + s * w, y + e), (x + s * (w + 1), y + e)], 1)
        ways.append([*X((x, y + e)), *X((x, y - l)), U(q['w'])])
    for a, b in BRIDGES: bank(a, b, BW); ways.append([*X(a), *X(b), U(BW)])
    out = dict(name='crag', tiles=dict(dir='res://' + OUT[6:], w=TW * T.T, h=TH * T.T, cols=math.ceil(W / TW), rows=math.ceil(H / TH)), w=W * T.T, h=H * T.T, rects=[], circles=circles, turned=turned_, tris=tris, places=[], roadEnds=[], exits=[], layout=None,
               heights=dict(w=W, h=H, top=0, ways=ways, cuts=[dict(pts=[c for p in q['q'] for c in X(p)], up=True, lv=q['lv'], wall=0, **(dict(void=True) if q.get('void') else dict(walls=[U(DEEP(min(n, 3))) if n else 0 for n in q['walls']]))) for q in STEPS]),
               peaks=dict(cloud='res://' + OUT[6:] + 'cloud.png', inside=[3, 4], nest=X(NEST), lands=[X(p) for p in LANDS], lee=[[0, U(51), U(98), U(33), .3]], bridges=[[*X(a), *X(b), U(BW)] for a, b in BRIDGES + [CROSS]]))
    out['field'] = FIELD.data(U)
    out['gully'] = dict(line=[[round(a, 2), round(b, 2)] for a, b in smooth(GULLY, 8)], wide=SLIDE, rocks=[[round(a, 2), round(b, 2)] for a, b in BOULDERS])      # (for the sled: in squares)
    # where the cloud lies: how far each point is from the heights it hides (red: from below; green: those that stand out of it, with their bridges; blue: without them)
    n = 6; lv = np.zeros((H * n, W * n), int)
    def fill(q, v): m = Image.new('L', (W * n, H * n), 0); ImageDraw.Draw(m).polygon([(a * n, b * n) for a, b in q], fill=255); lv[np.asarray(m) > 0] = v
    for q in STEPS: fill(q['q'], q['lv'])
    m = Image.new('L', (W * n, H * n), 0); ImageDraw.Draw(m).polygon([(a * n, b * n) for a, b in HILLS[0]], fill=255); m = np.asarray(m) > 0; yy = np.mgrid[0:H * n, 0:W * n][0] / n; lv = np.where(m, np.select([yy < 88, yy < 122], [6, 4], 2), lv)      # (the ridge comes out of it as the terraces beside it do)
    def off(m):
        """How far inside m each cell is, in squares (outside, less than nothing), no further than 5."""
        e = m.copy(); e[1:-1, 1:-1] &= m[:-2, 1:-1] & m[2:, 1:-1] & m[1:-1, :-2] & m[1:-1, 2:]; ys, xs = np.nonzero(m & ~e); yy, xx = np.mgrid[0:H * n, 0:W * n]; best = np.full(m.shape, 1e9, np.float32)
        edge_ = (ys > 0) & (ys < H * n - 1) & (xs > 0) & (xs < W * n - 1); ys, xs = ys[edge_], xs[edge_]
        for a, b in zip(ys, xs): y0, y1, x0, x1 = max(0, a - 5 * n), a + 5 * n + 1, max(0, b - 5 * n), b + 5 * n + 1; best[y0:y1, x0:x1] = np.minimum(best[y0:y1, x0:x1], np.hypot(yy[y0:y1, x0:x1] - a, xx[y0:y1, x0:x1] - b))
        return np.clip(np.where(m, best, -best) / n, -5, 5)
    m = Image.new('L', (W * n, H * n), 0); os.makedirs(OUT, exist_ok=True)
    for a, b in BRIDGES: ImageDraw.Draw(m).line([(a[0] * n, a[1] * n), (b[0] * n, b[1] * n)], fill=255, width=round((BW + .9) * n))
    Image.fromarray(np.dstack([np.clip(128 + off(v) * 25, 0, 255) for v in ((lv >= 3) | (lv < 0), (lv >= 5) | (np.asarray(m) > 0), lv >= 5)]).astype('uint8')).save(OUT + 'cloud.png')
    # the chasm's shore, for the light while you conjure (as shores.py does): how far, and how far along its middle
    x0, y0, x1, y1 = BOX; px = 12; yy, xx = np.mgrid[0:(y1 - y0) * px, 0:(x1 - x0) * px].astype(np.float32); xx, yy = (xx + .5) / px + x0, (yy + .5) / px + y0; best, along = np.full(xx.shape, 99, np.float32), np.zeros(xx.shape, np.float32); path_ = [p for p in line if p[0] <= 96]; full = sum(map(math.dist, path_, path_[1:])); acc = 0
    for a, b in zip(path_, path_[1:]): L = math.dist(a, b); u = np.clip(((xx - a[0]) * (b[0] - a[0]) + (yy - a[1]) * (b[1] - a[1])) / L ** 2, 0, 1); g = np.hypot(xx - a[0] - (b[0] - a[0]) * u, yy - a[1] - (b[1] - a[1]) * u); k = g < best; best = np.where(k, g, best); along = np.where(k, (acc + u * L) / full, along); acc += L
    Image.fromarray(np.dstack([np.clip(128 + (WIDE / 2 - best) * 48 / 160 * 127, 0, 255).round().astype('uint8'), (along * 255).round().astype('uint8'), np.zeros(xx.shape, 'uint8')])).save('godot/assets/shores/crag.png')
    import reach; out['heights']['links'] = reach.links(out); json.dump(out, open('godot/zones/crag.json', 'w')); print(len(turned_), 'turned', len(circles), 'circles', len(tris), 'triangles')
    print('path', [[round(c * 48) for c in p] for p in path_[::2] + path_[-1:]], 'w', round(WIDE * 48), 'wood', X((bx, (CROSS[0][1] + CROSS[1][1]) / 2)), 'box', [v * 48 for v in (x0, y0, x1 - x0, y1 - y0)]); print('packs', [(*map(U, p), level(p)) for p in PACKS])
BOX = (0, 132, 104, 156)
def plan():
    z = 8; im = Image.new('RGB', (W * z, H * z), '#a99f4c'); d = ImageDraw.Draw(im); P = lambda q: [(a * z, b * z) for a, b in q]; C = {-1: '#dfe9f0', 1: '#97904a', 2: '#8a8648', 3: '#7d7c68', 4: '#86847a', 5: '#a89a78', 6: '#b5a680', 7: '#b9bcbd', 8: '#d3dae0', 9: '#f3f7fa'}
    for q in STEPS:
        d.polygon(P(q['q']), fill=C[q['lv']])
        for a, b, v in zip(q['q'], q['q'][1:] + q['q'][:1], q['walls'] or []): v and d.line(P([a, b]), fill='#33302a', width=1 + 2 * v)
    for q in (RIFT, GLEN): d.polygon(P(q), fill='#14141c')
    for l, w in way_lines + [(paved, 3)]: d.line(P(l), fill='#c8b080', width=int(w * z))
    for i, q in enumerate(HILLS): d.polygon(P(q), fill=('#4a4654', '#4a4654', '#5a5664', '#6a6674')[(i + 2) // 3])
    d.line(P(GULLY), fill='#dfe9f7', width=2 * z)
    for q in RAMPS: x, y = q['c']; d.rectangle([(x - q['w'] / 2) * z, (y - lip(q['len'])) * z, (x + q['w'] / 2) * z, (y + face_depth(ONE)) * z], fill='#ffe08a')
    for a, b in BRIDGES + [CROSS]: d.line(P([a, b]), fill='#8a5a2a', width=int(BW * z))
    for h in HOMES: d.polygon(P(T.corners(h)), fill='#a33')
    for x, y, r in taken: d.ellipse([(x - r) * z, (y - r) * z, (x + r) * z, (y + r) * z], outline='#d33')
    for o in THINGS:
        if o['t'] in shapes.SHAPE: x, y = o['x'] - OFF + .5, o['y'] - OFF + .5; d.ellipse([(x - .5) * z, (y - .5) * z, (x + .5) * z, (y + .5) * z], fill='#264')
    im.save('test/crag-plan.png'); print(len(THINGS), 'things', [(p, level(p)) for p in PACKS + LANDS if level(p) < 0])
if __name__ == '__main__':
    if T.clash(): sys.exit(T.clash())
    if 'plan' in sys.argv: plan(); sys.exit()
    want = [a for a in sys.argv[1:] if re.fullmatch(r'\d-\d', a)]
    if not want: data()
    if 'data' in sys.argv: sys.exit()
    j, at = jobs(); files = T.draw(APP, j); print('drawn', flush=True); todo = [t for t in tiles(W, H, TW, TH) if not want or f'{t[0] // TW}-{t[1] // TH}' in want]
    with ProcessPoolExecutor(min(6, len(todo))) as pool:
        for r in pool.map(compose, [files] * len(todo), [at] * len(todo), todo): print(*r, flush=True)

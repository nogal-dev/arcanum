"""Greystone Quarry (docs/zona-cantera.md): a pit in three steps, the road to it and the hill round it, from one plan in squares.

Usage: python tools/carto/quarry.py <cartografo.html> [tile...]  draws the zone, in tiles -> godot/assets/maps/quarry/<column>-<row>.webp, and writes its data
       python tools/carto/quarry.py data                         only its data -> godot/zones/quarry.json
       python tools/carto/quarry.py plan                         a quick look at the plan -> test/quarry/plan.png
       python tools/carto/quarry.py <cartografo.html> bits        the pieces its missions change: mouths, wedges, carts -> godot/assets/quarry/
       python tools/carto/quarry.py <cartografo.html> works [tile...]   the tiles that change once the quarry is at work (the incline clear, its rails whole) -> godot/assets/maps/quarry/works/
       python tools/carto/quarry.py <cartografo.html> north       the tiles that change once the north of the high step is cleared -> godot/assets/maps/quarry/north/
       python tools/carto/quarry.py <cartografo.html> secrets     what the hill keeps, and the Colossus in parts (v1051+) -> godot/assets/quarry/
       python tools/carto/quarry.py <cartografo.html> body        cut blocks, wedges and what the Colossus is put together from meanwhile -> godot/assets/quarry/
       python tools/carto/quarry.py <cartografo.html> trade       what the trade works with (v1049+): the crane in parts, the crates of ore -> godot/assets/quarry/
"""
import json, math, os, random, re, sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np, town as T
from town import ob, path, doc, inside
from land import *
W, H, TW, TH = 180, 170, 36, 34                                # the zone, and one of its tiles, in squares
BIG = T.BIG; U = lambda v: round(v * T.T, 1)

# ---- the pit. Each cut goes a level down; its ramps: where they cross its edge, which way down, how wide, how long, their rails
A, B, C = ring(80, 66, 62, 50, 22, 3), ring(80, 60, 40, 34, 17, 8), ring(74, 55, 26, 20, 12, 4)
OLD = ring(152, 134, 15, 11, 11, 12)                           # the first quarry, given up long ago
MID = (80, 62); GATE = hit(B, 74, MID); LINE = [(97, 58), (144, 68)]; SLOPE = math.degrees(math.atan2(-10, -47))      # the road's way down to the low step; the incline
def crossing(poly):
    """Where the incline goes over an outline."""
    for a, b in zip(poly, poly[1:] + poly[:1]):
        (x1, y1), (x2, y2), (x3, y3), (x4, y4) = *LINE, a, b; d = (x2 - x1) * (y4 - y3) - (y2 - y1) * (x4 - x3)
        if abs(d) < 1e-9: continue
        t = ((x3 - x1) * (y4 - y3) - (y3 - y1) * (x4 - x3)) / d; u = ((x3 - x1) * (y2 - y1) - (y3 - y1) * (x2 - x1)) / d
        if -.1 < t < 1.1 and 0 <= u <= 1: return x1 + (x2 - x1) * t, y1 + (y2 - y1) * t
RAMPS = [dict(cut='A', c=(96, 112.4), down=-102, w=4, len=8, rails='none'), dict(cut='B', c=(40.5, 59.5), down=0, w=4, len=8, rails='none'),
         dict(cut='B', c=GATE, down=-76, w=4, len=8, rails='none'), dict(cut='C', c=(95.2, 42.4), down=142, w=4, len=9, rails='none'),
         *[dict(cut=k, c=crossing(p), down=SLOPE, w=3, len=n, rails='broken') for k, p, n in (('C', C, 9), ('B', B, 8), ('A', A, 8))],
         dict(cut='O', c=hit(OLD, 196, (152, 134)), down=16, w=3, len=7, rails='none')]
ADIT = dict(cut='C', c=hit(C, -92, (72, 55)), down=92, w=6)    # Stoneheart Deep's mouth
HOLES = [dict(cut='B', c=hit(B, a, MID), down=d, w=3) for a, d in ((200, 12), (262, 84), (338, 158))]      # where the creatures come out
CUTS = dict(A=[A, 2], B=[B, 2], C=[C, 3], O=[OLD, 2])
for q in RAMPS + [ADIT] + HOLES: CUTS[q['cut']][0] = straighten(CUTS[q['cut']][0], q['c'], q['down'], (q['w'] + 2) / 2 + (1.6 if 'len' in q else .8))
for k, n, s in (('A', 9, 1), ('B', 6, 2), ('C', 3, 3), ('O', 1, 4)): CUTS[k][0] = nicks(CUTS[k][0], n, s, [(*q['c'], q['w'] / 2 + 3) for q in RAMPS + [ADIT] + HOLES if q['cut'] == k])
A, B, C, OLD = (CUTS[k][0] for k in 'ABCO')
lip = lambda drop, n: n - face_depth(drop)                     # how far down a ramp's drawing the wall's edge is
COVERED = (82.5, 13.75)                                     # the way out of the mine that somebody shut (world/signe.gd lays it)
def level(p): return 2 if inside(p, OLD) else 3 - inside(p, A) - inside(p, B) - inside(p, C)

# ---- the hill where nobody cut: rock that stands over the rest. The first two are the two sides of the road's trench
def bank(s, x0, x1, y0, y1, seed):
    r = random.Random(seed); at = lambda y: 96.2 + (y - 112) * .16; q = [(at(y) + s * (x0 + r.uniform(-.25, .25)), y) for y in (y0 + (y1 - y0 - 1.6) * k for k in (0, .3, .55, .8, 1))]
    return q + [(at(y1) + s * (x0 + 1.6), y1 - .2), (at(y1) + s * (x1 - 3), y1 + r.uniform(0, .8)), (at(y1) + s * x1, y1 - 3), (at(y0) + s * (x1 + 1.4), (y0 + y1) / 2 + r.uniform(-1, 1)), (at(y0) + s * x1, y0 + 4), (at(y0) + s * (x1 - 3.4), y0 + .8)]
HILLS = [(bank(-1, 4.3, 13, 117.4, 130, 1), 3), (bank(1, 4.3, 13.6, 116.6, 132, 2), 3)] + [(blob(*q[:4], q[4], 19, .15), 3) for q in
         ((8, 3, 25, 10, 1), (60, -1, 27, 7.4, 2), (112, 0, 21, 6.4, 3), (174, 5, 15, 12, 4), (179, 50, 10, 15, 5), (180, 118, 9, 13, 6), (-1, 45, 8.6, 21, 7), (-1, 141, 8.6, 15, 8), (8, 170, 19, 8.6, 9), (182, 150, 7, 9, 10), (150, 172, 13, 5.6, 11), (78, 173, 14, 6, 12))]
HILLS = [(q if turned(q) else q[::-1], d) for q, d in HILLS]

# ---- the ways. (points, how wide, what kind)
TOP = lambda q: tuple(q['c'][i] - unit(q['down'])[i] * lip(CUTS[q['cut']][1], q['len']) for i in (0, 1)); FOOT = lambda q, d=.6: tuple(q['c'][i] + unit(q['down'])[i] * (face_depth(CUTS[q['cut']][1]) + d) for i in (0, 1))
r1, r2, r3, r4, i3, i2, i1, r8 = RAMPS
ROAD = [(119, 171), (117, 158), (108, 149), (101.4, 139), (99.4, 128), (98, 122), TOP(r1), r1['c'], FOOT(r1), (93.4, 106.4), (89, 102.6), TOP(r3), r3['c']]
WAYS = [(ROAD, 3.1, 'road'), ([FOOT(r1, -1), (92, 106.4), (84, 105.2), (72, 103), (62, 100), (46, 93.4), (39.4, 83), (38, 74), (36.6, 67), (33.4, 61.8), TOP(r2), r2['c']], 2.4, 'step'),
        ([r2['c'], FOOT(r2), (45.4, 58), (47, 49), (52, 37.4), (64, 32.6), (74, 31.4)], 1.6, 'step'), ([r3['c'], FOOT(r3), (96, 86.4), (105, 80), (110.6, 66), (109, 49), (105.4, 40), TOP(r4), r4['c'], FOOT(r4), (86, 50), (80, 53)], 2.4, 'step'),
        ([(101.8, 139.6), (112, 136.4), (124, 131.4), (133, 123), (142.6, 110), (152, 90), (152.4, 78), TOP(i1)], 1.8, 'earth'), ([(133, 123), (136, 127.4), TOP(r8), r8['c'], FOOT(r8, 1.4)], 1.1, 'trail'), ([(111.4, 151.6), (122, 153.4), (133, 152.6)], 1.1, 'trail'),
        ([(100, 140.6), (88, 141), (72, 139), (44, 134), (19, 119), (10.6, 93), (11.4, 62), (21.4, 34), (24, 26)], 1.3, 'trail'), ([(29, 17.4), (44, 12), (58, 10)], 1, 'trail'), ([(152, 90), (166, 87), (181, 85)], 1.5, 'trail')]
PAVED = [TOP(i1), (155.4, 60), (155, 44), (150.4, 22), (146, -2)]      # the stone road, to the capital
way_lines = [(smooth(p, 8), w) for p, w, _ in WAYS] + [(smooth(PAVED, 8), 4.4)]
# the incline's rails, from ramp to ramp, torn up here and there
RAILS = [[FOOT(i1, 0), TOP(i2)], [FOOT(i2, 0), (111, 61)], [(108.6, 60.4), TOP(i3)], [FOOT(i3, 0), (93, 57.2), (88, 56.6)]]

# ---- water: (outline, how much its edge wanders). The pit's green pool, a cut they had to leave when it flooded, with its islet, the old quarry's pond
POOL = smooth(blob(64.6, 63, 7.6, 4.7, 41, 11), 8, True); POND = smooth(blob(155.6, 136, 6, 4, 42, 11), 8, True)
FLOOD = [(65.4, 80), (72, 79.4), (72.3, 78.1), (77, 77.8), (77.2, 78.9), (84.6, 78.4), (87.6, 86.2), (78, 87.6), (69, 88.8)]; ISLE = [(74.6, 81.6), (78.8, 81), (79.4, 84.4), (75.2, 85)]
FLOOD, ISLE = FLOOD if turned(FLOOD) else FLOOD[::-1], ISLE if turned(ISLE) else ISLE[::-1]

# ---- houses: the stonecutters' row, the shepherd's, the foreman's hut
STONE, SLATE, WOOD = dict(rmat='slate', rkind='gable'), dict(rmat='slate', rkind='hip'), dict(rmat='shingle', rkind='gable')
def home(name, x, y, w, h, turn, front, roof, wall='p', wing=None, chim=None, **k):
    parts = [((0, 0, w, h), dict(roof, **(dict(chim='yes', chx=chim[0], chy=chim[1]) if chim else {}), **k), '4')] + ([(wing, dict(roof), '2')] if wing else [])
    if wing: parts[0] = ((0, 0, w, h - wing[3]) if wing[1] else (0, wing[3], w, h - wing[3]), *parts[0][1:])
    return T.stand(x, y, turn, w, h, front, name=name, doors=T.door(front, w, h), wall=wall, parts=parts, tall=1, rr=[list(p[0]) for p in parts])
HOMES = [home('dunstan', 90.6, 136, 7, 6, 8, 'e', STONE, chim=(1, 1)), home('old', 90, 146.6, 7, 5, -6, 'e', STONE, chim=(5.8, 1)), home('thora', 109.4, 142.6, 8, 6, -28, 'w', dict(STONE, rskl='yes'), wing=(4, 4, 4, 2), chim=(1, 1)), home('jory', 98.6, 152.6, 6, 5, -34, 'n', WOOD, 'z', chim=(1, 1)),
         home('empty1', 80.6, 135, 6, 5, 6, 's', STONE), home('empty2', 107.4, 158, 6, 5, 62, 'n', WOOD, 'z'), home('shepherd', 138, 149.4, 6, 5, 4, 's', WOOD, 'z', chim=(4.8, 1)), home('hut', 31, 51.2, 5, 7, 6, 'e', WOOD, 'z', chim=(1, 5.8))]
# the four you can go into (v0.117): what each holds, in its own squares. Their doors are barred until the barrier goes down.
def holds(wall, floor, rr, w, h, windows, things):
    """A room as rooms.json tells it: walls round its shape, with windows where it says (side, along)."""
    own = {(x, y) for a, b, c, d in rr for x in range(a, a + c) for y in range(b, b + d)}; f = lambda x, y: (x, y) in own
    wh = [''.join('.' if f(x, y) == f(x, y - 1) else 'W' if ('n' if y == 0 else 's' if y == h else '', x) in windows else wall for x in range(w)) for y in range(h + 1)]
    wv = [''.join('.' if f(x, y) == f(x - 1, y) else 'W' if ('w' if x == 0 else 'e' if x == w else '', y) in windows else wall for x in range(w + 1)) for y in range(h)]
    return dict(w=w, h=h, wall=wall, floor=[''.join(floor if f(x, y) else '.' for x in range(w)) for y in range(h)], wh=wh, wv=wv, things=[dict(t=t, x=x, y=y, r=r, **(k[0] if k else {})) for t, x, y, r, *k in things])
T.ROOMS.update({
    'q-dunstan': holds('p', 'b', [[0, 0, 7, 6]], 7, 6, {('n', 4), ('s', 2), ('w', 3), ('s', 5)}, [('fireplace', 1, 0, 0), ('cauldron', 3, 0, 0), ('bed', 6, 0, 0), ('chest', 5, 0, 0), ('tsq', 2, 3, 0), ('chair', 1, 3, 1), ('smithBench', 0, 5, 2), ('coatRack', 6, 5, 2), ('barrel', 4, 5, 0)]),
    'q-old': holds('p', '2', [[0, 0, 7, 5]], 7, 5, {('n', 2), ('s', 1), ('s', 4), ('w', 2)}, [('rugRound', 2.5, 1.5, 0, dict(col='#4a6b52')), ('fireplace', 5, 0, 0), ('bed', 0, 0, 0), ('bed', 1, 0, 0), ('dresser', 0, 4, 2), ('tround', 3, 2, 0), ('chair', 2, 2, 1), ('chair', 4, 2, 3), ('cauldron', 4, 0, 0), ('cupboard', 3, 4, 2), ('sacks', 6, 4, 0)]),
    'q-thora': holds('p', 'b', [[0, 0, 8, 4], [4, 4, 4, 2]], 8, 6, {('n', 4), ('e', 2), ('s', 6), ('e', 5)}, [('fireplace', 1, 0, 0), ('tableBenches', 2, 1, 0), ('desk', 4, 0, 0), ('bed', 7, 0, 0), ('strawBed', 4, 4, 0), ('strawBed', 5, 4, 0), ('strawBed', 7, 4, 0), ('cauldron', 3, 0, 0), ('coatRack', 0, 0, 0)]),
    'q-jory': holds('z', '1', [[0, 0, 6, 5]], 6, 5, {('e', 2), ('s', 3), ('w', 3)}, [('fireplace', 0, 1, 3), ('strawBed', 5, 0, 0), ('crate', 4, 4, 0), ('tsq', 2, 2, 0), ('chair', 2, 3, 2), ('barrel', 0, 4, 0), ('woodpile', 1, 4, 2), ('cauldron', 0, 0, 0)]),
})
for h in HOMES[:4]: h.update(room='q-' + h['name'], id=h['name'])
CAMP = (29.4, 69.4, 10, 10)                                        # the outlaws' (the game lays it)

# ---- what is cut and never left: blocks (x, y, wide, long, turn, marks), and what the Cartographer draws by itself, at any angle
R = random.Random(9); BLOCKS = []
for i in range(6):
    for j in range(3):
        if R.random() < .82: BLOCKS.append((43 + i * 3.3 + R.uniform(-.3, .3), 99.4 + j * 2.7 + i * .76 + R.uniform(-.2, .2), *R.choice([(2.3, 1.5), (1.9, 1.5), (2.4, 1.3)]), 10 + R.uniform(-5, 5), R.randrange(1, 9)))
BLOCKS += [(x, y, w, l, a, 0) for x, y, w, l, a in ((104, 101.4, 2, 1.4, -14), (107.4, 100, 2, 1.4, -18), (110.8, 98.4, 2, 1.4, -20), (106, 104, 1.8, 1.3, -10), (80.6, 108, 2, 1.4, 6), (84.4, 109, 2, 1.4, 12), (122.4, 88.6, 2, 1.4, -40), (124.6, 91.6, 1.8, 1.4, -30), (118, 100.6, 1.8, 1.3, 30),
           (84, 60.4, 2.2, 1.5, 20), (86.4, 63, 2, 1.4, 34), (78.8, 66.4, 2.2, 1.5, -8), (81.4, 67.4, 1.9, 1.3, 5), (57, 52, 2.2, 1.5, -24), (59.4, 49.4, 2, 1.4, -34), (63.6, 57.2, 2, 1.4, 12), (91, 50.6, 2, 1.4, 60), (56.6, 57.6, 1.8, 1.3, 76), (91.4, 60.6, 1.9, 1.3, 12), (70, 71, 2, 1.4, -4), (48.4, 72, 2, 1.4, 60), (102.6, 71, 2, 1.4, 118), (98.8, 78.6, 1.9, 1.3, 140), (113, 55, 2, 1.4, 84), (149, 129.6, 2, 1.4, 14), (157, 128.4, 1.8, 1.3, -20))]
HEAPS = [(x, y, a, s, v) for x, y, a, s, v in ((61, 19.6, 30, 4, 1), (60.2, 21.9, -10, 4, 2), (61, 24.2, 14, 4, 1), (60.3, 26.5, 4, 4, 2), (61.4, 28.5, -20, 4, 1), (57.2, 23, 60, 3, 1), (106.7, 26.3, 110, 4, 1), (105.7, 28.7, 20, 4, 2), (104, 30.9, 60, 4, 1), (103, 32.2, 10, 3, 2), (108.8, 30, 60, 3, 1),
         (147.6, 13.6, 15, 4, 1), (151.4, 14.4, -30, 4, 2), (144.2, 15, 80, 4, 2), (149.4, 17.4, 10, 4, 1), (154.4, 16.6, 60, 3, 1), (145.6, 11, 20, 3, 1), (52.6, 66.6, 30, 3, 1), (93, 63, 80, 3, 2), (60.4, 43.4, -30, 4, 2), (84.6, 44, 0, 3, 1), (120.6, 47, 60, 3, 2), (36, 45, 20, 3, 1), (130, 100, 0, 3, 2))]
at_ = lambda q, d: tuple(q['c'][i] - unit(q['down'])[i] * d for i in (0, 1))
HEAPS += [(*at_(q, d), q['down'] + 90, 4, v) for q, d, v in ((i3, 3.4, 1), (i2, 2.6, 2), (i1, 3, 1))]      # the incline is blocked, until the quarrymen have their pit back (the last three: 'works' is the hill without them)
NORTH = HEAPS[:11]; WORKS, OPEN, RING = 'works' in sys.argv, 'north' in sys.argv, 'ring' in sys.argv      # (and the two falls that cut the high step in the north, cleared one day)
QUIET = [(24 + 6.6 * math.cos(math.tau * k / 9 + .2), 20 + 5.6 * math.sin(math.tau * k / 9 + .2)) for k in range(9)]; STONES = [p for k, p in enumerate(QUIET) if k != 2]; LONE = (41.4, 130)      # (the ninth walks: the game draws it, world/quarry_secrets.gd)
PINES = (30, 151, 15, 8); GROVES = [(152, 134, 19.4, 15, 26, 1), (167, 101, 6, 6, 9, 0), (128, 143, 5, 4, 4, 0), (72, 153, 6, 5, 6, 0), (124, 163, 7, 4, 6, 0), (164, 76, 4, 4, 3, 0), (168, 32, 5, 5, 6, 0), (134, 32, 5, 5, 3, 0), (20, 104, 4, 5, 3, 0), (60, 163, 8, 4, 5, 0), (132, 108, 5, 5, 4, 0)]
FIRES = [(82, 61), (68.6, 46.6), (89.6, 47.4)]
PACKS = [(74, 132, 1), (46, 141, 1), (146, 114, 1), (54, 97.4, 2), (15, 82, 2), (22, 41, 3), (40.6, 90, 2), CAMP[:2] + (0,), (128, 50, 2), (121, 38, 2), (140, 38, 3), (49.4, 79, 3), (58, 84.6, 3), (48, 52, 3), (80, 30, 3), (92, 32.4, 3), (112, 60, 3), (103, 77, 3), (84, 21, 3)]
BOSS = (72, 50); DUNSTAN = (97.6, 126.6); SPAWN = (118, 165.6)

# ---- things drawn as they are, and scattered. taken: places that have something, so nothing else goes there
THINGS, taken = [], []
def put(t, x, y, r=0, **k):
    """With its corner at x, y."""
    THINGS.append(ob(t, x + 3, y + 3, r, **k)); return THINGS[-1]
def big(x, y, r): taken.append((x, y, r))
for h in HOMES: big(h['x'], h['y'], math.hypot(h['w'], h['h']) / 2 + .8)
for b in BLOCKS: big(b[0], b[1], 1.5)
for q in HEAPS: big(q[0], q[1], 1.9)
for x, y in STONES + [LONE] + QUIET: big(x, y, 1.4)
for x, y, _ in PACKS: big(x, y, 3)
for x, y, r in ((*BOSS, 7), (*CAMP[:2], 7), (*DUNSTAN, 1.5), (97.8, 122.6, 5), (*SPAWN, 3), (24, 20, 5), *((*q['c'], q['len']) for q in RAMPS), (*ADIT['c'], 5), *((*q['c'], 3.4) for q in HOLES), *((x, y, 1.4) for x, y in FIRES)): big(x, y, r)
walls = [A, B, C, OLD] + [q for q, _ in HILLS]; wets = [POOL, POND, FLOOD]
def free(p, r, wall=1.5, edge=.6):
    if any(math.dist(p, q[:2]) < r + q[2] for q in taken) or any(inside(p, q) or near(p, q, True) < r + .5 for q in wets): return False
    if any(near(p, l) < r + w / 2 + .5 for l, w in way_lines) or any(T.far(p, *q[:2]) < r + 1.4 or len(q) > 2 and T.far(p, *q[1:]) < r + 1.4 for q in RAILS): return False
    return not any(near(p, q, True) < r + wall for q in walls) and not any(inside(p, q) for q, _ in HILLS)
def scatter(t, n, lev, w=1, h=1, r=.5, by=None, where=None, turn=True, wall=1.5, seed=0, **k):
    """n of them on one level; by: no farther than that from a wall; where: (x, y, rx, ry), round there."""
    g = random.Random(f'{t}{n}{lev}{seed}'); done = 0
    for _ in range(n * 60):
        if done >= n: return
        if where: a, d = g.uniform(0, math.tau), math.sqrt(g.random()); p = (where[0] + math.cos(a) * d * where[2], where[1] + math.sin(a) * d * where[3])
        else: p = (g.uniform(1, W - 1), g.uniform(1, H - 1))
        if not (1 < p[0] < W - 1 and 1 < p[1] < H - 1) or level(p) not in (lev if isinstance(lev, tuple) else (lev,)) or not free(p, r, wall) or by and min(near(p, q, True) for q in walls) > by: continue
        big(*p, r); done += 1; put(t, p[0] - w / 2, p[1] - h / 2, g.randrange(4) if turn else 0, **(dict(w=w, h=h) if (w, h) != (1, 1) else {}), **k)
def grove(t, where, n, lev, seed, r=.72, wall=1.5):
    """Trees in groups, close together in the middle and thinner toward the edge."""
    g = random.Random(f'grove{seed}'); x, y, a, b = where; heart = [(x + g.gauss(0, .45) * a, y + g.gauss(0, .45) * b) for _ in range(max(1, n // 6))]; done = 0
    for _ in range(n * 40):
        if done >= n: return
        c = g.choice(heart); p = (c[0] + g.gauss(0, .24) * a + g.gauss(0, 1), c[1] + g.gauss(0, .24) * b + g.gauss(0, 1))
        if 1 < p[0] < W - 1 and 1 < p[1] < H - 1 and level(p) == lev and free(p, r, wall): big(*p, r); done += 1; put(t, p[0] - 1, p[1] - 1, g.randrange(4), w=2, h=2)
def crown(t, i, n, seed):
    """What grows on a hill's top, out of reach."""
    g = random.Random(f'crown{t}{i}{seed}'); q = HILLS[i][0]; xs, ys = [p[0] for p in q], [p[1] for p in q]; done = 0
    for _ in range(n * 40):
        if done >= n: return
        p = (g.uniform(min(xs), max(xs)), g.uniform(min(ys), max(ys))); s = 2 if t in ('pine', 'treeA', 'bigRockA') else 1
        if -1 < p[0] < W + 1 and -1 < p[1] < H + 1 and inside(p, q) and near(p, q, True) > s * .55 + .5 and not any(math.dist(p, o[:2]) < s * .36 + o[2] for o in taken): big(*p, s * .36); done += 1; put(t, p[0] - s / 2, p[1] - s / 2, g.randrange(4), **(dict(w=2, h=2) if s == 2 else {}))
def furnish():
    # the working part of the high step: the crane, what the trade needs, the carts; the row's yards; the shepherd's
    for t, x, y, r, w, h, rad_ in (('ptCrane', 113, 91.6, 0, 3, 3, 2.4), ('sawhorse', 88, 108, 0, 2, 1, 1.3), ('sawhorse', 101.6, 104, 1, 2, 1, 1.3), ('tools', 86.4, 108.6, 0, 1, 1, .6), ('tools', 103.4, 105.6, 1, 1, 1, .6), ('trFarmCart', 118.6, 93, 1, 2, 3, 2), ('trAbandonedCart', 50, 96.6, 1, 2, 3, 2),
            ('glCarverBench', 102, 97.6, 0, 2, 1, 1.4), ('woodpile', 95.4, 131.6, 0, 1, 1, .7), ('well', 103.4, 145.6, 0, 1, 1, 1.3), ('bench', 95.6, 137.4, 1, 2, 1, 1.2), ('trFarmCart', 84.6, 150, 0, 2, 3, 2), ('barrel', 95, 148.4, 0, 1, 1, .6), ('grindstoneWheel', 105, 147.4, 0, 1, 1, .7), ('woodpile', 93, 151.2, 0, 1, 1, .7),
            ('hayFeeder', 145, 151, 0, 2, 1, 1.4), ('trough', 143.4, 155, 0, 2, 1, 1.3), ('haybale', 142.4, 147.6, 0, 1, 1, .7), ('haybale', 143.4, 147.4, 1, 1, 1, .7), ('trWreckedCart', 121, 66.6, 1, 2, 3, 2), ('dwOreCart', 90.8, 57.4, 1, 1, 1, .8), ('dwOreCart', 126, 64.6, 0, 1, 1, .8), ('trOverturnedCart', 63, 39, 0, 2, 3, 2), ('ptCrane', 43.4, 63.6, 1, 3, 3, 2.4),
            ('barrel', 34.4, 48.2, 0, 1, 1, .6), ('crate', 34.6, 53.6, 0, 1, 1, .6), ('stump', 80, 142.4, 0, 1, 1, .6)): put(t, x, y, r); big(x + w / 2, y + h / 2, rad_)
    grove('pine', PINES, 58, 3, 1); [scatter('treeA', n, 3, 2, 2, 1.0, where=(x, y, a, b)) if ring_ else grove('treeA', (x, y, a, b), n, 3, 10 + i, .8) for i, (x, y, a, b, n, ring_) in enumerate(GROVES)]; [grove('pine', (x, y, 5, 4), n, 3, 30 + i) for i, (x, y, n) in enumerate(((12, 28, 6), (16, 126, 5), (164, 62, 5), (136, 14, 5), (90, 164, 5)))]; scatter('treeA', 8, 3, 2, 2, 1.05, seed=3)
    for i, (q, _) in enumerate(HILLS): n = max(1, round(abs(sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(q, q[1:] + q[:1]))) / 60)); crown('pine' if i % 2 else 'treeA', i, n if i > 1 else 2, 1); crown('bigRockA', i, 1 + n // 5, 2); crown('bush', i, n, 3); crown('tallGrass', i, n * 2, 4); crown('rock', i, n // 2, 5)
    scatter('bush', 5, 2, r=.6, where=(152, 134, 14, 10), wall=1.7); scatter('treeA', 3, 2, 2, 2, 1.05, where=(152, 134, 13, 9), wall=1.9)
    scatter('bigRockA', 7, 0, 2, 2, 1.0); scatter('bigRockA', 10, 1, 2, 2, 1.0); scatter('bigRockA', 7, 2, 2, 2, 1.0); scatter('bigRockA', 12, 3, 2, 2, 1.0); scatter('bigRockB', 8, (0, 1, 2), 2, 1, .9); scatter('bigRockB', 8, 3, 2, 1, .9)
    scatter('ruRubbleBig', 7, 0, 2, 2, .9, 3.6); scatter('ruRubbleBig', 9, 1, 2, 2, .9, 3.6); scatter('ruRubbleBig', 8, 2, 2, 2, .9, 3.4); scatter('ruBlocks', 26, (0, 1, 2), r=.6)
    scatter('rock', 26, 0, r=.45, by=5); scatter('rock', 34, 1, r=.45, by=4); scatter('rock', 34, 2, r=.45, by=4); scatter('rock', 44, 3, r=.45); scatter('bush', 70, 3, r=.5); scatter('bush', 24, 2, r=.45); scatter('bush', 6, 1, r=.45); scatter('stump', 8, 3, r=.5, where=(44, 148, 18, 10))
    scatter('tallGrass', 240, 3, r=.35, turn=False, wall=.9); scatter('tallGrass', 60, 2, r=.35, turn=False); scatter('grassTuft', 90, (1, 2), r=.35, turn=False); scatter('grassTuft', 120, 3, r=.35, turn=False, wall=.9); scatter('pebbles', 210, (0, 1, 2), r=.3); scatter('pebbles', 50, 3, r=.3, wall=.9); scatter('bones', 9, (0, 1), r=.5)
furnish()
# where the quarrymen set up their barrier (data/quarry_data.gd, BARRIERS), nothing loose lies under it
BARRED = [[[76.6, 90.2], [75.9, 97.4], [76.4, 109.2], [77.4, 115.8]], [[83.2, 97.5], [90.9, 99.5]], [[117.4, 72.1], [122.8, 72.5], [141.6, 74.6]], [[98.2, 32.0], [105.9, 41.8]]]
under = [o for o in THINGS if o['t'] in ('rock', 'bush', 'tallGrass', 'ruBlocks') and any(near((o['x'] - 3 + o.get('w', 1) / 2, o['y'] - 3 + o.get('h', 1) / 2), l) < .95 for l in BARRED)]
THINGS[:] = [o for o in THINGS if o not in under]
# three hollows by the stone road, one to each side in turn: whoever asks is told that earth was dug there for the road. They are the
# footprints of the beast that made it (docs/gremios-historias.md), and the road's own map goes on with them. (x, y, how wide, which way, what is in it now)
def hollow(cx, cy, r, way, seed):
    """Nearly round, worn by centuries: only its front still has something of toes."""
    g = random.Random(seed); out = []
    for i in range(60): t = 6 * i; toe = .5 + .5 * math.cos(math.radians(t * 9)) if min(t, 360 - t) <= 60 else 0; f = r * (.96 + .075 * toe + g.uniform(-.014, .014)); out.append((cx + math.cos(math.radians(way + t)) * f, cy + math.sin(math.radians(way + t)) * f))
    return smooth(out, 2, True)
PRINTS = [(hollow(145.4, 46.6, 5.4, -88, 1), 'green'), (hollow(162.6, 29.6, 5.5, -99, 2), 'water'), (hollow(137.6, 9.4, 5.3, -100, 3), 'rushes')]
sunk = lambda o: any(inside((o['x'] - 3 + o.get('w', 1) / 2, o['y'] - 3 + o.get('h', 1) / 2), q) or near((o['x'] - 3 + o.get('w', 1) / 2, o['y'] - 3 + o.get('h', 1) / 2), q, True) < .4 + .4 * (o.get('w', 1) > 1) for q, _ in PRINTS)
THINGS[:] = [o for o in THINGS if not sunk(o)]      # (taken away afterwards, so that nothing else on the hill moves)
def grown():
    g = random.Random(77)
    for q, kind in PRINTS:
        x, y = (sum(p[i] for p in q) / len(q) for i in (0, 1)); n, lo, hi, t = dict(green=(16, 0, 4.4, 'tallGrass'), water=(9, 3.3, 4.3, 'reeds'), rushes=(26, 0, 3.4, 'reeds'))[kind]; got = []
        for _ in range(900):
            if len(got) >= n: break
            a, d = g.uniform(0, math.tau), lo + (hi - lo) * math.sqrt(g.random()); p = (x + math.cos(a) * d, y + math.sin(a) * d)
            if all(math.dist(p, o) > (.62 if t == 'reeds' else 1.1) for o in got): got.append(p); put(t, p[0] - .5, p[1] - .5, 0)
grown()
# where to hide at the pit's bottom, the night the mine's door is open (docs/zonas/cantera-noche.jpg): great blocks, cut and never taken up.
# (added afterwards too, for the same reason: x, y, wide, long, turn)
HIDE = [(67.6, 43.1, 2.8, 2, 10), (60, 46.6, 3, 2.1, 60), (64.4, 52.9, 3.2, 2.1, -18), (79.4, 48.5, 3.2, 2.1, 78), (78.6, 53.7, 3, 2, 80), (76, 65.3, 3, 2, 84), (85.4, 65.9, 3.1, 2, 25), (90, 53.4, 3, 2.2, 40), (94, 50.3, 2.9, 2, -28)]
def on_block(p, q): a = math.radians(-q[4]); dx, dy = p[0] - q[0], p[1] - q[1]; return abs(dx * math.cos(a) - dy * math.sin(a)) < q[2] / 2 + .5 and abs(dx * math.sin(a) + dy * math.cos(a)) < q[3] / 2 + .5
BLOCKS += [(*q, 0) for q in HIDE]; THINGS[:] = [o for o in THINGS if not any(on_block((o['x'] - 3 + o.get('w', 1) / 2, o['y'] - 3 + o.get('h', 1) / 2), q) for q in HIDE)]

# ---- the pictures
APP = next((a for a in sys.argv[1:] if a.endswith('.html')), ''); OUT = 'godot/assets/maps/quarry/' + 'works/' * WORKS + 'north/' * OPEN + 'ring/' * RING      # (ring: one of the Quiet Ones is under the capital's carts, v0.121)
FLOORS = 'üeqcydÍomK'
if WORKS:                                                      # (only now: nothing else on the hill has to move)
    HEAPS = HEAPS[:-3]; THINGS[:] = [o for o in THINGS if not (o['t'] == 'dwOreCart' and o['x'] > 100)]      # (the falls, and the ore cart that stood too near the rails)
    for q in (i1, i2, i3): q['rails'] = 'none'
    RAILS = [[(88, 56.6), (92.4, 57.1), LINE[0], (LINE[1][0] + 2.4, LINE[1][1] + .51)]]
if OPEN: HEAPS = HEAPS[11:]
def jobs():
    j, at = [], {}; ask = lambda k, x: (at.__setitem__(k, len(j)), j.append(x)); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o))
    for f in FLOORS: ask(('floor', f), dict(doc=doc(T.SHEET + 2, T.SHEET + 2, t=f * (T.SHEET + 2) ** 2), opt=dict(px=PX, area=dict(x=1, y=1, w=T.SHEET, h=T.SHEET))))
    for d, c in ((2, 'none'), (3, 'none'), (2, 'ivy'), (3, 'ivy'), (1, 'none')):
        for i in range(4): ask(('wall', d, c, i), st('quarryWall', face='rough', len=40, drop=d, cover=c, seed=3 + i * 4))
    for i, q in enumerate(RAMPS): ask(('ramp', i), st('quarryRamp', width=q['w'], len=q['len'], drop=CUTS[q['cut']][1], rails=q['rails'], seed=i + 2))
    [ask(('hole', i), st('quarryBurrow', width=3, drop=2, face='rough', stage='open', seed=4 + i)) for i in range(3)]
    for s in (3, 4):
        for v in (1, 2): ask(('heap', s, v), st('rubbleHeap', size=f'{s}x3', variant=v, seed=s + v))
    for i in range(3): ask(('menhir', i), dict(doc=doc(5, 5, objs=[ob('glMenhir', 2, 2, i)], nols=1), opt=dict(px=BIG, bg='none')))
    import homes; [ask(('home', i, k), dict(doc=d, opt=dict(px=BIG, bg='none'))) for i, h in enumerate(HOMES) for k, d in enumerate(homes.docs(h))]
    everything = doc(W + 6, H + 6, objs=[path('mineRailL', 1.0, [(x + 3, y + 3) for x, y in q]) for q in RAILS] + THINGS); road = doc(W + 6, H + 6, objs=[path('paved', 4.4, [(x + 3, y + 3) for x, y in PAVED], sm=1)])
    for x, y, w, h in tiles(W, H, TW, TH):
        o = dict(px=PX, bg='none', area=dict(x=x + 3, y=y + 3, w=w, h=h)); ask(('things', x, y), dict(doc=everything, opt=o))
        if x + w > 140 and y < 74: ask(('paved', x, y), dict(doc=road, opt=o))
    return j, at
def block(w, h, n, marks):
    """A cut block (ours, till the Cartographer has one): its top, two lit edges, its marks."""
    z = BIG; im = Image.new('RGBA', (int((w + 1) * z), int((h + 1) * z)), (0, 0, 0, 0)); g = ImageDraw.Draw(im); r = random.Random(n); a, b, c, d = z // 2, z // 2, int((w + .5) * z), int((h + .5) * z); t = r.randrange(-12, 10); base = (172 + t, 165 + t, 150 + t, 255)
    g.rounded_rectangle([a, b, c, d], 7, fill=base, outline=(34, 30, 27, 255), width=8); g.rounded_rectangle([a + 14, b + 14, c - 14, d - 14], 4, fill=tuple(v + 16 for v in base[:3]) + (255,)); g.line([(a + 9, d - 11), (c - 11, d - 11), (c - 11, b + 9)], fill=(118 + t, 112 + t, 101 + t, 255), width=9)
    for _ in range(34): u, v = r.uniform(a + 18, c - 18), r.uniform(b + 18, d - 18); g.line([(u, v), (u + r.uniform(4, 13), v + r.uniform(-3, 3))], fill=(150 + t, 144 + t, 131 + t, 255), width=3)
    for i in range(marks % 5 + 1 if marks else 0): u = (a + c) / 2 - marks % 5 * 8 + i * 16; g.line([(u, (b + d) / 2 - 17), (u + 2, (b + d) / 2 + 17)], fill=(150, 62, 44, 255), width=7)
    return im
def compose(files, at, tile):
    t0 = time.time(); x, y, w, h = tile; get = lambda k: Image.open(files[at[k]]).convert('RGBA'); s = Window(W, H, x, y, w, h, {f: sheet(files[at[('floor', f)]]) for f in FLOORS}); F_ = lambda size, seed: s.field(size, seed) - .5
    # out on the hill: dry grass, green where water stays, earth worn round the pit, sand from the west
    dA = s.inward(A); dO = s.inward(OLD); Y = s.Y[:, None]; X = s.X[None, :]; wet = np.clip((Y - 128) / 26, 0, 1) * .10 + np.clip(1 - np.hypot(X - 152, (Y - 134) * 1.2) / 30, 0, 1) * .22 - np.clip(1 - np.hypot((X - 80) / 80, (Y - 64) / 66), 0, 1) * .14
    s.im = s.spread(('ü', (142, 131, 76), .85), 1); n = s.field(10, 3) + .1 * F_(.6, 4) + wet; s.over(('e', (112, 122, 62), .8), np.clip((n - .55) * 4, 0, 1) * .85, 5); s.over(('e', (90, 109, 52), .9), np.clip((n - .68) * 6, 0, 1) * .8, 6); s.patches(('d', (134, 112, 76), .8), 7, .30, 7, .4, 6)
    s.over(('d', (150, 127, 92), .8), np.clip((dA + 3.2 + F_(5, 8) * 7) * .8, 0, 1) * (dA < .2) * .85, 9)
    if x < 40: sand = 1 - np.hypot((X - 0) / 20, (Y - 89) / 15); s.over(('d', (190, 164, 116), .5), np.clip((sand + F_(5, 10) * .9) * 5, 0, 1) * .9, 11); s.over(('d', (212, 188, 138), .4), np.clip((sand - .3 + F_(4, 12) * .8) * 3, 0, 1) * .9, 13)
    # the hill's rock, over all that: grass on top, bare toward its edge
    for i, (q, drop) in enumerate(HILLS):
        d = s.inward(q)
        if d.max() <= -FAR: continue
        s.over(('c', (138, 127, 108)), np.clip((d + .1) * 20, 0, 1), 20 + i); s.over(('ü', (134, 124, 74), .85), np.clip((d - 1.2 + F_(2.4, 40 + i) * 3.4) * 4, 0, 1), 60 + i); s.over(('e', (98, 108, 56), .8), np.clip((d - 1.9 + F_(4, 80 + i) * 5) * 2, 0, 1) * .85, 100 + i)
    # the three steps, each darker
    dB, dC = s.inward(B), s.inward(C); inA, inB, inC = (np.clip(d * 20 + .5, 0, 1) for d in (dA, dB, dC)); dust = lambda d, w_, seed: np.clip((w_ - d + F_(2.6, seed) * 2.4) * 2.2, 0, 1)
    if dA.max() > 0:
        s.over(('c', (164, 150, 127)), inA, 12); s.patches(('q', (156, 144, 124), .9), 5, .38, 13, inA * .85); s.patches(('y', (146, 133, 111)), 7, .34, 14, inA * .7); s.over(('d', (172, 154, 124), .6), inA * dust(dA, 1.7, 15) * .5, 16)
        s.over(('e', (116, 122, 72), .7), inA * np.clip((s.field(6, 17) + .12 * F_(.6, 18) - .62 - .1 * np.clip((X - 60) / 60, 0, 1)) * 5, 0, 1) * .75, 19)
    if dB.max() > 0: s.over(('c', (121, 111, 96)), inB, 22); s.patches(('q', (114, 106, 93), .9), 5, .40, 23, inB * .85); s.patches(('y', (106, 97, 84)), 6, .36, 24, inB * .7); s.over(('q', (100, 93, 82), .8), inB * dust(dB, 1.7, 25) * .7, 26); s.over(('e', (88, 95, 58), .7), inB * np.clip((s.field(5, 27) + .12 * F_(.6, 28) - .73) * 6, 0, 1) * .7, 29)
    if dC.max() > 0: s.over(('c', (86, 79, 71)), inC, 32); s.patches(('q', (84, 78, 71), .9), 5, .36, 33, inC * .85); s.patches(('y', (76, 70, 63)), 6, .30, 34, inC * .7); s.over(('q', (74, 69, 63), .8), inC * dust(dC, 1.9, 35) * .7, 36)
    if dO.max() > 0: inO = np.clip(dO * 20 + .5, 0, 1); s.over(('c', (138, 128, 108)), inO, 42); s.over(('e', (96, 112, 58), .8), inO * np.clip((s.field(4, 43) + .12 * F_(.6, 44) - .36) * 5, 0, 1) * .9, 45); s.patches(('ü', (128, 122, 72), .8), 5, .3, 46, inO * .8, 6)
    s.light(1 + F_(13, 50) * .16 + F_(3.4, 51) * .07)
    # the three hollows by the stone road: a soft slope all round, dark where it turns from the light, and what has grown in each
    for i, (q, kind) in enumerate(PRINTS):
        d = s.inward(q)
        if d.max() <= -FAR: continue
        d = d + F_(1.8, 300 + i) * .5; mx, my = (sum(p[k] for p in q) / len(q) for k in (0, 1)); gx, gy = mx - X, my - Y; g = np.hypot(gx, gy) + .3; slope = np.clip((d + .5) / .9, 0, 1) * np.clip((2.3 - d) / 1.3, 0, 1)
        s.over(('e', dict(green=(98, 118, 56), water=(88, 108, 54), rushes=(82, 97, 51))[kind], .9), np.clip((d + .1 + F_(1.6, 310 + i) * 2.6) * .8, 0, 1) * dict(green=.72, water=.85, rushes=.88)[kind], 320 + i)
        if kind == 'rushes': s.over(('d', (78, 72, 50), .7), np.clip((d - 1.7 + F_(1.6, 330 + i) * 2.4) * 1.4, 0, 1) * .8, 340 + i)
        s.light(1 + .30 * slope * -(gx + gy) / g / math.sqrt(2) - .07 * np.clip(d / 1.6, 0, 1)); s.light(1 + .10 * np.clip(1 - np.abs(d + .35) / .4, 0, 1))
        if kind == 'water': s.water(s.inward(q) - 1.35 + F_(1.6, 360 + i) * .5, ('Í', (70, 122, 100), .8), 350 + i, (18, 62, 54), shore=('d', (86, 80, 54), .7))
    # the ways: brown earth outside, pale dust on the stone
    pit = np.clip(np.maximum(dA, dO) * 2 + .5, 0, 1); deep = np.clip(dB * 2 + .5, 0, 1); low = np.clip(dC * 2 + .5, 0, 1); EARTH, GREY = (152, 126, 88), ((178, 163, 136), (139, 126, 106), (106, 97, 84))
    for i, (p, wide, kind) in enumerate(WAYS):
        l = smooth(p, 8)
        if not any(x - 5 < a < x + w + 5 and y - 5 < b < y + h + 5 for a, b in l): continue
        ruts, k = kind != 'trail', .8 if kind == 'trail' else .95
        for c, m in ((EARTH, 1 - pit), (GREY[0], pit * (1 - deep)), (GREY[1], deep * (1 - low)), (GREY[2], low)):
            if m.max() > 0: s.way(l, wide, ('d', c, .55), 200 + i * 10, ruts, k, m)
    if ('paved', x, y) in at: p = np.asarray(get(('paved', x, y))).astype(np.float32); k = p[..., 3:] / 255 * np.clip((s.field(1.6, 61) + .3 * F_(.4, 62) - .24) * 6, .25, 1)[..., None]; s.im = s.im * (1 - k) + np.clip(p[..., :3] * np.array([1.42, 1.34, 1.2], np.float32), 0, 255) * k
    # water
    s.water(s.inward(POOL) + F_(1.6, 70) * .5, ('Í', (58, 128, 104), .8), 71, (12, 62, 52), shore=('d', (72, 64, 52), .7)); s.water(s.inward(POND) + F_(1.6, 72) * .5, ('Í', (74, 128, 98), .8), 73, (20, 66, 50), shore=('d', (92, 84, 58), .7))
    dF = s.inward(FLOOD)
    if dF.max() > -1: dI = s.inward(ISLE); s.water(np.minimum(dF, np.where(dI > -FAR, -dI - .5, FAR)), ('Í', (66, 132, 130), .8), 75, (14, 66, 70))
    walls_ = lambda d, c='none': strip(*(files[at[('wall', d, c, i)]] for i in range(4))); gaps = lambda k: [(q['c'], q['down'], (q['w'] + 2) / 2) for q in RAMPS if q['cut'] == k]; pic = T.Picture(Image.new('RGB', (s.pw, s.ph)), (-x, -y), None)
    if dF.max() > -1: one = walls_(1); s.dusk(FLOOD, .7); s.face(FLOOD, 1, one, seed=7, dark=.86); s.dusk(ISLE, .7, True); s.face(ISLE, 1, one, hill=True, seed=8, dark=.9)
    # the shadows of the high edges, and the edges themselves, from the deepest up
    for k, far_, dark in (('C', 2.3, .72), ('B', 1.7, .84), ('A', 1.7, 1), ('O', 1.5, .96)):
        poly, drop = CUTS[k]
        if s.inward(poly).max() > -FAR and s.inward(poly).min() < FAR: s.dusk(poly, far_); s.face(poly, drop, walls_(drop, 'ivy' if k == 'O' else 'none'), gaps(k), seed='CBAO'.index(k), dark=dark)
    def show(im): s.im = np.asarray(im).astype(np.float32)
    pic.im = Image.fromarray(np.clip(s.im, 0, 255).astype('uint8'))
    shine = lambda im, k: Image.merge('RGBA', [*(c.point(lambda v: min(255, int(v * k))) for c in im.split()[:3]), im.split()[3]]); sun = lambda a, k=1: 1 + k * (.17 - .24 * (unit(a)[0] + unit(a)[1]) / math.sqrt(2))
    dark = dict(C=.72, B=.84, A=1, O=.96)
    def piece(k, q, depth, at_lip, soft=1): im = get(k); u = unit(q['down']); d = depth / 2 - at_lip; pic.lay(shine(im, dark[q['cut']] * sun(q['down'], soft)), q['c'][0] + u[0] * d, q['c'][1] + u[1] * d, q['down'] - 90)
    for i, q in enumerate(HOLES): piece(('hole', i), q, 4, 1)
    for i, q in enumerate(RAMPS): piece(('ramp', i), q, q['len'], lip(CUTS[q['cut']][1], q['len']), .4)
    show(pic.im)
    for i, (q, drop) in enumerate(HILLS):
        if -FAR < s.inward(q).max(): s.dusk(q, 2.6 if i > 1 else 2, True); s.face(q, drop, walls_(drop, 'ivy' if i % 3 else 'none'), hill=True, seed=30 + i, dark=.92)
    pic.im = Image.fromarray(np.clip(s.im, 0, 255).astype('uint8'))
    for i, (a, b, c, d, t, m) in enumerate(BLOCKS): lv = level((a, b)); pic.lay(shine(block(c, d, i, m), (.74, .88, 1, 1)[lv]), a, b, t, cast=.42)
    for a, b, t, z, v in HEAPS: pic.lay(shine(get(('heap', z, v)), (.72, .84, .96, .96)[level((a, b))]), a, b, t, cast=.3)
    for i, (a, b) in enumerate(STONES):
        if not (RING and i == 2): pic.lay(get(('menhir', i % 3)), a, b, (i * 47) % 50 - 25, cast=.9)
    import homes
    pic.shadows([(q, 1.0) for h_ in HOMES for q in homes.outline(h_)])
    for i, h_ in enumerate(HOMES): pic.lay(get(('home', i, 0)), h_['x'], h_['y'], h_['turn'], cut=homes.cuts(h_))
    pic.over(get(('things', x, y))); os.makedirs(OUT, exist_ok=True); pic.im.save(f'{OUT}{x // TW}-{y // TH}.webp', 'WEBP', quality=82, method=2); return f'{x // TW}-{y // TH}', round(time.time() - t0)

# ---- the game's data, from the same plan
def data():
    turned_, circles, tris = [], [], []; X = lambda p: [U(p[0]), U(p[1])]
    block_ = lambda x, y, w, l, turn, k: turned_.append([*X((x, y)), U(w), U(l), round(turn % 360, 2), k]); shape = lambda q, k: tris.extend([[c for p in t for c in X(p)] + [k] for t in triangles(q)])
    import shapes
    ours = {t for t in shapes.SHAPE if t != 'well'}; told = json.load(open(T.draw(APP, [dict(doc=doc(W + 6, H + 6, objs=[o for o in THINGS if o['t'] not in ours]), solids=True)])[0], encoding='utf8'))['objects']
    for o in THINGS:
        if o['t'] in ours: circles.extend([*X((x - 3, y - 3)), U(r), k] for x, y, r, k in shapes.circles(o))
    for o in told:
        k = 0 if o['kind'] == 'tall' else 1
        if o.get('shape') == 'circle': circles.append([*X((o['cx'] - 3, o['cy'] - 3)), U(o['r']), k])
        elif 'w' in o: block_(o['x'] - 3 + o['w'] / 2, o['y'] - 3 + o['h'] / 2, o['w'], o['h'], 0, k)
    import city, homes; opened = [h for h in HOMES if h['room']]; m = homes.M
    for h in HOMES: [block_(*T.place(h, a + c / 2, b + d / 2), c + .3, d + .3, h['turn'], 0) for a, b, c, d in T.wings(h) if not h['room']]
    for h, f in zip(opened, T.draw(APP, [dict(doc=homes.docs(h)[0], solids=True) for h in opened])):
        for a, b, c, d in city.hall_walls(h): block_(*T.place(h, a + c / 2, b + d / 2), c, d, h['turn'], 0)
        for o in json.load(open(f, encoding='utf8'))['objects']:
            k = 0 if o['kind'] == 'tall' else 1
            if o.get('shape') == 'circle': circles.append([*X(T.place(h, o['cx'] - m, o['cy'] - m)), U(o['r']), k])
            elif 'w' in o: block_(*T.place(h, o['x'] - m + o['w'] / 2, o['y'] - m + o['h'] / 2), o['w'], o['h'], h['turn'], k)
    for x, y, w, l, a, _ in BLOCKS: block_(x, y, w, l, a, 0)
    n0 = len(turned_)
    for x, y, a, s, _ in HEAPS: block_(x, y, s - 1.2, 1.9, a, 0); block_(x, y, s - 2, 2.5, a, 0)
    shut = turned_[-6:]; del turned_[-6:]                      # (the incline's three falls, apart: they go one day)
    north = turned_[n0:n0 + 22]; del turned_[n0:n0 + 22]        # (and so do the two in the north)
    for p in STONES: circles.append([*X(p), U(.42), 0])
    for q, d in HILLS:                                         # a hill, with the face it shows below its edge
        shape(q, 0); f = face_depth(d); s = 1 if turned(q) else -1
        for a, b in zip(q, q[1:] + q[:1]):
            l = math.dist(a, b)
            if l < .01: continue
            n = ((b[1] - a[1]) / l * s, -(b[0] - a[0]) / l * s); m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2)
            if inside((m[0] + n[0] * .05, m[1] + n[1] * .05), q): n = (-n[0], -n[1])
            block_(m[0] + n[0] * f / 2, m[1] + n[1] * f / 2, l, f, math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])), 0); circles.append([*X(a), U(f - .1), 0])
    thin = lambda q, n: q[::n]
    wet = next(q for q, kind in PRINTS if kind == 'water'); mid = [sum(p[k] for p in wet) / len(wet) for k in (0, 1)]; shape([tuple(mid[k] + (p[k] - mid[k]) * .74 for k in (0, 1)) for p in wet[::6]], 1)
    shape(thin(POOL, 4), 1); shape(thin(POND, 4), 1); i, j = min(((i, j) for i in range(len(FLOOD)) for j in range(len(ISLE))), key=lambda t: math.dist(FLOOD[t[0]], ISLE[t[1]])); hole = (ISLE[j:] + ISLE[:j] + [ISLE[j]])[::-1]; shape(FLOOD[:i + 1] + hole + FLOOD[i:], 1)
    ways = []
    for q in RAMPS:                                            # its two banks, and the way itself
        n = unit(q['down']); t = (-n[1], n[0]); l = lip(CUTS[q['cut']][1], q['len']); at = lambda u, v: (q['c'][0] + n[0] * u + t[0] * v, q['c'][1] + n[1] * u + t[1] * v); w = q['w'] / 2; e = q['len'] - l
        for s in (-1, 1): shape([at(-l, s * w), at(e, s * w), at(e, s * (w + 1))], 1)
        ways.append([*X(at(e, 0)), *X(at(-l, 0)), U(q['w'])])
    for s in (-1, 1): n = unit(ADIT['down']); block_(ADIT['c'][0] + n[0] * .7 - n[1] * s * 2.2, ADIT['c'][1] + n[1] * .7 + n[0] * s * 2.2, 1.4, .4, ADIT['down'], 0)
    out = dict(name='quarry', tiles=dict(dir='res://assets/maps/quarry/', w=TW * T.T, h=TH * T.T, cols=math.ceil(W / TW), rows=math.ceil(H / TH)), w=W * T.T, h=H * T.T, rects=[], circles=circles, turned=turned_, tris=tris, places=[], roadEnds=[], exits=[], layout=None,
               heights=dict(w=W, h=H, top=3, cuts=[dict(pts=[c for p in CUTS[k][0] for c in X(p)], wall=U(face_depth(CUTS[k][1]))) for k in 'ABCO'], ways=ways))
    out['houses'] = [dict(id=h['id'], roof=f"res://assets/quarry/roof-{h['id']}.webp", x=U(h['x'] - h['w'] / 2), y=U(h['y'] - h['h'] / 2), w=U(h['w']), h=U(h['h']), margin=T.T, turn=round(h['turn'], 2), wings=[[U(h['x'] - h['w'] / 2 + a), U(h['y'] - h['h'] / 2 + b), U(c), U(d)] for a, b, c, d in T.wings(h)],
                          doors=[dict(zip('xy', X(T.place(h, x, y))), rot=round({'s': 0, 'w': 90, 'n': 180, 'e': -90}[s] + h['turn'], 2)) for s, x, y in h['doors']]) for h in opened]
    # what its missions go by (world/quarry.gd): the creatures' mouths, the way the carts take down to the pit, the ramps
    way = smooth([(98.6, 114), (95.7, 110.8), (93.4, 106.4), (89, 102.6), TOP(r3), r3['c'], FOOT(r3), (96, 86.4), (105, 80), (110.6, 66), (109, 49), (105.4, 40), TOP(r4)], 8)
    out['quest'] = dict(mouths=[[*X(h['c']), h['down']] for h in HOLES], adit=[*X(ADIT['c']), ADIT['down']], covered=[*X(COVERED), 87], route=[c for p in way for c in X(p)], ramps=[[*X(q['c']), q['down'], *X(TOP(q)), *X(FOOT(q))] for q in RAMPS])
    import reach; near_ = [q for q in turned_ if math.dist(q[:2], X((126.5, 65))) < 9]; turned_[:] = [q for q in turned_ if q not in near_]; shut += near_; out['blocked'] = shut; out['north'] = north; out['heights']['links_all'] = reach.links(out); out['turned'] = turned_ + north; out['heights']['links_open'] = reach.links(out); out['turned'] = turned_ + shut + north; out['heights']['links'] = reach.links(out); out['turned'] = turned_; json.dump(out, open('godot/zones/quarry.json', 'w')); print(len(turned_), 'turned', len(circles), 'circles', len(tris), 'triangles')
    print(json.dumps(dict(spawns=[(U(x), U(y), n) for x, y, n in PACKS], boss=X(BOSS), dunstan=X(DUNSTAN), spawn=X(SPAWN), adit=X(ADIT['c']), camp=X(CAMP[:2]))))

def rooms():
    """The roofs of the houses you can go into, and with 'look' what they hold, to see it by itself (test/quarry/room-*.png)."""
    import homes; hs = [h for h in HOMES if h['room']]; f = iter(T.draw(APP, [dict(doc=d, opt=dict(px=BIG, bg='none')) for h in hs for d in homes.docs(h)])); e = (homes.M - 1) * BIG
    for h in hs:
        low, top = (Image.open(next(f)).convert('RGBA') for _ in range(2)); low.save(f"test/quarry/room-{h['id']}.png")
        top.crop((e, e, top.width - e, top.height - e)).resize(((h['w'] + 2) * PX, (h['h'] + 2) * PX), Image.LANCZOS).save(f"godot/assets/quarry/roof-{h['id']}.webp", 'WEBP', quality=90, method=4)

def cold(im):
    """A bonfire with its flames out and no glow: the game puts them in."""
    a = np.asarray(im).astype(np.float32).copy(); hot = (a[..., 0] > 205) & (a[..., 0] > a[..., 2] + 60); a[hot, :3] = a[hot, :3] * [.16, .17, .26] + [10, 8, 8]; a[..., 3] = np.where(a[..., 3] < 200, 0, a[..., 3])
    return Image.fromarray(a.clip(0, 255).astype('uint8'))
def bits():
    """The three mouths shut (whole: one rock over the rubble; half: rubble that leaves a gap), the wedges' rock, the carts; the mine's door, shut, forced and at work, with what was torn off it (the game lays them: v0.118)."""
    tone = lambda im, k: Image.merge('RGBA', [*(c.point(lambda v: min(255, int(v * k))) for c in im.split()[:3]), im.split()[3]])
    out = 'godot/assets/quarry/'; os.makedirs(out, exist_ok=True); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o)); j = []
    for i in range(3): j += [st('quarryBurrow', width=3, drop=2, face='rough', stage=s, seed=4 + i) for s in ('open', 'blocked', 'sealed')]
    j += [st('quarryCrack', stage=s, seed=4) for s in ('dry', 'swollen', 'fallen')] + [st('quarryCart', stage=s) for s in ('loaded', 'empty')]
    # the barrier (v1047+), without shadows: the game lays each piece at its own angle and casts them itself
    wall = [(f'barrier-{w}-{g}-{n}', st('quarryBarrier', width=w, stage=g, seed=n)) for w in (2, 3) for g in ('whole', 'damaged', 'broken') for n in ((1, 2, 3) if g == 'whole' else (1,))]
    wall += [(f'gate-{w}-{p}', st('quarryBarrierGate', width=w, stage='closed', part=p)) for w in (3, 4) for p in ('posts', 'frame')] + [('corner', st('quarryBarrierCorner'))]
    wall += [('washing', dict(doc=doc(9, 7, objs=[ob('clothesline', 3, 3, 0)], nols=1), opt=dict(px=BIG, bg='none', area=dict(x=2, y=2, w=5, h=3))))]
    wall += [(f'cart-{l}', st('quarryCart', load=l)) for l in ('stakes',)]
    wall += [(f'adit-{s}', st('quarryAdit', width=6, drop=3, face='rough', stage=s, seed=6)) for s in ('closed', 'forced', 'working')] + [(f'adit-{p}', st('quarryAditBits', part=p, seed=5)) for p in ('planks', 'board', 'staples', 'block')]
    one = lambda t, **k: dict(doc=doc(3, 3, objs=[dict(ob(t, 1, 1, 0), **k)], nols=1), opt=dict(px=BIG, bg='none'))
    wall += [('fire', one('fire')), ('grave', one('cairn')), ('lamp-lit', one('mineLamp', mnl='lit')), ('lamp-out', one('mineLamp', mnl='out'))]
    for (n, _), p in zip(wall, T.draw(APP, [q for _, q in wall])):
        im = Image.open(p).convert('RGBA'); im = tone(im, .724 if n in ('adit-closed', 'adit-forced', 'adit-working') else .86) if n.startswith('adit') else cold(im) if n == 'fire' else im; print(n, im.width / BIG, im.height / BIG); im.resize((im.width * PX // BIG, im.height * PX // BIG), Image.LANCZOS).save(f'{out}{n}.webp', 'WEBP', quality=90)
    # the mine's door as they leave it afterwards: its blocks back, and between them a gap one person fits through
    shut, wide = (Image.open(f'{out}adit-{s}.webp').convert('RGBA') for s in ('closed', 'forced')); w, h = shut.size; m = Image.new('L', shut.size, 0); a, b = 2.2 * PX, 3.75 * PX
    r = random.Random(3); ImageDraw.Draw(m).polygon([(a + r.uniform(-4, 4), y) for y in range(int(1.18 * PX), h, 9)] + [(b + r.uniform(-4, 4), y) for y in range(h, int(1.18 * PX), -9)], fill=255); low = Image.new('L', shut.size, 0); low.paste(255, (0, 0, w, int(2.78 * PX))); shut.paste(wide, (0, 0), Image.composite(m, Image.new('L', shut.size, 0), low)); shut.save(f'{out}adit-gap.webp', 'WEBP', quality=90)
    f = [Image.open(p).convert('RGBA') for p in T.draw(APP, j)]
    for i, q in enumerate(HOLES):
        k = .84 * (1 + .17 - .24 * sum(unit(q['down'])) / math.sqrt(2)); op, bl, se = f[i * 3:i * 3 + 3]; w, h = op.size
        # half shut: the rubble only up to a broken line, with the dark over it
        r = random.Random(i); edge = [(0, h)] + [(w * n / 14, h * (.24 + .11 * r.random() - .05 * math.sin(n / 14 * math.pi))) for n in range(15)] + [(w, h)]; m = Image.new('L', op.size, 0); ImageDraw.Draw(m).polygon(edge, fill=255)
        half = op.copy(); half.paste(bl, (0, 0), Image.composite(bl.getchannel('A'), Image.new('L', op.size, 0), m)); whole = bl.copy(); whole.alpha_composite(se)
        for n, im in (('half', half), ('whole', whole)): tone(im, k).resize((w * PX // BIG, h * PX // BIG), Image.LANCZOS).save(f'{out}mouth-{i}-{n}.webp', 'WEBP', quality=90)
    for n, im in zip(('crack-dry', 'crack-swollen', 'crack-fallen', 'cart-loaded', 'cart-empty'), f[9:]): (tone(im, 1.04) if n[1] == 'r' else im).resize((im.width * PX // BIG, im.height * PX // BIG), Image.LANCZOS).save(f'{out}{n}.webp', 'WEBP', quality=90)

def trade():
    """The crane, in the parts that move by themselves (their middle is their axis, except the arm's: QuarryData.CRANE), and the crates of ore, each with the light of its veins apart, for when it beats."""
    out = 'godot/assets/quarry/'; st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o)); small = lambda im: im.resize((im.width * PX // BIG, im.height * PX // BIG), Image.LANCZOS)
    j = [(f'crane-{p}', st('quarryCrane', part=p)) for p in ('base', 'wheel', 'arm', 'hook', 'load')] + [(f'ore-{s}', st('quarryOreCrate', width=1.5, stage=s)) for s in ('full', 'half', 'empty', 'lid', 'tipped')] + [(f'ore-{p}', st('quarryOre', part=p)) for p in ('lump', 'heap')]
    for (n, _), p in zip(j, T.draw(APP, [q for _, q in j])):
        big = Image.open(p).convert('RGBA'); im = small(big); im.save(f'{out}{n}.webp', 'WEBP', quality=92); print(n, im.width / PX, im.height / PX)
        if n[:3] != 'ore' or n in ('ore-empty', 'ore-lid'): continue
        a = np.asarray(big).astype(int); vein = Image.fromarray((np.clip((a[..., 0] - a[..., 2] - 52) * 7, 0, 255) * (a[..., 3] > 90)).astype('uint8')).filter(ImageFilter.MaxFilter(3))
        halo = vein.filter(ImageFilter.GaussianBlur(BIG / 11)).point(lambda v: min(150, int(v * 1.7))); glow = Image.new('RGBA', big.size, (255, 122, 58, 0)); glow.putalpha(Image.fromarray(np.maximum(np.asarray(vein), np.asarray(halo)))); small(glow).save(f'{out}{n}-glow.webp', 'WEBP', quality=92)

def secrets():
    """What the hill keeps (v0.120): the stone that walks, the shepherd's sheep, a chest, the way into the covered gallery; and the Colossus (v1051+), in parts, without shadows."""
    out = 'godot/assets/quarry/'; st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o)); one = lambda t, r=0, n=3, **k: dict(doc=doc(n, n, objs=[dict(ob(t, (n - 1) / 2, (n - 1) / 2, r), **k)], nols=1), opt=dict(px=BIG, bg='none'))
    j = [('menhir', one('glMenhir', 2, 5)), ('sheep', one('sheep')), ('chest', one('chest')), ('chest-open', one('chestOpen')), ('covered', st('quarryBurrow', width=3, drop=2, face='rough', stage='open', seed=9))]
    for s in ('sleep', 'rise1', 'rise2'): j.append((f'colossus-{s}', st('quarryColossus', stage=s)))
    j += [(f'colossus-body-{c}', st('quarryColossus', stage='stand', part='body', crack=c)) for c in (0, 1, 2)] + [(f'colossus-light-{c}', st('quarryColossus', stage='stand', part='light', crack=c)) for c in (1, 2)]
    j += [(f'colossus-{a}-{h}', st('quarryColossus', stage='stand', part=a, hand=h)) for a in ('left', 'right') for h in ('fist', 'open')] + [('colossus-rubble', st('quarryColossus', stage='broken', part='rubble'))]
    for (n, _), p in zip(j, T.draw(APP, [q for _, q in j])): im = Image.open(p).convert('RGBA'); print(n, im.width / BIG, im.height / BIG); im.resize((im.width * PX // BIG, im.height * PX // BIG), Image.LANCZOS).save(f'{out}{n}.webp', 'WEBP', quality=92)

def sill():
    """The block for the capital's west gate (v0.121): in its trench, loose, on rollers and cracked, 4 squares by 2.5; and the sill it becomes, as each stone would be, 2.7 by 3 of it: the gate's opening."""
    out = 'godot/assets/quarry/'; st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o))
    j = [(f'big-{s}', st('quarryBigBlock', stage=s, seed=4)) for s in ('uncut', 'loose', 'rollers', 'cracked')] + [('big-trench', st('quarryBigBlock', stage='uncut', part='trench', seed=4)), ('roller', st('quarryRoller', axis='x'))]
    for (n, _), p in zip(j, T.draw(APP, [q for _, q in j])): im = Image.open(p).convert('RGBA'); print(n, im.width / BIG, im.height / BIG); im.resize((im.width * PX // BIG, im.height * PX // BIG), Image.LANCZOS).save(f'{out}{n}.webp', 'WEBP', quality=92)

def shore():
    """How far each point of the flooded cut's corner is from its shore, for the glow while you conjure (as shores.py does for the rivers): the box is CrossData's."""
    x0, y0, w, h = 3408, 3648, 912, 720; y, x = np.mgrid[0:h // 3, 0:w // 3]; x, y = x * 3 + x0 + 1.5, y * 3 + y0 + 1.5; near = np.full(x.shape, 1e9); wet = np.zeros(x.shape, bool)
    for q in (FLOOD, ISLE):
        for (ax, ay), (bx, by) in zip(q, q[1:] + q[:1]):
            ax, ay, bx, by = (v * 48 for v in (ax, ay, bx, by)); dx, dy = bx - ax, by - ay; t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1); near = np.minimum(near, np.hypot(x - ax - t * dx, y - ay - t * dy)); wet ^= ((ay > y) != (by > y)) & (x < (bx - ax) * (y - ay) / ((by - ay) or 1e-9) + ax)
    along = np.clip((x - 3560) / 258, 0, 1); im = np.clip(128 + np.where(wet, near, -near) / 160 * 127, 0, 255).round().astype('u1'); Image.fromarray(np.dstack([im, (along * 255).round().astype('u1'), im * 0])).save('godot/assets/shores/quarry.png', optimize=True)

def body():
    """Cut blocks without their shadow (width, look, red marks), a stack of them, and the wedges: the game lays each at its own angle."""
    st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o)); j = [(f'block-{w}-{v}', st('quarryBlock', width=w, variant=v, mark=(v + int(w * 2)) % 5)) for w in (1, 1.5, 2) for v in (1, 2)]
    j += [(f'stack-{v}', st('quarryBlockStack', variant=v)) for v in (1, 2)] + [(f'wedge-{s}', st('quarryWedges', len=1, stage=s)) for s in ('dry', 'wet')]
    for (n, _), p in zip(j, T.draw(APP, [q for _, q in j])): im = Image.open(p).convert('RGBA'); print(n, im.width / BIG, im.height / BIG); im.resize((im.width * PX // BIG, im.height * PX // BIG), Image.LANCZOS).save(f'godot/assets/quarry/{n}.webp', 'WEBP', quality=92)

def plan():
    z = 10; im = Image.new('RGB', (W * z, H * z), '#8b8a4c'); d = ImageDraw.Draw(im); P = lambda q: [(a * z, b * z) for a, b in q]; os.makedirs('test/quarry', exist_ok=True)
    for q, c in ((A, '#b9ab8b'), (B, '#a3967b'), (C, '#887d69'), (OLD, '#7f9355')): d.polygon(P(q), fill=c, outline='#33302a', width=8)
    for q, _ in HILLS: d.polygon(P(q), fill='#4a4654', outline='#222', width=5)
    for q in wets: d.polygon(P(q), fill='#3f8f9b')
    for q, kind in PRINTS: d.polygon(P(q), fill=dict(green='#6f9a3d', water='#3f8f9b', rushes='#5d6e35')[kind], outline='#222')
    d.polygon(P(ISLE), fill='#c9bda1')
    for l, w in way_lines: d.line(P(l), fill='#c8b080', width=int(w * z))
    for l in RAILS: d.line(P(l), fill='#ddd', width=8)
    for q in RAMPS: d.line(P([TOP(q), FOOT(q, 0)]), fill='#ffe08a', width=q['w'] * z)
    for q in HOLES + [ADIT]: d.ellipse([(q['c'][0] - 1.5) * z, (q['c'][1] - 1.5) * z, (q['c'][0] + 1.5) * z, (q['c'][1] + 1.5) * z], fill='#000')
    for h in HOMES: d.polygon(P(T.corners(h)), fill='#a0713f')
    for x, y, r in taken: d.ellipse([(x - r) * z, (y - r) * z, (x + r) * z, (y + r) * z], outline='#d33')
    im.save('test/quarry/plan.png')
if __name__ == '__main__':
    if 'under' in sys.argv: print([(o['t'], o['x'] - 3, o['y'] - 3) for o in under]); sys.exit()
    if 'plan' in sys.argv: plan(); sys.exit()
    if 'bits' in sys.argv: bits(); sys.exit()
    if 'trade' in sys.argv: trade(); sys.exit()
    if 'body' in sys.argv: body(); sys.exit()
    if 'rooms' in sys.argv: rooms(); sys.exit()
    if 'secrets' in sys.argv: secrets(); sys.exit()
    if 'sill' in sys.argv: sill(); sys.exit()
    if 'shore' in sys.argv: shore(); sys.exit()
    if not WORKS and not OPEN and not RING: data()
    if 'data' in sys.argv: sys.exit()
    j, at = jobs(); files = T.draw(APP, j); print('drawn', flush=True); want = [a for a in sys.argv[1:] if re.fullmatch(r'\d-\d', a)] or (['2-1', '3-1', '4-1', '3-2', '4-2'] if WORKS else ['1-0', '2-0', '3-0'] if OPEN else ['0-0'] if RING else [])
    todo = [t for t in tiles(W, H, TW, TH) if not want or f'{t[0] // TW}-{t[1] // TH}' in want]
    with ProcessPoolExecutor(min(8, len(todo))) as pool:
        for r in pool.map(compose, [files] * len(todo), [at] * len(todo), todo): print(*r, flush=True)

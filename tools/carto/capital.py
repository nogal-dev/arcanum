"""The capital's quarters, of our own design (docs/capital.md): a hill in terraces, each quarter a sixth of the ring.

Usage: python3 tools/carto/capital.py                       → maps/capgate.carto.json, godot/zones/capgate.json
       python3 tools/carto/capital.py <cartografo.html>     → and its pictures too (capital.cjs draws them); 'roofs' after it: only the roofs

The plan is ours, square by square; the Cartographer gives the floors, walls, roofs and furniture. This writes one of its
map files, and from the same plan the game's own data: solids, heights, and each house (its roof apart, its door).
Everything is in squares, (0, 0) the plan's corner; OX squares of country are added on the west.

The first quarter: the west gate and the market. The market runs along the terrace, one row of houses round it (owner).
"""
import json, math, os, random, subprocess, sys

APP = sys.argv[1] if len(sys.argv) > 1 else None
ROOFS = 'roofs' in sys.argv        # only the roofs again, the base as it is
T, PX = 48, 64
W0, H, OX = 104, 134, 12
CX, CY = 136, 67                      # the hill's middle, off the map to the east
WALL, L1, L2, L3 = 130, 98, 60, 36    # the city wall, and where each terrace begins
SIDE = 29                             # the quarter's borders, in degrees north and south of due west
rng = random.Random(21)

rad = lambda x, y: math.hypot(x + .5 - CX, y + .5 - CY)
ang = lambda x, y: math.degrees(math.atan2(CY - (y + .5), CX - (x + .5)))
at = lambda r, a: (CX - r * math.cos(math.radians(a)), CY - r * math.sin(math.radians(a)))
def side(x, y, deg):
    """How far a square is from the line that leaves the middle at deg: south of it is positive."""
    t = math.radians(deg); dx, dy = -math.cos(t), -math.sin(t)
    return (x + .5 - CX) * dy - (y + .5 - CY) * dx
rect = lambda x, y, w, h: [(i, j) for i in range(x, x + w) for j in range(y, y + h)]
CELLS = [(x, y) for y in range(H) for x in range(-OX, W0)]

# ---- the ground: what each square is, and its level
G, LV = {}, {}
for c in CELLS:
    r = rad(*c)
    LV[c] = 0 if r > L1 else 1 if r > L2 else 2 if r > L3 else 3
    n, s = side(*c, SIDE), side(*c, -SIDE)
    G[c] = 'out' if r > WALL else 'wall' if r > WALL - 2 else 'ground'
    if r <= WALL - 2:                 # north, an avenue with trees down its middle; south, a plain one
        if abs(n) < 2.8: G[c] = 'green'
        elif n <= -2.8: G[c] = 'farst' if n > -5.2 else 'far'
        elif s >= 2.4: G[c] = 'far'
        elif n < 5.4 or abs(s) < 2.4: G[c] = 'street'
        elif r <= L3: G[c] = 'crown'

def put(kind, cells, over=('ground',)):
    for c in cells:
        if G.get(c) in over: G[c] = kind
ring = lambda r0, w, a0=-90, a1=90: [c for c in CELLS if abs(rad(*c) - r0) < w / 2 and a0 <= ang(*c) <= a1]

put('street', rect(-OX, 65, OX + 7, 4), ('out',)); put('gate', rect(5, 64, 4, 6), ('ground', 'wall')); put('street', rect(9, 63, 10, 8))
put('yard', rect(24, 79, 12, 16)); put('yard', rect(22, 54, 8, 5))
for r, w in ((117, 4.4), (88, 4), (69, 3.4), (53, 3.4)): put('street', ring(r, w)); put('farst', ring(r, w), ('far',))
put('street', ring(106.3, 2, 9, 24)); put('street', ring(106.3, 2, -19, -14)); put('street', ring(44.4, 1.6))
put('plaza', [c for c in CELLS if 68.6 < rad(*c) < 89.4 and 47 <= c[1] <= 95], ('ground', 'street'))
put('plaza', rect(57, 108, 8, 7), ('ground', 'street'))
put('view', rect(77, 69, 6, 8)); put('court', [c for c in rect(56, 24, 12, 17) if rad(*c) < 84.8 and side(*c, SIDE) > 6.6])    # fenced off: the only way in is through the house beside the bell tower
put('street', rect(41, 52, 8, 3)); put('street', rect(31, 46, 8, 2)); put('street', rect(37, 48, 2, 2))    # by the house you pass through, up to the market

# ---- stairs up the hill: x, y, how long, how wide. The last square of each is up; the rest is cut into the terrace
STAIRS = [(36, 71, 7, 6), (74, 63, 5, 4), (41, 37, 5, 2), (78, 46, 5, 2), (42, 100, 5, 2), (79, 92, 5, 2),
          (47, 23, 3, 2), (81, 41, 3, 2), (48, 112, 4, 5), (81, 94, 4, 5), (37, 53, 3, 1)]
RAMP = {}
for a in (rect(19, 71, 17, 6), rect(43, 71, 8, 6), rect(67, 63, 7, 4), rect(79, 63, 6, 4), rect(20, 37, 21, 2), rect(46, 37, 9, 2),
          rect(72, 46, 6, 2), rect(83, 46, 6, 2), rect(20, 100, 22, 2), rect(47, 100, 9, 2), rect(70, 92, 9, 2), rect(84, 92, 6, 2)): put('street', a)
for x, y, n, w in STAIRS:
    lo = min(LV[x, y + k] for k in range(w)); hi = lo + 1
    for i, j in rect(x, y, n, w):
        if (x, y) != (37, 53): G[i, j] = 'stair'    # (that one is inside the house you pass through)
        RAMP[i, j] = (1, 0); LV[i, j] = hi if i == x + n - 1 else lo
    for k in range(w):                # the squares at both ends stand level with it
        if LV[x - 1, y + k] != lo: LV[x - 1, y + k] = lo
        if LV[x + n, y + k] != hi: LV[x + n, y + k] = hi

# ---- houses: {x, y, w, h, kind, door side, open}
HOUSES = []
def house(x, y, w, h, kind, **k):
    rr = k.pop('rr', [[0, 0, w, h]])     # its wings, when it is not a plain rectangle
    cells = {c for a, b, i, j in rr for c in rect(x + a, y + b, i, j)}
    for c in cells: G[c] = 'house'
    HOUSES.append(dict(x=x, y=y, w=w, h=h, kind=kind, rr=rr, cells=cells, **k))
house(24, 48, 12, 11, 'inn', side='s', rr=[[0, 0, 12, 6], [6, 0, 6, 11]]); house(36, 88, 4, 7, 'stable', side='w'); house(10, 53, 7, 9, 'barracks', side='e')
house(63, 41, 5, 6, 'bell', side='s'); house(57, 40, 6, 7, 'pass', side='s'); house(57, 96, 11, 6, 'hall', side='n')
house(36, 50, 5, 7, 'cross', side='n', door=(38, 50)); house(32, 104, 9, 9, 'baths', side='w')
for x, y in rect(36, 50, 5, 7): LV[x, y] = 0 if x < 39 else 1

def fits(x, y, w, h, over): 
    cs = rect(x, y, w, h)
    return all(G.get(c) == over for c in cs) and len({LV[c] for c in cs}) == 1
def fill(rout, rin, least, over='ground', kind='home'):
    """A row of houses between two radii, wall to wall, square with the map and stepping back with the curve."""
    y = 0
    while y < H:
        done = False
        for h in range(rng.randint(5, 8), 3, -1):
            m = y + h / 2 - CY
            if rout ** 2 <= m * m or rin ** 2 <= m * m: break
            x0, x1 = math.ceil(CX - math.sqrt(rout ** 2 - m * m)), math.floor(CX - math.sqrt(rin ** 2 - m * m)); x1 = min(x1, x0 + 10)
            for a, b in [q for s in range(5) for q in ((x0 + s, x1), (x0, x1 - s), (x0 + s, x1 - 1), (x0 + s, x1 - 2))]:
                if b - a >= least and fits(a, y, b - a, h, over): house(a, y, b - a, h, kind); done = True; break
            if done: y += h + (rng.random() < .18) * 2; break
        if not done: y += 1
ROWS = [(127.5, 119.6, 4), (114.4, 107.6, 4), (114.4, 99.3, 4), (105, 99.3, 4), (96.8, 90.2, 4), (85.8, 79.6, 4), (85.8, 71, 4),
        (77, 71, 4), (67, 61.3, 4), (59.5, 55, 3), (51, 45.3, 4), (43.4, 37, 4)]
for q in ROWS: fill(*q)
for q in ROWS: fill(*q, over='far', kind='far')
for kind, over in (('home', 'ground'), ('far', 'far')):     # and small ones where the rows left a gap
    for w, h in ((6, 5), (5, 6), (5, 5), (4, 5), (5, 4), (4, 4)):
        for x, y in CELLS:
            if y >= 0 and y + h <= H and x + w <= W0 and fits(x, y, w, h, over) and not any(abs(rad(i, j) - r) < v for i, j in rect(x, y, w, h) for r, v in ((106.3, 1.6), (78.3, 1.4), (44.4, 1.6))) \
               and any(G.get(c) in ('street', 'farst', 'house', 'yard') for c in rect(x - 1, y - 1, w + 2, h + 2)): house(x, y, w, h, kind)

# ---- which way each door looks: onto the widest open ground beside the house; the ones nobody opens too
OPEN = ('street', 'plaza', 'yard', 'ground', 'court', 'green')
walk = lambda c: G.get(c) in OPEN + ('stair', 'view', 'gate')
start = (10, 66)
def reach():
    seen, q = {start}, [start]
    while q:
        x, y = q.pop()
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            c = (x + d[0], y + d[1])
            if c in seen or not walk(c) or (G[c] == 'court') != (G.get((x, y)) == 'court'): continue
            if LV[c] != LV[x, y] and RAMP.get(c, RAMP.get((x, y))) not in (d, (-d[0], -d[1])): continue
            seen.add(c); q.append(c)
    return seen
SEEN = reach()
def edge(h, s):
    """The squares inside a house along side s, each with the one outside."""
    a, b = {'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0)}[s]
    return [(c, (c[0] + a, c[1] + b)) for c in sorted(h['cells']) if (c[0] + a, c[1] + b) not in h['cells']]
SCORE = {'plaza': 3, 'street': 2.5, 'yard': 2, 'court': 1, 'ground': .6}
for h in HOUSES:
    if h['kind'] == 'far': continue
    best = None
    for s in ([h['side']] if h.get('side') else 'swen'):
        e = edge(h, s); n = len(e)
        for k, (i, o) in enumerate(e):
            if o not in SEEN or LV[o] != LV[i]: continue
            v = SCORE.get(G[o], 0) - abs(k - (n - 1) / 2) * .22 - (.8 if k in (0, n - 1) else 0) + (.3 if s == 's' else 0)
            if best is None or v > best[0]: best = (v, s, i)
    if h.get('door'): continue
    if best: h['side'], h['door'] = best[1], best[2]
    else: h['kind'] = 'shut'
by = lambda k: next(h for h in HOUSES if h['kind'] == k)
by('cross')['door2'] = ((40, 53), 'e'); by('pass')['door2'] = ((60, 40), 'n')

# ---- the Cartographer's map: floors, streets as strokes that follow the curve, walls, roofs, things
W = W0 + OX
_n = [0]
OBJ = []
BUSY, TOWERS = set(), []
def add(t, x, y, w=None, h=None, r=0, **k):
    """An object on the map; x, y in the plan's squares."""
    _n[0] += 1
    o = dict(id=f'cap{_n[0]:05d}', k='p', t=t, x=round(x + OX, 2), y=round(y, 2), r=r, **k)
    if w: o['w'] = w
    if h: o['h'] = h
    OBJ.append(o); return o
def stroke(st, w, pts, **k):
    _n[0] += 1
    OBJ.append(dict(id=f'cap{_n[0]:05d}', k='r', st=st, w=w, pts=[[round(x + OX, 2), round(y, 2)] for x, y in pts], **k))
def arc(r, a0, a1, step=2.0):
    n = max(2, int(abs(a1 - a0) / step))
    return [at(r, a0 + (a1 - a0) * i / n) for i in range(n + 1)]
off = lambda deg, d, r0, r1: [(CX - r * math.cos(math.radians(deg)) + d * math.sin(math.radians(deg)), CY - r * math.sin(math.radians(deg)) - d * math.cos(math.radians(deg))) for r in (r0, r1)]

# the fence round the hidden court: along the street, then along the avenue, down to the bell tower
_a = next(a / 10 for a in range(100, 300) if side(at(85.3, a / 10)[0] - .5, at(85.3, a / 10)[1] - .5, SIDE) < 6.1)
_b = next(r / 10 for r in range(853, 600, -1) if off(SIDE, -6.1, r / 10, 1)[0][0] > 68.2 or off(SIDE, -6.1, r / 10, 1)[0][1] > 41)
FENCE = [(57, 40.1)] + [at(85.3, a) for a in range(math.ceil(math.degrees(math.asin((CY - 40) / 85.3))), int(_a) + 1, 2)] + [at(85.3, _a), off(SIDE, -6.1, _b, 1)[0], (68.2, 41.1)]
FLOOR = {'out': 'e', 'wall': 'd', 'green': 'e', 'street': 'd', 'farst': 'd', 'far': 'd', 'ground': 'd', 'crown': 'a', 'gate': 'm', 'plaza': 'n', 'yard': 'q',
         'view': 'a', 'court': 'a', 'stair': 'm', 'house': 'b'}
MAT = {'inn': 'z', 'stable': 'm', 'barracks': 'p', 'bell': 'p', 'pass': 'z', 'hall': 'p', 'cross': 'p', 'baths': 'p'}
ROOF = {'inn': 'tile', 'stable': 'thatch', 'barracks': 'slate', 'bell': 'slate', 'pass': 'tile', 'hall': 'slate', 'cross': 'slate', 'baths': 'slate'}
def compose():
    t = {c: FLOOR[G[c]] for c in CELLS}
    lk, wh, wv = {}, {}, {}
    def corner(kinds, floor, only=None, ys=(-1, H)):
        """Round the steps of a shape: the square in each inner corner takes half of it."""
        inside = lambda c: G.get(c) in kinds
        for x, y in CELLS:
            if inside((x, y)) or not ys[0] <= y <= ys[1] or (only and G[x, y] not in only): continue
            n = [inside((x, y - 1)), inside((x + 1, y)), inside((x, y + 1)), inside((x - 1, y))]
            if sum(n) == 2 and n[0] != n[2]:
                hd = (1 if n[1] else 0) if n[0] else (2 if n[1] else 3)
                lk[f'd{x + OX},{y}'] = {'hc': floor, 'hd': hd}
    corner(('plaza',), 'n', ('ground', 'street'), (48, 94)); corner(('green',), 'e')
    for c in CELLS:                      # what the streets cut off from the market is no longer paved
        if G[c] == 'plaza' and c[1] > 104: t[c] = 'd'
    for c in CELLS:                      # grass in the yards, in patches
        if G[c] == 'out' and math.sin(c[1] * .31) * 1.5 + math.sin(c[1] * .13 + 2) * 2 + rng.random() > c[0] + 6: t[c] = 'ü' if math.sin(c[1] * .21 + 1) > -.2 else 'd'    # (the Rise's dry grass, by its road)
        elif t[c] == 'd' and G[c] != 'wall' and math.sin(c[0] * .55 + 1) + math.sin(c[1] * .47 + c[0] * .2) + rng.random() * .7 > .75: t[c] = 'e'
    # streets: the ring ones, the alleys, the ways up, the road outside
    for r, w in ((117, 4.4), (88, 4), (53, 3.4)): stroke('cobble', w, arc(r, 75, -75), sm=1)
    for a, b in ((SIDE - 4.2, -75), (75, SIDE + 4.2)): stroke('cobble', 3.4, arc(69, a, b), sm=1)
    stroke('cobble', 2, arc(106.3, 10.85, 26.7)); stroke('cobble', 1.6, arc(44.4, 23.5, -29))
    stroke('cobble', 4.6, off(-SIDE, 0, 30, 128)); stroke('cobble', 2.4, off(SIDE, 4.1, 34, 128)); stroke('cobble', 2.4, off(SIDE, -4.1, 34, 128))
    stroke('dirt', 4, [(-OX, 67), (4, 67)]); stroke('cobble', 6, [(7, 67), (18, 67)]); stroke('cobble', 6, [(20.3, 73.9), (47, 73.9)]); stroke('cobble', 4, [(69, 65), (110, 65)])
    for a, b, y in ((22.2, 53, 38), (71, 87, 47), (23.5, 55, 101), (73, 88, 93)): stroke('cobble', 2, [(a, y), (b, y)])
    stroke('cobble', 3, [(42.6, 53.5), (48, 53.5)]); stroke('cobble', 2, [(31.6, 47), (38, 47), (38, 48.8)], sm=0)
    # a street's end is round: against a house, thin ones side by side square it off
    row_ = lambda a, b, n: [a + (b - a) * i / (n - 1) for i in range(n)]
    for y in row_(52.15, 54.85, 10): stroke('cobble', .3, [(41.2, y), (44, y)])
    for x in row_(37.15, 38.85, 7): stroke('cobble', .3, [(x, 47.5), (x, 49.75)])
    for y in row_(64.2, 69.8, 15): stroke('cobble', .4, [(4.2, y), (10, y)])    # (and under the gate, where the dirt road comes in)
    stroke('palisadeL', .6, FENCE, sm=0)
    # the city wall: a walk between two parapets that follows the curve, with a tower every so often
    for a, b in ((-31.5, -1.4), (1.4, 34)): stroke('bridgeS', 3, arc(WALL - 1, a, b, 1), nsh=0)
    for a in (-26, -19.5, -13, -6.5, 6.5, 13, 19.5, 26.4, 32.8):
        x, y = at(WALL, a); x, y = round(x) - 2, round(y) - 2; add('roofKeep', x, y, 4, 4); TOWERS.append((x, y, 4, 4)); BUSY.update(rect(x - 1, y - 1, 6, 6))
    for y in (59, 70): add('roofKeep', 4, y, 5, 5); TOWERS.append((4, y, 5, 5)); BUSY.update(rect(3, y - 1, 7, 7))
    stroke('bridgeS', 2.4, arc(L3, SIDE, -SIDE, 1))
    # houses
    for h in HOUSES:
        x, y, w, d, k = h['x'], h['y'], h['w'], h['h'], h['kind']
        r = random.Random(x * 131 + y * 17)
        m = MAT.get(k) or ('z' if h.get('trade') else r.choice('mzzmzp')); rm = ROOF.get(k) or r.choice(['tile', 'tile', 'shingle', 'slate', 'shingle'])
        h['mat'], h['rmat'] = m, rm
        for c in sorted(h['cells']): t[c] = 'B' if k == 'baths' else 'a' if m == 'p' else r.choice('b12') if c == min(h['cells']) else t[min(h['cells'])]
        for s in 'nswe':
            e = edge(h, s)
            for i, (a, o) in enumerate(e):
                ch = 'W' if G.get(o) != 'house' and i % 3 == 1 and len(e) > 3 else m
                if (h.get('door') == a and h['side'] == s) or h.get('door2') == (a, s): ch = '.' if h.get('trade') else 'D'    # (Godot hangs the doors that open)
                X, Y = (a[0], a[1] + (s == 's')) if s in 'ns' else (a[0] + (s == 'e'), a[1])
                q = wh if s in 'ns' else wv
                if q.get((X, Y)) not in ('D', '.'): q[X, Y] = ch
        chim = dict(chim='yes', chx=r.choice([.5, w - 1.5]), chy=r.choice([.5, d - 1.5])) if k in ('home', 'far', 'inn', 'shut') and r.random() < .8 else {}
        if len(h['rr']) > 1: add('roofPoly', x, y, w, d, rr=h['rr'], rw=w, rh=d, rkind='gable', rmat=rm)
        elif k == 'barracks': add('roofKeep', x, y, w, d)
        else: add('roofHip' if min(w, d) > 6 and rm == 'slate' else 'roofGable', x, y, w, d, rmat=rm, **chim)
    # the hill: terraces of cut rock, and the stairs in them
    ck = {c: 0 for c in CELLS}
    for x, y in CELLS:
        if any(LV.get((x + a, y + b), 9) < LV[x, y] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))): ck[x, y] = 1
        elif LV[x, y] and any(LV.get((x + a, y + b), 9) < LV[x, y] for a in (-1, 1) for b in (-1, 1)): ck[x, y] = 1
    for x, y in CELLS:                  # a terrace's outer corner is cut across, so the edge follows the curve
        if not LV[x, y] or G[x, y] in ('house', 'stair') : continue
        low = [LV.get((x + a, y + b), 9) < LV[x, y] for a, b in ((0, -1), (1, 0), (0, 1), (-1, 0))]
        if sum(low) == 2 and low[0] != low[2]:
            o = (x, y - 1 if low[0] else y + 1)
            if G.get(o) in ('stair', 'house') or G.get((x + (1 if low[1] else -1), y)) in ('stair',): continue
            lk[f'd{x + OX},{y}'] = {'hc': t[o], 'hd': (1 if low[1] else 0) if low[0] else (2 if low[1] else 3)}
    for h in HOUSES:
        for c in h['cells']: ck[c] = 0
    for x, y, n, w in STAIRS: add('stairsStone', x, y, w, n, r=1, dir='up')
    outdoors()
    for h in HOUSES:
        if h.get('trade'): indoors(h)
    row = lambda q, n, m, d: ''.join(str(q.get((x - OX, y), d)) for y in range(n) for x in range(m))
    return dict(app='cartografo-de-mazmorras', version=1, name='Capital: gate and market', w=W, h=H, terrain=row(t, H, W, 'e'), lk=lk,
                wh=row(wh, H + 1, W, '.'), wv=row(wv, H, W + 1, '.'), el=row(LV, H, W, 0), ck=row(ck, H, W, 0), fog='', objects=OBJ, order=1,
                combat={'on': False, 'round': 1, 'turn': None}, light={'dark': False, 'auto': True}, floor0='Ground', grid=True, amb={}, blend=1, foam=1, createdAt=0, updatedAt=0)

def ends(doc):
    """Streets whose round end shows past the street, paving or house it meets: it bites into the ground there."""
    roads = [o for o in doc['objects'] if o['k'] == 'r' and o['st'] in ('cobble', 'dirt', 'bridgeS')]
    over = [(o['x'], o['y'], o['w'], o['h']) if o['t'] != 'stairsStone' else (o['x'], o['y'], o['h'], o['w']) for o in doc['objects']
            if o['k'] == 'p' and o.get('w') and o.get('h') and (o['t'].startswith('roof') or o['t'] == 'stairsStone')]
    def far(p, a, b):
        dx, dy = b[0] - a[0], b[1] - a[1]; u = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / ((dx * dx + dy * dy) or 1)))
        return math.hypot(p[0] - a[0] - u * dx, p[1] - a[1] - u * dy)
    def hidden(p, me):
        if not (0 <= p[0] < W and 0 <= p[1] < H) or doc['terrain'][int(p[1]) * W + int(p[0])] not in 'deü': return True
        return any(x <= p[0] <= x + w and y <= p[1] <= y + h for x, y, w, h in over) or \
            any(o is not me and any(far(p, a, b) <= o['w'] / 2 + .05 for a, b in zip(o['pts'], o['pts'][1:])) for o in roads)
    out = []
    for o in roads:
        if o['w'] < 1 or o['st'] == 'bridgeS': continue
        for e, q in ((o['pts'][0], o['pts'][1]), (o['pts'][-1], o['pts'][-2])):
            a, r = math.atan2(e[1] - q[1], e[0] - q[0]), o['w'] / 2 - .1
            n = sum(not hidden((e[0] + r * math.cos(a + math.radians(k)), e[1] + r * math.sin(a + math.radians(k))), o) for k in range(-80, 81, 5))
            if n > 1: out.append((o['id'], round(e[0] - OX, 1), round(e[1], 1), n))
    return out

def free(x, y, w, h, kinds, gap=0):
    cs = rect(math.floor(x) - gap, math.floor(y) - gap, math.ceil(w) + 2 * gap, math.ceil(h) + 2 * gap)
    return all(G.get(c) in kinds and c not in BUSY for c in cs)
def outdoors():
    """What stands outdoors: the market, lamps, trees, carts."""
    fx, fy = at(79, 0)
    add('fountain', round(fx) - 2, 65, 4, 4); BUSY.update(rect(round(fx) - 3, 64, 6, 6))
    cols, i = ['red', 'blue', 'green', 'ochre', 'purple'], 0
    for r in (74.6, 83.4):                          # two rows of stalls along the band, facing the walk between them
        for a in range(-19, 18, 4):
            x, y = at(r, a); x, y = round(x), round(y)
            if abs(a) < 3 or not free(x - 1, y - 2, 3, 3, ('plaza',)): continue
            add('marketCounter', x - 1, y, 3, 1, col=cols[i % 5], meal='full'); add('marketRoof', x - 1, y - 1.5, 3, 2, col=cols[i % 5]); BUSY.update(rect(x - 3, y - 2, 5, 3)); i += 1    # (room beside it for whoever sells)
            if free(x + 2, y, 1, 1, ('plaza',)): add(['crate', 'barrel', 'sacks', 'fruitBasket'][i % 4], x + 2, y, r=i % 4); BUSY.add((x + 2, y))
    for a in range(-19, 19, 4):                      # planters with a tree in the middle of the band, and benches by them
        x, y = at(79, a); x, y = round(x), round(y)
        for dx in (0, -2, -4, 2) if abs(a) > 4 else ():
            if not free(x + dx, y, 3, 1, ('plaza',)): continue
            add('bigPlanter' if a % 8 else 'flowerPlanter', x + dx, y); add('gardenBench', x + dx + 1, y); BUSY.update(rect(x + dx, y, 3, 1)); break
    add('questBoardTop', 52, 60, 3, 1); BUSY.update(rect(52, 59, 3, 3))
    for t, x, y, w, h, r in (('trCoachTeam', 25, 81, 2, 5, 0), ('trFarmCart', 29, 80, 2, 3, 0), ('trBarrelWagon', 32, 80, 2, 3, 0), ('haybale', 34, 85, 1, 1, 0), ('haybale', 34, 86, 1, 1, 0),
                             ('trough', 28, 93, 2, 1, 0), ('woodpile', 25, 93, 1, 1, 0), ('wheelbarrow', 31, 88, 1, 1, 0), ('crate', 33, 92, 1, 1, 0), ('crate', 32, 93, 1, 1, 0), ('barrel', 33, 93, 1, 1, 0),
                             ('trHorseCart', 50, 86, 2, 5, 0), ('hatchIron', 62, 35, 1, 1, 0), ('crate', 58, 38, 1, 1, 0), ('barrel', 66, 39, 1, 1, 0), ('fireLampPost', 59, 34, 1, 1, 1), ('fireLampPost', 65, 37, 1, 1, 1), ('statue', 60, 111, 1, 1, 0),
                             ('gardenBench', 82, 71, 1, 2, 3), ('gardenBench', 82, 74, 1, 2, 3), ('tableBenches', 25, 55, 2, 2, 0), ('tableBenches', 27, 57, 2, 2, 0)):
        if all(c not in BUSY and G.get(c) in OPEN + ('view',) for c in rect(x, y, w, h)):
            add(t, x, y, w if t == 'tableBenches' else None, r=r, **({'off': 1} if t == 'fireLampPost' else {})); BUSY.update(rect(x, y, w, h))
        else: print('no room for', t, x, y)
    for t, x, y, r in BARS: add('barricade', x, y, r=r); BUSY.update(rect(x, y, 2, 2))
    # the north avenue: a hedge along its far side with a gap at each street, trees, benches and lamps between the two lanes
    cross = lambda r: min(abs(r - q) for q in (117, 88, 53))
    for i in range(int((127 - 37) / .8)):
        r = 37 + i * .8; x, y = off(SIDE, 2.5, r, r)[0]
        c = (math.floor(x), math.floor(y))
        if c in LV and cross(r) > 2.6 and all(LV.get((c[0] + a, c[1] + b)) == LV[c] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))): add('bush', x - .5, y - .5, r=i % 4); BUSY.add(c)
    for i, r in enumerate(range(40, 127, 4)):
        x, y = off(SIDE, -.4, r, r)[0]; x, y = round(x), round(y)
        if cross(r) < 4: continue
        t, w, h = (('tree', 2, 2), ('gardenBench', 2, 1), ('treeA', 2, 2), ('fireLampPost', 1, 1))[i % 4]
        if free(x, y, w, h, ("green",)) and len({LV.get(q) for q in rect(x - 1, y - 1, w + 2, h + 2)}) == 1: add(t, x, y, **({'off': 1} if t == 'fireLampPost' else {})); BUSY.update(rect(x, y, w, h))
    BUSY.update((math.floor(ax + (bx - ax) * i / 40) + d, math.floor(ay + (by_ - ay) * i / 40)) for (ax, ay), (bx, by_) in zip(FENCE, FENCE[1:]) for i in range(41) for d in (0, 1))
    lamp = 0
    for r, half in ((117, 2.7), (88, 2.5), (69, 2.2), (53, 2.2)):
        for k, a in enumerate(range(-27, 28, max(5, round(700 / r)))):
            x, y = at(r + half * (1 if k % 2 else -1), a); x, y = math.floor(x), math.floor(y)
            if G.get((x, y)) in ('ground', 'street', 'plaza') and (x, y) not in BUSY:
                add('fireLampPost', x, y, r=1, **({'off': 1} if a > 8 else {})); BUSY.add((x, y)); lamp += 1    # toward the north they have gone out
    for h in HOUSES:                                 # nothing grows in front of a door
        for (x, y), s in ([(h['door'], h['side'])] if h.get('door') else []) + ([h['door2']] if h.get('door2') else []):
            dx, dy = {'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0)}[s]
            BUSY.update((x + dx * i + dy * j, y + dy * i + dx * j) for i in (1, 2) for j in (-1, 0, 1))
    for c in CELLS:                                  # trees where the houses leave a gap, and the country outside
        x, y = c
        if G[c] == 'ground' and rng.random() < .16 and free(x, y, 2, 2, ('ground',)) and len({LV.get(q) for q in rect(x - 1, y - 1, 4, 4)}) == 1:
            add(rng.choice(['tree', 'treeA', 'bush', 'berryBush']), x, y); BUSY.update(rect(x, y, 2, 2))
        if G[c] == 'out' and rng.random() < .03 and free(x, y, 3, 3, ('out',)) and rad(x + 1, y + 1) > WALL + 3:
            add(rng.choice(['tree', 'treeA', 'tree', 'pine']), x, y, 3); BUSY.update(rect(x, y, 3, 3))

# ---- what the open houses hold. Each piece: name, its length along the wall, its depth; or 'mid' for the middle of the room
TRADE = {
    'home': [('fireplace', 2, 1), ('bed', 1, 2), ('chest', 1, 1), ('dresser', 2, 1), ('coatRack', 1, 1), ('tsq', 1, 1, 'mid')],
    'baker': [('fireplace', 2, 1), ('doughTable', 2, 1), ('breadDisplay', 2, 1), ('flourBin', 1, 1), ('sacks', 1, 1), ('breadBasket', 1, 1)],
    'herbs': [('herbTable', 2, 1), ('potionRack', 2, 1), ('shelf', 2, 1), ('barrel', 1, 1), ('chest', 1, 1), ('tsq', 1, 1, 'mid')],
    'smith': [('forge', 2, 2), ('smithBench', 2, 1), ('barrel', 1, 1), ('crate', 1, 1), ('weaponRack', 2, 1)],
    'books': [('shelf', 2, 1), ('shelf', 2, 1), ('shelf', 2, 1), ('desk', 2, 1), ('bookPile', 1, 1), ('globeStand', 1, 1), ('bookPile', 1, 1)],
    'cloth': [('tailorTable', 2, 1), ('fabricBolts', 1, 1), ('fabricBolts', 1, 1), ('dressForm', 1, 1), ('shelf', 2, 1), ('chest', 1, 1)],
    'shop': [('innCounter', 2, 1), ('shelf', 2, 1), ('shelf', 2, 1), ('crate', 1, 1), ('sacks', 1, 1), ('barrel', 1, 1)],
    'inn': [('bar', 4, 1), ('kegRack', 2, 1), ('fireplace', 2, 1), ('barrel', 1, 1), ('roundTableStools', 2, 2, 'mid'), ('roundTableStools', 2, 2, 'mid'), ('tableBenches', 2, 2, 'mid'), ('coatRack', 1, 1)],
    'stable': [('hayFeeder', 2, 1), ('horse', 1, 2), ('horse', 1, 2), ('haybale', 1, 1)],
    'barracks': [('weaponRack', 2, 1), ('strawBed', 1, 2), ('strawBed', 1, 2), ('strawBed', 1, 2), ('chest', 1, 1), ('guardTable', 1, 1, 'mid'), ('fireplace', 2, 1)],
    'bell': [('churchBell', 1, 1, 'mid'), ('crate', 1, 1), ('barrel', 1, 1)],
    'pass': [('desk', 2, 1), ('shelf', 2, 1), ('crate', 1, 1), ('chest', 1, 1)],
    'hall': [('innCounter', 3, 1), ('desk', 2, 1), ('desk', 2, 1), ('shelf', 2, 1), ('pigeonholes', 2, 1), ('scales', 1, 1), ('crate', 1, 1), ('sacks', 1, 1), ('statue', 1, 1)],
    'cross': [('crate', 1, 1), ('barrel', 1, 1), ('coatRack', 1, 1)],
    'baths': [('washtub', 1, 2), ('washtub', 1, 2), ('washtub', 1, 2), ('washtub', 1, 2), ('fireplace', 2, 1), ('bench', 2, 1), ('candStand', 1, 1), ('candStand', 1, 1)],
}
LONG = ('shelf', 'innCounter', 'bar', 'bench')
IN = {'n': (0, 1), 's': (0, -1), 'w': (1, 0), 'e': (-1, 0)}
def indoors(h):
    r = random.Random(h['x'] * 7 + h['y'] * 3)
    doors = [(h['door'], h['side'])] + ([h['door2']] if h.get('door2') else [])
    keep = {c for c, _ in doors} | {(c[0] + IN[s][0], c[1] + IN[s][1]) for c, s in doors} | {c for c in h['cells'] if c in RAMP}
    if h['kind'] in ('cross', 'pass'):                # the way through stays clear
        (a, _), (b, _) = doors; keep |= {c for c in h['cells'] if min(a[0], b[0]) <= c[0] <= max(a[0], b[0]) and min(a[1], b[1]) <= c[1] <= max(a[1], b[1])}
    used = set()
    def whole(more):
        """Can you still walk to every free square from the door?"""
        room = h['cells'] - used - more; q, seen = [doors[0][0]], {doors[0][0]}
        while q:
            x, y = q.pop()
            for c in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if c in room and c not in seen: seen.add(c); q.append(c)
        return len(seen) == len(room)
    for t, w, d, *mid in TRADE[h['trade']]:
        spots = []
        for s in ('n' if mid else 'nswe'):
            for c, _ in ([(c, 0) for c in sorted(h['cells'])] if mid else edge(h, s)):
                cs = rect(*c, w, d) if s == 'n' else rect(c[0], c[1] - d + 1, w, d) if s == 's' else rect(*c, d, w) if s == 'w' else rect(c[0] - d + 1, c[1], d, w)
                if not all(q in h['cells'] and q not in used and q not in keep for q in cs) or len({LV[q] for q in cs}) > 1: continue
                if mid and any(n in used or n not in h['cells'] for x, y in cs for n in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)) if n not in cs): continue
                if not mid and len([1 for e, _ in edge(h, s) if e in cs]) < w: continue
                if whole(set(cs)): spots.append((s, cs))
        if not spots: continue
        s, cs = r.choice(spots); used.update(cs); h['used'] = used
        o = add(t, min(c[0] for c in cs), min(c[1] for c in cs), r='nesw'.index(s))
        if t in LONG: o['w'] = w
        if t == 'tsq':
            for n, k in (((-1, 0), 1), ((1, 0), 3)):
                c = (cs[0][0] + n[0], cs[0][1])
                if c in h['cells'] and c not in used and c not in keep and whole({c}): add('chair', *c, r=k); used.add(c)

# which houses open: the ones with a name, and the row round the market
for k in ('inn', 'stable', 'barracks', 'bell', 'pass', 'hall', 'cross', 'baths'): by(k)['trade'] = k
_row = sorted((h for h in HOUSES if h['kind'] == 'home'), key=lambda h: abs(abs(rad(*h['door']) - 79) - 13) + max(0, abs(h['door'][1] - 68) - 26) * 2 + (6 if min(h['w'], h['h']) < 5 else 0))
for h, k in zip(_row, ('baker', 'herbs', 'smith', 'books', 'home', 'cloth', 'shop', 'home', 'home')): h['trade'] = k

# the borders, closed for now: stakes across each street (x, y, r) on the near side
BARS = []
for r in (117, 88, 53):
    x, y = at(r, SIDE + 2.3 * 57.3 / r); BARS += [('bar', round(x) - 1 + i * 2, round(y + i * 1.1), 0) for i in (-1, 0, 1)]
for r in (117, 88, 69, 53):
    x, y = at(r, -SIDE - 3.1 * 57.3 / r); BARS += [('bar', round(x) - 1 + i * 2, round(y - i * 1.1), 0) for i in (-1, 0, 1)]

# ---- the game's data, from the same plan: what blocks, heights, houses
def merge(cells):
    """Squares as few rectangles: runs along each row, then the same run on the rows below."""
    out, runs = [], {}
    for y in range(H + 1):
        row, x = {}, -OX
        while x < W0:
            if (x, y) in cells:
                a = x
                while (x, y) in cells: x += 1
                row[a, x] = runs.get((a, x), y)
            else: x += 1
        for (a, b), y0 in runs.items():
            if (a, b) not in row: out.append([a, y0, b - a, y - y0])
        runs = row
    return out
U = lambda v: round(v * T, 1)
def data(sol):
    """godot/zones/capgate.json. sol: what CARTO.solids says of the map (walls, windows, furniture)."""
    sys.path.insert(0, os.path.dirname(__file__))
    from shapes import circles as prop
    box = lambda x, y, w, h, k: [U(x + OX), U(y), U(w), U(h), k]
    shut = {c for h in HOUSES if not h.get('trade') for c in h['cells']}
    opened = [h for h in HOUSES if h.get('trade')]
    inside = set().union(*(h['cells'] for h in opened))
    rects = [box(*q, 0) for q in merge(shut)] + [box(*q, 1) for q in merge({c for c in CELLS if G[c] in ('farst', 'far', 'crown')})]
    rects += [box(*t, 0) for t in TOWERS]
    circles = []
    for a in [v / 2 for v in range(-63, 69)]:
        x, y = at(WALL - 1, a)
        if not (64 <= y <= 70): circles.append([U(x + OX), U(y), U(1.5), 0])
    for (ax, ay), (bx, by_) in zip(FENCE, FENCE[1:]):
        n = max(1, math.ceil(math.hypot(bx - ax, by_ - ay) / .4))
        circles += [[U(ax + (bx - ax) * i / n + OX), U(ay + (by_ - ay) * i / n), U(.3), 0] for i in range(n + 1)]
    near = lambda x, y: (math.floor(x) - OX, math.floor(y)) in inside
    for x1, y1, x2, y2, k in sol['edges']:
        mx, my = (x1 + x2) / 2, (y1 + y2) / 2
        if (near(mx, my + .5) or near(mx, my - .5)) if y1 == y2 else (near(mx + .5, my) or near(mx - .5, my)):
            rects.append([U(x1 - .1), U(y1 - .1), U(x2 - x1 + .2), U(y2 - y1 + .2), 1 if k == 'low' else 0])
    for o in OBJ:
        if o['k'] == 'p' and prop(o): circles += [[U(x), U(y), U(r), k] for x, y, r, k in prop(o)]
    skip = {'pine', 'tree', 'treeA'}
    for o in sol['objects']:
        if o['what'] in skip: continue
        k = 0 if o['kind'] == 'tall' else 1
        if o.get('shape') == 'circle': circles.append([U(o['cx']), U(o['cy']), U(o['r']), k])
        elif 'w' in o: rects.append([U(o['x']), U(o['y']), U(o['w']), U(o['h']), k])
    diag = {}
    for key, v in DOC['lk'].items():
        x, y = (int(n) for n in key[1:].split(',')); x -= OX
        a, b = [(-1, -1), (1, -1), (1, 1), (-1, 1)][v['hd']]
        low = max(LV.get((x + a, y), 0), LV.get((x, y + b), 0))
        if low < LV[x, y] and (x, y) not in RAMP: diag[f'{x + OX},{y}'] = [v['hd'], low]
    heights = dict(w=W, h=H, cells=[LV[c] for c in CELLS], open=''.join('0' for c in CELLS), ramps=[[x + OX, y, *d] for (x, y), d in RAMP.items()], diag=diag)
    # where the townsfolk walk: along the ring streets, up from the gate, and through the market
    line = lambda pts: [[U(x + OX), U(y)] for x, y in pts]
    walks = [line(arc(r, 23, -24, 3)) for r in (116.2, 117.8, 87.2, 70.6, 69, 53)] + [line(q) for q in ([(12, 67), (18.5, 67.5), (19.5, 73), (45, 74.5), (48.5, 74)], [(21, 38), (48, 38)], [(23, 101), (51, 101)], [(68, 65), (83, 65.4), (84, 65)])]
    ROT = {'s': 0, 'w': 90, 'n': 180, 'e': -90}
    houses = []
    for i, h in enumerate(opened):
        doors = [(h['door'], h['side'])] + ([h['door2']] if h.get('door2') else [])
        houses.append(dict(id=h['trade'] + str(sum(q['trade'] == h['trade'] for q in opened[:i]) or ''), roof=f'res://assets/capital/gate-roof{i}.webp', x=U(h['x'] + OX), y=U(h['y']), w=U(h['w']), h=U(h['h']), margin=U(1),
                           wings=[[U(h['x'] + a + OX), U(h['y'] + b), U(w), U(d)] for a, b, w, d in h['rr']],
                           doors=[dict(x=U(c[0] + OX + .5 + IN[s][0] * -.5), y=U(c[1] + .5 + IN[s][1] * -.5), rot=ROT[s]) for c, s in doors]))
    houses.append(dict(id='gate', roof='res://assets/capital/gate-arch.webp', x=U(4 + OX), y=U(63), w=U(5), h=U(8), margin=U(1), wings=[[U(4 + OX), U(64), U(5), U(6)]], doors=[]))
    json.dump(dict(name='capgate', img='res://assets/maps/capgate.webp', w=W * T, h=H * T, walks=walks, rects=rects, circles=circles, places=[], roadEnds=[], exits=[], layout=None, heights=heights, tris=[], houses=houses,
                   lamps=[[U(o['x'] + .5), U(o['y'] + .5), o.get('off', 0)] for o in OBJ if o.get('t') == 'fireLampPost'],
                   shut=[[U(h['x'] + a + OX), U(h['y'] + b), U(w), U(d)] for h in HOUSES if not h.get('trade') for a, b, w, d in h['rr']]),
              open('godot/zones/capgate.json', 'w'))
    print('solids:', len(rects), 'rects', len(circles), 'circles; houses you can enter:', [(h['id'], round(h['x'] / T), round(h['y'] / T)) for h in houses])

def pictures():
    """The base (closed houses with their roofs on) in four parts, and each open house's roof by itself."""
    from PIL import Image
    os.makedirs('test/capital', exist_ok=True); os.makedirs('godot/assets/capital', exist_ok=True)
    opened = [h for h in HOUSES if h.get('trade')]
    tops = {(h['x'] + OX, h['y'], h['w'], h['h']) for h in opened}
    mine = lambda o: str(o.get('t', '')).startswith('roof') and (o['x'], o['y'], o.get('w'), o.get('h')) in tops
    base = dict(DOC, objects=[o for o in DOC['objects'] if not mine(o)])
    roofs = []
    for h in opened:
        o = next(o for o in DOC['objects'] if mine(o) and (o['x'], o['y']) == (h['x'] + OX, h['y']))
        w, d = h['w'] + 2, h['h'] + 2
        roofs.append(dict(app=DOC['app'], version=1, name='roof', w=w, h=d, terrain='e' * (w * d), wh='.' * (w * (d + 1)), wv='.' * ((w + 1) * d), objects=[dict(o, x=1, y=1)], order=1, light=DOC['light'], floor0='Ground', grid=True, blend=1, foam=1))
    # the walk over the gate, from tower to tower: it goes over you like a roof
    arch = dict(app=DOC['app'], version=1, name='arch', w=11, h=14, terrain=',' * 154, wh='.' * 165, wv='.' * 168, objects=[dict(id='arch', k='r', st='bridgeS', w=3.6, pts=[[5.5, 3.2], [5.5, 10.8]], sm=0)],
                order=1, light=DOC['light'], floor0='Ground', grid=True, blend=1, foam=1)
    json.dump(dict(base=base, roofs=roofs, arch=arch, px=PX), open('test/capital/job.json', 'w', encoding='utf8'), ensure_ascii=False)
    subprocess.run(['node', 'tools/carto/capital.cjs', APP] + (['roofs'] if ROOFS else []), check=True, timeout=600)
    if not ROOFS:
        im = Image.new('RGB', (W * PX, H * PX))
        for i in range(4): im.paste(Image.open(f'test/capital/base{i}.png').convert('RGB'), (i % 2 * (W // 2) * PX, i // 2 * (H // 2) * PX))
        im.save('godot/assets/maps/capgate.webp', 'WEBP', quality=82, method=4)
    for i in range(len(roofs)): Image.open(f'test/capital/roof{i}.png').save(f'godot/assets/capital/gate-roof{i}.webp', 'WEBP', quality=88, method=4)
    Image.open('test/capital/arch.png').save('godot/assets/capital/gate-arch.webp', 'WEBP', quality=88, method=4)
    print('picture', os.path.getsize('godot/assets/maps/capgate.webp') // 1024, 'KB;', len(roofs), 'roofs')

if __name__ == '__main__':
    lost = [c for c in CELLS if walk(c) and G[c] not in ('ground', 'court') and c not in SEEN and c[0] >= 0]
    print(len([h for h in HOUSES if h['kind'] != 'far']), 'houses; no door:', len([h for h in HOUSES if h['kind'] == 'shut']), '; streets nobody reaches:', len(lost))
    DOC = compose()
    print('street ends that show:', ends(DOC) or 'none')
    json.dump(DOC, open('maps/capgate.carto.json', 'w', encoding='utf8'), ensure_ascii=False)
    if APP: pictures()
    if os.path.exists('test/capital/solids.json'): data(json.load(open('test/capital/solids.json', encoding='utf8')))

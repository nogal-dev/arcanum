"""What the capital's quarters are made with (docs/capital.md): used by capital.py (the west quarter) and workshops.py.

Each quarter calls setup() with the size of its plan and where the hill's middle falls, then takes everything from here
(from quarter import *). The plan is ours, square by square: G says what each square is, LV its level, RAMP the stairs,
HOUSES the houses, OBJ the things on the Cartographer's map. From it come the map file, its pictures and the game's data.
Everything is in squares, (0, 0) the plan's corner; OX squares of country are added on the west.
"""
import json, math, os, random, subprocess, sys
sys.path.insert(0, os.path.dirname(__file__))
from shapes import circles as prop

T, PX = 48, 64
WALL, L1, L2, L3 = 130, 98, 60, 36    # the city wall, and where each terrace begins, from the hill's middle
W0 = H = OX = CX = CY = W = 0
rng = random.Random()
CELLS, G, LV, RAMP, STAIRS, HOUSES, SEEN, OBJ, BUSY, TOWERS = [], {}, {}, {}, [], [], set(), [], set(), []
def setup(w, h, ox, cx, cy, seed):
    """The plan's size, the country added on its west, the hill's middle, and the seed of its chance."""
    global W0, H, OX, CX, CY, W
    W0, H, OX, CX, CY, W = w, h, ox, cx, cy, w + ox
    rng.seed(seed); CELLS[:] = [(x, y) for y in range(H) for x in range(-OX, W0)]

rad = lambda x, y: math.hypot(x + .5 - CX, y + .5 - CY)
ang = lambda x, y: math.degrees(math.atan2(CY - (y + .5), CX - (x + .5)))
at = lambda r, a: (CX - r * math.cos(math.radians(a)), CY - r * math.sin(math.radians(a)))
def side(x, y, deg):
    """How far a square is from the line that leaves the middle at deg: south of it is positive."""
    t = math.radians(deg); dx, dy = -math.cos(t), -math.sin(t)
    return (x + .5 - CX) * dy - (y + .5 - CY) * dx
rect = lambda x, y, w, h: [(i, j) for i in range(x, x + w) for j in range(y, y + h)]
def put(kind, cells, over=('ground',)):
    for c in cells:
        if G.get(c) in over: G[c] = kind
ring = lambda r0, w, a0=-90, a1=90: [c for c in CELLS if abs(rad(*c) - r0) < w / 2 and a0 <= ang(*c) <= a1]

# ---- houses: {x, y, w, h, kind, door side, open}
def house(x, y, w, h, kind, **k):
    rr = k.pop('rr', [[0, 0, w, h]])     # its wings, when it is not a plain rectangle
    cells = {c for a, b, i, j in rr for c in rect(x + a, y + b, i, j)}
    for c in cells: G[c] = 'house'
    HOUSES.append(dict(x=x, y=y, w=w, h=h, kind=kind, rr=rr, cells=cells, **k))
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
# ---- which way each door looks: onto the widest open ground beside the house; the ones nobody opens too
OPEN = ('street', 'plaza', 'yard', 'ground', 'court', 'green', 'quay', 'bridge')
walk = lambda c: G.get(c) in OPEN + ('stair', 'view', 'gate')
def reach(start):
    """Every square you can walk to from start."""
    seen, q = {start}, [start]
    while q:
        x, y = q.pop()
        for d in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            c = (x + d[0], y + d[1])
            if c in seen or not walk(c) or (G[c] == 'court') != (G.get((x, y)) == 'court'): continue
            if LV[c] != LV[x, y] and RAMP.get(c, RAMP.get((x, y))) not in (d, (-d[0], -d[1])): continue
            seen.add(c); q.append(c)
    return seen
def edge(h, s):
    """The squares inside a house along side s, each with the one outside."""
    a, b = {'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0)}[s]
    return [(c, (c[0] + a, c[1] + b)) for c in sorted(h['cells']) if (c[0] + a, c[1] + b) not in h['cells']]
SCORE = {'plaza': 3, 'street': 2.5, 'yard': 2, 'quay': 2.2, 'court': 1, 'ground': .6}
def hang(start):
    """Give every house its door, and keep what you can reach in SEEN."""
    SEEN.update(reach(start))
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

# ---- the Cartographer's map: floors, streets as strokes that follow the curve, walls, roofs, things
_n = [0]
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

FLOOR = {'out': 'e', 'wall': 'd', 'green': 'e', 'street': 'd', 'farst': 'd', 'far': 'd', 'ground': 'd', 'crown': 'a', 'gate': 'm', 'plaza': 'n', 'yard': 'q',
         'view': 'a', 'court': 'a', 'stair': 'm', 'house': 'b'}
MAT = {'inn': 'z', 'stable': 'm', 'barracks': 'p', 'bell': 'p', 'pass': 'z', 'hall': 'p', 'cross': 'p', 'baths': 'p'}
ROOF = {'inn': 'tile', 'stable': 'thatch', 'barracks': 'slate', 'bell': 'slate', 'pass': 'tile', 'hall': 'slate', 'cross': 'slate', 'baths': 'slate'}
def corner(lk, kinds, floor, only=None, ys=(-1, 999)):
    """Round the steps of a shape: the square in each inner corner takes half of it."""
    inside = lambda c: G.get(c) in kinds
    for x, y in CELLS:
        if inside((x, y)) or not ys[0] <= y <= ys[1] or (only and G[x, y] not in only): continue
        n = [inside((x, y - 1)), inside((x + 1, y)), inside((x, y + 1)), inside((x - 1, y))]
        if sum(n) == 2 and n[0] != n[2]:
            hd = (1 if n[1] else 0) if n[0] else (2 if n[1] else 3)
            lk[f'd{x + OX},{y}'] = {'hc': floor, 'hd': hd}
def raise_houses(t, wh, wv):
    """The houses' floors, walls, windows, doors and roofs."""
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
        chim = dict(chim='yes', chx=r.choice([.5, w - 1.5]), chy=r.choice([.5, d - 1.5])) if k in ('foundry', 'glass', 'dyers') or k in ('home', 'far', 'inn', 'shut') and r.random() < .8 else {}
        if len(h['rr']) > 1: add('roofPoly', x, y, w, d, rr=h['rr'], rw=w, rh=d, rkind='gable', rmat=rm)
        elif k in ('barracks', 'valve'): add('roofKeep', x, y, w, d)
        else: add('roofHip' if min(w, d) > 6 and rm == 'slate' else 'roofGable', x, y, w, d, rmat=rm, **chim)
def cliffs(t, lk):
    """The hill: terraces of cut rock, and the stairs in them (x, y, how long, how wide, and which way is up: east unless it says 'n')."""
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
    for x, y, n, w, *up in STAIRS: add('stairsStone', x, y, w, n, r=0 if up else 1, dir='up')
    return ck
def document(name, t, lk, wh, wv, ck):
    """The Cartographer's map file of it all, the open houses furnished."""
    for h in HOUSES:
        if h.get('trade'): indoors(h)
    row = lambda q, n, m, d: ''.join(str(q.get((x - OX, y), d)) for y in range(n) for x in range(m))
    return dict(app='cartografo-de-mazmorras', version=1, name=name, w=W, h=H, terrain=row(t, H, W, 'e'), lk=lk,
                wh=row(wh, H + 1, W, '.'), wv=row(wv, H, W + 1, '.'), el=row(LV, H, W, 0), ck=row(ck, H, W, 0), fog='', objects=OBJ, order=1,
                combat={'on': False, 'round': 1, 'turn': None}, light={'dark': False, 'auto': True}, floor0='Ground', grid=True, amb={}, blend=1, foam=1, createdAt=0, updatedAt=0)

def borrow(name, mx, my, inside):
    """What the next quarter's map shows on its side of the avenue they share, moved (mx, my) to where it falls on this one, so
    both show the same houses. inside(x, y): how far a square is on its side, over 0 being there."""
    path = f'maps/{name}.carto.json'
    if not os.path.exists(path): return {}, ({}, {}), [], []
    doc = json.load(open(path, encoding='utf8')); w, h = doc['w'], doc['h']; mx, my = mx + OX, my
    here = lambda x, y, d=0: inside(x - OX, y) > d
    cells, walls = {}, ({}, {})
    for y in range(h):
        for x in range(w):
            c = (x + mx - OX, y + my)
            if c in G and here(x + mx, y + my): cells[c] = [doc[k][y * w + x] for k in ('terrain', 'el', 'ck')] + [doc['lk'].get(f'd{x},{y}')]
    for k, n, q in (('wh', w, walls[0]), ('wv', w + 1, walls[1])):
        for i, v in enumerate(doc[k]):
            x, y = i % n + mx, i // n + my
            if v != '.' and here(x - (0 if k == 'wh' else .5), y - (.5 if k == 'wh' else 0), 3.9) and (x - OX, y) in G: q[x - OX, y] = v
    roads, things = [], []
    for o in doc['objects']:
        if o['id'].startswith('w'): continue              # (what it borrowed itself)
        if o['k'] == 'r':                                 # (points far off the map would be drawn on its edge)
            pts = [[a + mx, b + my] for a, b in o['pts'] if -6 < a + mx < W + 6 and -6 < b + my < H + 6]
            if len(pts) == 2 and math.hypot(pts[0][0] - OX - CX, pts[0][1] - CY) < L3:
                (a, b), (c, d) = pts; u = L3 / math.hypot(c - OX - CX, d - CY); pts[0] = [OX + CX + (c - OX - CX) * u, CY + (d - CY) * u]
            if len(pts) > 1 and o['st'] not in ('palisadeL', 'river', 'paved'): roads.append(dict(o, id='w' + o['id'], pts=pts))
        elif o['t'] != 'barricade':
            a, b = o.get('w') or 1, o.get('h') or 1
            if here(o['x'] + mx + a / 2 - .5, o['y'] + my + b / 2 - .5, 4.4 if o['t'].startswith('roof') else 0) and -a < o['x'] + mx < W and -b < o['y'] + my < H: things.append(dict(o, id='w' + o['id'], x=o['x'] + mx, y=o['y'] + my))
    return cells, walls, roads, things
def lend(cells, walls, t, lk, wh, wv, ck):
    """Lay borrowed squares and walls on this map."""
    for c, (f, el, k, d) in cells.items():
        t[c], LV[c], ck[c] = f, int(el), int(k)
        lk.pop(f'd{c[0] + OX},{c[1]}', 0)
        if d: lk[f'd{c[0] + OX},{c[1]}'] = d
    wh.update(walls[0]); wv.update(walls[1])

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
    for t, dx, dy, *k in h.get('things', ()):             # a house that says itself where each thing goes
        k = k[0] if k else {}; o = add(t, h['x'] + dx, h['y'] + dy, k.get('w'), k.get('h'), k.get('r', 0), **{a: b for a, b in k.items() if a not in 'whr'})
    if h.get('things'): return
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
box = lambda x, y, w, h, k: [U(x + OX), U(y), U(w), U(h), k]
line = lambda pts: [[U(x + OX), U(y)] for x, y in pts]
def solids(sol, inside, rects, circles):
    """What blocks by the Cartographer's word (sol: what CARTO.solids says of the map): the walls of the houses you can enter
    (inside: their squares), and the things that stand about."""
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
def heights(doc):
    """The zone's levels, stairs and the corners of its terraces cut across."""
    diag = {}
    for key, v in doc['lk'].items():
        x, y = (int(n) for n in key[1:].split(',')); x -= OX
        a, b = [(-1, -1), (1, -1), (1, 1), (-1, 1)][v['hd']]
        low = max(LV.get((x + a, y), 0), LV.get((x, y + b), 0))
        if low < LV[x, y] and (x, y) not in RAMP: diag[f'{x + OX},{y}'] = [v['hd'], low]
    return dict(w=W, h=H, cells=[LV[c] for c in CELLS], open=''.join('0' for c in CELLS), ramps=[[x + OX, y, *d] for (x, y), d in RAMP.items()], diag=diag)
def town_houses(opened, prefix):
    """The houses you can enter, for the game: roof, wings and doors."""
    ROT = {'s': 0, 'w': 90, 'n': 180, 'e': -90}
    houses = []
    for i, h in enumerate(opened):
        doors = [(h['door'], h['side'])] + ([h['door2']] if h.get('door2') else [])
        houses.append(dict(id=h['trade'] + str(sum(q['trade'] == h['trade'] for q in opened[:i]) or ''), roof=f'res://assets/capital/{prefix}-roof{i}.webp', x=U(h['x'] + OX), y=U(h['y']), w=U(h['w']), h=U(h['h']), margin=U(1),
                           wings=[[U(h['x'] + a + OX), U(h['y'] + b), U(w), U(d)] for a, b, w, d in h['rr']],
                           doors=[dict(x=U(c[0] + OX + .5 + IN[s][0] * -.5), y=U(c[1] + .5 + IN[s][1] * -.5), rot=ROT[s]) for c, s in doors]))
    return houses

def write_zone(name, doc, rects, circles, walks, houses, **more):
    """godot/zones/<name>.json"""
    json.dump(dict(name=name, img=f'res://assets/maps/{name}.webp', w=W * T, h=H * T, walks=walks, rects=rects, circles=circles, places=[], roadEnds=[], exits=[], layout=None, heights=heights(doc), tris=more.pop('tris', []), houses=houses,
                   lamps=[[U(o['x'] + .5), U(o['y'] + .5), o.get('off', 0)] for o in OBJ if o.get('t') == 'fireLampPost'],
                   shut=[[U(h['x'] + a + OX), U(h['y'] + b), U(w), U(d)] for h in HOUSES if not h.get('trade') for a, b, w, d in h['rr']], **more),
              open(f'godot/zones/{name}.json', 'w'))
    print('solids:', len(rects), 'rects', len(circles), 'circles; houses you can enter:', [(h['id'], round(h['x'] / T), round(h['y'] / T)) for h in houses])

def open_houses():
    """The houses you can enter, in the order of their roofs' pictures; a house opened later (late) goes last, so the others keep theirs."""
    return sorted((h for h in HOUSES if h.get('trade')), key=lambda h: h.get('late', 0))
def patch(name, prefix):
    """Only the houses opened later, laid on the picture there was: their floor and walls out of the new one, and their roofs. The rest
    of the quarter stays as it is until it is all drawn again."""
    from PIL import Image
    Image.MAX_IMAGE_PIXELS = None
    DIR = f'test/capital/{name}'; path = f'godot/assets/maps/{name}.webp'; im = Image.open(path).convert('RGB'); new = Image.new('RGB', im.size)
    for i in range(4): new.paste(Image.open(f'{DIR}/base{i}.png').convert('RGB'), (i % 2 * (W // 2) * PX, i // 2 * (H // 2) * PX))
    for i, h in enumerate(open_houses()):
        if not h.get('late'): continue
        m = .16; b = [round(v * PX) for v in (h['x'] + OX - m, h['y'] - m, h['x'] + OX + h['w'] + m, h['y'] + h['h'] + m)]
        im.paste(new.crop(b), b[:2]); Image.open(f'{DIR}/roof{i}.png').save(f'godot/assets/capital/{prefix}-roof{i}.webp', 'WEBP', quality=88, method=4); print('patched', h['trade'], b)
    im.save(path, 'WEBP', quality=88, method=4)

def pictures(doc, name, prefix, app, only_roofs=False, arch=None, more={}, save=True):
    """The base (closed houses with their roofs on) in four parts, and each open house's roof by itself."""
    from PIL import Image
    DIR = f'test/capital/{name}'; os.makedirs(DIR, exist_ok=True); os.makedirs('godot/assets/capital', exist_ok=True)
    opened = open_houses()
    tops = {(h['x'] + OX, h['y'], h['w'], h['h']) for h in opened}
    mine = lambda o: str(o.get('t', '')).startswith('roof') and (o['x'], o['y'], o.get('w'), o.get('h')) in tops
    base = dict(doc, objects=[o for o in doc['objects'] if not mine(o)])
    roofs = []
    for h in opened:
        o = next(o for o in doc['objects'] if mine(o) and (o['x'], o['y']) == (h['x'] + OX, h['y']))
        w, d = h['w'] + 2, h['h'] + 2
        roofs.append(dict(app=doc['app'], version=1, name='roof', w=w, h=d, terrain='e' * (w * d), wh='.' * (w * (d + 1)), wv='.' * ((w + 1) * d), objects=[dict(o, x=1, y=1)], order=1, light=doc['light'], floor0='Ground', grid=True, blend=1, foam=1))
    json.dump(dict(base=base, roofs=roofs, arch=arch, px=PX, **more), open(f'{DIR}/job.json', 'w', encoding='utf8'), ensure_ascii=False)
    subprocess.run(['node', 'tools/carto/capital.cjs', app, DIR] + (['roofs'] if only_roofs else []), check=True, timeout=600)
    if not save: return
    if not only_roofs:
        im = Image.new('RGB', (W * PX, H * PX))
        for i in range(4): im.paste(Image.open(f'{DIR}/base{i}.png').convert('RGB'), (i % 2 * (W // 2) * PX, i // 2 * (H // 2) * PX))
        im.save(f'godot/assets/maps/{name}.webp', 'WEBP', quality=82, method=4)
    for i in range(len(roofs)): Image.open(f'{DIR}/roof{i}.png').save(f'godot/assets/capital/{prefix}-roof{i}.webp', 'WEBP', quality=88, method=4)
    if arch: Image.open(f'{DIR}/arch.png').save(f'godot/assets/capital/{prefix}-arch.webp', 'WEBP', quality=88, method=4)
    print('picture', os.path.getsize(f'godot/assets/maps/{name}.webp') // 1024, 'KB;', len(roofs), 'roofs')


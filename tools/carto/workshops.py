"""The capital's second quarter (docs/capital-talleres.md): the workshops, south of the west gate's avenue.

Usage: python3 tools/carto/workshops.py                       → maps/workshops.carto.json, godot/zones/workshops.json
       python3 tools/carto/workshops.py <cartografo.html>     → and its pictures too; 'roofs' after it: only the roofs

What every quarter shares is in quarter.py. This one keeps the hill's middle north and east of its plan: angles are in
degrees south of due west (29, the avenue it shares with the west quarter; 90, the south avenue). A canal comes down the
hill at 60 in three falls, to a dock, and leaves for the port along the wall; another, high, turns off along the middle
terrace. Whatever lies north of the avenue is the west quarter's own, taken from its map, so both show the same houses.
"""
import json, math, os, sys
import quarter
quarter.setup(128, 128, 0, 118, -11, 34)
from quarter import *

APP = sys.argv[1] if len(sys.argv) > 1 else None
ROOFS = 'roofs' in sys.argv
PATCH = 'patch' in sys.argv           # only what was opened later, over the picture there is (quarter.patch)
A0, A1, CAN = 29, 90, 60              # the two avenues and the canal
WIDE, HIGH_W = 5.2, 3.8               # the canals, down the hill and along the terrace
LOW_R, HIGH_R, LANE = 111.5, 79.5, 106.8
P = lambda r, a, d=0: (CX - r * math.cos(math.radians(a)) + d * math.sin(math.radians(a)), CY + r * math.sin(math.radians(a)) + d * math.cos(math.radians(a)))    # d: aside, toward greater angles
sang = lambda x, y: -ang(x, y)
aside = lambda x, y, a: side(x, y, -a)       # south and east of the line at a: positive
arcs = lambda r, a0, a1, step=2.0: [P(r, a0 + (a1 - a0) * i / max(2, int(abs(a1 - a0) / step))) for i in range(max(2, int(abs(a1 - a0) / step)) + 1)]
DOCK, DOCK_R, QUAY = P(LOW_R, CAN), 6.8, 3.6      # a round basin where the canal meets the low one, both through its middle (owner, 23 December)
by_dock = lambda f, r: (DOCK[0] - r * math.cos(math.radians(CAN + f)), DOCK[1] + r * math.sin(math.radians(CAN + f)))      # round it: f 0 is away from the hill, 90 down the low canal, 180 the canal that comes
BENCHES = [(by_dock(f, 9.45), f) for f in (-32, -12, 18, -100, -128, -154)]      # (none before a door)
POSTS = [by_dock(f, 9.7) for f in (-22, 46, -114, -141)] + [by_dock(f, 10.5) for f in (-46, -75)]      # its lamps, between the benches and where the street comes in
CRANE = by_dock(132, 7.9)

# ---- the ground
for c in CELLS:
    r, w = rad(*c), aside(*c, A0)
    LV[c] = 0 if r > L1 else 1 if r > L2 else 2 if r > L3 else 3
    if abs(aside(*c, CAN)) < 3.2 and r < 104:       # each fall runs straight across the water
        LV[c] = sum(c[1] < round(CY + L * math.sin(math.radians(CAN))) for L in (L1, L2, L3))
    e = c[0] + .5 - CX
    G[c] = 'out' if r > WALL else 'wall' if r > WALL - 2 else 'far' if w < -2.4 else 'farst' if w < 2.4 else 'garden' if e > 2.8 else 'crown' if r <= L3 else 'street' if abs(e) <= 2.8 else 'ground'

def put(kind, cells, over=('ground',)):
    for c in cells:
        if G.get(c) in over: G[c] = kind
ring = lambda r0, w, a0=A0, a1=100: [c for c in CELLS if abs(rad(*c) - r0) < w / 2 and a0 <= sang(*c) <= a1]
strip = lambda a, d, w, r0, r1: [c for c in CELLS if abs(aside(*c, a) - d) < w / 2 and r0 < rad(*c) < r1]
near = lambda p, r: [c for c in CELLS if math.hypot(c[0] + .5 - p[0], c[1] + .5 - p[1]) < r]
put('water', strip(CAN, 0, WIDE, 30, 112), ('ground', 'crown')); put('water', ring(LOW_R, WIDE, CAN), ('ground', 'street', 'garden'))
put('water', near(DOCK, DOCK_R), ('ground',)); put('water', ring(HIGH_R, HIGH_W, CAN), ('ground', 'street', 'garden'))
RINGS = ((117, 4.4), (88, 4), (69, 3.4), (53, 3.4))
for r, w in RINGS: put('street', ring(r, w)); put('gstreet', ring(r, w), ('garden',))
put('street', ring(LANE, 2.4, 65)); put('gstreet', ring(LANE, 2.4), ('garden',))
put('quay', strip(CAN, -4, 2.8, 37, 104)); put('quay', strip(CAN, 4, 2.8, 37, 102)); put('quay', near(DOCK, DOCK_R + QUAY))
put('plaza', [c for c in CELLS if 86 < rad(*c) < 97 and 43 < sang(*c) < 57])
ALLEYS = [(18, 50, 40, 2), (40, 30, 45, 2), (28, 63, 28, 2), (83, 69, 2, 22), (92, 53, 2, 50), (105, 40, 2, 36)]    # x, y, w, h
for q in ALLEYS: put('street', rect(*q))
# bridges: where they cross, how long, how wide, and which way they run
BRIDGES = [(P(r, CAN), P(r, CAN, -4.1), P(r, CAN, 4.1), w) for r, w in ((88, 4), (69, 3.4), (53, 3.4))]
def over_ring(x, r, w, half): y = CY + math.sqrt(r * r - (x - CX) ** 2); return ((x, y), (x, y - half), (x, y + half), w)
BRIDGES += [(P(104.4, CAN), P(104.4, CAN, -3.8), P(104.4, CAN, 3.8), 1.8), (P(LOW_R, 64.6), P(LOW_R - 3.8, 64.6), P(LOW_R + 3.8, 64.6), 1.8)]      # one over each mouth of the basin, to walk all round it
BRIDGES += [over_ring(x, HIGH_R, w, 3) for x, w in ((93, 2.4), (106, 2.4), (CX, 5.6))] + [over_ring(x, LOW_R, w, 3.7) for x, w in ((93, 2.4), (CX, 5.6))]
def on_bridge(x, y, grow=0.0):
    for _, a, b, w in BRIDGES:
        dx, dy = b[0] - a[0], b[1] - a[1]; L = math.hypot(dx, dy); u = ((x - a[0]) * dx + (y - a[1]) * dy) / L; v = ((x - a[0]) * -dy + (y - a[1]) * dx) / L
        if -.2 <= u <= L + .2 and abs(v) < w / 2 + grow: return True
    return False
put('bridge', [c for c in CELLS if on_bridge(c[0] + .5, c[1] + .5)], ('water',))

# ---- stairs up the hill: x, y, how long, how wide, and 'n' if up is north (east otherwise)
def climb(x, L, w): return (x, round(CY + math.sqrt(L * L - (x + w / 2 - CX) ** 2)) - 1, 4 if w > 3 else 3, w, 'n')
def climb_e(y, L, w): return (round(CX - math.sqrt(L * L - (y + w / 2 - CY) ** 2)) - 2, y, 3, w)
STAIRS += [climb(115, L1, 6), climb(115, L2, 6), climb(92, L1, 2), climb(83, L1, 2), climb(105, L2, 2), climb_e(50, L1, 2), climb_e(63, L1, 2), climb_e(30, L2, 2)]
for L, d in ((L1, 5), (L2, -5)):            # and one on the bank of each fall that has no wheel
    x, y = P(L, CAN, d); STAIRS.append((round(x) - 1, round(y) - 1, 3, 3, 'n'))
for x, y, n, w, *up in STAIRS:
    cs = rect(x, y, w, n) if up else rect(x, y, n, w)
    last = (lambda i, j: j == y) if up else (lambda i, j: i == x + n - 1)
    ends_ = ([(x + k, y + n) for k in range(w)], [(x + k, y - 1) for k in range(w)]) if up else ([(x - 1, y + k) for k in range(w)], [(x + n, y + k) for k in range(w)])
    lo = min(LV[c] for c in ends_[0]); hi = lo + 1
    for c in cs: G[c] = 'stair'; RAMP[c] = (0, -1) if up else (1, 0); LV[c] = hi if last(*c) else lo
    for c in ends_[0]: LV[c] = lo; G[c] = G[c] if G[c] != 'ground' else 'street'
    for c in ends_[1]: LV[c] = hi; G[c] = G[c] if G[c] != 'ground' else 'street'

# ---- the workshops, each in its place; then the houses in rows, wall to wall
big = {}
def shop(kind, x, y, w, h, side, **k): house(x, y, w, h, kind, side=side, **k); big[kind] = HOUSES[-1]
FURN = lambda *q: list(q)
shop('foundry', 31, 54, 13, 9, 's')            # (its inside is a map of its own: halls.py)
shop('glass', 55, 36, 10, 8, 'e', door=(64, 39))
shop('wire', 95, 88, 20, 4, 's', things=FURN(('mineWheel', 0, 1), ('mineWheel', 18, 1), ('ingots', 0, 0), ('ingots', 1, 0), ('smithBench', 4, 0), ('smithBench', 12, 0), ('grindstoneWheel', 8, 0), ('crate', 16, 0), ('barrel', 19, 0), ('forge', 9, 0)))
shop('rueda', 62, 46, 12, 8, 's', door=(68, 53), things=FURN(('mineWheel', 5, 3), ('innCounter', 1, 1, {'w': 3}), ('pigeonholes', 0, 0), ('desk', 2, 0), ('carpenterBench', 8, 0), ('smithBench', 10, 0), ('shelf', 5, 0, {'w': 2}), ('hatchCellar', 0, 6), ('carpenterBench', 11, 3, {'r': 1}), ('weaponRack', 11, 5, {'r': 1}), ('coal', 11, 7), ('chest', 0, 3), ('roundTableStools', 2, 5), ('bookPile', 0, 4)))
shop('dyers', 95, 58, 8, 4, 'n', things=FURN(('washtub', 0, 1, {'r': 0}), ('washtub', 2, 1, {'r': 0}), ('washtub', 4, 1, {'r': 0}), ('fabricBolts', 7, 1), ('fabricBolts', 7, 2), ('shelf', 5, 3, {'w': 2, 'r': 2}), ('fireplace', 0, 3, {'r': 2})))
shop('mill', 90, 43, 6, 6, 's')
for x, y in rect(90, 43, 6, 6): LV[x, y] = 1
for x, y in ((86, 85), (47, 33), (101, 32)): house(x, y, 4, 4, 'valve')      # the key houses: each shuts the water of its terrace
shop('proof', 104, 79, 11, 6, 'e', door=(114, 81))      # (over the yard where it used to shoot at targets: the rams want a roof)
put('plaza', [c for c in rect(61, 54, 14, 6) if rad(*c) > 71 and rad(*c) < 88]); put('yard', rect(48, 69, 11, 9)); put('yard', rect(103, 79, 8, 6)); put('yard', rect(45, 64, 4, 5))

def fits(x, y, w, h, over):
    cs = rect(x, y, w, h)
    return all(G.get(c) == over for c in cs) and len({LV[c] for c in cs}) == 1
quarter.fits = fits
def fill_south(rout, rin, least, over='ground', kind='home'):
    """fill(), for where the rings run east and west: a row of houses side by side."""
    x = 0
    while x < W0:
        done = False
        for w in range(rng.randint(5, 8), 3, -1):
            m = x + w / 2 - CX
            if rout ** 2 <= m * m or rin ** 2 <= m * m: break
            y0, y1 = math.ceil(CY + math.sqrt(rin ** 2 - m * m)), math.floor(CY + math.sqrt(rout ** 2 - m * m)); y0 = max(y0, y1 - 10)
            for a, b in [q for s in range(5) for q in ((y0 + s, y1), (y0, y1 - s), (y0 + s, y1 - 1), (y0 + s, y1 - 2))]:
                if b - a >= least and fits(x, a, w, b - a, over): house(x, a, w, b - a, kind); done = True; break
            if done: x += w + (rng.random() < .18) * 2; break
        if not done: x += 1
RIM = [c for c in near(DOCK, DOCK_R + QUAY + .8) if G[c] == 'ground']      # no house on the basin's kerb
for c in RIM: G[c] = 'rim'
ROWS = [(127.5, 119.6, 4), (114.4, 107.6, 4), (114.4, 99.3, 4), (105, 99.3, 4), (97, 90.4, 4), (85.6, 81.9, 3), (76.8, 71, 4), (85.6, 71, 4), (67, 61, 4), (59.5, 55, 3), (51, 44, 4), (45, 37.5, 4)]
WALLED = [c for c in CELLS if G[c] == 'ground' and aside(*c, A0) < 5.2]       # the fire wall, along the avenue
for c in WALLED: G[c] = 'firewall'
south = [c for c in CELLS if G[c] == 'ground' and sang(*c) > 56]
for c in south: G[c] = 'later'
for q in ROWS: fill(*q)
west = [c for c in CELLS if G[c] == 'ground']
for c in west: G[c] = 'later'
for c in south: G[c] = 'ground'
for q in ROWS: fill_south(*q)
for c in west: G[c] = 'ground'
for w, h in ((7, 6), (6, 7), (6, 5), (5, 6), (5, 5), (4, 5), (5, 4), (4, 4)):     # and small ones where the rows left a gap
    for x, y in CELLS:
        if x + w <= W0 and y + h <= H and fits(x, y, w, h, 'ground') and any(G.get(c) in ('street', 'house', 'yard', 'plaza', 'quay', 'rim') for c in rect(x - 1, y - 1, w + 2, h + 2)): house(x, y, w, h, 'home')
for c in RIM: G[c] = 'ground'
# a yard before the glassworks' gate, open to the street: the row had shut it in with a house
for h in [h for h in HOUSES if (66, 41) in h['cells']]:
    HOUSES.remove(h)
    for c in h['cells']: G[c] = 'ground'
put('yard', rect(65, 36, 4, 8))
hang((45, 38))
for c in CELLS:                       # a scrap of quay nobody can reach
    if G[c] == 'quay' and c not in SEEN: G[c] = 'ground'

# ---- which houses open, besides the workshops: the nearest of a fair size to each of these spots
quarter.TRADE.update({
    'potter': [('carpenterBench', 2, 1), ('shelf', 2, 1), ('amphorae', 1, 1), ('vessel', 1, 1), ('vessel', 1, 1), ('barrel', 1, 1), ('tround', 1, 1, 'mid')],
    'joiner': [('carpenterBench', 2, 1), ('plankStack', 2, 1), ('sawhorse', 2, 1), ('woodpile', 1, 1), ('shelf', 2, 1), ('chair', 1, 1), ('woodShavings', 1, 1)],
    'tanner': [('cobblerBench', 1, 1), ('leatherPile', 1, 1), ('leatherPile', 1, 1), ('shoeDisplay', 1, 1), ('shelf', 2, 1), ('quenchTub', 1, 1)],
    'canteen': [('bar', 4, 1), ('stove', 2, 1), ('barrel', 1, 1), ('sacks', 1, 1), ('kegRack', 2, 1), ('tableBenches', 2, 2, 'mid'), ('tableBenches', 2, 2, 'mid'), ('coatRack', 1, 1)],
    'weaver': [('loom', 2, 2), ('spinningWheel', 1, 1), ('fabricBolts', 1, 1), ('fabricBolts', 1, 1), ('shelf', 2, 1), ('fleece', 1, 1)],
    'tools': [('innCounter', 2, 1), ('smithBench', 2, 1), ('shelf', 2, 1), ('shelf', 2, 1), ('grindstoneWheel', 1, 1), ('ingots', 1, 1), ('crate', 1, 1)],
    'cutler': [('forge', 2, 2), ('anvil', 1, 1), ('grindstoneWheel', 1, 1), ('quenchTub', 1, 1), ('weaponRack', 2, 1), ('smithBench', 2, 1)],
})
for kind, x, y in (('potter', 45, 74), ('cutler', 24, 66), ('canteen', 80, 64), ('weaver', 90, 57), ('joiner', 100, 81), ('tools', 74, 36), ('tanner', 97, 68), ('home', 104, 24), ('home', 88, 100), ('home', 42, 44)):
    h = min((h for h in HOUSES if h['kind'] == 'home' and not h.get('trade') and min(h['w'], h['h']) >= 5 and h['w'] * h['h'] >= (36 if kind == 'canteen' else 25)), key=lambda h: math.hypot(h['x'] + h['w'] / 2 - x, h['y'] + h['h'] / 2 - y))
    h['trade'] = kind
for h in HOUSES:
    if h.get('things') is not None: h['trade'] = h['kind']
# opened for the quarter's quest (v0.111, docs/capital-silencio.md): the key houses, their wheel laid by Godot in the middle, and the mill
KEYS = {(86, 85): ('keylow', [('barrel', 0, 0), ('vessel', 3, 0)]), (47, 33): ('keymid', [('vessel', 0, 0), ('barrel', 3, 3)]), (101, 32): ('keytop', [('barrel', 3, 0), ('vessel', 0, 3)])}
for h in HOUSES:
    if h['kind'] == 'valve': h['trade'], h['things'] = KEYS[h['x'], h['y']]; h['late'] = 1 + list(KEYS).index((h['x'], h['y']))
    if h['kind'] == 'mill': h['trade'], h['late'] = 'mill', 9; h['things'] = [('millstone', 0, 0), ('mineWheel', 0, 3), ('flourBin', 2, 0), ('sacks', 3, 0), ('sacks', 4, 0), ('desk', 4, 4), ('chair', 4, 3), ('hatchCellar', 3, 2)]

# ---- the Cartographer's map
FLOOR.update({'water': 'd', 'quay': 'a', 'bridge': 'a', 'garden': 'e', 'gstreet': 'd', 'firewall': 'd'})
MAT.update({k: 'p' for k in ('foundry', 'glass', 'wire', 'rueda', 'dyers', 'mill', 'valve', 'proof')})
ROOF.update({'foundry': 'slate', 'glass': 'slate', 'wire': 'slate', 'rueda': 'tile', 'dyers': 'shingle', 'mill': 'shingle', 'valve': 'keep', 'proof': 'slate'})
FIRE = [r for r in range(36, 129)]    # the fire wall: along the avenue, open where a street goes through
def gaps(r): return any(abs(r - q) < w / 2 + 1.1 for q, w in RINGS)
def fire_runs():
    out, run = [], []
    for r in FIRE + [999]:
        if r == 999 or gaps(r):
            if len(run) > 1: out.append((run[0], run[-1]))
            run = []
        else: run.append(r)
    return out
def compose():
    cells, walls, roads, things = borrow('capgate', -30, -78, lambda x, y: -aside(x, y, A0) + 2.4)      # the west quarter, north of the avenue
    t = {c: 'a' if rad(*c) < L3 else FLOOR[G[c]] for c in CELLS}
    lk, wh, wv = {}, {}, {}
    corner(lk, ('plaza',), 'n', ('ground', 'street')); corner(lk, ('garden',), 'e')
    for c in CELLS:                      # yards of beaten earth and cinders, little grass
        x, y = c; v = math.sin(x * .5 + 1) + math.sin(y * .43 + x * .22) + rng.random() * .7
        if G[c] == 'ground': t[c] = 'q' if v > 1.0 else 'e' if v < -1.05 else 'd'
    for c in CELLS:                      # the paving runs on under the street's edge
        if G[c] in ('street', 'stair') and any(G.get((c[0] + a, c[1] + b)) == 'plaza' for a in (-1, 0, 1) for b in (-1, 0, 1)): t[c] = 'n'
    OBJ.extend(roads)
    # streets: the ring ones, the lanes, the avenue
    hoop = lambda r: [(DOCK[0] + r * math.cos(i / 40 * math.tau), DOCK[1] + r * math.sin(i / 40 * math.tau)) for i in range(41)]
    stroke('paved', 1, hoop(DOCK_R + QUAY - .1), sm=1)      # the basin's outer kerb: under the streets, so they open onto it
    for r, w in RINGS[1:]: stroke('cobble', w, arcs(r, 27, 101), sm=1)
    stroke('cobble', 3, arcs(LANE, 64, 101), sm=1)
    for x, y, w, h in ALLEYS: stroke('cobble', min(w, h), [(x + 1, y + 1), (x + w - 1, y + 1)] if w > h else [(x + 1, y + 1), (x + 1, y + h - 1)])
    stroke('cobble', 5.6, [(CX, CY + 36), (CX, CY + 126)])
    # the canals' banks: the quays and a kerb of stone (the water itself is wet()'s)
    stroke('cobble', 4.4, arcs(117, 27, 101), sm=1); stroke('cobble', WIDE + 5.8, [P(36, CAN), P(106, CAN)], sm=0)
    stroke('cobble', QUAY - .3, hoop(DOCK_R + QUAY / 2 - .3), sm=1); stroke('paved', 1.7, hoop(DOCK_R), sm=1); stroke('paved', WIDE + 1.4, [P(36, CAN), P(106, CAN)], sm=0)
    stroke('paved', HIGH_W + 1.4, arcs(HIGH_R, CAN, 101), sm=1); stroke('paved', WIDE + 1.4, arcs(LOW_R, 61.5, 101), sm=1)
    # walls: the city's, the crown's, the fire wall
    stroke('bridgeS', 3, arcs(WALL - 1, 31.5, 97, 1), nsh=0)
    for a in (38, 45, 52, 59, 66, 73, 80, 86.5):
        x, y = P(WALL, a); x, y = round(x) - 2, round(y) - 2; add('roofKeep', x, y, 4, 4); TOWERS.append((x, y, 4, 4)); BUSY.update(rect(x - 1, y - 1, 6, 6))
    stroke('bridgeS', 2.4, arcs(L3, A0, 101, 1))
    for a, b in fire_runs(): stroke('bridgeS', 1.7, [P(a, A0, 4), P(b, A0, 4)], sm=0)
    for m, a, b, w in BRIDGES: stroke('bridgeS', w, [a, b], sm=0)
    OBJ.extend(things)
    raise_houses(t, wh, wv)
    ck = cliffs(t, lk)
    lend(cells, walls, t, lk, wh, wv, ck)
    outdoors()
    return document('Capital: the workshops', t, lk, wh, wv, ck)

def outdoors():
    """What stands outdoors: work half done, carts, lamps, a few trees."""
    for h in HOUSES:                                 # nothing in front of a door
        if h.get('door'):
            (x, y), s = h['door'], h['side']; dx, dy = {'n': (0, -1), 's': (0, 1), 'w': (-1, 0), 'e': (1, 0)}[s]
            BUSY.update((x + dx * i + dy * j, y + dy * i + dx * j) for i in (1, 2) for j in (-1, 0, 1))
    dx, dy = round(DOCK[0]), round(DOCK[1])
    for (x, y), _ in BENCHES + [(CRANE, 0)]: BUSY.update(rect(round(x) - 1, round(y) - 1, 2, 2))      # (the benches and the crane are laid in Godot: they stand at any angle, and it turns)
    BUSY.update(c for q in ((49, 70, 3, 3), (53, 70, 3, 3), (51, 74, 3, 3), (55, 74, 1, 2), (49, 76, 1, 1), (49, 74, 1, 1), (48, 74, 1, 1)) for c in rect(*q))      # the kilns' yard stays clear: Godot lays the three kilns (tools/carto/kilns.py)
    spots = [  # t, x, y, w, h, r
        # the foundry's gate: a bell on show (Godot draws the gate)
        ('churchBell', 34, 63, 1, 1, 0),
        # the kilns' yard
        ('amphorae', 57, 73, 1, 1, 0), ('amphorae', 58, 73, 1, 1, 1), ('vessel', 52, 77, 1, 1, 0), ('coal', 48, 75, 1, 1, 0),
        # the square: ore for sale, a finished anvil on show, carts
        ('greatAnvil', 58, 65, 3, 3, 0), ('dwOreStall', 51, 56, 3, 2, 0), ('trDwWagon', 54, 59, 2, 3, 0), ('plankStack', 62, 60, 2, 1, 0), ('gardenBench', 57, 61, 2, 1, 0), ('gardenBench', 62, 66, 2, 1, 0), ('dwOreCart', 50, 58, 1, 1, 0),
        # the dock
        ('ptRopeCoil', dx + 10, dy - 5, 1, 1, 0), ('crate', dx + 10, dy - 4, 1, 1, 0), ('crate', dx + 10, dy - 3, 1, 1, 0), ('sacks', dx + 10, dy - 2, 1, 1, 0),
        # the dyers' cloth by the high canal
        ('clothesline', 99, 63, 3, 1, 0), ('clothesline', 88, 60, 3, 1, 0), ('washtub', 103, 59, 1, 2, 0)]
    for t, x, y, w, h, r in spots:
        if all(c not in BUSY and G.get(c) in OPEN for c in rect(x, y, w, h)): add(t, x, y, w if t == 'clothesline' else None, r=r); BUSY.update(rect(x, y, w, h))
        else: print('no room for', t, x, y, [G.get(c) for c in rect(x, y, w, h)][:4])
    for r, w in list(RINGS) + [(LANE, 2.4)]:        # the gardens are closed yet
        x, y = CX + 4, CY + math.sqrt(r * r - 16); n = round(w / 2 + .4)
        for i in range(n): add('barricade', x, round(y - n + i * 2), r=1)
    for i in range(14, 118):                        # and hedged, open at each street and canal
        y = i + .3; r = math.hypot(CX + 3.4 - CX, y - CY)
        if min(abs(r - q) - w / 2 for q, w in list(RINGS) + [(LANE, 2.4), (HIGH_R, HIGH_W), (LOW_R, WIDE)]) > .7 and r < 127 and r > L3 + 1.5: add('bush', CX + 2.9, y - .5, r=i % 4)
    for c in CELLS:
        x, y = c
        if G[c] == 'garden' and x > CX + 4 and rng.random() < .07 and free(x, y, 2, 2, ('garden',)): add(rng.choice(['tree', 'treeA', 'tree', 'flowers']), x, y); BUSY.update(rect(x, y, 2, 2))
        if G[c] == 'out' and rng.random() < .025 and free(x, y, 3, 3, ('out',)) and rad(x + 1, y + 1) > WALL + 3: add(rng.choice(['tree', 'treeA', 'tree', 'pine']), x, y, 3); BUSY.update(rect(x, y, 3, 3))
    for x, y in POSTS: add('fireLampPost', x - .5, y - .5, r=1); BUSY.update(rect(round(x) - 1, round(y) - 1, 2, 2))
    for r, half in ((117, 2.7), (88, 2.5), (69, 2.2), (53, 2.2), (LANE, -1.8)):
        for k, a in enumerate(range(32, 90, max(5, round(700 / r)))):
            x, y = P(r + half * (1 if k % 2 or half < 0 else -1), a); x, y = math.floor(x), math.floor(y)
            if G.get((x, y)) in ('ground', 'street', 'plaza', 'quay') and (x, y) not in BUSY and math.hypot(x - DOCK[0], y - DOCK[1]) > DOCK_R + QUAY + .8: add('fireLampPost', x, y, r=1); BUSY.add((x, y))
    work = ['crate', 'barrel', 'coal', 'plankStack', 'sacks', 'woodpile', 'dwOreHeap', 'amphorae', 'barrel', 'crate', 'wheelbarrow', 'dwOreCart']
    for h in HOUSES:                                 # each workshop's things, against its walls
        r = random.Random(h['x'] * 11 + h['y'] * 5)
        for s in 'nswe':
            for i, o in edge(h, s):
                t = r.choice(work); w = 2 if t == 'plankStack' else 1
                if r.random() < .13 and math.hypot(o[0] + .5 - DOCK[0], o[1] + .5 - DOCK[1]) > DOCK_R + QUAY + 1.2 and all(c not in BUSY and G.get(c) == 'ground' and LV[c] == LV[i] for c in rect(*o, w, 1)): add(t, *o, r=0 if w == 2 else r.randrange(4)); BUSY.update(rect(*o, w, 1))
    for c in CELLS:                                  # and a tree where there is room
        if G[c] == 'ground' and rng.random() < .05 and free(*c, 2, 2, ('ground',)) and len({LV.get(q) for q in rect(c[0] - 1, c[1] - 1, 4, 4)}) == 1: add(rng.choice(['tree', 'treeA', 'bush']), *c); BUSY.update(rect(*c, 2, 2))

def wet():
    """Lay the water on the picture: every canal and the dock as one, by its distance to the nearest bank, so nothing shows where
    they meet; then the bridges and the crown's wall again, over it."""
    import numpy as np
    from PIL import Image, ImageFilter
    Image.MAX_IMAGE_PIXELS = None
    DIR = 'test/capital/workshops/'; im = Image.new('RGB', (W * PX, H * PX)); over = Image.new('RGBA', im.size); half = W // 2 * PX
    for i in range(4):
        at_ = (i % 2 * half, i // 2 * half)
        im.paste(Image.open(f'{DIR}base{i}.png').convert('RGB'), at_); over.paste(Image.open(f'{DIR}over{i}.png').convert('RGBA'), at_)
    tex = np.asarray(Image.open(f'{DIR}tex.png').convert('RGB'), np.float32)[PX:-PX, PX:-PX]; tex = np.concatenate([tex, tex[::-1]]); tex = np.concatenate([tex, tex[:, ::-1]], 1); tex = tex.mean(2, keepdims=True); tex = tex / tex.mean() - 1
    shade = np.asarray(over.getchannel('A').filter(ImageFilter.GaussianBlur(8)), np.float32) / 255
    cv, sv = math.cos(math.radians(CAN)), math.sin(math.radians(CAN)); rows = 512; k = int(.4 * PX)
    def deep(x, y):                                  # how far inside the water, in squares
        dx, dy = x - CX, y - CY; r = np.hypot(dx, dy); a = dx * sv + dy * cv; a61 = dx * math.sin(math.radians(61)) + dy * math.cos(math.radians(61))
        main = np.minimum(np.minimum(WIDE / 2 - abs(a), r - 34.9), 108 - r); high = np.minimum(HIGH_W / 2 - abs(r - HIGH_R), a); low = np.minimum(WIDE / 2 - abs(r - LOW_R), a61)
        return np.maximum(np.maximum(main, high), np.maximum(low, DOCK_R - np.hypot(x - DOCK[0], y - DOCK[1])))
    out = np.asarray(im).copy(); xs = (np.arange(W * PX, dtype=np.float32) + .5) / PX
    for y0 in range(0, H * PX, rows):
        ys = (np.arange(y0, min(H * PX, y0 + rows), dtype=np.float32) + .5) / PX; x, y = np.meshgrid(xs, ys); d = deep(x, y)
        if d.max() < -.1: continue
        t = np.clip(d / 1.9, 0, 1)[..., None]; t = t * t * (3 - 2 * t)
        c = np.array([64, 124, 160], np.float32) * (1 - t) + np.array([32, 78, 116], np.float32) * t
        c *= 1 + .9 * tex[np.ix_(np.arange(y0, y0 + len(ys)) % tex.shape[0], np.arange(W * PX) % tex.shape[1])]
        c *= 1 - .34 * np.clip(-deep(x - .42, y - .42) / .12 + .5, 0, 1)[..., None]                                     # the bank's own shadow, from the north-west
        sh = np.roll(shade, (k, k), (0, 1))[y0:y0 + len(ys)]; c *= 1 - .4 * sh[..., None]                                 # and the bridges'
        rim = np.clip(1 - abs(d - .06) / .05, 0, 1)[..., None]; c = c * (1 - .75 * rim) + np.array([214, 236, 244], np.float32) * .75 * rim
        a = np.clip(d * PX / 1.5 + .5, 0, 1)[..., None]; line = np.clip(1 - abs(d + .05) / .05, 0, 1)[..., None] * .7
        o = out[y0:y0 + len(ys)].astype(np.float32); o = o * (1 - line) + np.array([26, 22, 18], np.float32) * line; out[y0:y0 + len(ys)] = np.clip(o * (1 - a) + c * a, 0, 255)
    im = Image.fromarray(out); im.paste(over, (0, 0), over)
    im.save('godot/assets/maps/workshops.webp', 'WEBP', quality=82, method=4)

# ---- the game's data
def quads(pts, w):
    """A band of this width along pts, as triangles."""
    out = []
    for (ax, ay), (bx, by_) in zip(pts, pts[1:]):
        L = math.hypot(bx - ax, by_ - ay) or 1; nx, ny = -(by_ - ay) / L * w / 2, (bx - ax) / L * w / 2
        a, b, c, d = (ax + nx, ay + ny), (bx + nx, by_ + ny), (bx - nx, by_ - ny), (ax - nx, ay - ny)
        out += [[*a, *b, *c], [*a, *c, *d]]
    return out
def water():
    """The water you can't walk on: the canals but for their bridges, and the dock."""
    out = []
    def band(pts, w):
        run = []
        for p in pts + [None]:
            if p is None or on_bridge(*p, .15):
                if len(run) > 1: out.extend(quads(run, w))
                run = []
            else: run.append(p)
    band([P(r / 4, CAN) for r in range(36 * 4, 108 * 4)], WIDE); band(arcs(HIGH_R, CAN, 95, .25), HIGH_W); band(arcs(LOW_R, 62, 95, .2), WIDE)
    rim = [(DOCK[0] + DOCK_R * math.cos(i / 24 * math.tau), DOCK[1] + DOCK_R * math.sin(i / 24 * math.tau)) for i in range(25)]
    return out + [[*DOCK, *a, *b] for a, b in zip(rim, rim[1:])]
def round_dock(pts):
    """The street along the wall goes round the basin, on its quay."""
    out = []
    for x, y in pts:
        dx, dy = x - DOCK[0], y - DOCK[1]; d = math.hypot(dx, dy); k = max(1, (DOCK_R + 1.5) / d); out.append((DOCK[0] + dx * k, DOCK[1] + dy * k))
    return out
def data(sol):
    """godot/zones/workshops.json. sol: what CARTO.solids says of the map (walls, windows, furniture)."""
    shut = {c for h in HOUSES if not h.get('trade') for c in h['cells']}
    opened = open_houses()
    inside = set().union(*(h['cells'] for h in opened))
    rects = [box(*q, 0) for q in merge(shut)] + [box(*q, 1) for q in merge({c for c in CELLS if G[c] in ('farst', 'far', 'crown', 'garden', 'gstreet')})] + [box(*t, 0) for t in TOWERS]
    circles = [[U(x), U(y), U(1.5), 0] for x, y in arcs(WALL - 1, 29, 95, .5)]
    for a, b in fire_runs(): circles += [[U(x), U(y), U(.85), 0] for x, y in [P(a + i * .7, A0, 4) for i in range(int((b - a) / .7) + 1)] + [P(b, A0, 4)]]
    for m, a, b, w in BRIDGES:                       # the parapets
        L = math.hypot(b[0] - a[0], b[1] - a[1]); ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L
        circles += [[U(a[0] + ux * i * .4 - uy * s * (w / 2 - .1)), U(a[1] + uy * i * .4 + ux * s * (w / 2 - .1)), U(.2), 1] for s in (-1, 1) for i in range(int(L / .4) + 1)]
    mine = set(id(o) for o in OBJ if not str(o['id']).startswith('w'))
    solids(sol, inside, rects, circles)
    circles[:] = [c for c in circles if c[0] < W * T]
    circles.append([U(CRANE[0]), U(CRANE[1]), U(.7), 0])          # the crane's foot, and the benches
    for (x, y), f in BENCHES:
        a = math.radians(CAN + f); circles += [[U(x + math.sin(a) * d), U(y + math.cos(a) * d), U(.4), 1] for d in (-.65, 0, .65)]
    tris = [[U(v) for v in q] + [1] for q in water()]
    walks = [line(round_dock(arcs(r, 29 + 7 * 57.3 / r, 88, 1 if r > 110 else 3))) for r in (116.2, 117.8, 87.2, 88.8, 69, 53)] + [line(q) for q in ([(28, 51), (57, 51)], [(29, 64), (57, 64)], [(93, 55), (93, 102)], [(CX - .1, 30), (CX - .1, 112)], [(CX + 1.4, 112), (CX + 1.4, 30)], [(106, 44), (106, 74)])]
    houses = town_houses(opened, 'work')
    smoke = [[U(o['x'] + o['chx'] + .5), U(o['y'] + o['chy'] + .5)] for o in OBJ if o.get('chim') and not str(o['id']).startswith('w')]
    flow = dict(canals=[dict(pts=line([P(r, CAN) for r in range(35, 105, 2)]), w=U(WIDE)), dict(pts=line(arcs(HIGH_R, CAN + 1.6, 97, 2)), w=U(HIGH_W)), dict(pts=line(arcs(LOW_R, 64, 97, 2)), w=U(WIDE))], dock=[U(DOCK[0]), U(DOCK[1]), U(DOCK_R)], crane=[U(CRANE[0]), U(CRANE[1])], benches=[[U(x), U(y), round(math.degrees(math.atan2(math.cos(math.radians(CAN + f)), math.sin(math.radians(CAN + f)))), 1)] for (x, y), f in BENCHES],
                falls=[[U(CX - (round(CY + L * math.sin(math.radians(CAN))) - CY) / math.tan(math.radians(CAN))), U(round(CY + L * math.sin(math.radians(CAN)))), U(WIDE / math.sin(math.radians(CAN)))] for L in (L1, L2, L3)],
                bridges=[line([a, b]) + [U(w)] for _, a, b, w in BRIDGES])
    write_zone('workshops', DOC, rects, circles, walks, houses, tris=tris, smoke=smoke, flow=flow)
    for h in opened:                                 # somewhere to stand in each house, for its people
        room = [c for c in h['cells'] if c not in h.get('used', ())]; print('  ', h['trade'], h['x'], h['y'], h['w'], h['h'], 'door', h['door'], h['side'])

if __name__ == '__main__':
    lost = [c for c in CELLS if walk(c) and G[c] != 'ground' and c not in SEEN]
    print(len(HOUSES), 'houses; no door:', [(h['kind'], h['x'], h['y']) for h in HOUSES if not h.get('door')], '; streets nobody reaches:', len(lost), lost[:12])
    DOC = compose()
    print('street ends that show:', ends(DOC) or 'none')
    json.dump(DOC, open('maps/workshops.carto.json', 'w', encoding='utf8'), ensure_ascii=False)
    if APP:
        # what goes over the water, by itself, and a piece of the Cartographer's own water for its grain
        over = dict(DOC, terrain=',' * (W * H), wh='.' * (W * (H + 1)), wv='.' * ((W + 1) * H), el='0' * (W * H), ck='0' * (W * H), lk={}, objects=[o for o in OBJ if o['k'] == 'r' and o['st'] == 'bridgeS' and o['w'] not in (3, 1.7)])
        tex = dict(DOC, w=34, h=34, terrain='g' * 1156, wh='.' * 1190, wv='.' * 1190, el='0' * 1156, ck='0' * 1156, lk={}, objects=[])
        pictures(DOC, 'workshops', 'work', APP, ROOFS, more=dict(over=over, tex=tex), save=not PATCH)
        if PATCH: patch('workshops', 'work')
        elif not ROOFS: wet()
    if os.path.exists('test/capital/workshops/solids.json'): data(json.load(open('test/capital/workshops/solids.json', encoding='utf8')))

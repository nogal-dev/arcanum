"""The capital's quarters, of our own design (docs/capital.md): a hill in terraces, each quarter a sixth of the ring.

Usage: python3 tools/carto/capital.py                       → maps/capgate.carto.json, godot/zones/capgate.json
       python3 tools/carto/capital.py <cartografo.html>     → and its pictures too (capital.cjs draws them); 'roofs' after it: only the roofs

What every quarter shares (houses, doors, furniture, cliffs, the game's data, the pictures) is in quarter.py.

The first quarter: the west gate and the market. The market runs along the terrace, one row of houses round it (owner).
"""
import json, math, os, sys
import quarter
quarter.setup(104, 134, 12, 136, 67, 21)
from quarter import *

APP = sys.argv[1] if len(sys.argv) > 1 else None
ROOFS = 'roofs' in sys.argv        # only the roofs again, the base as it is
SIDE = 29                             # the quarter's borders, in degrees north and south of due west

# ---- the ground: what each square is, and its level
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

put('street', rect(-OX, 65, OX + 7, 4), ('out',)); put('gate', rect(5, 64, 4, 6), ('ground', 'wall')); put('street', rect(9, 63, 10, 8))
put('yard', rect(24, 79, 12, 16)); put('yard', rect(22, 54, 8, 5))
for r, w in ((117, 4.4), (88, 4), (69, 3.4), (53, 3.4)): put('street', ring(r, w)); put('farst', ring(r, w), ('far',))
put('street', ring(106.3, 2, 9, 24)); put('street', ring(106.3, 2, -19, -14)); put('street', ring(44.4, 1.6))
put('plaza', [c for c in CELLS if 68.6 < rad(*c) < 89.4 and 47 <= c[1] <= 95], ('ground', 'street'))
put('plaza', rect(57, 108, 8, 7), ('ground', 'street'))
put('view', rect(77, 69, 6, 8)); put('court', [c for c in rect(56, 24, 12, 17) if rad(*c) < 84.8 and side(*c, SIDE) > 6.6])    # fenced off: the only way in is through the house beside the bell tower
put('street', rect(41, 52, 8, 3)); put('street', rect(31, 46, 8, 2)); put('street', rect(37, 48, 2, 2))    # by the house you pass through, up to the market

# ---- stairs up the hill: x, y, how long, how wide. The last square of each is up; the rest is cut into the terrace
STAIRS += [(36, 71, 7, 6), (74, 63, 5, 4), (41, 37, 5, 2), (78, 46, 5, 2), (42, 100, 5, 2), (79, 92, 5, 2),
          (47, 23, 3, 2), (81, 41, 3, 2), (48, 112, 4, 5), (81, 94, 4, 5), (37, 53, 3, 1)]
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
house(24, 48, 12, 11, 'inn', side='s', rr=[[0, 0, 12, 6], [6, 0, 6, 11]]); house(36, 88, 4, 7, 'stable', side='w'); house(10, 53, 7, 9, 'barracks', side='e')
house(63, 41, 5, 6, 'bell', side='s'); house(57, 40, 6, 7, 'pass', side='s'); house(57, 96, 11, 6, 'hall', side='n')
house(36, 50, 5, 7, 'cross', side='n', door=(38, 50)); house(32, 104, 9, 9, 'baths', side='w')
for x, y in rect(36, 50, 5, 7): LV[x, y] = 0 if x < 39 else 1

ROWS = [(127.5, 119.6, 4), (114.4, 107.6, 4), (114.4, 99.3, 4), (105, 99.3, 4), (96.8, 90.2, 4), (85.8, 79.6, 4), (85.8, 71, 4),
        (77, 71, 4), (67, 61.3, 4), (59.5, 55, 3), (51, 45.3, 4), (43.4, 37, 4)]
for q in ROWS: fill(*q)
for q in ROWS: fill(*q, over='far', kind='far')
for kind, over in (('home', 'ground'), ('far', 'far')):     # and small ones where the rows left a gap
    for w, h in ((6, 5), (5, 6), (5, 5), (4, 5), (5, 4), (4, 4)):
        for x, y in CELLS:
            if y >= 0 and y + h <= H and x + w <= W0 and fits(x, y, w, h, over) and not any(abs(rad(i, j) - r) < v for i, j in rect(x, y, w, h) for r, v in ((106.3, 1.6), (78.3, 1.4), (44.4, 1.6))) \
               and any(G.get(c) in ('street', 'farst', 'house', 'yard') for c in rect(x - 1, y - 1, w + 2, h + 2)): house(x, y, w, h, kind)

hang((10, 66))
by = lambda k: next(h for h in HOUSES if h['kind'] == k)
by('cross')['door2'] = ((40, 53), 'e'); by('pass')['door2'] = ((60, 40), 'n')

# ---- the Cartographer's map: floors, streets as strokes that follow the curve, walls, roofs, things
# the fence round the hidden court: along the street, then along the avenue, down to the bell tower
_a = next(a / 10 for a in range(100, 300) if side(at(85.3, a / 10)[0] - .5, at(85.3, a / 10)[1] - .5, SIDE) < 6.1)
_b = next(r / 10 for r in range(853, 600, -1) if off(SIDE, -6.1, r / 10, 1)[0][0] > 68.2 or off(SIDE, -6.1, r / 10, 1)[0][1] > 41)
FENCE = [(57, 40.1)] + [at(85.3, a) for a in range(math.ceil(math.degrees(math.asin((CY - 40) / 85.3))), int(_a) + 1, 2)] + [at(85.3, _a), off(SIDE, -6.1, _b, 1)[0], (68.2, 41.1)]
def compose():
    cells, walls, roads, things = borrow('workshops', 18, 78, lambda x, y: side(x, y, -SIDE) - 2.4)      # the workshops, south of the avenue
    for h in [h for h in HOUSES if cells and h['kind'] == 'far' and side(h['x'] + h['w'] / 2, h['y'] + h['h'] / 2, -SIDE) > 0]:
        HOUSES.remove(h); G.update({c: 'far' for c in h['cells']})
    t = {c: FLOOR[G[c]] for c in CELLS}
    lk, wh, wv = {}, {}, {}
    corner(lk, ('plaza',), 'n', ('ground', 'street'), (48, 94)); corner(lk, ('green',), 'e')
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
    OBJ.extend(roads)
    raise_houses(t, wh, wv)
    # the hill: terraces of cut rock, and the stairs in them
    ck = cliffs(t, lk)
    outdoors()
    OBJ.extend(things); lend(cells, walls, t, lk, wh, wv, ck)
    return document('Capital: gate and market', t, lk, wh, wv, ck)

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

# which houses open: the ones with a name, and the row round the market
for k in ('inn', 'stable', 'barracks', 'bell', 'pass', 'hall', 'cross', 'baths'): by(k)['trade'] = k
_row = sorted((h for h in HOUSES if h['kind'] == 'home'), key=lambda h: abs(abs(rad(*h['door']) - 79) - 13) + max(0, abs(h['door'][1] - 68) - 26) * 2 + (6 if min(h['w'], h['h']) < 5 else 0))
for h, k in zip(_row, ('baker', 'herbs', 'smith', 'books', 'home', 'cloth', 'shop', 'home', 'home')): h['trade'] = k

# the north border, closed for now: stakes across each street (x, y, r) on the near side. South, the streets go on to the workshops
BARS = []
for r in (117, 88, 53):
    x, y = at(r, SIDE + 2.3 * 57.3 / r); BARS += [('bar', round(x) - 1 + i * 2, round(y + i * 1.1), 0) for i in (-1, 0, 1)]

# ---- the game's data, from the same plan: what blocks, heights, houses
def data(sol):
    """godot/zones/capgate.json. sol: what CARTO.solids says of the map (walls, windows, furniture)."""
    shut = {c for h in HOUSES if not h.get('trade') for c in h['cells']}
    opened = [h for h in HOUSES if h.get('trade')]
    inside = set().union(*(h['cells'] for h in opened))
    rects = [box(*q, 0) for q in merge(shut)] + [box(*q, 1) for q in merge({c for c in CELLS if G[c] in ('farst', 'far', 'crown') and not (G[c] == 'farst' and 0 < side(*c, -SIDE) < 7)})]
    rects += [box(*t, 0) for t in TOWERS]
    circles = []
    for a in [v / 2 for v in range(-63, 69)]:
        x, y = at(WALL - 1, a)
        if not (64 <= y <= 70): circles.append([U(x + OX), U(y), U(1.5), 0])
    for (ax, ay), (bx, by_) in zip(FENCE, FENCE[1:]):
        n = max(1, math.ceil(math.hypot(bx - ax, by_ - ay) / .4))
        circles += [[U(ax + (bx - ax) * i / n + OX), U(ay + (by_ - ay) * i / n), U(.3), 0] for i in range(n + 1)]
    solids(sol, inside, rects, circles)
    # where the townsfolk walk: along the ring streets, up from the gate, and through the market
    walks = [line(arc(r, 23, -24, 3)) for r in (116.2, 117.8, 87.2, 70.6, 69, 53)] + [line(q) for q in ([(12, 67), (18.5, 67.5), (19.5, 73), (45, 74.5), (48.5, 74)], [(21, 38), (48, 38)], [(23, 101), (51, 101)], [(68, 65), (83, 65.4), (84, 65)])]
    houses = town_houses(opened, 'gate')
    houses.append(dict(id='gate', roof='res://assets/capital/gate-arch.webp', x=U(4 + OX), y=U(63), w=U(5), h=U(8), margin=U(1), wings=[[U(4 + OX), U(64), U(5), U(6)]], doors=[]))
    write_zone('capgate', DOC, rects, circles, walks, houses)

def canal():
    """The corner of the workshops' canal that shows here, from their picture (workshops.py lays the water there)."""
    from PIL import Image, ImageDraw
    Image.MAX_IMAGE_PIXELS = None
    if not os.path.exists('godot/assets/maps/workshops.webp'): return
    im = Image.open(f'test/capital/capgate/base3.png').convert('RGB'); x0, y0 = W // 2 - OX, H // 2      # (plan squares of its corner)
    other = Image.open('godot/assets/maps/workshops.webp').convert('RGB'); mask = Image.new('L', im.size, 0)
    ImageDraw.Draw(mask).polygon([((x - x0) * PX, (y - y0) * PX) for x, y in off(-60, -6, 40, 110) + off(-60, 6, 40, 110)[::-1]], fill=255)
    part = Image.new('RGB', im.size); part.paste(other, ((18 - x0) * PX, (78 - y0) * PX)); im.paste(part, (0, 0), mask); im.save('test/capital/capgate/base3.png')
    whole = Image.new('RGB', (W * PX, H * PX))
    for i in range(4): whole.paste(Image.open(f'test/capital/capgate/base{i}.png').convert('RGB'), (i % 2 * (W // 2) * PX, i // 2 * (H // 2) * PX))
    whole.save('godot/assets/maps/capgate.webp', 'WEBP', quality=82, method=4)

if __name__ == '__main__':
    lost = [c for c in CELLS if walk(c) and G[c] not in ('ground', 'court') and c not in SEEN and c[0] >= 0]
    print(len([h for h in HOUSES if h['kind'] != 'far']), 'houses; no door:', len([h for h in HOUSES if h['kind'] == 'shut']), '; streets nobody reaches:', len(lost))
    DOC = compose()
    print('street ends that show:', ends(DOC) or 'none')
    json.dump(DOC, open('maps/capgate.carto.json', 'w', encoding='utf8'), ensure_ascii=False)
    # the walk over the gate, from tower to tower: it goes over you like a roof
    arch = dict(app=DOC['app'], version=1, name='arch', w=11, h=14, terrain=',' * 154, wh='.' * 165, wv='.' * 168, objects=[dict(id='arch', k='r', st='bridgeS', w=3.6, pts=[[5.5, 3.2], [5.5, 10.8]], sm=0)],
                order=1, light=DOC['light'], floor0='Ground', grid=True, blend=1, foam=1)
    if APP: pictures(DOC, 'capgate', 'gate', APP, ROOFS, arch)
    if APP and not ROOFS: canal()
    if os.path.exists('test/capital/capgate/solids.json'): data(json.load(open('test/capital/capgate/solids.json', encoding='utf8')))

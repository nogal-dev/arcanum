"""Compose a large Dungeon Cartographer map from a recipe, without the app's generator.

Usage: python3 tools/carto/compose.py <recipe> [seed]
Recipes: cinder, marsh, crag (see RECIPES below).

Writes maps/<recipe>.carto.json (a normal Cartographer map: open it in the app to edit it by hand)
and maps/<recipe>.layout.json (what the game needs to know: entry, exits, open clearings for
creature groups, the boss arena), in map squares.

A map is built in layers, with the app's own floors, paths and objects:
  1. a base floor with natural patches of other floors (value noise);
  2. roads: a main road and branches that wander between waypoints (path strokes);
  3. rivers of water, lava or chasms crossing the map, with a bridge wherever a road crosses;
  4. pools (blobs of water or lava) and rock walls along the edges and in outcrops;
  5. open clearings kept free for fights, and a boss arena;
  6. trees, rocks and plants scattered from the biome's list, kept off roads and clearings.
"""
import json, math, os, random, sys, time

# Floors that block movement (same set as convert.py).
SOLID = set('wKLYZ90αβγδεpgáéÍh')
# Props that block movement, with the radius (in squares) the game gives them; see convert.py.
SOLID_PROPS = {'bareTree', 'bareTreeA', 'bareLobed', 'pine', 'barePineTop', 'treeA', 'tree', 'lobed', 'willowTop', 'cursedTree',
               'cursedTreeA', 'cursedLobed', 'ruffle', 'bigRockA', 'bigRockB', 'rockCluster', 'rockSlab', 'glMenhir', 'snowRock'}
SIZE = {'bareTree': 2, 'bareTreeA': 2, 'bareLobed': 2, 'pine': 2, 'barePineTop': 2, 'treeA': 2, 'tree': 2, 'lobed': 2, 'ruffle': 2,
        'cursedTree': 2, 'cursedTreeA': 2, 'cursedLobed': 2, 'willowTop': 3, 'bigRockA': 2, 'swampGas': 2, 'fallenWillow': 2,
        'fallenPine': 2, 'snowDrift': (2, 1), 'bigRockB': (2, 1), 'rockSlab': (2, 1), 'hollowLog': (3, 1), 'log': (3, 1)}


def size_of(t):
    s = SIZE.get(t, 1)
    return (s, s) if isinstance(s, int) else s


# ---------------------------------------------------------------- noise
class Noise:
    """Smooth value noise: random values on a lattice, blended with a smoothstep. fbm adds octaves."""
    def __init__(self, rng, w, h, scale):
        self.s = scale
        self.gw, self.gh = int(w / scale) + 3, int(h / scale) + 3
        self.v = [[rng.random() for _ in range(self.gw)] for _ in range(self.gh)]

    def at(self, x, y):
        fx, fy = x / self.s, y / self.s
        ix, iy = int(fx), int(fy)
        tx, ty = fx - ix, fy - iy
        tx, ty = tx * tx * (3 - 2 * tx), ty * ty * (3 - 2 * ty)
        v = self.v
        a = v[iy][ix] + (v[iy][ix + 1] - v[iy][ix]) * tx
        b = v[iy + 1][ix] + (v[iy + 1][ix + 1] - v[iy + 1][ix]) * tx
        return a + (b - a) * ty


class Fbm:
    def __init__(self, rng, w, h, scale, octaves=3):
        self.layers = [Noise(rng, w, h, scale / 2 ** i) for i in range(octaves)]

    def at(self, x, y):
        t, amp, tot = 0, 1, 0
        for n in self.layers:
            t += n.at(x, y) * amp; tot += amp; amp *= .5
        return t / tot


# ---------------------------------------------------------------- geometry
def densify(pts, step=.5):
    out = []
    for (ax, ay), (bx, by) in zip(pts, pts[1:]):
        n = max(1, int(math.hypot(bx - ax, by - ay) / step))
        out += [(ax + (bx - ax) * i / n, ay + (by - ay) * i / n) for i in range(n)]
    return out + [tuple(pts[-1])]


def wander(rng, way, W, H, amp=2.5, step=3.5):
    """A natural line through waypoints: points every `step` squares, pushed sideways by a smooth wave
    that fades to nothing at the waypoints, so the line still meets each one (and the edges) cleanly."""
    pts = [tuple(way[0])]
    for (ax, ay), (bx, by) in zip(way, way[1:]):
        L = math.hypot(bx - ax, by - ay); n = max(2, round(L / step))
        nx, ny = -(by - ay) / L, (bx - ax) / L
        ph1, ph2 = rng.random() * 6.28, rng.random() * 6.28
        f1, f2 = 1 + rng.random() * 1.5, 2.5 + rng.random() * 2
        for i in range(1, n + 1):
            t = i / n
            off = amp * math.sin(math.pi * t) * (.7 * math.sin(f1 * math.pi * t + ph1) + .3 * math.sin(f2 * math.pi * t + ph2))
            x, y = ax + (bx - ax) * t + nx * off, ay + (by - ay) * t + ny * off
            if i < n: x, y = min(W - 1, max(1, x)), min(H - 1, max(1, y))
            pts.append((x, y))
    return [[round(x, 2), round(y, 2)] for x, y in pts]


def seg_hit(p, q, r, s):
    """Where segments p-q and r-s cross, or None."""
    d = (q[0] - p[0]) * (s[1] - r[1]) - (q[1] - p[1]) * (s[0] - r[0])
    if abs(d) < 1e-9: return None
    t = ((r[0] - p[0]) * (s[1] - r[1]) - (r[1] - p[1]) * (s[0] - r[0])) / d
    u = ((r[0] - p[0]) * (q[1] - p[1]) - (r[1] - p[1]) * (q[0] - p[0])) / d
    if 0 <= t <= 1 and 0 <= u <= 1: return (p[0] + (q[0] - p[0]) * t, p[1] + (q[1] - p[1]) * t, q[0] - p[0], q[1] - p[1])
    return None


def point_on(pts, frac):
    """The point a fraction of the way along a line."""
    d = densify(pts, .25)
    return d[min(len(d) - 1, int(frac * (len(d) - 1)))]


class DistField:
    """Distance (in squares) from each cell centre to the nearest point of some lines."""
    def __init__(self, W, H):
        self.W, self.H = W, H
        self.d = [[1e9] * W for _ in range(H)]

    def add(self, pts, reach=14):
        for px, py in densify(pts, .5):
            for y in range(max(0, int(py - reach)), min(self.H, int(py + reach) + 1)):
                row = self.d[y]
                for x in range(max(0, int(px - reach)), min(self.W, int(px + reach) + 1)):
                    dd = math.hypot(x + .5 - px, y + .5 - py)
                    if dd < row[x]: row[x] = dd

    def at(self, x, y):
        x, y = int(x), int(y)
        return self.d[y][x] if 0 <= x < self.W and 0 <= y < self.H else 1e9


# ---------------------------------------------------------------- the composer
def compose(name, R, seed):
    rng = random.Random(seed)
    W, H = R['w'], R['h']
    T = [[R['base']] * W for _ in range(H)]
    objects, uid = [], [0]

    def oid():
        uid[0] += 1
        return f'c{seed % 100000:05d}{uid[0]:05d}'

    # 1. Floor patches, in order: later ones paint over earlier ones.
    for code, scale, thr, *rest in R.get('patches', []):
        n = Fbm(rng, W, H, scale)
        band = rest[0] if rest else None  # optional (y0, y1): only within these rows, fading at the edges
        for y in range(H):
            for x in range(W):
                v = n.at(x, y)
                if band:
                    y0, y1 = band
                    if y < y0 or y > y1: continue
                    v -= .2 * max(0, 1 - min(y - y0 if y0 > 0 else 99, y1 - y if y1 < H else 99) / 6)  # thins out towards the band's edge
                if v > thr: T[y][x] = code

    # 2. Roads.
    roads = []
    for rd in R['roads']:
        way = [tuple(p) for p in rd['way']]
        if 'from' in rd:  # a branch: starts on an earlier road
            way[0] = point_on(roads[rd['from']]['pts'], rd['at'])
        pts = wander(rng, way, W, H, rd.get('amp', 2.5))
        roads.append({'pts': pts, 'st': rd['st'], 'w': rd['w']})
    road_d = DistField(W, H)
    for r in roads: road_d.add(r['pts'], 10)

    # 3. Rivers (water, lava or chasms), and bridges where roads cross them.
    rivers = []
    for rv in R.get('rivers', []):
        pts = wander(rng, [tuple(p) for p in rv['way']], W, H, rv.get('amp', 3), 3)
        rivers.append({'pts': pts, 'st': rv['st'], 'w': rv['w']})
    river_d = DistField(W, H)
    for r in rivers: river_d.add(r['pts'], 8)
    bridges = []
    for rv in rivers:
        for rd in roads:
            for p, q in zip(rd['pts'], rd['pts'][1:]):
                for a, b in zip(rv['pts'], rv['pts'][1:]):
                    hit = seg_hit(p, q, a, b)
                    if not hit: continue
                    hx, hy, dx, dy = hit
                    L = math.hypot(dx, dy); dx, dy = dx / L, dy / L
                    half = rv['w'] / 2 + 1.6
                    bridges.append({'pts': [[round(hx - dx * half, 2), round(hy - dy * half, 2)], [round(hx + dx * half, 2), round(hy + dy * half, 2)]],
                                    'st': R.get('bridge', 'bridgeW'), 'w': rd['w'] + .75})

    # 4. Clearings: open ground for creature groups, spread along the map; and the boss arena.
    clear = [dict(c) for c in R.get('fixed', [])]
    tries = 0
    while len(clear) < R['clearings'] and tries < 5000:
        tries += 1
        x, y = 6 + rng.random() * (W - 12), 5 + rng.random() * (H - 10)
        r = 3.5 + rng.random() * 2
        if road_d.at(x, y) > 14 or river_d.at(x, y) < r + 2: continue
        if any(math.hypot(x - c['x'], y - c['y']) < r + c['r'] + 4 for c in clear): continue
        if x < 12: continue  # leave the entry quiet
        clear.append({'x': round(x, 1), 'y': round(y, 1), 'r': round(r, 1)})
    in_clear = lambda x, y, pad=0: any(math.hypot(x - c['x'], y - c['y']) < c['r'] + pad for c in clear)

    # Exits: where roads reach the edge (the recipe names them).
    exits = []
    for ex in R['exits']:
        pts = roads[ex['road']]['pts']
        x, y = pts[-1] if ex.get('end', True) else pts[0]
        if x <= .5: rect = [0, y - 1.5, 2, 3]
        elif x >= W - .5: rect = [W - 2, y - 1.5, 2, 3]
        elif y <= .5: rect = [x - 1.5, 0, 3, 2]
        else: rect = [x - 1.5, H - 2, 3, 2]
        exits.append({'id': ex['id'], 'x': round(rect[0], 2), 'y': round(rect[1], 2), 'w': rect[2], 'h': rect[3]})
    near_exit = lambda x, y, pad: any(e['x'] - pad < x < e['x'] + e['w'] + pad and e['y'] - pad < y < e['y'] + e['h'] + pad for e in exits)

    keep_open = lambda x, y, pad: road_d.at(x, y) < pad or in_clear(x, y, 1.5) or near_exit(x, y, 4)

    # 5. Pools of water or lava (solid floors usually), away from roads and clearings.
    for code, count, rmin, rmax in R.get('pools', []):
        n = Fbm(rng, W, H, 3, 2)
        made = 0
        for _ in range(count * 40):
            if made >= count: break
            cx, cy, r = 4 + rng.random() * (W - 8), 4 + rng.random() * (H - 8), rmin + rng.random() * (rmax - rmin)
            if road_d.at(cx, cy) < r + 3 or in_clear(cx, cy, r + 2) or river_d.at(cx, cy) < r + 2 or near_exit(cx, cy, r + 4): continue
            made += 1
            for y in range(max(0, int(cy - r - 2)), min(H, int(cy + r + 3))):
                for x in range(max(0, int(cx - r - 2)), min(W, int(cx + r + 3))):
                    if math.hypot(x + .5 - cx, y + .5 - cy) < r * (.75 + .5 * n.at(x, y)) and not keep_open(x + .5, y + .5, 2.5):
                        T[y][x] = code

    # 6. Rock walls: along the edges (a ragged depth) and as outcrops inside.
    wl = R.get('walls')
    if wl:
        n, m = Fbm(rng, W, H, wl.get('scale', 7)), Fbm(rng, W, H, 5)
        for y in range(H):
            for x in range(W):
                cx, cy = x + .5, y + .5
                depth = wl['depth'][0] + (wl['depth'][1] - wl['depth'][0]) * n.at(x, y)
                edge = min([d for side, d in (('n', cy), ('s', H - cy), ('w', cx), ('e', W - cx)) if side in wl['sides']] or [1e9])
                wall = edge < depth or m.at(x, y) > wl.get('outcrop', 2)
                if wall and not keep_open(cx, cy, R['roads'][0]['w'] / 2 + wl.get('road_gap', 2)):
                    T[y][x] = wl['code']
        # Round the shapes: a few passes where a square becomes wall if most of its neighbours are (and stops being one if few are).
        for _ in range(wl.get('smooth', 2)):
            old = [row[:] for row in T]
            for y in range(H):
                for x in range(W):
                    n = sum(old[yy][xx] == wl['code'] if 0 <= xx < W and 0 <= yy < H else 1
                            for yy in (y - 1, y, y + 1) for xx in (x - 1, x, x + 1))
                    if old[y][x] == wl['code'] and n <= 3: T[y][x] = R['base']
                    elif old[y][x] != wl['code'] and n >= 6 and not keep_open(x + .5, y + .5, R['roads'][0]['w'] / 2 + wl.get('road_gap', 2)): T[y][x] = wl['code']

    # 7. Scatter: trees, rocks and plants. Solid ones keep off roads, clearings, exits and each other.
    placed = []  # solid props: (centre x, centre y, radius)
    def free(t, x, y):
        w, h = size_of(t); cx, cy = x + w / 2, y + h / 2
        if not (0 <= x and x + w <= W and 0 <= y and y + h <= H): return None
        cells = [T[int(yy)][int(xx)] for yy in (y, y + h - .01) for xx in (x, x + w - .01)]
        if any(c in SOLID for c in cells): return None
        if river_d.at(cx, cy) < river_w_max / 2 + .9: return None
        if t in SOLID_PROPS:
            if road_d.at(cx, cy) < rd_w_max / 2 + 1.6 or in_clear(cx, cy, 1) or near_exit(cx, cy, 3): return None
            if river_d.at(cx, cy) < river_w_max / 2 + 1.2: return None
            if any(math.hypot(cx - px, cy - py) < 1.7 for px, py, _ in placed): return None
        return cx, cy
    rd_w_max = max(r['w'] for r in roads)
    river_w_max = max([r['w'] for r in rivers] or [0])
    for grp in R['scatter']:
        types, weights = zip(*grp['types'])
        n = Fbm(rng, W, H, grp.get('scale', 8)) if 'thr' in grp else None
        floors = grp.get('on')
        target = int(W * H * grp['density'])
        made = 0
        for _ in range(target * 12):
            if made >= target: break
            x, y = rng.random() * W, rng.random() * H
            if n and n.at(x, y) < grp['thr']: continue
            if floors and T[int(y)][int(x)] not in floors: continue
            if grp.get('near_road') and road_d.at(x, y) > grp['near_road']: continue
            if grp.get('off_road', 0) and road_d.at(x, y) < grp['off_road']: continue
            if grp.get('near_water') and min(river_d.at(x, y), 99) > grp['near_water'] and T[int(y)][int(x)] not in grp.get('water_floors', ''): continue
            t = rng.choices(types, weights)[0]
            x, y = round(x * 2) / 2, round(y * 2) / 2
            c = free(t, x, y)
            if not c: continue
            if t in SOLID_PROPS: placed.append((c[0], c[1], .7))
            elif grp.get('keep_roads', True) and road_d.at(*c) < rd_w_max / 2 + .3: continue
            o = {'id': oid(), 'k': 'p', 't': t, 'x': x, 'y': y, 'r': 0}
            w, h = size_of(t)
            if (w, h) != (1, 1): o['w'], o['h'] = w, h
            objects.append(o); made += 1

    # 8. Check every clearing and exit can be reached on foot from the entry (floors, rivers, solid props).
    block = [[T[y][x] in SOLID for x in range(W)] for y in range(H)]
    br_d = DistField(W, H)
    for b in bridges: br_d.add(b['pts'], 4)
    for y in range(H):
        for x in range(W):
            if river_d.d[y][x] < 1.2 and not br_d.d[y][x] < 1.6: block[y][x] = True
    for px, py, _ in placed: block[int(py)][int(px)] = True
    ex0 = exits[0]
    start = (int(min(W - 1, ex0['x'] + ex0['w'] / 2)), int(ex0['y'] + ex0['h'] / 2))
    seen, todo = {start}, [start]
    while todo:
        x, y = todo.pop()
        for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
            if 0 <= nx < W and 0 <= ny < H and (nx, ny) not in seen and not block[ny][nx]:
                seen.add((nx, ny)); todo.append((nx, ny))
    lost = [c for c in clear if (int(c['x']), int(c['y'])) not in seen]
    for c in lost: print('  dropped unreachable clearing', c)
    clear = [c for c in clear if c not in lost]
    for e in exits:
        if (int(e['x'] + e['w'] / 2), int(e['y'] + e['h'] / 2)) not in seen: print('  WARNING: exit not reachable', e)

    # 9. Write the map, in the Cartographer's own format.
    for r in rivers: objects.append({'id': oid(), 'k': 'r', 'st': r['st'], 'w': r['w'], 'pts': r['pts'], 'rg': 1, 'sd': rng.randrange(9999)})
    for r in roads: objects.append({'id': oid(), 'k': 'r', 'st': r['st'], 'w': r['w'], 'pts': r['pts'], 'rg': 1, 'sd': rng.randrange(9999)})
    for b in bridges: objects.append({'id': oid(), 'k': 'r', 'st': b['st'], 'w': b['w'], 'pts': b['pts'], 'sm': 0})
    for e in exits: objects.append({'id': oid(), 'k': 'p', 't': 'exit', 'x': e['x'], 'y': e['y'], 'w': e['w'], 'h': e['h'], 'lbl': e['id'], 'btn': 'Seguir el camino'})
    now = int(time.time() * 1000)
    doc = {'app': 'cartografo-de-mazmorras', 'version': 1, 'name': R['title'], 'w': W, 'h': H, 'terrain': ''.join(''.join(r) for r in T),
           'fog': '', 'objects': objects, 'order': 1, 'combat': {'on': False, 'round': 1, 'turn': None}, 'light': {'dark': False, 'auto': True},
           'floor0': 'Planta baja', 'grid': True, 'amb': {'wind': .7}, 'blend': 1, 'foam': 1, 'createdAt': now, 'updatedAt': 0}
    os.makedirs('maps', exist_ok=True)
    json.dump(doc, open(f'maps/{name}.carto.json', 'w'), ensure_ascii=False)
    layout = {'w': W, 'h': H, 'seed': seed, 'exits': exits, 'clearings': [c for c in clear if not c.get('boss')],
              'boss': next((c for c in clear if c.get('boss')), None)}
    json.dump(layout, open(f'maps/{name}.layout.json', 'w'), indent=1)
    from collections import Counter
    print(f'{name}: {W}x{H}, {len(objects)} objects ({len(placed)} solid), {len(roads)} roads, {len(rivers)} rivers, {len(bridges)} bridges, '
          f'{len(layout["clearings"])} clearings; floors {Counter(doc["terrain"]).most_common(8)}')


# ---------------------------------------------------------------- recipes
# Coordinates are in map squares. Roads: st = path style, w = width, way = waypoints (a branch starts
# 'at' a fraction along road 'from'). Scatter groups: types with weights, density per square, an
# optional noise threshold (thr) for groves, and the floors they may stand on.
RECIPES = {
    'cinder': {
        'title': 'Cinder Road', 'w': 100, 'h': 60, 'base': 'S', 'seed': 4101,
        'patches': [('T', 9, .58), ('l', 7, .68), ('d', 10, .70)],
        'roads': [
            {'st': 'dirt', 'w': 2.5, 'way': [(0, 30), (20, 35), (42, 26), (64, 32), (82, 27), (100, 29)], 'amp': 3},
            {'st': 'trail', 'w': 1.5, 'from': 0, 'at': .63, 'way': [(0, 0), (66, 14), (63, 0)], 'amp': 2},
            {'st': 'trail', 'w': 1.5, 'from': 0, 'at': .38, 'way': [(0, 0), (40, 42), (44, 50)], 'amp': 1.5},
        ],
        'rivers': [{'st': 'lava', 'w': 3, 'way': [(33, 0), (31, 22), (27, 40), (30, 60)]},
                   {'st': 'lava', 'w': 2.5, 'way': [(78, 60), (80, 40), (77, 20), (84, 0)]}],
        'bridge': 'bridgeS',
        'fixed': [{'x': 90, 'y': 42, 'r': 7, 'boss': True}],
        'clearings': 16,
        'pools': [('h', 6, 1.8, 3.5)],
        'walls': {'code': '9', 'sides': 'ns', 'depth': (1, 6), 'outcrop': 2, 'scale': 12},
        'exits': [{'id': 'west', 'road': 0, 'end': False}, {'id': 'east', 'road': 0}, {'id': 'forge', 'road': 1}],
        'scatter': [
            {'types': [('bareTree', 3), ('bareTreeA', 3), ('bareLobed', 2), ('deadShrub', 2)], 'density': .035, 'thr': .55, 'scale': 10},
            {'types': [('bareTree', 1), ('bareTreeA', 1), ('rockCluster', 2), ('bigRockA', 1), ('bigRockB', 1), ('rockSlab', 1)], 'density': .012},
            {'types': [('deadShrub', 4), ('bones', 2), ('cairn', 1), ('pebbles', 3), ('dwLavaPit', 1), ('smoke', 1)], 'density': .03},
        ],
    },
    'marsh': {
        'title': 'Saltmarsh', 'w': 100, 'h': 60, 'base': 'P', 'seed': 5207,
        'patches': [('Ѯ', 9, .52), ('v', 6, .68), ('M', 8, .70), ('e', 6, .78)],
        'roads': [
            {'st': 'logsO', 'w': 2, 'way': [(0, 30), (24, 24), (48, 34), (72, 25), (100, 21)], 'amp': 3},
            {'st': 'mud', 'w': 1.5, 'from': 0, 'at': .56, 'way': [(0, 0), (58, 46), (55, 60)], 'amp': 2},
            {'st': 'mud', 'w': 1.5, 'from': 0, 'at': .2, 'way': [(0, 0), (22, 10), (30, 6)], 'amp': 1.5},
        ],
        'rivers': [{'st': 'foul', 'w': 3, 'way': [(40, 0), (37, 20), (44, 40), (41, 60)]}],
        'bridge': 'bridgeW',
        'fixed': [{'x': 88, 'y': 42, 'r': 7, 'boss': True}],
        'clearings': 16,
        'pools': [('g', 8, 2, 4.5)],
        'exits': [{'id': 'west', 'road': 0, 'end': False}, {'id': 'east', 'road': 0}, {'id': 'archive', 'road': 1}],
        'scatter': [
            {'types': [('willowTop', 3), ('treeA', 2), ('cursedTree', 1), ('cursedTreeA', 1), ('lobed', 1)], 'density': .03, 'thr': .56, 'scale': 9},
            {'types': [('treeA', 1), ('willowTop', 1)], 'density': .004},
            {'types': [('reeds', 6), ('fern', 1), ('bramble', 1), ('grassDense', 2), ('tallGrass', 2)], 'density': .07},
            {'types': [('lilyPads', 3), ('swampBubbles', 2), ('swampGas', 1), ('dragonfly', 1), ('frog', 1)], 'density': .02, 'on': 'Ѯ'},
            {'types': [('mushrooms', 2), ('mushroomPatch', 2), ('stump', 2), ('hollowLog', 1), ('fallenWillow', 1)], 'density': .008},
        ],
    },
    'crag': {
        'title': 'Stormcrag', 'w': 100, 'h': 60, 'base': 'd', 'seed': 6313,
        'patches': [('q', 8, .60), ('ü', 9, .62), ('Q', 6, .72), ('s', 7, .48, (0, 16))],
        'roads': [
            {'st': 'gravel', 'w': 2, 'way': [(0, 32), (18, 26), (38, 35), (58, 27), (80, 33), (90, 30)], 'amp': 3},
            {'st': 'trail', 'w': 1.5, 'from': 0, 'at': .66, 'way': [(0, 0), (62, 46), (66, 60)], 'amp': 2},
            {'st': 'trail', 'w': 1.5, 'from': 0, 'at': .35, 'way': [(0, 0), (32, 16), (26, 10)], 'amp': 1.5},
        ],
        'rivers': [{'st': 'chasm', 'w': 1.5, 'way': [(46, 0), (49, 20), (44, 40), (48, 60)], 'amp': 2}],
        'bridge': 'bridgeW',
        'fixed': [{'x': 90, 'y': 30, 'r': 7, 'boss': True}],
        'clearings': 15,
        'walls': {'code': '9', 'sides': 'nse', 'depth': (3, 12), 'outcrop': .70, 'scale': 9, 'road_gap': 3},
        'exits': [{'id': 'west', 'road': 0, 'end': False}, {'id': 'spire', 'road': 1}],
        'scatter': [
            {'types': [('pine', 5), ('barePineTop', 2)], 'density': .03, 'thr': .57, 'scale': 9},
            {'types': [('bigRockA', 3), ('bigRockB', 2), ('rock', 3), ('snowRock', 1), ('glMenhir', 1)], 'density': .014},
            {'types': [('grassTuft', 4), ('pebbles', 3), ('stump', 1), ('cairn', 1), ('twigs', 1)], 'density': .03},
            {'types': [('snowDrift', 2), ('snowRock', 1)], 'density': .02, 'on': 's'},
        ],
    },
}

if __name__ == '__main__':
    name = sys.argv[1]
    R = RECIPES[name]
    compose(name, R, int(sys.argv[2]) if len(sys.argv) > 2 else R['seed'])

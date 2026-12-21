"""Compose a large Dungeon Cartographer map from a recipe, without the app's generator.

Usage: python3 tools/carto/compose.py <recipe> [seed]
Recipes: cinder, marsh, crag (see RECIPES below).

Writes maps/<recipe>.carto.json (a normal Cartographer map: open it in the app to edit it by hand)
and maps/<recipe>.layout.json (what the game needs to know: exits, open clearings for creature
groups, the boss arena), in map squares.

A map is built in layers, with the app's own floors, paths and objects:
  1. a base floor with one or two large zones of other floors (value noise), small leftovers removed;
  2. one road with its side paths as branches of the same path (the way the Cartographer's village
     generator joins its streets, so they meet without seams);
  3. rivers of water, lava or chasms, with a bridge wherever the road or a branch crosses;
  4. pools of water or lava, and rock walls along the edges;
  5. open clearings kept free for fights, and a boss arena;
  6. formations (a big rock or two with smaller rocks and rubble around them) and scattered trees,
     rocks and plants, placed on the quarter-square grid, turned, and in several sizes and colours.
What blocks what (and how the game sees each object) is in shapes.py.
"""
import json, math, os, random, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from shapes import SOLID_FLOORS, LAVA_FLOORS, TALL, LOW, LAVA, ICE, foot, circles as solid_circles

q4 = lambda v: round(v * 4) / 4  # the Cartographer's fine grid: a quarter square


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
def despeckle(T, W, H, min_size, keep=''):
    """Floor leftovers smaller than min_size squares take the floor that surrounds them most."""
    seen = [[False] * W for _ in range(H)]
    for y0 in range(H):
        for x0 in range(W):
            if seen[y0][x0]: continue
            code = T[y0][x0]
            comp, todo, border = [], [(x0, y0)], {}
            seen[y0][x0] = True
            while todo:
                x, y = todo.pop(); comp.append((x, y))
                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                    if not (0 <= nx < W and 0 <= ny < H): continue
                    if T[ny][nx] == code:
                        if not seen[ny][nx]: seen[ny][nx] = True; todo.append((nx, ny))
                    else: border[T[ny][nx]] = border.get(T[ny][nx], 0) + 1
            if code in keep or len(comp) >= min_size or not border: continue
            fill = max(border, key=border.get)
            for x, y in comp: T[y][x] = fill


def compose(name, R, seed):
    rng = random.Random(seed)
    W, H = R['w'], R['h']
    T = [[R['base']] * W for _ in range(H)]
    objects, uid = [], [0]

    def oid():
        uid[0] += 1
        return f'c{seed % 100000:05d}{uid[0]:05d}'

    # How far along the area a point is: 0 at the entry from the village, 1 at the far end (the dungeon).
    # Gentle things go near the entry; the element's dangers (lava, deep water, pits) go past `far`.
    (in_x, in_y), (end_x, end_y) = R['roads'][0]['way'][0], R['roads'][0]['way'][-1]
    prog = lambda x, y: math.hypot(x - in_x, y - in_y) / (math.hypot(x - in_x, y - in_y) + math.hypot(x - end_x, y - end_y) + 1e-9)
    FAR = R.get('far', .5)

    # 1. Large floor zones, in order: later ones paint over earlier ones.
    for zn in R.get('zones', []):
        code, scale, thr = zn['code'], zn['scale'], zn['thr']
        n = Fbm(rng, W, H, scale, 2)
        band = zn.get('band')  # optional (y0, y1): only within these rows, thinning towards the band's edge
        for y in range(H):
            for x in range(W):
                v = n.at(x, y)
                if zn.get('far'): v -= .3 * max(0, min(1, (FAR + .08 - prog(x, y)) / .16))  # fades in around the halfway mark
                if band:
                    y0, y1 = band
                    if y < y0 or y > y1: continue
                    v -= .25 * max(0, 1 - min(y - y0 if y0 > 0 else 99, y1 - y if y1 < H else 99) / 7)
                if v > thr: T[y][x] = code

    # 2. The road: a main road and side paths, all one path object (branches join without seams).
    roads = []
    for rd in R['roads']:
        way = [tuple(p) for p in rd['way']]
        if 'from' in rd: way[0] = point_on(roads[rd['from']]['pts'], rd['at'])  # a branch starts on an earlier road
        pts = wander(rng, way, W, H, rd.get('amp', 2.5))
        if 'from' in rd: pts[0] = [round(way[0][0], 2), round(way[0][1], 2)]
        roads.append({'pts': pts, 'w': rd['w']})
    road_d = DistField(W, H)
    for r in roads: road_d.add(r['pts'], 10)
    main_w = roads[0]['w']

    # 3. Rivers (water, lava or chasms), and bridges where the road or a branch crosses them.
    rivers = []
    for rv in R.get('rivers', []):
        pts = wander(rng, [tuple(p) for p in rv['way']], W, H, rv.get('amp', 3), 3)
        rivers.append({'pts': pts, 'st': rv['st'], 'w': rv['w']})
    river_d = DistField(W, H)
    for r in rivers: river_d.add(r['pts'], 8)
    river_w = max([r['w'] for r in rivers] or [0])
    # Rivers run over the base floor, so they never melt into a zone of bog water or similar.
    for y in range(H):
        for x in range(W):
            if river_d.d[y][x] < max([r['w'] for r in rivers] or [0]) / 2 + 1.5: T[y][x] = R['base']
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
    while len(clear) < R['clearings'] and tries < 8000:
        tries += 1
        x, y = 6 + rng.random() * (W - 12), 5 + rng.random() * (H - 10)
        r = 3.5 + rng.random() * 2
        if road_d.at(x, y) > 12 or river_d.at(x, y) < r + 2 or x < 12: continue
        if any(math.hypot(x - c['x'], y - c['y']) < r + c['r'] + 4 for c in clear): continue
        clear.append({'x': round(x, 1), 'y': round(y, 1), 'r': round(r, 1)})
    in_clear = lambda x, y, pad=0: any(math.hypot(x - c['x'], y - c['y']) < c['r'] + pad for c in clear)

    # Exits: where the road or a branch reaches the edge (the recipe names them).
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

    # 5. Pools of water or lava, away from the road and clearings.
    for code, count, rmin, rmax, *far in R.get('pools', []):
        n = Fbm(rng, W, H, 3, 2)
        made = 0
        for _ in range(count * 60):
            if made >= count: break
            cx, cy, r = 4 + rng.random() * (W - 8), 4 + rng.random() * (H - 8), rmin + rng.random() * (rmax - rmin)
            if road_d.at(cx, cy) < r + 3 or in_clear(cx, cy, r + 2) or river_d.at(cx, cy) < r + 2 or near_exit(cx, cy, r + 4): continue
            if T[int(cy)][int(cx)] != R['base']: continue  # pools sit on the base floor, with clean edges
            if far and far[0] and prog(cx, cy) < FAR: continue
            made += 1
            for y in range(max(0, int(cy - r - 2)), min(H, int(cy + r + 3))):
                for x in range(max(0, int(cx - r - 2)), min(W, int(cx + r + 3))):
                    if math.hypot(x + .5 - cx, y + .5 - cy) < r * (.75 + .5 * n.at(x, y)) and not keep_open(x + .5, y + .5, 2.5):
                        T[y][x] = code

    # 6. Rock walls along the edges: a ragged depth, then rounded.
    wl = R.get('walls')
    if wl:
        n, m = Fbm(rng, W, H, wl.get('scale', 10)), Fbm(rng, W, H, 6)
        gap = main_w / 2 + wl.get('road_gap', 2)
        for y in range(H):
            for x in range(W):
                cx, cy = x + .5, y + .5
                depth = wl['depth'][0] + (wl['depth'][1] - wl['depth'][0]) * n.at(x, y)
                edge = min([d for side, d in (('n', cy), ('s', H - cy), ('w', cx), ('e', W - cx)) if side in wl['sides']] or [1e9])
                outcrop = m.at(x, y) > wl.get('outcrop', 2) and (not wl.get('far') or prog(cx, cy) > FAR)
                if (edge < depth or outcrop) and not keep_open(cx, cy, gap): T[y][x] = wl['code']
        for _ in range(wl.get('smooth', 3)):
            old = [row[:] for row in T]
            for y in range(H):
                for x in range(W):
                    k = sum(old[yy][xx] == wl['code'] if 0 <= xx < W and 0 <= yy < H else 1 for yy in (y - 1, y, y + 1) for xx in (x - 1, x, x + 1))
                    if old[y][x] == wl['code'] and k <= 3: T[y][x] = R['base']
                    elif old[y][x] != wl['code'] and k >= 6 and not keep_open(x + .5, y + .5, gap): T[y][x] = wl['code']

    # Painted blobs: a floor laid at a set place, over clearings too (a frozen lake under the guardian's arena).
    for code, cx, cy, r in R.get('paint', []):
        n = Fbm(rng, W, H, 4, 2)
        for y in range(max(0, int(cy - r - 3)), min(H, int(cy + r + 4))):
            for x in range(max(0, int(cx - r - 3)), min(W, int(cx + r + 4))):
                if math.hypot(x + .5 - cx, y + .5 - cy) < r * (.8 + .4 * n.at(x, y)) and road_d.at(x + .5, y + .5) > main_w / 2 + .5: T[y][x] = code

    # Remove small floor leftovers: only large zones stay.
    despeckle(T, W, H, R.get('min_zone', 40), keep=''.join(c for c, *_ in R.get('pools', [])) + ''.join(c for c, *_ in R.get('paint', [])))
    if wl: despeckle(T, W, H, 6)  # and stray single wall squares

    # Where lava and water are, for objects that like to be near them.
    lava_d, water_d = DistField(W, H), DistField(W, H)
    for y in range(H):
        for x in range(W):
            if T[y][x] in LAVA_FLOORS: lava_d.d[y][x] = 0
            elif T[y][x] in 'gÍѮ': water_d.d[y][x] = 0
    for r in rivers: (lava_d if r['st'] == 'lava' else water_d).add(r['pts'], 6)
    for f in (lava_d, water_d):  # spread the zeros a few squares (cheap chamfer pass)
        for _ in range(2):
            for y in range(H):
                for x in range(W):
                    for nx, ny, c in ((x - 1, y, 1), (x, y - 1, 1), (x - 1, y - 1, 1.41), (x + 1, y - 1, 1.41)):
                        if 0 <= nx < W and 0 <= ny < H and f.d[ny][nx] + c < f.d[y][x]: f.d[y][x] = f.d[ny][nx] + c
            for y in range(H - 1, -1, -1):
                for x in range(W - 1, -1, -1):
                    for nx, ny, c in ((x + 1, y, 1), (x, y + 1, 1), (x + 1, y + 1, 1.41), (x - 1, y + 1, 1.41)):
                        if 0 <= nx < W and 0 <= ny < H and f.d[ny][nx] + c < f.d[y][x]: f.d[y][x] = f.d[ny][nx] + c

    # 7. Objects. Every solid one (tall, low or lava) keeps its circles apart from the others, off the road,
    # clearings, exits and rivers; decoration keeps off the road and rivers.
    placed = []  # solid circles (x, y, r)
    road_max = max(r['w'] for r in roads)

    def place(t, x, y, rot=0, opts=None, size=None, overlap=.1, allow_lava=False):
        o = {'id': oid(), 'k': 'p', 't': t, 'x': q4(x), 'y': q4(y), 'r': rot}
        if size: o['w'], o['h'] = size
        if opts: o.update(opts)
        w, h = foot(o)
        if not (0 <= o['x'] and o['x'] + w <= W and 0 <= o['y'] and o['y'] + h <= H): return False
        cx, cy = o['x'] + w / 2, o['y'] + h / 2
        cells = {T[int(yy)][int(xx)] for yy in (o['y'] + .1, o['y'] + h - .1, cy) for xx in (o['x'] + .1, o['x'] + w - .1, cx)}
        if cells & SOLID_FLOORS: return False
        if cells & LAVA_FLOORS and not allow_lava: return False
        if river_d.at(cx, cy) < river_w / 2 + max(w, h) / 2 + .3: return False
        cs = solid_circles(o)
        if cs:
            for x0, y0, r0, k in cs:
                if road_d.at(x0, y0) < road_max / 2 + r0 + .6 or in_clear(x0, y0, r0) or near_exit(x0, y0, 3): return False
                if any(math.hypot(x0 - px, y0 - py) < r0 + pr - overlap for px, py, pr in placed): return False
            placed.extend((x0, y0, r0) for x0, y0, r0, _ in cs)
        elif road_d.at(cx, cy) < road_max / 2 + .2: return False
        if o.get('w') == foot({'t': t})[0] and o.get('h') == foot({'t': t})[1]: o.pop('w'); o.pop('h')
        objects.append(o)
        return True

    def pick(types):
        t = rng.choices(types, [e[1] for e in types])[0]
        return t[0], (t[2] if len(t) > 2 else None)

    def mask_ok(grp, x, y, n):
        if n and n.at(x, y) < grp['thr']: return False
        if grp.get('on') and T[int(y)][int(x)] not in grp['on']: return False
        if grp.get('near_lava') and lava_d.at(x, y) > grp['near_lava']: return False
        if grp.get('near_water') and water_d.at(x, y) > grp['near_water']: return False
        if grp.get('off_road') and road_d.at(x, y) < grp['off_road']: return False
        if grp.get('far') and prog(x, y) < FAR: return False
        if grp.get('near') and prog(x, y) > FAR: return False
        return True

    # Formations first (they need room): a core of big rocks, smaller rocks around, sometimes a rubble pile.
    for fm in R.get('formations', []):
        n = Fbm(rng, W, H, fm.get('scale', 10)) if 'thr' in fm else None
        made = 0
        for _ in range(fm['count'] * 80):
            if made >= fm['count']: break
            x, y = 2 + rng.random() * (W - 4), 2 + rng.random() * (H - 4)
            if not mask_ok(fm, x, y, n) or road_d.at(x, y) < road_max / 2 + 3 or in_clear(x, y, 3) or near_exit(x, y, 5): continue
            core = 0
            for i in range(rng.randint(*fm.get('core_n', (1, 2)))):
                t, opts = pick(fm['core'])
                a, d = rng.random() * 6.28, (0 if i == 0 else 1.1 + rng.random() * .5)
                fw, fh = foot({'t': t})
                core += place(t, x + math.cos(a) * d - fw / 2, y + math.sin(a) * d - fh / 2, rng.randrange(4), opts, overlap=.3)
            if not core: continue
            made += 1
            for _ in range(rng.randint(*fm.get('ring_n', (3, 6)))):
                t, opts = pick(fm['ring'])
                a, d = rng.random() * 6.28, 1.4 + rng.random() * fm.get('spread', 1.4)
                place(t, x + math.cos(a) * d - .5, y + math.sin(a) * d - .5, rng.randrange(4), opts, overlap=.25)
            for t, opts, p in fm.get('extra', []):  # e.g. a rubble pile beside the formation
                if rng.random() < p:
                    a, d = rng.random() * 6.28, 2 + rng.random()
                    s = rng.choice([(2, 2), (3, 2), (2, 3), (3, 3)]) if t == 'ckFallRocks' else None
                    place(t, x + math.cos(a) * d - 1, y + math.sin(a) * d - 1, rng.randrange(4), opts, size=s, overlap=.3)

    # Then scattered objects: groves (with a noise mask), loose rocks, plants and decoration.
    for grp in R['scatter']:
        n = Fbm(rng, W, H, grp.get('scale', 8)) if 'thr' in grp else None
        target = int(W * H * grp['density'])
        made = 0
        for _ in range(target * 15):
            if made >= target: break
            x, y = rng.random() * W, rng.random() * H
            if not mask_ok(grp, x, y, n): continue
            t, opts = pick(grp['types'])
            size = None
            if t in grp.get('sizes', {}): size = rng.choice(grp['sizes'][t])
            made += place(t, x, y, rng.randrange(4) if grp.get('turn', True) else 0, opts, size, allow_lava=grp.get('in_lava', False))

    # 8. Check every clearing and exit can be reached on foot from the entry, without wading through lava.
    block = [[T[y][x] in SOLID_FLOORS or T[y][x] in LAVA_FLOORS for x in range(W)] for y in range(H)]
    br_d = DistField(W, H)
    for b in bridges: br_d.add(b['pts'], 4)
    for y in range(H):
        for x in range(W):
            if river_d.d[y][x] < 1.2 and not br_d.d[y][x] < 1.6: block[y][x] = True
    for px, py, pr in placed:
        if pr > .3: block[int(py)][int(px)] = True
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

    # 9. Write the map, in the Cartographer's own format. Rivers first, then the road (one path with branches), bridges on top.
    for r in rivers: objects.append({'id': oid(), 'k': 'r', 'st': r['st'], 'w': r['w'], 'pts': r['pts'], 'rg': 1, 'sd': rng.randrange(1, 9999)})
    road = {'id': oid(), 'k': 'r', 'st': R['road'], 'w': main_w, 'pts': roads[0]['pts'], 'rg': 1, 'sd': rng.randrange(1, 9999), 'nsh': 1}
    if len(roads) > 1:
        road['br'] = [r['pts'] for r in roads[1:]]
        road['bw'] = [r['w'] for r in roads[1:]]
    objects.append(road)
    for b in bridges: objects.append({'id': oid(), 'k': 'r', 'st': b['st'], 'w': b['w'], 'pts': b['pts'], 'sm': 0})
    for e in exits: objects.append({'id': oid(), 'k': 'p', 't': 'exit', 'x': e['x'], 'y': e['y'], 'w': e['w'], 'h': e['h'], 'lbl': e['id'], 'btn': 'Seguir el camino'})
    # Heights (v0.68, the Cartographer's 'el' and 'ck'): raised ground from blobs, each {x, y, r, lv, ck, stairs}. The edge
    # of a raised square is a cliff (ck '1' rock, '2' earth) except where the road crosses it, which becomes a slope
    # ('4'), so the road is always the way up. 'stairs' ('n', 'e', 's' or 'w') cuts stairs into that side of the blob.
    # Done last, so a map composed again with heights keeps every rock and clearing where it was.
    EL = [[0] * W for _ in range(H)]
    CK = [['0'] * W for _ in range(H)]
    CUT = [[False] * W for _ in range(H)]
    for hb in R.get('heights', []):
        hn = Fbm(random.Random(seed + hb['lv'] * 7 + int(hb['x'])), W, H, hb.get('scale', 6), 2)
        for y in range(H):
            for x in range(W):
                if math.hypot(x + .5 - hb['x'], y + .5 - hb['y']) < hb['r'] * (.85 + .3 * hn.at(x, y)) and EL[y][x] < hb['lv']:
                    EL[y][x] = hb['lv']
                    CK[y][x] = hb.get('ck', '1')
                    CUT[y][x] = hb.get('cut', False)
    for y in range(H):
        for x in range(W):
            if EL[y][x] and road_d.at(x + .5, y + .5) < road_max / 2 + 1.2:
                if CUT[y][x]: EL[y][x], CK[y][x] = 0, '0'
                else: CK[y][x] = '4'
    for hb in R.get('heights', []):
        side = hb.get('stairs')
        if not side: continue
        cx, cy = int(hb['x']), int(hb['y'])
        dx, dy = {'e': (1, 0), 'w': (-1, 0), 's': (0, 1), 'n': (0, -1)}[side]
        x, y = cx, cy
        while 0 <= x + dx < W and 0 <= y + dy < H and EL[y + dy][x + dx] >= hb['lv']: x, y = x + dx, y + dy
        objects.append({'id': oid(), 'k': 'p', 't': 'ckStairs', 'x': x, 'y': y, 'r': {'e': 3, 'w': 1, 's': 0, 'n': 2}[side], 'h': hb['lv'] + 1})
    now = int(time.time() * 1000)
    doc = {'app': 'cartografo-de-mazmorras', 'version': 1, 'name': R['title'], 'w': W, 'h': H, 'terrain': ''.join(''.join(r) for r in T),
           'fog': '', 'objects': objects, 'order': 1, 'combat': {'on': False, 'round': 1, 'turn': None}, 'light': {'dark': False, 'auto': True},
           'floor0': 'Planta baja', 'grid': True, 'amb': {'wind': .7}, 'blend': 1, 'foam': 1, 'createdAt': now, 'updatedAt': 0}
    if any(any(r) for r in EL):
        doc['el'] = ''.join(str(v) for r in EL for v in r)
        doc['ck'] = ''.join(''.join(r) for r in CK)
        # half squares on the peak of each cliff step (Cartographer v948 'lk'), so round terraces don't come out
        # stair-stepped. Only drawing: the game still counts the whole square at its level.
        L = lambda x, y: EL[y][x] if 0 <= x < W and 0 <= y < H else 9
        lk = {}
        for y in range(H):
            for x in range(W):
                v = EL[y][x]
                if not v or CK[y][x] not in '123': continue
                for i, (dx, dy) in enumerate([(-1, -1), (1, -1), (1, 1), (-1, 1)]):
                    if L(x + dx, y) < v and L(x, y + dy) < v and L(x + dx, y + dy) < v and L(x - dx, y) == v and L(x, y - dy) == v:
                        lk[f'd{x},{y}'] = {'hc': T[y + dy][x], 'hd': i}
        if lk: doc['lk'] = lk
    os.makedirs('maps', exist_ok=True)
    json.dump(doc, open(f'maps/{name}.carto.json', 'w'), ensure_ascii=False)
    layout = {'w': W, 'h': H, 'seed': seed, 'exits': exits, 'clearings': [c for c in clear if not c.get('boss') and not c.get('site')],
              'boss': next((c for c in clear if c.get('boss')), None)}
    # Sites: fixed clearings kept for something the game places (a building from a scene, a future town), by name.
    sites = {c['site']: c for c in clear if c.get('site')}
    if sites: layout['sites'] = sites
    json.dump(layout, open(f'maps/{name}.layout.json', 'w'), indent=1)
    from collections import Counter
    kinds = Counter(k for o in objects if o['k'] == 'p' for *_, k in solid_circles(o))
    print(f'{name}: {W}x{H}, {len(objects)} objects (solid circles: {kinds[TALL]} tall, {kinds[LOW]} low, {kinds[LAVA]} lava, {kinds[ICE]} ice), '
          f'{len(roads) - 1} branches, {len(rivers)} rivers, {len(bridges)} bridges, {len(layout["clearings"])} clearings; '
          f'floors {Counter(doc["terrain"]).most_common(6)}')


# ---------------------------------------------------------------- recipes
# Coordinates are in map squares.
#   zones: (floor, noise scale, threshold[, (row0, row1)]): large areas of another floor; keep to one or two.
#   road: the path style of the main road and all its branches. roads: w = width, way = waypoints;
#     a branch starts 'at' a fraction along road 'from'.
#   formations: core (big rocks) with a ring of smaller ones; types are (object, weight[, options]).
#   scatter: types with weights, density per square, optional noise mask (thr, scale), 'on' floors,
#     near_lava / near_water (squares), sizes for stretchable objects.
GREY, RED = {'rock': 'grey'}, {'rock': 'red'}
# Each area starts gentle near the village (its entry) and gets dangerous towards its dungeon (the far end of the
# main road): lava, deep water, pits and cliffs only appear past `far` (0.5 = halfway).
RECIPES = {
    'cinder': {  # fire, east of Hollowmere: barren ash and dead trees first, lava near the Ember Forge
        'title': 'Cinder Road', 'w': 100, 'h': 60, 'base': 'S', 'seed': 4101, 'far': .5,
        'zones': [{'code': 'T', 'scale': 16, 'thr': .55, 'far': True}],
        'road': 'dirt',
        'roads': [
            {'w': 2.5, 'way': [(0, 30), (18, 36), (38, 27), (58, 33), (78, 28), (100, 31)], 'amp': 3},
            {'w': 1.5, 'from': 0, 'at': .3, 'way': [(0, 0), (30, 46), (38, 52)], 'amp': 1.5},
            {'w': 1.5, 'from': 0, 'at': .55, 'way': [(0, 0), (56, 14), (50, 6)], 'amp': 1.5},
        ],
        'rivers': [{'st': 'lava', 'w': 3, 'way': [(72, 0), (70, 22), (76, 42), (73, 60)]}],
        'bridge': 'bridgeS',
        'fixed': [{'x': 89, 'y': 31, 'r': 6, 'boss': True}],
        'clearings': 15,
        'pools': [('h', 7, 2, 4, True)],
        'walls': {'code': '9', 'sides': 'ns', 'depth': (1, 6), 'scale': 14},
        'exits': [{'id': 'hub', 'road': 0, 'end': False}, {'id': 'forge', 'road': 0}],
        'formations': [
            {'count': 40, 'core': [('bigRockA', 3), ('sfBoulder', 3, GREY), ('sfBoulder', 1, RED), ('bigRockB', 2)], 'core_n': (2, 3),
             'ring': [('rock', 3), ('shGlBoulders', 2), ('sfAlienRock', 2, GREY), ('sfObsidian', 1)], 'ring_n': (4, 8),
             'extra': [('ckFallRocks', None, .45), ('sfRockSpire', GREY, .3)]},
            {'count': 10, 'core': [('sfObsidian', 1)], 'core_n': (1, 1), 'ring': [('sfObsidian', 2), ('rock', 1)], 'ring_n': (2, 4), 'spread': .8, 'far': True},
        ],
        'scatter': [
            {'types': [('bareTree', 2), ('bareTreeA', 2), ('bareLobed', 1)], 'density': .02, 'thr': .5, 'scale': 12, 'near': True},
            {'types': [('bareTree', 2), ('bareTreeA', 1)], 'density': .004},
            {'types': [('rock', 3), ('shGlBoulders', 2), ('bigRockB', 1), ('sfBoulder', 1, GREY)], 'density': .006},
            {'types': [('sfLavaVent', 2), ('embers', 3), ('dwLavaPit', 1)], 'density': .03, 'near_lava': 2.5, 'sizes': {'embers': [(1, 1), (2, 2), (2, 1)]}},
            {'types': [('deadShrub', 3), ('bones', 1), ('pebbles', 2), ('twigs', 1)], 'density': .02},
            {'types': [('sfLavaCrack', 2), ('smoke', 1)], 'density': .006, 'far': True},
        ],
    },
    'marsh': {  # water, south of Hollowmere: meadows and shallow bog first, deep ponds and cursed trees near the Drowned Archive
        'title': 'Saltmarsh', 'w': 100, 'h': 60, 'base': 'P', 'seed': 5207, 'far': .5,
        'zones': [{'code': 'Ѯ', 'scale': 16, 'thr': .55}],
        'road': 'logsO',
        'roads': [
            {'w': 2, 'way': [(14, 0), (20, 16), (40, 28), (62, 22), (80, 38), (100, 44)], 'amp': 3},
            {'w': 1.5, 'from': 0, 'at': .35, 'way': [(0, 0), (30, 46), (24, 54)], 'amp': 1.5},
            {'w': 1.5, 'from': 0, 'at': .6, 'way': [(0, 0), (70, 10), (76, 5)], 'amp': 1.5},
            {'w': 1.5, 'from': 0, 'at': .14, 'way': [(0, 0), (10, 28), (0, 36)], 'amp': 1.5},  # west to Rimewater
        ],
        'rivers': [{'st': 'foul', 'w': 3, 'way': [(50, 0), (47, 22), (54, 42), (50, 60)]}],
        'bridge': 'bridgeW',
        'fixed': [{'x': 88, 'y': 42, 'r': 6, 'boss': True}],
        'clearings': 15,
        'pools': [('g', 8, 2, 4.5, True), ('g', 2, 1.5, 2.5)],
        'exits': [{'id': 'hub', 'road': 0, 'end': False}, {'id': 'archive', 'road': 0}, {'id': 'rime', 'road': 3}],
        'formations': [
            {'count': 10, 'core': [('bigRockA', 2, {'moss': 'a'}), ('bigRockA', 1, {'moss': 'b'})], 'core_n': (1, 2),
             'ring': [('stump', 2), ('rock', 1), ('mushroomPatch', 2)], 'ring_n': (2, 4)},
        ],
        'scatter': [
            {'types': [('willowTop', 3), ('treeA', 3), ('lobed', 1)], 'density': .03, 'thr': .55, 'scale': 10, 'near': True},
            {'types': [('willowTop', 2), ('cursedTree', 2), ('cursedTreeA', 2), ('cursedLobed', 1)], 'density': .035, 'thr': .55, 'scale': 10, 'far': True},
            {'types': [('treeA', 1), ('willowTop', 1)], 'density': .004},
            {'types': [('stump', 3), ('hollowLog', 2), ('log', 1), ('fallenWillow', 1)], 'density': .006},
            {'types': [('reeds', 6), ('fern', 1), ('bramble', 1), ('grassDense', 2), ('tallGrass', 2)], 'density': .07, 'turn': False},
            {'types': [('reeds', 4), ('lilyPads', 2)], 'density': .03, 'near_water': 1.5, 'turn': False},
            {'types': [('lilyPads', 3), ('swampBubbles', 2), ('swampGas', 1), ('dragonfly', 1), ('frog', 1)], 'density': .02, 'on': 'Ѯ', 'turn': False},
            {'types': [('mushrooms', 2), ('mushroomPatch', 2)], 'density': .005},
        ],
    },
    'crag': {  # wind, west of Hollowmere: open hillside first, cliffs, snow and a chasm near the Sky Spire
        'title': 'Stormcrag', 'w': 100, 'h': 60, 'base': 'd', 'seed': 6313, 'far': .5,
        'zones': [{'code': 's', 'scale': 9, 'thr': .42, 'band': (0, 17), 'far': True}],
        'road': 'gravel',
        'roads': [
            {'w': 2, 'way': [(100, 30), (82, 26), (62, 35), (42, 27), (22, 33), (0, 30)], 'amp': 3},
            {'w': 1.5, 'from': 0, 'at': .3, 'way': [(0, 0), (68, 46), (64, 54)], 'amp': 1.5},
            {'w': 1.5, 'from': 0, 'at': .6, 'way': [(0, 0), (40, 14), (36, 8)], 'amp': 1.5},  # extend.py takes it on to the Sunward Rise
            {'w': 1.5, 'from': 0, 'at': .8, 'way': [(0, 0), (17, 46), (14, 60)], 'amp': 1.5},  # down to Rimewater
        ],
        'rivers': [{'st': 'chasm', 'w': 1.5, 'way': [(30, 0), (28, 22), (33, 42), (30, 60)], 'amp': 2}],
        'bridge': 'bridgeW',
        'fixed': [{'x': 11, 'y': 30, 'r': 6, 'boss': True}],
        'clearings': 15,
        'walls': {'code': '9', 'sides': 'ns', 'depth': (2, 10), 'outcrop': .72, 'scale': 12, 'road_gap': 3, 'far': True},
        'exits': [{'id': 'hub', 'road': 0, 'end': False}, {'id': 'spire', 'road': 0}, {'id': 'rime', 'road': 3}],
        'formations': [
            {'count': 22, 'core': [('bigRockA', 3), ('bigRockB', 2), ('glMenhir', 1)], 'core_n': (1, 3),
             'ring': [('rock', 3), ('shGlBoulders', 2), ('snowRock', 1)], 'ring_n': (3, 6), 'extra': [('ckFallRocks', None, .4)]},
        ],
        'scatter': [
            {'types': [('pine', 5), ('barePineTop', 2)], 'density': .035, 'thr': .55, 'scale': 10},
            {'types': [('pine', 1)], 'density': .003},
            {'types': [('rock', 3), ('cairn', 1), ('stump', 1)], 'density': .006},
            {'types': [('grassTuft', 4), ('pebbles', 3), ('twigs', 1)], 'density': .03, 'turn': False},
            {'types': [('snowDrift', 2), ('snowRock', 1)], 'density': .02, 'on': 's'},
        ],
    },
    'rime': {  # frost (water + wind), the first area of the second ring: south of Stormcrag, west of the Saltmarsh.
        # A frozen lake you slide on, with the guardian's arena out on the ice; a frozen river feeding it; ice walls.
        'title': 'Rimewater', 'w': 100, 'h': 60, 'base': 's', 'seed': 8521, 'far': .5,
        'zones': [{'code': 'Ü', 'scale': 14, 'thr': .52}],
        'road': 'trail',
        'roads': [
            {'w': 2, 'way': [(30, 0), (34, 16), (52, 26), (72, 22), (88, 34), (100, 38)], 'amp': 3},
            {'w': 1.5, 'from': 0, 'at': .35, 'way': [(0, 0), (44, 44), (40, 54)], 'amp': 1.5},
            {'w': 1.5, 'from': 0, 'at': .7, 'way': [(0, 0), (78, 10), (84, 6)], 'amp': 1.5},
        ],
        'rivers': [{'st': 'frozen', 'w': 3, 'way': [(0, 12), (10, 24), (16, 34)], 'amp': 2}],
        'bridge': 'bridgeW',
        'paint': [('t', 20, 44, 11), ('t', 66, 46, 5), ('t', 86, 14, 4)],
        'fixed': [{'x': 20, 'y': 44, 'r': 7, 'boss': True}],
        'clearings': 14,
        'walls': {'code': '0', 'sides': 'ws', 'depth': (1, 6), 'scale': 12},
        'exits': [{'id': 'crag', 'road': 0, 'end': False}, {'id': 'marsh', 'road': 0}],
        'formations': [
            {'count': 22, 'core': [('iceSpire', 2), ('bigRockA', 1, {'rsnow': 'lots'}), ('snowRock', 1)], 'core_n': (1, 2),
             'ring': [('iceBlock', 3), ('iceSpikes', 2), ('snowRock', 2), ('iceShard', 2)], 'ring_n': (3, 6)},
        ],
        'scatter': [
            {'types': [('pine', 5, {'rsnow': 'lots'}), ('barePineTop', 2)], 'density': .035, 'thr': .55, 'scale': 10},
            {'types': [('pine', 1, {'rsnow': 'some'})], 'density': .003},
            {'types': [('frostedBush', 3), ('snowDrift', 2), ('snowDriftLong', 1), ('snowMound', 2), ('snowPatch', 1)], 'density': .03},
            {'types': [('iceCrack', 3), ('frozenPuddle', 1)], 'density': .02, 'on': 't'},
            {'types': [('iceShard', 2), ('snowHare', 1)], 'density': .004},
        ],
    },
    'quarry': {  # earth, north of Hollowmere: dry meadows first, then the old quarry: cracked ground, pits, cliffs and rubble
        'title': 'Greystone Quarry', 'w': 100, 'h': 60, 'base': 'ü', 'seed': 7411, 'far': .45,
        'zones': [{'code': 'l', 'scale': 14, 'thr': .45, 'far': True}],
        'road': 'cobble',
        'roads': [
            {'w': 2, 'way': [(80, 60), (76, 44), (58, 36), (40, 40), (22, 30), (0, 26)], 'amp': 3},
            {'w': 1.5, 'from': 0, 'at': .3, 'way': [(0, 0), (82, 24), (88, 14)], 'amp': 1.5},
            {'w': 1.5, 'from': 0, 'at': .55, 'way': [(0, 0), (44, 52), (38, 56)], 'amp': 1.5},
        ],
        'fixed': [{'x': 11, 'y': 26, 'r': 6, 'boss': True}],
        # the cutting (v0.75): the old road runs between two quarried rock walls (ck '5', the Cartographer's quarry face, v972), where the rockslide falls on it
        # ('cut': the road is cut through the rock instead of climbing it, so the walls stand at its sides)
        'heights': [{'x': 71, 'y': 47.5, 'r': 3.5, 'lv': 2, 'ck': '5', 'cut': True}, {'x': 71.5, 'y': 52, 'r': 3.5, 'lv': 2, 'ck': '5', 'cut': True},
                    {'x': 81, 'y': 44, 'r': 3.5, 'lv': 2, 'ck': '5', 'cut': True}, {'x': 81.5, 'y': 48.5, 'r': 3.5, 'lv': 2, 'ck': '5', 'cut': True},
                    {'x': 82, 'y': 53, 'r': 3, 'lv': 2, 'ck': '5', 'cut': True}],
        'clearings': 15,
        'pools': [('Í', 6, 2, 4, True)],  # flooded quarry pits
        'walls': {'code': '9', 'sides': 'nw', 'depth': (1, 7), 'scale': 12, 'road_gap': 3},
        'exits': [{'id': 'hub', 'road': 0, 'end': False}, {'id': 'deep', 'road': 0}],
        'formations': [
            {'count': 34, 'core': [('bigRockA', 3), ('bigRockB', 2), ('rockSlab', 1)], 'core_n': (1, 3),
             'ring': [('rock', 3), ('shGlBoulders', 3), ('cairn', 1)], 'ring_n': (3, 7), 'extra': [('ckFallRocks', None, .5)]},
            {'count': 14, 'core': [('ckFallRocks', 1)], 'core_n': (1, 1), 'ring': [('rock', 2), ('shGlBoulders', 2)], 'ring_n': (2, 4), 'far': True},
        ],
        'scatter': [
            {'types': [('treeA', 2), ('lobed', 1), ('bareTreeA', 1)], 'density': .02, 'thr': .55, 'scale': 10, 'near': True},
            {'types': [('rock', 3), ('shGlBoulders', 2), ('stump', 1)], 'density': .006},
            {'types': [('grassTuft', 4), ('tallGrass', 2), ('pebbles', 2)], 'density': .04, 'turn': False, 'near': True},
            {'types': [('pebbles', 3), ('twigs', 1), ('bones', 1)], 'density': .02, 'turn': False, 'far': True},
        ],
    },
}

RECIPES['rise'] = {  # the Sunward Rise (v0.66), north of Stormcrag: high meadows where the guild of light keeps its tower.
    # A paved road climbs from Stormcrag to the tower's site; the open ground east of it is kept for the town that comes later.
    'title': 'The Sunward Rise', 'w': 70, 'h': 50, 'base': 'ü', 'seed': 9137, 'far': .5,
    'zones': [{'code': 'd', 'scale': 12, 'thr': .5}],
    'road': 'cobble',
    'roads': [
        {'w': 2, 'way': [(37, 50), (34, 40), (38, 30), (34, 22)], 'amp': 2},
        {'w': 1.5, 'from': 0, 'at': .7, 'way': [(0, 0), (46, 26), (52, 24)], 'amp': 1},  # toward the town's ground
    ],
    'fixed': [{'x': 34, 'y': 15, 'r': 7, 'site': 'tower'}, {'x': 56, 'y': 20, 'r': 9, 'site': 'town'}],
    # the tower stands on the top of the rise (v0.68): two terraces, the paved road climbing them
    'heights': [{'x': 34, 'y': 15, 'r': 13, 'lv': 1, 'ck': '2'}, {'x': 34, 'y': 15, 'r': 8.5, 'lv': 2, 'ck': '1'},
                {'x': 12, 'y': 36, 'r': 4, 'lv': 1, 'ck': '1', 'stairs': 'e'}],
    'clearings': 9,
    'walls': {'code': '9', 'sides': 'nw', 'depth': (1, 6), 'scale': 12, 'road_gap': 3},
    'exits': [{'id': 'crag', 'road': 0, 'end': False}],
    'formations': [
        {'count': 12, 'core': [('bigRockA', 2), ('glMenhir', 1)], 'core_n': (1, 2),
         'ring': [('rock', 3), ('shGlBoulders', 2)], 'ring_n': (2, 5)},
    ],
    'scatter': [
        {'types': [('pine', 3), ('treeA', 2)], 'density': .02, 'thr': .58, 'scale': 10},
        {'types': [('rock', 2), ('cairn', 1)], 'density': .004},
        {'types': [('grassTuft', 4), ('tallGrass', 3), ('pebbles', 1)], 'density': .05, 'turn': False},
    ],
}

RECIPES['gallows'] = {  # Gallows Crag (v0.67), hidden south of Saltmarsh behind the reeds: where the dark guild hides.
    # Bog at the foot, where the hidden way comes in; a trail climbs between rock walls to the ruined keep on the crag.
    'title': 'Gallows Crag', 'w': 60, 'h': 50, 'base': 'd', 'seed': 6661, 'far': .5,
    'zones': [{'code': 'Ѯ', 'scale': 10, 'thr': .45, 'band': (0, 14)}],
    'road': 'trail',
    'roads': [
        {'w': 1.5, 'way': [(24, 0), (28, 12), (22, 22), (32, 30), (30, 36)], 'amp': 2},
    ],
    'fixed': [{'x': 30, 'y': 40, 'r': 7, 'site': 'keep'}],
    # the keep on its crag (v0.68): two rock terraces the trail winds up; a lookout rock with stairs cut into it
    'heights': [{'x': 30, 'y': 40, 'r': 13, 'lv': 1, 'ck': '1'}, {'x': 30, 'y': 40, 'r': 9, 'lv': 2, 'ck': '1'},
                {'x': 12, 'y': 22, 'r': 3.5, 'lv': 2, 'ck': '1', 'stairs': 'e'}],
    'clearings': 7,
    'walls': {'code': '9', 'sides': 'esw', 'depth': (2, 8), 'outcrop': .7, 'scale': 10, 'road_gap': 3},
    'exits': [{'id': 'marsh', 'road': 0, 'end': False}],
    'formations': [
        {'count': 8, 'core': [('bigRockB', 2), ('bigRockA', 1)], 'core_n': (1, 2),
         'ring': [('rock', 3), ('bones', 1)], 'ring_n': (2, 4)},
    ],
    'scatter': [
        {'types': [('cursedTree', 2), ('bareTree', 2), ('bareTreeA', 1)], 'density': .02, 'thr': .55, 'scale': 9},
        {'types': [('deadShrub', 3), ('bones', 1), ('stump', 1)], 'density': .012},
        {'types': [('reeds', 4), ('swampGas', 1)], 'density': .02, 'band': (0, 12)},
        {'types': [('pebbles', 2), ('twigs', 1)], 'density': .03, 'turn': False},
    ],
}

if __name__ == '__main__':
    name = sys.argv[1]
    R = RECIPES[name]
    compose(name, R, int(sys.argv[2]) if len(sys.argv) > 2 else R['seed'])

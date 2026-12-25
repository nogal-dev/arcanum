"""Stoneheart Deep's floor (v0.87): the galleries are carved out of the rock by the shapes below, with uneven edges.
Writes godot/zones/deep.json (solids, heights) and, with the Cartographer (v987+), the pictures of the two floors:
its mountain as walls, its picked rock underfoot, rubble along the walls and the worn ways (tools/carto/deep.cjs).
Positions are in squares and match godot/data/deep_data.gd; docs/stoneheart-deep.md has the plan.

    python tools/carto/deep.py [<cartografo.html>]      (without it, the pictures stay as they are)
"""
import json, os, subprocess, sys
import numpy as np
from PIL import Image

W, H, T, PX = 120, 96, 48, 48
APP = sys.argv[1] if len(sys.argv) > 1 else None
Image.MAX_IMAGE_PIXELS = None
rng = np.random.default_rng(87)

# open ground: thick lines (points, half width), circles, boxes with round corners
LINES = [([(60, 50), (60, 97)], 2.9),                       # the way in
         ([(50, 48), (22, 48)], 2.7), ([(70, 48), (98, 48)], 2.7),   # west and east
         ([(25, 47), (25, 34)], 2.7), ([(95, 47), (95, 32)], 2.7),   # to the balance and to the props
         ([(25, 49), (25, 60)], 2.5), ([(83, 49), (83, 58)], 2.5),   # to the golems and to the track
         ([(45, 69.5), (53, 55.5)], 1.9), ([(75, 69.5), (67, 55.5)], 1.9),   # and their shortcuts
         ([(98, 48), (105, 48)], 1.6),                              # behind the sand counterweight
         ([(40, 30.5), (53, 42)], 1.9), ([(80, 30.5), (67, 42)], 1.9)]   # shortcuts
CIRCLES = [(60, 48, 13), (60, 80, 6.5), (36, 48, 5.5), (84, 47, 5), (95, 20, 13.5), (85, 24, 9), (105, 25, 9), (97, 47.6, 3.9), (109, 48, 4.6)]
BOXES = [(6, 6, 44, 38, 5),
         (7, 57.1, 42.6, 62.5, 1), (30, 54.2, 32.8, 58, .8), (35.4, 54.2, 38.2, 58, .8), (14, 54.2, 16.8, 58, .8),   # the boulder's corridor, its niches
         (35, 61, 39.6, 67, .8), (7, 65.6, 47, 90, 4), (72.4, 56, 114, 90.4, 3)]                               # the golems, the track
LEDGE = (4, 4, 46, 14)     # the balance's high side, one level up
STEADY = [(10, 14, 42, 38), (90, 36, 100, 42), (6, 53, 45, 67), (74, 58, 113, 89), (95, 44, 107, 52)]
GAP = [(94, 54.6), (93.7, 58), (94.2, 63.5), (94, 70), (94, 78), (94.4, 84), (93.8, 94)]; GAP_W = 3   # as in cross_data.gd   # where edges must not wander


def field(n):
    """How far inside the open ground each point of an n-per-square grid is (squares; below 0, rock)."""
    y, x = np.mgrid[0:H * n, 0:W * n]
    x, y = (x + .5) / n, (y + .5) / n
    f = np.full(x.shape, -9.)
    for pts, hw in LINES:
        for (ax, ay), (bx, by) in zip(pts, pts[1:]):
            dx, dy = bx - ax, by - ay
            t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
            f = np.maximum(f, hw - np.hypot(x - ax - t * dx, y - ay - t * dy))
    for cx, cy, r in CIRCLES: f = np.maximum(f, r - np.hypot(x - cx, y - cy))
    for x0, y0, x1, y1, r in BOXES:
        qx, qy = np.abs(x - (x0 + x1) / 2) - (x1 - x0) / 2 + r, np.abs(y - (y0 + y1) / 2) - (y1 - y0) / 2 + r
        f = np.maximum(f, r - np.hypot(np.maximum(qx, 0), np.maximum(qy, 0)) - np.minimum(np.maximum(qx, qy), 0))
    k = np.ones(x.shape)
    for x0, y0, x1, y1 in STEADY:
        k = np.minimum(k, np.clip(np.maximum(np.maximum(x0 - x, x - x1), np.maximum(y0 - y, y - y1)) / 2, .25, 1))
    return f + k * (up(NOISE[0], n) * .75 + up(NOISE[1], n) * .35)


def up(a, n):
    return np.asarray(Image.fromarray(a.astype('f4')).resize((W * n, H * n), Image.BICUBIC))


NOISE = [rng.uniform(-1, 1, (H // 3, W // 3)), rng.uniform(-1, 1, (H, W))]


def solids():
    """Rock as boxes, from a grid of half squares: runs in each row, joined with the same run in the rows above."""
    rock = field(2) <= 0
    rects, live = [], {}
    for j in range(rock.shape[0]):
        row, i, now = rock[j], 0, {}
        while i < rock.shape[1]:
            if not row[i]: i += 1; continue
            k = i
            while k < rock.shape[1] and row[k]: k += 1
            now[(i, k)] = live.get((i, k), j); i = k
        for (a, b), top in live.items():
            if (a, b) not in now: rects.append([a * 24, top * 24, (b - a) * 24, (j - top) * 24, 0])
        live = now
    for (a, b), top in live.items(): rects.append([a * 24, top * 24, (b - a) * 24, (rock.shape[0] - top) * 24, 0])
    return rects


def grain(scale, seed, n):
    r = np.random.default_rng(seed)
    a = r.uniform(-1, 1, (int(H * scale), int(W * scale)))
    return np.asarray(Image.fromarray(a.astype('f4')).resize((W * n, H * n), Image.BICUBIC))


def gap(x, y):
    """Distance to the chasm's middle line, and how far along it (0 to 1)."""
    best, out, run = np.full(x.shape, 1e9), np.zeros(x.shape), 0
    for (ax, ay), (bx, by) in zip(GAP, GAP[1:]):
        dx, dy = bx - ax, by - ay
        L = np.hypot(dx, dy)
        t = np.clip(((x - ax) * dx + (y - ay) * dy) / L ** 2, 0, 1)
        q = np.hypot(x - ax - t * dx, y - ay - t * dy)
        near = q < best
        best[near] = q[near]; out[near] = (run + t * L)[near]; run += L
    return best, out / run


def shore():
    """Distances to the chasm's edge for the glow while you conjure, as tools/carto/shores.py makes for the outdoor maps."""
    y, x = np.mgrid[0:H * 16, 0:W * 16]
    d, along = gap((x + .5) / 16, (y + .5) / 16)
    # (it ends where the floor does)
    s = np.minimum(GAP_W / 2 - d, up(field(4), 16)) * T
    im = np.clip(128 + s / 160 * 127, 0, 255).round().astype('u1')
    Image.fromarray(np.dstack([im, (along * 255).round().astype('u1'), im * 0])).save('godot/assets/shores/deep1.png', optimize=True)


def outline(name):
    """The rock's outline for the Cartographer's mountain, in quarters of a square: 0 floor, 1 rock, 2 ledge, 3 chasm."""
    q = 4
    f = field(q)
    y, x = np.mgrid[0:H * q, 0:W * q]
    x, y = (x + .5) / q, (y + .5) / q
    d, _ = gap(x, y)
    rock = f <= 0
    m = np.zeros(f.shape, 'u1')
    m[(x > LEDGE[0]) & (x < LEDGE[2]) & (y < LEDGE[3] + .3 * grain(.45, 6, q))] = 2     # (broken edges: they are rock)
    m[d < GAP_W / 2 + .3 * grain(.6, 8, q)] = 3
    m[rock] = 1
    # a whole square is the mountain only if the ring of quarters round it is rock too (its softened outline would leave a black tooth)
    r = np.pad(rock, 1, constant_values=True)
    full = [''.join('9' if r[j * q:j * q + q + 2, i * q:i * q + q + 2].all() else ',' for i in range(W)) for j in range(H)]
    json.dump({'app': 'cartografo-de-mazmorras', 'version': 1, 'name': name, 'w': W, 'h': H, 'terrain': ''.join(full), 'objects': [], 'nols': 1,
               'mtn': 1, 'mtnDark': 1, 'mtnPal': 'brown', 'mtnFine': {'q': q, 'cells': ''.join(map(str, m.ravel()))}}, open(f'test/deep/{name}.json', 'w'))


def mask(a): return Image.fromarray((np.clip(a, 0, 1) * 255).astype('u1')).resize((W * PX, H * PX), Image.BICUBIC)


def picture(name, worn):
    """Floors under walls: rubble thick against the rock and thinning out, the worn ways along the lines feet and rails took."""
    os.makedirs('test/deep', exist_ok=True)
    outline(name)
    subprocess.run(['node', 'tools/carto/deep.cjs', APP, str(PX), name], check=True, timeout=170)
    pic = lambda k: Image.open(f'test/deep/{name}-{k}.png').convert('RGBA')
    im = pic('rock')
    n = 8
    f = field(n)
    near = 1.15 + .9 * grain(.35, 11, n) + .35 * grain(1.3, 12, n)     # how far from the rock the rubble reaches, here
    rubble = pic('rubble')
    rubble.putalpha(Image.composite(rubble.getchannel('A'), Image.new('L', rubble.size, 0), mask((near - f) / .5)))
    im.alpha_composite(rubble)
    y, x = np.mgrid[0:H * n, 0:W * n]
    x, y = (x + .5) / n, (y + .5) / n
    for k in 'hv':
        m = np.zeros(f.shape)
        for pts, hw in worn:
            for (ax, ay), (bx, by) in zip(pts, pts[1:]):
                dx, dy = bx - ax, by - ay
                if (abs(dx) >= abs(dy)) != (k == 'h'): continue
                t = np.clip(((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy), 0, 1)
                m = np.maximum(m, (hw + .5 * grain(.5, 13, n) - np.hypot(x - ax - t * dx, y - ay - t * dy)) / .8)
        way = pic('worn' + k)
        way.putalpha(Image.composite(way.getchannel('A'), Image.new('L', way.size, 0), mask(np.minimum(m, 1) * .85)))
        im.alpha_composite(way)
    im.alpha_composite(pic('walls'))
    im.convert('RGB').save(f'godot/assets/deep/{name}.webp', quality=88)


if __name__ == '__main__':
    rects = solids()
    cells = [1 if LEDGE[0] <= x < LEDGE[2] and y < LEDGE[3] else 0 for y in range(H) for x in range(W)]
    json.dump({'img': 'res://assets/deep/floor.webp', 'w': W * T, 'h': H * T, 'rects': rects, 'circles': [],
               'heights': {'w': W, 'h': H, 'cells': cells, 'open': '', 'ramps': [], 'diag': {}}},
              open('godot/zones/deep.json', 'w'), separators=(',', ':'))
    if APP: picture('floor', [(p, w * .45) for p, w in LINES] + [([(9, 59.8), (41, 59.8)], 1.2), ([(75, 48), (75, 59)], 1.0)])
    shore()
    print(len(rects), 'boxes of rock')

    # the Stoneheart's hall, under the slab (data/heart_data.gd)
    W, H = 46, 48
    LINES = [([(23, 38), (23, 49)], 2.8)]
    CIRCLES = [(23, 23, 17.4), (9, 14, 4), (38, 31, 4), (34, 8, 3.4)]
    BOXES, STEADY, LEDGE, GAP = [], [], (0, 0, 0, 0), [(-90, 0), (-90, 9)]
    NOISE = [rng.uniform(-1, 1, (H // 3, W // 3)), rng.uniform(-1, 1, (H, W))]
    rects = solids()
    json.dump({'img': 'res://assets/deep/heart.webp', 'w': W * T, 'h': H * T, 'rects': rects, 'circles': []}, open('godot/zones/deepboss.json', 'w'), separators=(',', ':'))
    if APP: picture('heart', [([(23, 47), (23, 34)], 1.3)])
    print(len(rects), 'boxes of rock in the hall')

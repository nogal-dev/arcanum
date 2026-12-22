"""The Drowned Archive's floors (v0.91, v0.93) and its master's hall (v0.94), in stand-in art until the Cartographer's pieces come: built from
boxes of floor at three levels (0 the drowned bottom, 1 a step, 2 dry even at high tide; the third floor has a fourth, 3,
the quay over the canal), stairs and bookcases. Writes godot/zones/archive1.json to archive3.json and archiveboss.json (solids, heights) and their pictures, godot/assets/archive/*.webp.
Positions are in squares and match godot/data/archive_data.gd; docs/drowned-archive.md has the plan.

    python tools/carto/archive.py
"""
import json
import numpy as np
from PIL import Image

T, PX = 48, 28
WALL = 3          # rock and bookcases stand above any water (a floor may have its own)

# floors: (x0, y0, x1, y1, level); stairs: (x, y, dx, dy[, level]), a square at level 1 (or that one) that goes up along (dx, dy);
# cases: bookcases, tall; rails: low, magic crosses them; wells: where stairs lead to the other floor (picture only)
UPPER = {
    'w': 100, 'h': 64, 'name': 'archive1', 'seed': 91,
    'floors': [(15, 60, 21, 64, 2), (6, 44, 30, 60, 2), (15, 40, 21, 44, 2),          # the way in, the hall, the passage
               (6, 30, 42, 40, 2), (6, 16, 42, 30, 0), (6, 8, 42, 16, 2),             # the scriptorium: shelf, pool, gallery
               (42, 10, 46, 14, 2), (46, 6, 60, 26, 2),                               # the west stairs
               (48, 26, 52, 48, 2), (30, 48, 52, 53, 2),                              # the shortcut back to the hall
               (60, 9, 62, 23, 2), (62, 4, 68, 60, 0), (68, 9, 70, 23, 2),            # the sunken nave between two balconies
               (70, 6, 84, 26, 2), (84, 14, 90, 18, 2)],                              # the east stairs, and on
    'stairs': [(9, 30, 0, 1), (10, 30, 0, 1)],
    'cases': [(6, 44, 13, 45.4), (23, 44, 30, 45.4), (6, 47, 7.4, 58), (24, 56.6, 30, 58), (9.5, 49, 14, 50.4), (9.5, 53, 14, 54.4),
              (6, 38.6, 14, 40), (30, 38.6, 41, 40), (6, 8, 20, 9.4), (28, 8, 42, 9.4),
              (46, 6, 49, 7.4), (57, 6, 60, 7.4), (70, 6, 73, 7.4), (81, 6, 84, 7.4), (82.6, 19, 84, 25), (40, 51.6, 46, 53)],
    'rails': [(61.6, 9, 62, 23), (68, 9, 68.4, 23)],
    'sunk': [(62, 4, 68, 60)],
    'wells': [(53, 21, 6, 5, 0, 1), (74, 21, 6, 5, 0, 1)],
}
LOWER = {
    'w': 116, 'h': 60, 'name': 'archive2', 'seed': 92,
    'floors': [(6, 22, 18, 38, 2), (18, 8, 54, 52, 0), (54, 8, 62, 52, 2), (62, 8, 98, 52, 0), (98, 22, 110, 38, 2),
               (27, 11, 34, 17, 2), (36, 27, 42, 33, 2), (27, 42, 34, 48, 2)],
    'stairs': [(17, 29, -1, 0), (17, 30, -1, 0), (54, 29, 1, 0), (54, 30, 1, 0), (61, 29, -1, 0), (61, 30, -1, 0), (98, 29, 1, 0), (98, 30, 1, 0),
               (27, 13, 1, 0), (27, 14, 1, 0), (33, 13, -1, 0), (33, 14, -1, 0), (27, 44, 1, 0), (27, 45, 1, 0), (33, 44, -1, 0), (33, 45, -1, 0),
               (36, 29, 1, 0), (36, 30, 1, 0), (41, 29, -1, 0), (41, 30, -1, 0)],
    'cases': [(22, 20, 32, 21.6), (22, 37.4, 32, 39), (44, 8, 45.6, 22), (44, 38, 45.6, 52), (48.6, 24, 50.2, 36), (20, 8, 25, 9.4), (20, 50.6, 25, 52),
              (71, 8, 72.8, 43), (83, 17, 84.8, 52), (64, 14, 69, 15.6), (64, 21, 69, 22.6), (66, 36, 71, 37.6), (75, 26, 80, 27.6), (75.6, 36, 83, 37.6),
              (87, 14, 95, 15.6), (87, 42, 95, 43.6), (88, 21, 89.6, 27), (6, 22, 8.6, 23.4), (6, 36.6, 14, 38), (107.4, 22, 110, 23.4), (102, 36.6, 110, 38), (54, 8, 62, 9.4), (54, 50.6, 62, 52)],
    'rails': [],
    'wells': [(9, 22, 6, 5, 0, -1), (101, 22, 6, 5, 0, -1)],
}
# the canal between its quay and the rock, the monks' baths north of it, and the deep room where the shelves float
CANAL = {
    'w': 110, 'h': 48, 'name': 'archive3', 'seed': 93, 'wall': 4,
    'floors': [(2, 30, 6, 34, 3), (6, 26, 16, 38, 3), (16, 28, 68, 35, 3), (18, 35, 66, 39, 0),   # the way in, the hall, the quay, the canal
               (39, 24, 43, 28, 3), (28, 14, 58, 24, 3), (45, 10, 49, 14, 3), (41, 3, 53, 10, 3),  # the baths, and what is behind them
               (68, 30, 74, 34, 3), (74, 28, 80, 38, 2),                                           # the great gate, the landing
               (80, 22, 94, 44, 1), (84, 28, 87, 31, 2), (85, 22, 90, 24, 2),                      # the deep room and its two plinths
               (94, 20, 102, 30, 2), (102, 22, 106, 26, 2)],                                       # the far ledge, and on
    'stairs': [(73, y, -1, 0, 2) for y in range(30, 34)] + [(80, 35, -1, 0), (80, 36, -1, 0)],
    'cases': [(6, 26, 13, 27.4), (6, 36.6, 12, 38), (19, 28, 31, 29.4), (45, 28, 58, 29.4), (28, 14, 29.4, 22), (56.6, 17, 58, 24),
              (86, 36, 90, 37.4), (90, 31, 91.4, 36), (96, 28.6, 102, 30)],
    'rails': [(18, 34.6, 66, 35)],
    'wells': [],
}

# the reading room: a ring of low bookcases over a pool, each a dash from the next, between two landings (master_data.gd)
HALL = {
    'w': 44, 'h': 38, 'name': 'archiveboss', 'seed': 94,
    'floors': [(2, 15, 8, 23, 2), (36, 15, 42, 23, 2), (8, 5, 36, 33, 0)],
    'shelves': [(10, 16, 14, 21), (12, 10, 18, 14), (20, 8, 25, 12), (27, 10, 33, 14), (30, 16, 34, 21), (27, 23, 33, 27), (19, 25, 25, 29), (11, 23, 17, 27)],
    'stairs': [(7, 21, -1, 0), (7, 22, -1, 0), (36, 21, 1, 0), (36, 22, 1, 0), (13, 18, -1, 0), (13, 19, -1, 0), (16, 13, 0, -1), (17, 13, 0, -1),
               (20, 11, 0, -1), (21, 11, 0, -1), (27, 13, 0, -1), (28, 13, 0, -1), (30, 18, 1, 0), (30, 19, 1, 0), (28, 23, 0, 1), (29, 23, 0, 1),
               (23, 25, 0, 1), (24, 25, 0, 1), (15, 23, 0, 1), (16, 23, 0, 1)],
    'cases': [(9, 5, 17, 6.4), (27, 5, 35, 6.4), (9, 31.6, 16, 33), (28, 31.6, 35, 33)],
    'rails': [],
    'wells': [],
}


def build(m):
    W, H = m['w'], m['h']
    WALL = m.get('wall', 3)
    lv = np.full((H, W), WALL)
    for x0, y0, x1, y1, l in m['floors'] + [(*s, 2) for s in m.get('shelves', [])]: lv[y0:y1, x0:x1] = l
    ramps = []
    for x, y, dx, dy, *l in m['stairs']:
        lv[y, x] = l[0] if l else 1; ramps.append([x, y, dx, dy])
    # walls: every square of rock, in boxes (runs in each row, joined with the same run above)
    rects, live = [], {}
    for j in range(H + 1):
        now, i = {}, 0
        while j < H and i < W:
            if lv[j, i] != WALL: i += 1; continue
            k = i
            while k < W and lv[j, k] == WALL: k += 1
            now[(i, k)] = live.get((i, k), j); i = k
        for (a, b), top in live.items():
            if (a, b) not in now: rects.append([a * T, top * T, (b - a) * T, (j - top) * T, 0])
        live = now
    for x0, y0, x1, y1 in m['cases']: rects.append([x0 * T, y0 * T, (x1 - x0) * T, (y1 - y0) * T, 0])
    for x0, y0, x1, y1 in m['rails']: rects.append([x0 * T, y0 * T, (x1 - x0) * T, (y1 - y0) * T, 1])
    json.dump({'img': f"res://assets/archive/{m['name']}.webp", 'w': W * T, 'h': H * T, 'rects': rects, 'circles': [],
               'dry': m['cases'], 'heights': {'w': W, 'h': H, 'cells': lv.flatten().tolist(), 'open': '', 'ramps': ramps, 'diag': {}}},
              open(f"godot/zones/{m['name']}.json", 'w'), separators=(',', ':'))
    picture(m, lv)
    print(m['name'], len(rects), 'solids')


def picture(m, lv):
    W, H = m['w'], m['h']
    WALL = m.get('wall', 3)
    rng = np.random.default_rng(m['seed'])

    def grain(s, k):
        a = np.random.default_rng(m['seed'] * 10 + k).uniform(-1, 1, (int(H * s) + 1, int(W * s) + 1))
        return np.asarray(Image.fromarray(a.astype('f4')).resize((W * PX, H * PX), Image.BICUBIC))

    y, x = np.mgrid[0:H * PX, 0:W * PX] / PX
    L = np.kron(lv, np.ones((PX, PX), int))
    g = grain(.35, 1) * .5 + grain(2, 2) * .3 + grain(9, 3) * .3
    base = np.array([[52, 62, 62], [84, 84, 76], [118, 108, 90]] + [[126, 114, 94]] * (WALL - 3) + [[24, 25, 31]], float)[L]
    img = base * (1 + .15 * g[..., None])
    # flagstones: courses of uneven height, each cut at its own places, so no pattern shows from afar
    cut, tone, top = np.zeros(L.shape, bool), np.ones(L.shape), 0
    while top < H * PX:
        h = int(rng.integers(20, 40)); left = -int(rng.integers(0, 50))
        cut[top:top + 1] = True
        while left < W * PX:
            w = int(rng.integers(24, 74))
            tone[top:top + h, max(0, left):left + w] = 1 + rng.normal(0, .045)
            if left > 0: cut[top:top + h, left:left + 1] = True
            left += w
        top += h
    floor = L < WALL
    img[floor] *= tone[floor][:, None]
    img[floor & cut] *= .74
    # weed and silt on what the water covers
    weed = floor & (L < 2) & (grain(.8, 5) + .5 * grain(3, 6) > .32)
    img[weed] = img[weed] * .6 + np.array([34, 58, 46]) * .4
    # what has sunk for good lies far down, out of the light
    for x0, y0, x1, y1 in m.get('sunk', []): img[y0 * PX:y1 * PX, x0 * PX:x1 * PX] *= .42
    # edges: a drop is lit along its rim, shows its face below it, and shades what lies under
    def box(x0, y0, x1, y1): return slice(max(0, round(y0 * PX)), max(0, round(y1 * PX))), slice(max(0, round(x0 * PX)), max(0, round(x1 * PX)))
    ramp = {(s[0], s[1]) for s in m['stairs']}
    for j in range(H):
        for i in range(W):
            a = lv[j, i]
            if a == 0 or (i, j) in ramp: continue
            for dx, dy in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                p, q = i + dx, j + dy
                if not (0 <= p < W and 0 <= q < H) or lv[q, p] >= a or (p, q) in ramp: continue
                rim = {(0, 1): (i, j + .86, i + 1, j + 1), (0, -1): (i, j, i + 1, j + .1), (1, 0): (i + .88, j, i + 1, j + 1), (-1, 0): (i, j, i + .12, j + 1)}[dx, dy]
                img[box(*rim)] = np.array([74, 72, 80] if a == WALL else [168, 154, 126])
                n = (a - lv[q, p]) * .42 if dy == 1 else .16
                if dy == 1:
                    s = box(i, q, i + 1, q + n)
                    img[s] = np.array([46, 45, 52] if a == WALL else [70, 64, 58]) * (1 + .3 * g[s][..., None]) * (1 - .25 * cut[s][..., None])
                    s = box(i, q + n, i + 1, q + n + .5); img[s] *= .62
                elif dy == 0:
                    s = box(p, q, p + .3, q + 1) if dx == 1 else box(p + .7, q, p + 1, q + 1); img[s] *= .66
    for i, j, dx, dy, *_ in m['stairs']:
        for k in range(5):
            u = k / 5
            s = box(i, j + u, i + 1, j + u + .2) if dy else box(i + u, j, i + u + .2, j + 1)
            up = (k if (dx + dy) > 0 else 4 - k) / 4
            img[s] = np.array([74, 72, 66]) * (.75 + .75 * up)
            e = box(i, j + u, i + 1, j + u + .05) if dy else box(i + u, j, i + u + .05, j + 1)
            img[e] *= .6
    # a low bookcase you can stand on: boards on top, and books all along the side you see
    steps = {(q[0], q[1]) for q in m['stairs']}
    for x0, y0, x1, y1 in m.get('shelves', []):
        for yy in range(y0, y1):
            for xx in range(x0, x1):
                if (xx, yy) in steps: continue
                s = box(xx + (.1 if xx == x0 else 0), yy + (.1 if yy == y0 else 0), xx + (.9 if xx == x1 - 1 else 1), yy + (.86 if yy == y1 - 1 else 1))
                img[s] = np.array([112, 82, 54]) * (1 + .22 * g[s][..., None])
        across, u = y1 - y0 < x1 - x0, 0.
        while u < (y1 - y0 if across else x1 - x0):
            t, k = rng.uniform(.5, .8), rng.uniform(.86, 1.1)
            b = (x0, y0 + u, x1, min(y0 + u + t, y1)) if across else (x0 + u, y0, min(x0 + u + t, x1), y1)
            e = (b[0], b[1], b[2], b[1] + .05) if across else (b[0], b[1], b[0] + .05, b[3])
            keep = {q: img[box(q[0], q[1], q[0] + 1, q[1] + 1)].copy() for q in steps if x0 <= q[0] < x1 and y0 <= q[1] < y1}
            img[box(*b)] *= k; img[box(*e)] *= .62
            for q, was in keep.items(): img[box(q[0], q[1], q[0] + 1, q[1] + 1)] = was
            u += t
        for xx in range(x0, x1):
            if (xx, y1 - 1) in steps: continue
            img[box(xx, y1, xx + 1, y1 + .84)] = [30, 21, 16]
            img[box(xx, y1 - .16, xx + 1, y1)] = [134, 98, 64]
            img[box(xx, y1 + .78, xx + 1, y1 + .84)] = [66, 46, 31]
            u = xx + .04
            while u < xx + .9:
                t = min(rng.uniform(.1, .26), xx + .97 - u)
                if rng.random() > .1:
                    c = np.array([[122, 52, 44], [58, 84, 96], [128, 104, 58], [66, 92, 62], [92, 66, 100], [142, 128, 102]][rng.integers(6)]) * rng.uniform(.6, .9)
                    img[box(u, y1 + rng.uniform(.1, .24), u + t, y1 + .78)] = c
                u += t + .025
    # bookcases from above: a dark top, and the backs of the books along both long sides
    for x0, y0, x1, y1 in m['cases']:
        s = box(x0 + .12, y1, x1 + .3, y1 + .4); img[s] *= .55
        img[box(x0, y0, x1, y1)] = [66, 46, 31]
        img[box(x0 + .1, y0 + .1, x1 - .1, y1 - .1)] = [36, 25, 19]
        wide = x1 - x0 > y1 - y0
        u, end = .16, (x1 - x0 if wide else y1 - y0) - .16
        while u < end - .1:
            t = rng.uniform(.09, .24)
            for side in (0, 1):
                if rng.random() < .12: continue
                c = np.array([[122, 52, 44], [58, 84, 96], [128, 104, 58], [66, 92, 62], [92, 66, 100], [142, 128, 102]][rng.integers(6)]) * rng.uniform(.7, 1.05)
                d = rng.uniform(.36, .5); o = .12 if side == 0 else (y1 - y0 if wide else x1 - x0) - .12 - d
                b = (x0 + u, y0 + o, x0 + min(u + t, end), y0 + o + d) if wide else (x0 + o, y0 + u, x0 + o + d, y0 + min(u + t, end))
                img[box(*b)] = c
            u += t + .025
    for x0, y0, x1, y1 in m['rails']:
        img[box(x0, y0, x1, y1)] = [58, 52, 48]
        for k in np.arange(y0 + .3, y1, 1.0): img[box(x0 - .12, k, x1 + .12, k + .4)] = [150, 138, 114]
    # stairs to the other floor: treads going into the dark
    for wx, wy, w, h, dx, dy in m['wells']:
        img[box(wx - .3, wy, wx + w + .3, wy + h)] = [150, 138, 114]
        for k in range(10):
            u = k / 10 if dy > 0 else 1 - (k + 1) / 10
            f = 1 - k / 10
            f = f if m['name'] == 'archive1' else .55 + .45 * k / 10
            img[box(wx, wy + u * h, wx + w, wy + (u + .1) * h)] = np.array([118, 108, 90]) * f
            img[box(wx, wy + u * h, wx + w, wy + u * h + .07)] = np.array([60, 54, 48]) * f
    Image.fromarray(np.clip(img, 0, 255).astype('u1')).save(f"godot/assets/archive/{m['name']}.webp", quality=88)


build(UPPER)
build(LOWER)
build(CANAL)
build(HALL)

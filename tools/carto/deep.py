"""Stoneheart Deep's floor (v0.87): the galleries are carved out of the rock by the shapes below, with uneven edges.
Writes godot/zones/deep.json (solids, heights) and a stand-in picture, godot/assets/deep/floor.webp, until the
Cartographer draws it. Positions are in squares and match godot/data/deep_data.gd; docs/stoneheart-deep.md has the plan.

    python tools/carto/deep.py
"""
import json
import numpy as np
from PIL import Image, ImageFilter

W, H, T, PX = 120, 96, 48, 28
rng = np.random.default_rng(87)

# open ground: thick lines (points, half width), circles, boxes with round corners
LINES = [([(60, 50), (60, 97)], 2.9),                       # the way in
         ([(50, 48), (22, 48)], 2.7), ([(70, 48), (98, 48)], 2.7),   # west and east
         ([(25, 47), (25, 34)], 2.7), ([(95, 47), (95, 32)], 2.7),   # to the balance and to the props
         ([(25, 49), (25, 55)], 2.5), ([(83, 49), (83, 55)], 2.5),   # caved in: the golems and the track, later
         ([(40, 30.5), (53, 42)], 1.9), ([(80, 30.5), (67, 42)], 1.9)]   # shortcuts
CIRCLES = [(60, 48, 13), (60, 80, 6.5), (36, 48, 5.5), (84, 47, 5), (95, 20, 13.5), (85, 24, 9), (105, 25, 9)]
BOXES = [(6, 6, 44, 38, 5)]
LEDGE = (4, 4, 46, 14)     # the balance's high side, one level up
STEADY = [(10, 14, 42, 38), (90, 36, 100, 42)]   # where edges must not wander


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


def grain(scale, seed):
    r = np.random.default_rng(seed)
    a = r.uniform(-1, 1, (int(H * scale), int(W * scale)))
    return np.asarray(Image.fromarray(a.astype('f4')).resize((W * PX, H * PX), Image.BICUBIC))


def picture():
    f = field(PX)
    y, x = np.mgrid[0:H * PX, 0:W * PX] / PX
    g = grain(1.2, 1) * .5 + grain(4, 2) * .3 + grain(14, 3) * .25
    floor = np.array([92, 78, 65.]) * (1 + .22 * g[..., None])
    # broken slabs of rock underfoot: thin dark seams between the cells of a scattering of points
    seams = np.abs(grain(.7, 4) + .5 * grain(1.6, 5)) < .022
    floor[seams] *= .87
    wall = np.array([38, 31, 27.]) * (1 + .3 * g[..., None])
    # the rock's lip catches the light, and its foot is in shadow
    lip = np.clip(1 + f / .55, 0, 1) * (f <= 0)
    wall += lip[..., None] * np.array([52, 44, 36.])
    foot = np.clip(f / 1.3, 0, 1) * .55 + .45
    img = np.where((f > 0)[..., None], floor * foot[..., None], wall)
    # the high ledge: lighter ground, and the face of its cliff below the edge
    up_ = (f > 0) & (x > LEDGE[0]) & (x < LEDGE[2]) & (y < LEDGE[3])
    img[up_] *= 1.22
    edge = LEDGE[3] + .12 * grain(2, 6)
    here = (f > 0) & (x > LEDGE[0]) & (x < LEDGE[2])
    face = here & (y >= edge) & (y < edge + .95)
    img[face] = np.array([46, 37, 31.]) * (1 + .5 * grain(6, 7)[face][:, None])
    rim = here & (y >= edge - .16) & (y < edge)
    img[rim] = [158, 138, 112]
    shade = here & (y >= edge + .95) & (y < edge + 2.2)
    img[shade] *= (.55 + .45 * np.clip((y - edge - .95) / 1.25, 0, 1))[shade][:, None]
    im = Image.fromarray(np.clip(img, 0, 255).astype('u1')).filter(ImageFilter.UnsharpMask(1.2, 60))
    im.save('godot/assets/deep/floor.webp', quality=88)


rects = solids()
cells = [1 if LEDGE[0] <= x < LEDGE[2] and y < LEDGE[3] else 0 for y in range(H) for x in range(W)]
json.dump({'img': 'res://assets/deep/floor.webp', 'w': W * T, 'h': H * T, 'rects': rects, 'circles': [],
           'heights': {'w': W, 'h': H, 'cells': cells, 'open': '', 'ramps': [], 'diag': {}}},
          open('godot/zones/deep.json', 'w'), separators=(',', ':'))
picture()
print(len(rects), 'boxes of rock')

"""The outline of each map's river, lava or chasm as a picture of distances to its shore (v0.86), for anything that has to
follow it: the glow while you conjure now, floods and ice later.
Usage: python tools/carto/shores.py <folder with the pictures of shores.cjs>
Writes godot/assets/shores/<map>.png: one pixel is TEXEL units; 128 is the shore, more is inside, each step HALF/127 units (red); and how far
along its middle line that point is, 0 to 255 (green), so what happens at one height happens on both shores alike.
"""
import sys, os, glob, re, json
import numpy as np
from PIL import Image

UNIT, PX = 48, 32           # game units and rendered pixels per square
TEXEL, HALF = 3.0, 160.0
P = UNIT / PX               # units per rendered pixel
STEP = int(TEXEL / P)


def dist(mask):
    """Distance (in pixels, up to a limit) from every pixel to the nearest one of the mask."""
    lim = int(HALF / P) + 2
    h, w = mask.shape
    idx = np.arange(w)
    left = np.where(mask, idx, -10**6); left = np.maximum.accumulate(left, axis=1)
    right = np.where(mask, idx, 10**6); right = np.minimum.accumulate(right[:, ::-1], axis=1)[:, ::-1]
    g = np.minimum(np.minimum(idx - left, right - idx), lim).astype(np.int32) ** 2
    pad = np.full((lim, w), lim * lim, np.int32)
    g = np.vstack([pad, g, pad])
    out = np.full((len(range(0, h, STEP)), w), lim * lim, np.int32)
    for d in range(-lim, lim + 1):
        out = np.minimum(out, g[lim + d:lim + d + h][::STEP] + d * d)
    return np.sqrt(out[:, ::STEP])


def along(name, shape):
    """How far along the middle line (0..1 of its length) the nearest point of it is, for every texel."""
    site = open('godot/data/cross_data.gd', encoding='utf-8').read().split('"%s": {"id"' % name)[1]
    pts = np.array(json.loads(re.search(r'"path": (\[\[.*?\]\])', site, re.S).group(1)), np.float32)
    h, w = shape
    x, y = np.meshgrid((np.arange(w) + .5) * TEXEL, (np.arange(h) + .5) * TEXEL)
    best = np.full(shape, 1e12, np.float32); out = np.zeros(shape, np.float32); run = 0.0
    for a, b in zip(pts[:-1], pts[1:]):
        d = b - a; l = float(np.hypot(*d))
        t = np.clip(((x - a[0]) * d[0] + (y - a[1]) * d[1]) / l ** 2, 0, 1)
        q = (x - a[0] - t * d[0]) ** 2 + (y - a[1] - t * d[1]) ** 2
        near = q < best
        best[near] = q[near]; out[near] = (run + t * l)[near]; run += l
    return out / run


os.makedirs('godot/assets/shores', exist_ok=True)
for f in sorted(glob.glob(os.path.join(sys.argv[1], '*.png'))):
    name = os.path.splitext(os.path.basename(f))[0]
    if name not in ('marsh', 'cinder', 'crag'): continue
    a = np.array(Image.open(f).convert('RGBA'))[..., 3] >= 245
    # (the app frames the map with a dark line: take what is just inside it)
    a[:3] = a[3]; a[-3:] = a[-4]; a[:, :3] = a[:, 3:4]; a[:, -3:] = a[:, -4:-3]
    s = (dist(~a) - dist(a)) * P
    im = np.clip(128 + s / HALF * 127, 0, 255).round().astype(np.uint8)
    out = f'godot/assets/shores/{name}.png'
    g = (along(name, im.shape) * 255).round().astype(np.uint8)
    Image.fromarray(np.dstack([im, g, np.zeros_like(g)])).save(out, optimize=True)
    print(out, im.shape[::-1], os.path.getsize(out) // 1024, 'KB', round(a.mean() * 100, 1), '% inside')

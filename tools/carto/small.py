"""Two small dark places under Greystone Quarry's hill (v0.120), carved and drawn as burrow.py does: the covered gallery (godot/data/signe_data.gd) and the
room under the ring of standing stones (godot/data/secret_data.gd). Positions are in squares and come from those two files.

    python tools/carto/small.py covered|under|seacave|tube|shelter|eyrie [<cartografo.html>]      (without it, the picture stays as it is)
"""
import json, re, sys
which = sys.argv.pop(1)
import numpy as np
import deep as D

f, pre = dict(covered=('signe_data', ''), under=('secret_data', 'ROOM_'), seacave=('hermit_data', 'CAVE_'), tube=('porter_data', 'TUBE_'), shelter=('storm_data', 'CAVE_'), eyrie=('storm_data', 'ROOM_'))[which]
src = open(f'godot/data/{f}.gd', encoding='utf8').read()
data = lambda n: json.loads(re.search(rf'const {pre}{n} := (\[.*?\])(?: *#.*)?$', src, re.M).group(1))
WAY, SIZE, WIDE = data('WAY'), data('SIZE'), data('WIDE')[0]
D.W, D.H = SIZE
rng = np.random.default_rng(120)
D.LINES = [([tuple(p) for p in WAY] + ([] if which == 'tube' else [(WAY[-1][0], SIZE[1] + 1)]), WIDE)]
if which in ('seacave', 'tube'): D.LINES.append(([tuple(p) for p in data('SIDE')], 1.7))
D.CIRCLES = [tuple(c) for c in data('ROOMS')] if which in ('seacave', 'tube', 'shelter', 'eyrie') else [(12.4, 7.4, 2.5)] if which == 'covered' else [(WAY[0][0], WAY[0][1], 5.4)]
D.BOXES, D.LEDGE, D.GAP = [], (0, 0, 0, 0), [(-90, 0), (-90, 9)]
D.STEADY = [] if which == 'tube' else [(0, SIZE[1] - 5, SIZE[0], SIZE[1])] + ([(8, 10, 16, 16)] if which == 'covered' else [] if which == 'seacave' else [(0, 0, *SIZE)])
D.NOISE = [rng.uniform(-1, 1, (D.H // 3, D.W // 3)), rng.uniform(-1, 1, (D.H, D.W))]
rects = D.solids()
json.dump({'img': f'res://assets/deep/{which}.webp', 'w': D.W * D.T, 'h': D.H * D.T, 'rects': rects, 'circles': []}, open(f'godot/zones/{which}.json', 'w'), separators=(',', ':'))
if D.APP: D.picture(which, [([tuple(p) for p in WAY] + ([] if which == 'tube' else [(WAY[-1][0], SIZE[1])]), .8)])
if which == 'seacave':      # (v0.130) where there is floor, for its water; and the rock washed paler and cooler, with sand where the tide gets to
    from PIL import Image, ImageFilter
    n = 8; fl = np.clip(D.field(n) * 3 + .5, 0, 1); Image.fromarray((fl * 255).astype('uint8')).resize((D.W * 24, D.H * 24), Image.BICUBIC).save('godot/assets/deep/seacave-floor.png')
    if D.APP:
        im = Image.open('godot/assets/deep/seacave.webp').convert('RGB'); a = np.asarray(im, np.float32); y, x = np.mgrid[0:im.height, 0:im.width]; y = y / im.height * D.H; m = np.asarray(Image.fromarray((fl * 255).astype('uint8')).resize(im.size, Image.BICUBIC), np.float32) / 255
        g = a.mean(2, keepdims=True); rock = (a * .45 + g * .55) * np.array([1.02, 1.10, 1.14]) + np.array([10, 16, 20]); wave = np.sin(y * 9 + np.sin(x * 1.3) * 1.6 + np.sin(x * .37 + y * .8) * 2) * 5 + rng.normal(0, 3.2, y.shape)
        sand = np.array([176, 158, 122]) + (wave + (g[..., 0] - 90) * .16)[..., None]; k = (np.clip((m - .55) * 2.4, 0, 1) * np.clip((y - 19.5) / 3.5, 0, 1) * .86)[..., None]
        Image.fromarray(np.clip(rock * (1 - k) + sand * k, 0, 255).astype('uint8')).save('godot/assets/deep/seacave.webp', quality=88)
if which == 'tube' and D.APP:      # (v0.138) a tunnel that lava left: glazed walls, dark and a little red, and a floor of ropes that run along it
    from PIL import Image
    im = Image.open('godot/assets/deep/tube.webp').convert('RGB'); a = np.asarray(im, np.float32); fl = np.clip(D.field(8) * 3 + .5, 0, 1); m = np.asarray(Image.fromarray((fl * 255).astype('uint8')).resize(im.size, Image.BICUBIC), np.float32) / 255
    y, x = np.mgrid[0:im.height, 0:im.width]; k = im.width / D.W; x = x / k; y = y / k; pts = np.array(WAY, float); mid = np.interp(x, pts[:, 0], pts[:, 1]); off = y - mid; g = a.mean(2, keepdims=True); rock = (g * .62) * np.array([1.08, .94, .92]) + np.array([4, 0, 0])
    big = lambda n, s: np.asarray(Image.fromarray((np.random.default_rng(s).random((round(D.H * n), round(D.W * n))) * 255).astype('uint8')).resize(im.size, Image.BICUBIC), np.float32) / 255 - .5; wx = big(.35, 1) * 5 + big(1.1, 2) * 1.6; rope = np.sin((x + off ** 2 * .3 + wx) * 7) * (2.5 + 9 * np.clip(big(.5, 3) * 2 + .4, 0, 1)) + big(2.2, 4) * 16 + big(.4, 5) * 14 + rng.normal(0, 2.5, y.shape); flo = np.array([62, 53, 53]) + (rope + (g[..., 0] - 90) * .14)[..., None]; q = (np.clip((m - .5) * 2.6, 0, 1) * .88)[..., None]
    Image.fromarray(np.clip(rock * (1 - q) + flo * q, 0, 255).astype('uint8')).save('godot/assets/deep/tube.webp', quality=88)
print(which, len(rects), 'boxes of rock')

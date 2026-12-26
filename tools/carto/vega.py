"""What is round the four buried houses (v0.135, 'vega' in halls.py, drawn first): the lava that went cold in the street, the ways somebody dug through it from
wall to wall, the tongue that came in at a window, the ash of sixty years, and the farmers' front door.

    python tools/carto/vega.py      -> godot/assets/halls/vega.webp and godot/zones/vega.json, over what halls.py left
"""
import json, math, random
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
PX, T = 64, 48
W, H = 38, 29
WAYS = [[(12, 13), (13.5, 12.8), (15, 13)], [(19, 16), (18.8, 17.5), (19, 19)], [(24, 23), (25.5, 23.3), (27, 23)]]      # the ways through, from hole to hole
TONGUE = [(24.3, 8.7), (23.5, 8.8), (22.7, 9.1), (22.2, 9.8), (22.5, 10.6), (23.3, 11.1), (24.3, 11.2)]
DOOR = (30.6, 25.5, 2.2, .34)                                   # where the farmers went in and out: x, y, wide, thick (matches data/smoke_data.gd)
LIVED = (3, 9, 12, 17)                                          # nobody has swept the other three
rng = np.random.default_rng(135); y, x = np.mgrid[0:H * PX, 0:W * PX].astype(np.float32); x, y = (x + .5) / PX, (y + .5) / PX
def field(size, seed):
    r = np.random.default_rng(seed); n = r.random((int(H / size) + 4, int(W / size) + 4)); return np.asarray(Image.fromarray((n * 255).astype('uint8')).resize((W * PX, H * PX), Image.BICUBIC, box=(1, 1, 1 + W / size, 1 + H / size)), np.float32) / 255 - .5
def blob(pts, blur=0, wob=.0, seed=1):
    r = random.Random(seed); m = Image.new('L', (W * PX, H * PX)); q = [(a + r.uniform(-wob, wob), b + r.uniform(-wob, wob)) for a, b in pts]; ImageDraw.Draw(m).polygon([(a * PX, b * PX) for a, b in q], fill=255)
    return np.asarray(m.filter(ImageFilter.GaussianBlur(blur * PX)) if blur else m, np.float32) / 255
# the cold lava: the map's own colours, its ropes, and cracks
d = field(7, 1) * 9 + field(2.4, 2) * 3; g = np.sin(d * 5.2 + field(3, 3) * 9); fine = field(.12, 4) * .5 + field(.4, 5)
lava = np.array([50, 46, 53], np.float32) * (1 + .16 * g + .22 * fine + .3 * field(4, 6))[..., None]; k = (np.clip(g - .74, 0, 1) * .8)[..., None]; lava = lava * (1 - k) + np.array([98, 100, 122]) * k
crack = np.abs(field(1.7, 7) + field(.5, 8) * .3); lava *= (1 - .5 * np.clip(1 - crack / .012, 0, 1))[..., None]
house = Image.open('godot/assets/halls/vega.webp').convert('RGBA'); a = np.asarray(house, np.float32); al = a[..., 3:] / 255; im = lava * (1 - al) + a[..., :3] * al
sol = json.load(open('godot/zones/vega.json')); rooms = [(3, 9, 9, 8), (15, 8, 9, 8), (16, 19, 8, 7), (27, 17, 8, 9)]
# (the Cartographer's houses throw a shadow on open ground: here there is lava up to the wall)
inn = np.zeros((H * PX, W * PX), np.float32)
for a0, b0, w, h in rooms: inn[int((b0 - .13) * PX):int((b0 + h + .13) * PX), int((a0 - .13) * PX):int((a0 + w + .13) * PX)] = 1
im = lava * (1 - inn[..., None]) + im * inn[..., None]
near = np.asarray(Image.fromarray((inn * 255).astype('uint8')).filter(ImageFilter.GaussianBlur(PX * .35)), np.float32) / 255; im *= (1 - .45 * near * (1 - inn))[..., None]
# the ways through
earth = np.array([112, 100, 92], np.float32) * (1 + .3 * fine + .35 * field(1.1, 9))[..., None]
for i, w in enumerate(WAYS):
    dist = np.full(x.shape, 9., np.float32)
    for p, q in zip(w, w[1:]):
        L = math.dist(p, q); ux, uy = (q[0] - p[0]) / L, (q[1] - p[1]) / L; u = np.clip((x - p[0]) * ux + (y - p[1]) * uy, 0, L); dist = np.minimum(dist, np.hypot(x - p[0] - ux * u, y - p[1] - uy * u))
    e = dist + field(.6, 20 + i) * .28; over = [(w[0][0], w[-1][0], w[0][1], w[-1][1])][0]; across = abs(w[-1][0] - w[0][0]) > abs(w[-1][1] - w[0][1])
    t = np.clip((x - w[0][0] + .14) * 9, 0, 1) * np.clip((w[-1][0] + .14 - x) * 9, 0, 1) if across else np.clip((y - w[0][1] + .14) * 9, 0, 1) * np.clip((w[-1][1] + .14 - y) * 9, 0, 1)
    k = (np.clip((.86 - e) * 12, 0, 1) * t)[..., None]; im = im * (1 - k) + earth * (.62 + .38 * np.clip((.86 - e) * 2.4, 0, 1))[..., None] * k; im *= (1 - .5 * np.clip(1 - np.abs(e - .92) / .1, 0, 1) * t)[..., None]
# sixty years of ash on the floors nobody walks on, thicker along the walls and under the window that broke
dust = np.zeros_like(x)
for a0, b0, w, h in rooms[1:]:
    e = np.minimum.reduce([x - a0, a0 + w - x, y - b0, b0 + h - y]); dust = np.maximum(dust, np.clip(e * 20, 0, 1) * np.clip(.30 + .34 * np.exp(-np.clip(e, 0, 9) / .8) + field(1.6, 30) * .5 + field(.3, 31) * .14, 0, .72))
im = im * (1 - dust[..., None]) + np.array([150, 141, 134]) * (1 + .2 * fine)[..., None] * dust[..., None]
# the tongue: it came in at the window, fell to the floor and stopped
from collections import deque
m = blob(TONGUE, .0, .0); soft = blob(TONGUE, .16); im *= (1 - .5 * np.clip(blob([(p + .14, q + .18) for p, q in TONGUE], .12) - m, 0, 1))[..., None]
e = np.clip((blob(TONGUE, .09) - .5) * 9 + field(.5, 40) * 1.5, 0, 1); r = np.sin(soft * 21 + field(1, 41) * 3); t = lava * (1.12 + .2 * r)[..., None] + (np.clip(r - .7, 0, 1) * 60)[..., None]; im = im * (1 - e[..., None]) + t * e[..., None]; im *= (1 - .55 * np.clip(1 - np.abs(e - .5) * 2, 0, 1))[..., None]
im = Image.fromarray(np.clip(im, 0, 255).astype('uint8')); dr = ImageDraw.Draw(im); P = lambda *q: [v * PX for v in q]
# the front door, bowed in by what is behind it
X, Y, L, TH = DOOR; r = random.Random(4); dr.rectangle(P(X - .16, Y - .14, X + L + .16, Y + .62), fill=(34, 24, 16)); dr.rectangle(P(X - .12, Y - .1, X + L + .12, Y + .58), fill=(92, 64, 40))
for i in range(6):
    a0, a1 = X + L * i / 6, X + L * (i + 1) / 6; b = .10 * math.sin((i + .5) / 6 * math.pi); c = r.randint(-9, 9); dr.rectangle(P(a0, Y - b, a1 - .03, Y + TH - b * .4), fill=(126 + c, 88 + c, 54 + c), outline=(48, 32, 20), width=2)
for t_ in (.09, .22): dr.line(P(X, Y + t_ - .02, X + L / 2, Y + t_ - .11, X + L, Y + t_ - .02), fill=(64, 58, 56), width=6)
im.save('godot/assets/halls/vega.webp', 'WEBP', quality=88, method=4)
U = lambda v: round(v * T, 1)
for a_, b_, c_, d_ in ((11.8, 11.2, 3.4, .95), (11.8, 13.85, 3.4, .95), (17.1, 15.8, .95, 3.4), (19.9, 15.8, .95, 3.4), (23.8, 21.2, 3.4, .95), (23.8, 24.05, 3.4, .95)): sol['rects'].append([U(a_), U(b_), U(c_), U(d_), 0])
sol['rects'].append([U(X), U(Y), U(L), U(.5), 0]); sol['circles'] += [[U(23.4), U(9.9), U(1.05), 1], [U(22.8), U(9.8), U(.6), 1]]
json.dump(sol, open('godot/zones/vega.json', 'w')); print('vega', len(sol['rects']), 'rects')

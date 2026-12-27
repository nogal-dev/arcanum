"""Two things to look at from close (v0.151, docs/vista-de-frente.md): the iron post by the valley door, whose rings you count, and the board
in the mine with its four hooks and its tags. Stand-in art, drawn here; the names and numbers are the game's.
python tools/front/close.py [out folder]  ->  godot/assets/front/gauge-*.webp and tags-*.webp"""
import math, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1] if len(sys.argv) > 1 else 'godot/assets/front'
K = 2
def col(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32)
def fog(w, h, cx, cy, seed, octaves=4):
    """Noise of about cx by cy pixels a grain, between -1 and 1 or so."""
    r = np.random.default_rng(seed); a = np.zeros((h, w), np.float32); amp = 1
    for o in range(octaves):
        g = r.random((max(2, int(h / cy * 2 ** o)) + 3, max(2, int(w / cx * 2 ** o)) + 3)).astype(np.float32)
        a += amp * np.asarray(Image.fromarray(g).resize((w, h), Image.BICUBIC)); amp *= .5
    return (a - a.mean()) / a.std() / 2
def image(a): return Image.fromarray(np.clip(a, 0, 255).astype(np.uint8))
def save(name, im): im.save(f'{OUT}/{name}.webp', quality=92, method=5); print(name, im.size)
class Pic:
    def __init__(s, w, h): s.w, s.h = w, h; s.im = Image.new('RGBA', (w * K, h * K)); s.d = ImageDraw.Draw(s.im)
    def q(s, p): return [(x * K, y * K) for x, y in p]
    def poly(s, p, c): s.d.polygon(s.q(p), fill=c)
    def line(s, p, c, w): s.d.line(s.q(p), fill=c, width=round(w * K), joint='curve')
    def oval(s, x, y, a, b, c, w=0): (s.d.ellipse if not w else lambda q, fill: s.d.ellipse(q, outline=fill, width=round(w * K)))([(x - a) * K, (y - b) * K, (x + a) * K, (y + b) * K], fill=c)
    def done(s): return s.im.convert('RGBa').resize((s.w, s.h), Image.LANCZOS).convert('RGBA')
def ragged(pts, amp, seed, step=14):
    r = np.random.default_rng(seed); out = []
    for a, b in zip(pts, pts[1:]):
        n = max(1, int(math.dist(a, b) / step))
        for i in range(n): t = i / n; out.append((a[0] + (b[0] - a[0]) * t + r.normal() * amp, a[1] + (b[1] - a[1]) * t + r.normal() * amp))
    return out + [pts[-1]]
def masked(pic_mask, rgb): m = np.asarray(pic_mask, np.float32); return Image.fromarray(np.dstack([np.clip(rgb, 0, 255), m]).astype(np.uint8), 'RGBA')

# ---------------------------------------------------------------- the post
def rock_wall(w, h, seed, lit, dark, facet=90):
    """Basalt: flat faces of a few greys, with dark joints."""
    r = np.random.default_rng(seed); n = int(w * h / facet ** 2 * 1.5); P = np.column_stack([r.random(n) * w, r.random(n) * h]); tone = r.random(n)
    X, Y = np.meshgrid(np.arange(w, dtype=np.float32), np.arange(h, dtype=np.float32)); X2 = X + 10 * fog(w, h, 60, 60, seed + 1); 
    a = np.full((h, w), 1e9, np.float32); b = a.copy(); who = np.zeros((h, w), np.int32)
    for i, (x, y) in enumerate(P):
        x0, x1, y0, y1 = [int(v) for v in (max(0, x - facet * 2), min(w, x + facet * 2), max(0, y - facet * 3), min(h, y + facet * 3))]
        d = np.hypot(X2[y0:y1, x0:x1] - x, (Y[y0:y1, x0:x1] - y) * (.62 if seed > 40 else .36)); A = a[y0:y1, x0:x1]; B = b[y0:y1, x0:x1]; m = d < A
        B[...] = np.where(m, A, np.minimum(B, d)); who[y0:y1, x0:x1][m] = i; A[...] = np.where(m, d, A)
    edge = np.clip((b - a) / 5, 0, 1); t = tone[who] * .75 + .2 * fog(w, h, 30, 60, seed + 2) + .15
    return (col(dark) + (col(lit) - col(dark)) * np.clip(t, 0, 1)[..., None]) * (.45 + .55 * edge)[..., None]

def gauge():
    W, H = 1920, 420
    Y = np.arange(H, dtype=np.float32)[:, None, None]
    # the range on the far side, lit from below by what runs at its foot; over it, ash and the light of the lake
    sky = col('#2b1c22') + (col('#8a4a34') - col('#2b1c22')) * np.clip(Y / 260, 0, 1) ** 1.4 + 10 * fog(W, H, 420, 90, 3)[..., None]
    wall = rock_wall(W, H, 11, '#4a3a3c', '#1b1418', 80); glow = np.clip((Y - 90) / 300, 0, 1) ** 1.8
    wall = wall * (1 - .35 * glow) + col('#d8602a') * glow * .55 * (wall / 90)
    top = [(0, 92), (150, 60), (330, 104), (520, 74), (690, 118), (860, 96), (1080, 122), (1260, 70), (1440, 108), (1640, 48), (1800, 84), (1920, 60)]
    p = Pic(W, H); p.poly(ragged(top, 5, 4) + [(W, H), (0, H)], (255,) * 4); m = np.asarray(p.done())[..., 3:].astype(np.float32) / 255
    save('gauge-back', image(sky * (1 - m) + wall * m))
    # the bank you stand on
    B = 300; near = rock_wall(W, B, 23, '#5a4c4a', '#1a1315', 120); p = Pic(W, B)
    edge = ragged([(0, 40), (260, 84), (520, 120), (760, 166), (980, 172), (1220, 150), (1480, 96), (1700, 70), (1920, 24)], 6, 6)
    p.poly(edge + [(W, B), (0, B)], (255,) * 4); im = masked(p.done().split()[3], near * .8)
    save('gauge-near', im); q = Pic(W, B); q.line(edge, (255, 150, 62, 210), 7); q.line([(x, y + 9) for x, y in edge], (255, 110, 40, 70), 14); save('gauge-edge', q.done())
    # the post: 260 by 1040, its five rings every 170; cold, and as it is when it has just been under
    w, h = 260, 1040; mask = Pic(w, h); ink = Pic(w, h); C = 130; RINGS = [120 + 170 * i for i in range(5)]
    def shape(p, g, c):
        p.poly([(C - 27 - g, 24 - g), (C + 27 + g, 24 - g), (C + 27 + g, h), (C - 27 - g, h)], c); p.poly([(C - 38 - g, 10 - g), (C + 38 + g, 10 - g), (C + 34 + g, 40 + g), (C - 34 - g, 40 + g)], c)
        for y in RINGS: p.poly([(C - 78 - g, y - 21), (C + 78 + g, y - 21), (C + 78 + g, y + 21), (C - 78 - g, y + 21)], c); p.oval(C, y + 21, 78 + g, 17 + g, c); p.oval(C, y - 21, 78 + g, 17 + g, c)
    shape(ink, 5, (18, 11, 12, 255)); shape(mask, 0, (255,) * 4)
    X = np.arange(w, dtype=np.float32)[None, :, None]; n = fog(w, h, 34, 40, 8)[..., None]; f = fog(w, h, 9, 12, 9)[..., None]
    pole = np.clip(1 - np.abs(X - (C - 9)) / 40, 0, 1) ** .7
    iron = col('#2c2729') + (col('#7d7470') - col('#2c2729')) * pole + 9 * n + 7 * f; rust = np.clip(n * 1.3 - .1, 0, 1); iron = iron * (1 - .5 * rust) + col('#7a4a30') * .5 * rust * (.5 + .7 * pole)
    hot = col('#5a1c12') + (col('#ff7a26') - col('#5a1c12')) * np.clip(.62 * pole + .35 + .5 * n, 0, 1); hot += (col('#ffe08a') - hot) * np.clip(n * 1.8 - .55, 0, 1)
    crust = np.clip(f * 2.4 - .5, 0, 1) * np.clip(1 - 1.2 * n, 0, 1); hot = hot * (1 - .85 * crust) + col('#241316') * .85 * crust
    for name, a in (('cold', iron), ('hot', hot)):
        p = Pic(w, h); base = ink.done(); base.alpha_composite(masked(mask.done().split()[3], a)); a = a.copy()
        for y in RINGS:       # each ring stands out from the post, round as it is, with its top seen from a little above
            r = Pic(w, h); r.poly([(C - 78, y - 21), (C + 78, y - 21), (C + 78, y + 21), (C - 78, y + 21)], (255,) * 4); r.oval(C, y + 21, 78, 17, (255,) * 4)
            band = np.clip(1 - np.abs(X - (C - 26)) / 118, .12, 1); body = (iron / 88 * col('#8a7d76') if name == 'cold' else hot * 1.12) * (.35 + .8 * band)
            if name == 'cold': body = body * .45 + col('#94867d') * .55 * (.25 + .85 * band) * (1 + .16 * f) - 26 * np.clip(-n, 0, 1)
            sh = Pic(w, h); sh.poly([(C - 27, y + 30), (C + 27, y + 30), (C + 27, y + 66), (C - 27, y + 58)], (10, 6, 8, 120 if name == 'cold' else 50)); base.alpha_composite(sh.done())
            rim = Pic(w, h); rim.poly([(C - 83, y - 21), (C + 83, y - 21), (C + 83, y + 21), (C - 83, y + 21)], (18, 11, 12, 255)); rim.oval(C, y + 21, 83, 22, (18, 11, 12, 255)); rim.oval(C, y - 21, 83, 22, (18, 11, 12, 255)); base.alpha_composite(rim.done())
            base.alpha_composite(masked(r.done().split()[3], body))
            t = Pic(w, h); lid = (168, 156, 146, 255) if name == 'cold' else (255, 176, 84, 255); t.oval(C, y - 21, 78, 17, lid); t.oval(C, y - 20, 40, 8, (30, 20, 20, 255)); t.poly([(C - 27, y - 70), (C + 27, y - 70), (C + 27, y - 18), (C - 27, y - 18)], (0, 0, 0, 0)); base.alpha_composite(t.done())
            up = masked(mask.done().split()[3], a).crop((C - 27, y - 60, C + 27, y - 17)); base.alpha_composite(up, (C - 27, y - 60))
            for x in (-52, 46):   # its rivets
                b = Pic(w, h); b.oval(C + x, y + 9, 8, 8, (18, 11, 12, 255)); b.oval(C + x - 1, y + 8, 5.5, 5.5, (150, 138, 128, 255) if name == 'cold' else (255, 190, 96, 255)); base.alpha_composite(b.done())
        if name == 'hot':          # what has stuck to it
            r = np.random.default_rng(2); b = Pic(w, h)
            for i in range(70):
                y = 200 + r.random() * 820; x = C + r.normal() * 40; s = 5 + 9 * r.random(); b.poly([(x + s * math.cos(k * 1.05) * (1 + .3 * r.random()), y + s * .7 * math.sin(k * 1.05)) for k in range(6)], (40, 20, 22, 235))
            z = np.asarray(b.done()).copy(); z[..., 3] = np.minimum(z[..., 3], np.asarray(base)[..., 3]); base.alpha_composite(Image.fromarray(z, 'RGBA'))
        save('gauge-' + name, base)

# ---------------------------------------------------------------- the board
def wood(w, h, seed, c):
    r = np.random.default_rng(seed); Y, X = np.mgrid[0:h, 0:w].astype(np.float32); bend = 11 * fog(w, h, 700, 160, seed + 3, 2)
    for _ in range(3):
        x, y = r.random() * w, h * (.2 + .6 * r.random()); d = np.hypot((X - x) / 3.2, Y - y); bend += np.sign(Y - y) * 13 * np.exp(-(d / 26) ** 2)
    y = Y + bend; g = .5 * np.sin(y / 4.6 + 2 * np.sin(y / 23)) + .5 * np.sin(y / 11 + 1.3); g = np.clip(g, -.2, 1) ** 2
    a = col(c) * (1 + .13 * fog(w, h, 500, 22, seed))[..., None]; a = a * (1 - .2 * g * (.6 + .5 * fog(w, h, 300, 30, seed + 5)))[..., None]
    a *= (1.1 - .28 * (Y / h) ** 2)[..., None]; a += 16 * np.exp(-Y / 6)[..., None]; return a
def tags():
    W, H = 1920, 1200; Y, X = np.mgrid[0:H, 0:W].astype(np.float32); a = rock_wall(W, H, 41, '#5b5450', '#26211f', 150)
    lamp = np.clip(1.25 - np.hypot((X - 900) / 1150, (Y - 480) / 760), .12, 1.1); a = a * lamp[..., None] * np.array([1.06, .97, .86], np.float32); im = image(a).convert('RGBA')
    for k, (y0, y1, tilt, c) in enumerate(((150, 412, 5, '#6d5238'), (420, 852, -4, '#63492f'))):
        w, h = 1560, y1 - y0; m = Pic(w, h); m.poly(ragged([(6, 5 + tilt), (w - 5, 4), (w - 8, h - 6), (4, h - 5 - tilt), (6, 5 + tilt)], 1.6, 50 + k, 40), (255,) * 4); m = m.done().split()[3]
        out = Image.new('L', (w + 40, h + 60)); out.paste(m, (20, 20)); s = out.filter(ImageFilter.GaussianBlur(14)); im.paste((8, 5, 5), (180 - 10, y0 - 2), s.point(lambda v: int(v * .7)))
        im.paste((20, 12, 11), (160, y0 - 20), out.filter(ImageFilter.MaxFilter(11))); b = wood(w, h, 60 + k, c) * (.62 + .5 * lamp[y0:y1, 180:1740])[..., None]; im.paste(image(b), (180, y0), m)
        for x in (226, 1694):
            for y in (y0 + 46, y1 - 46):
                b = Pic(40, 40); b.oval(20, 20, 13, 13, (18, 11, 12, 255)); b.oval(19, 19, 9.5, 9.5, (92, 84, 82, 255)); b.oval(16, 16, 3.5, 3.5, (176, 166, 158, 255)); im.alpha_composite(b.done(), (x - 20, y - 20))
    save('tags-board', im.convert('RGB'))
    # a tag, 220 across, by its face and by its back; its hole at the top. The hook's plate is behind it, and its point in front
    for name in ('face', 'back'):
        n = 220; p = Pic(n, n); p.oval(110, 110, 104, 104, (24, 14, 10, 255)); m = Pic(n, n); m.oval(110, 110, 98, 98, (255,) * 4); m.oval(110, 40, 15, 15, (0, 0, 0, 0))
        y, x = np.mgrid[0:n, 0:n].astype(np.float32); d = np.hypot(x - 110, y - 110); L = -(x - 110) * .5 - (y - 110) * .8
        c = col('#b8893f' if name == 'face' else '#8d6b3a') * (1 + L / 420 + .10 * fog(n, n, 60, 60, 5) + .05 * fog(n, n, 3, 40, 6))[..., None]
        rim = np.exp(-((d - 88) / 4) ** 2) * np.sign(L) if name == 'face' else 0 * d; c = c + (46 * rim)[..., None]; c = c * (1 - .38 * np.clip((d - 90) / 9, 0, 1))[..., None]
        st = np.clip(fog(n, n, 40, 40, 8 if name == 'face' else 12) - (.35 if name == 'face' else .05), 0, 1); c = c * (1 - .5 * st)[..., None] + col('#4d5540') * (.35 * st)[..., None]
        base = p.done(); base.alpha_composite(masked(m.done().split()[3], c)); q = Pic(n, n); q.oval(110, 40, 16.5, 16.5, (30, 18, 12, 255), 3.5); r = np.random.default_rng(4)
        for i in range(9 if name == 'face' else 16): x0, y0, g = 40 + 140 * r.random(), 50 + 130 * r.random(), r.random() * 3; q.line([(x0, y0), (x0 + 26 * math.cos(g), y0 + 26 * math.sin(g))], (60, 40, 20, 90), 1.4)
        base.alpha_composite(q.done())
        # (the hole shows the wood in the dark)
        z = np.asarray(base).copy(); hole = np.hypot(x - 110, y - 40) < 13; z[hole] = (34, 22, 16, 255); save('tags-' + name, Image.fromarray(z, 'RGBA'))
    p = Pic(90, 130); I = (20, 13, 14, 255)
    p.poly([(23, 6), (67, 6), (67, 62), (23, 62)], I); p.poly([(27, 10), (63, 10), (63, 58), (27, 58)], (84, 77, 76, 255)); p.line([(28, 11), (62, 11)], (140, 130, 126, 255), 2.5)
    for y in (20, 48): p.oval(45, y, 5.5, 5.5, I); p.oval(44, y - 1, 3.4, 3.4, (150, 140, 134, 255))
    save('tags-plate', p.done()); p = Pic(90, 130); arc = [(45, 34), (45, 84)] + [(45 + 16 - 16 * math.cos(t), 84 + 17 * math.sin(t)) for t in np.linspace(0, math.pi * 1.02, 16)] + [(77, 72)]
    p.line(arc, I, 17); p.oval(77, 72, 8.5, 8.5, I); p.oval(45, 34, 8.5, 8.5, I); p.line(arc, (104, 96, 94, 255), 10); p.oval(77, 72, 5, 5, (150, 140, 134, 255)); p.oval(45, 34, 5, 5, (104, 96, 94, 255)); p.line([(42.5, 34), (42.5, 84)], (164, 154, 148, 255), 2.6); save('tags-hook', p.done())

if __name__ == '__main__': gauge(); tags()

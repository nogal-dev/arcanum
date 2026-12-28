"""The adventurers' board in the capital, from the front (v0.168): dark planks in an iron frame, with the guild's shield, a part for each rank,
and the papers. Stand-in art, drawn here; the words are the game's.
python tools/front/board.py [out folder]  ->  godot/assets/front/board-*.webp"""
import math, sys
import numpy as np
from PIL import Image, ImageFilter
from close import Pic, col, fog, image, masked, ragged, wood
import close
if len(sys.argv) > 1: close.OUT = sys.argv[1]
INK = (20, 12, 10, 255)

def back():
    W, H = 1920, 1200; Y, X = np.mgrid[0:H, 0:W].astype(np.float32); a = np.zeros((H, W, 3), np.float32)
    lamp = np.clip(1.28 - np.hypot((X - 820) / 1300, (Y - 460) / 900), .22, 1.12)
    for i, y0 in enumerate(range(0, H, 150)):          # the planks, one over another
        h = min(150, H - y0); b = wood(W, h, 100 + i, ['#573c29', '#4c3424', '#5d412c'][i % 3]); b[-4:] *= .35; b[:2] *= 1.15; a[y0:y0 + h] = b
    r = np.random.default_rng(9)
    for _ in range(150):                               # years of nails
        x, y = r.random() * W, r.random() * H; d = np.hypot(X - x, Y - y); a *= (1 - .75 * (d < 2.6 + r.random()))[..., None]
    im = image(a * lamp[..., None] * np.array([1.06, .98, .88], np.float32)).convert('RGBA'); p = Pic(W, H)
    def band(x0, y0, x1, y1):
        p.poly([(x0 + 6, y0 + 10), (x1 + 6, y0 + 10), (x1 + 6, y1 + 10), (x0 + 6, y1 + 10)], (0, 0, 0, 90)); p.poly([(x0 - 4, y0 - 4), (x1 + 4, y0 - 4), (x1 + 4, y1 + 4), (x0 - 4, y1 + 4)], INK)
        p.poly([(x0, y0), (x1, y0), (x1, y1), (x0, y1)], (70, 66, 68, 255)); p.line([(x0 + 2, y0 + 3), (x1 - 2, y0 + 3)] if x1 - x0 > y1 - y0 else [(x0 + 3, y0 + 2), (x0 + 3, y1 - 2)], (132, 126, 124, 255), 3)
        n = max(2, int(max(x1 - x0, y1 - y0) / 190))
        for i in range(n + 1):
            t = (i + .5) / (n + 1); x, y = (x0 + (x1 - x0) * t, (y0 + y1) / 2) if x1 - x0 > y1 - y0 else ((x0 + x1) / 2, y0 + (y1 - y0) * t)
            p.oval(x, y, 9, 9, INK); p.oval(x - 1, y - 1, 6.5, 6.5, (116, 108, 106, 255)); p.oval(x - 3, y - 3, 2.4, 2.4, (190, 182, 176, 255))
    band(1196, 215, 1218, 1070); band(1236, 640, 1800, 660); band(70, 215, 1800, 235); band(70, 1060, 1800, 1084); band(60, 100, 84, 1084); band(1800, 100, 1824, 1084); band(60, 96, 1824, 120)
    # the shield: a road between two hills, and two pairs of footprints, going out and coming in
    cx, cy = 960, 150; sh = lambda g: [(cx - 74 - g, 62 - g), (cx + 74 + g, 62 - g), (cx + 74 + g, 150)] + [(cx + (74 + g) * math.cos(t), 150 + (92 + g) * math.sin(t)) for t in np.linspace(0, math.pi, 24)]
    p.poly([(x + 7, y + 11) for x, y in sh(6)], (0, 0, 0, 110)); p.poly(sh(7), INK); p.poly(sh(0), (142, 52, 40, 255)); p.poly(sh(-11), (96, 32, 30, 255)); p.poly(sh(-15), (150, 58, 44, 255))
    p.poly([(cx - 12, 82), (cx + 12, 82), (cx + 34, 206), (cx + 16, 222), (cx - 16, 222), (cx - 34, 206)], (222, 190, 128, 255))
    for k in range(4): y = 98 + 30 * k; g = 1 + k * .35; p.oval(cx - 5 * g - (k % 2) * 3, y, 3.2 * g, 5 * g, (110, 66, 40, 255)); p.oval(cx + 6 * g - (k % 2) * 3, y + 13, 3.2 * g, 5 * g, (110, 66, 40, 255))
    p.line([(cx - 66, 70), (cx - 66, 146)], (206, 110, 84, 150), 4)
    im.alpha_composite(p.done()); close.save('board-back', im.convert('RGB'))

def paper(name, w, h, seed, tone, fold=False, torn=0):
    r = np.random.default_rng(seed); m = Pic(w, h); q = 8 + torn
    m.poly(ragged([(q, q), (w - q, q + r.random() * 4), (w - q - r.random() * 3, h - q), (q + r.random() * 3, h - q - r.random() * 4), (q, q)], 1.1 + torn * .35, seed, 12), (255,) * 4); m = m.done().split()[3]
    Y, X = np.mgrid[0:h, 0:w].astype(np.float32); e = np.minimum(np.minimum(X, w - X), np.minimum(Y, h - Y))
    a = col(tone) * (1 + .055 * fog(w, h, w / 2, h / 2, seed) + .03 * fog(w, h, 7, 7, seed + 1))[..., None]; a *= (1 - .22 * np.exp(-e / (w * .045)))[..., None]
    for s in range(2): x, y, R = r.random() * w, r.random() * h, w * (.12 + .12 * r.random()); d = np.hypot(X - x, Y - y); a *= (1 - .10 * np.exp(-((d - R) / 4) ** 2) - .035 * (d < R))[..., None]
    for t in ([.5] if not fold else [.33, .66]): d = Y - h * t; a *= (1 - .10 * np.exp(-(d / 2) ** 2) + .05 * np.exp(-((d - 5) / 4) ** 2))[..., None]
    out = Image.new('RGBA', (w + 40, h + 40)); s = Image.new('L', out.size); s.paste(m, (20 + 5, 20 + 9)); s = s.filter(ImageFilter.GaussianBlur(7)); out.paste((0, 0, 0, 255), (0, 0), s.point(lambda v: int(v * .6)))
    line = Image.new('L', out.size); line.paste(m, (20, 20)); out.paste((34, 22, 16, 255), (0, 0), line.filter(ImageFilter.MaxFilter(5 if w < 500 else 7))); out.alpha_composite(masked(m, a), (20, 20)); close.save(name, out)

def scrap():
    """What is left on the nail when a paper has been torn off."""
    p = Pic(110, 80); p.poly([(26, 8), (84, 8), (86, 34), (74, 48), (66, 40), (55, 58), (45, 42), (36, 52), (24, 30)], INK); p.poly([(29, 11), (81, 11), (82, 32), (74, 42), (65, 34), (55, 51), (46, 36), (37, 45), (28, 29)], (214, 190, 144, 255)); close.save('board-scrap', p.done())
def nail():
    p = Pic(44, 44); p.oval(25, 28, 13, 12, (0, 0, 0, 90)); p.oval(21, 21, 12, 12, INK); p.oval(20.5, 20.5, 9, 9, (98, 92, 92, 255)); p.oval(17, 17, 3.4, 3.4, (200, 192, 186, 255)); close.save('board-nail', p.done())
def seal(name, c, seed):
    """A drop of wax with the guild's stamp; the rank's letter is the game's."""
    r = np.random.default_rng(seed); n = 110; ring = lambda R: [(55 + (R + 3.5 * math.sin(3 * t + seed) + 2 * math.sin(7 * t)) * math.cos(t), 55 + (R + 3.5 * math.sin(3 * t + seed) + 2 * math.sin(7 * t)) * math.sin(t)) for t in np.linspace(0, math.tau, 60)]
    k = lambda f: tuple(int(min(255, v * f)) for v in col(c)) + (255,); p = Pic(n, n); p.poly([(x + 3, y + 5) for x, y in ring(45)], (0, 0, 0, 90)); p.poly(ring(46), INK); p.poly(ring(42), k(1)); p.poly([(x - 2, y - 3) for x, y in ring(37)], k(1.18)); p.oval(55, 55, 31, 31, k(.72)); p.oval(56, 57, 29, 29, k(.95)); close.save(name, p.done())

back()
for i, t in enumerate(['#dcc698', '#d2b98a', '#e2d2ac', '#cdb793']): paper(f'board-paper{i}', 250, 320, 30 + i, t)
paper('board-note', 215, 170, 41, '#d8c8a4', torn=3); paper('board-folded', 150, 200, 44, '#cbb288', fold=True); paper('board-big', 780, 900, 47, '#dfcb9f')
scrap(); nail(); seal('board-seal-d', '#3f6d4c', 1); seal('board-seal-c', '#3a5d92', 2); seal('board-seal-red', '#a82c26', 3); seal('board-seal-x', '#5a4a6a', 4)

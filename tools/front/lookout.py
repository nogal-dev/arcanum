"""The Galecrag's lookout seen from the front (docs/vista-de-frente.md): the four zones round Hollowmere from the watchman's post, looking east.
From left (north) to right (south): the stone road, the quarry, the ring of mountains far behind, Hollowmere, the valley of ash with its volcano,
the marsh and the sea, and Rimewater under the glacier. Stand-in art, drawn here. What depends on your game is a piece of its own.
python tools/front/lookout.py [out folder]  ->  godot/assets/front/lookout-*.webp and lookout.json (x, y, w, h in the scene's units)"""
import json, math, os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

OUT = sys.argv[1] if len(sys.argv) > 1 else 'godot/assets/front'
S = 2.5                       # pixels for each unit: the spyglass looks from close
W, TOP, BOT = 3800, 430, 1200
HOR = 596                     # the horizon
HAZE = np.array([196, 168, 176], np.float32)
rng = np.random.default_rng(7)
PLACES = {}

# ---------------------------------------------------------------- noise
N = 1024
def _fbm(seed, first=4, octaves=7):
    r = np.random.default_rng(seed); a = np.zeros((N, N), np.float32); amp = 1.0; tot = 0
    for o in range(octaves):
        n = first * 2 ** o
        if n > N: break
        g = r.random((n, n), np.float32); g = np.pad(g, 2, mode='wrap')
        k = N // n; im = Image.fromarray(g).resize(((n + 4) * k, (n + 4) * k), Image.BICUBIC)
        a += amp * np.asarray(im)[2 * k:2 * k + N, 2 * k:2 * k + N]; tot += amp; amp *= .55
    a /= tot; return (a - a.mean()) / a.std()
NOISE = [_fbm(i) for i in range(5)]
def noise(i, u, v):
    u = np.mod(u, 1) * N; v = np.mod(v, 1) * N
    x0 = u.astype(np.int32) % N; y0 = v.astype(np.int32) % N; fx = u - np.floor(u); fy = v - np.floor(v); x1 = (x0 + 1) % N; y1 = (y0 + 1) % N; t = NOISE[i]
    return (t[y0, x0] * (1 - fx) + t[y0, x1] * fx) * (1 - fy) + (t[y1, x0] * (1 - fx) + t[y1, x1] * fx) * fy
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def col(h): return np.array([int(h[i:i + 2], 16) for i in (1, 3, 5)], np.float32)
def far(y): return np.clip(1 - (y - HOR) / 420, 0, 1) ** 1.6 * .72       # how much of the haze is on what stands at y
ICE = np.array([206, 208, 226], np.float32)     # (the snow keeps its white)
def hz(h, y, a=255, haze=HAZE): c = col(h) * (1 - far(y)) + haze * far(y); return tuple(int(v) for v in c) + (a,)

# ---------------------------------------------------------------- pieces
def save(name, im, x, y):
    im.save(f'{OUT}/lookout-{name}.webp', quality=90, method=5); PLACES[name] = [round(x, 2), round(y, 2), round(im.width / S, 2), round(im.height / S, 2)]
class Piece:
    """Something drawn on its own, in the scene's units; k finer while it is drawn."""
    def __init__(s, x0, y0, x1, y1, k=2): s.o = (x0, y0); s.k = S * k; s.im = Image.new('RGBA', (int((x1 - x0) * s.k), int((y1 - y0) * s.k))); s.d = ImageDraw.Draw(s.im); s.fine = k
    def p(s, pts): return [((x - s.o[0]) * s.k, (y - s.o[1]) * s.k) for x, y in pts]
    def poly(s, pts, c): s.d.polygon(s.p(pts), fill=c)
    def line(s, pts, c, w): s.d.line(s.p(pts), fill=c, width=max(1, round(w * s.k)), joint='curve')
    def oval(s, x, y, a, b, c): q = s.p([(x - a, y - b), (x + a, y + b)]); s.d.ellipse(q[0] + q[1], fill=c)
    def blur(s, r): s.im = s.im.convert('RGBa').filter(ImageFilter.GaussianBlur(r * s.k)).convert('RGBA'); s.d = ImageDraw.Draw(s.im)
    def done(s): return s.im.convert('RGBa').resize((s.im.width // s.fine, s.im.height // s.fine), Image.LANCZOS).convert('RGBA')
    def save(s, name): save(name, s.done(), *s.o)
def rough(pts, amp, seed, closed=True, step=6):
    r = np.random.default_rng(seed); out = []; q = pts + [pts[0]] if closed else pts
    for a, b in zip(q, q[1:]):
        n = max(1, int(math.dist(a, b) / step))
        for i in range(n): t = i / n; out.append((a[0] + (b[0] - a[0]) * t + r.normal() * amp, a[1] + (b[1] - a[1]) * t + r.normal() * amp * .45))
    return out if closed else out + [pts[-1]]
def curve(pts, n=10):
    out = []; q = [pts[0]] + pts + [pts[-1]]
    for i in range(1, len(q) - 2):
        a, b, c, d = q[i - 1:i + 3]
        for k in range(n):
            t = k / n; out.append(tuple(.5 * (2 * b[j] + (c[j] - a[j]) * t + (2 * a[j] - 5 * b[j] + 4 * c[j] - d[j]) * t * t + (3 * b[j] - a[j] - 3 * c[j] + d[j]) * t ** 3) for j in (0, 1)))
    return out + [pts[-1]]
def house(P, x, y, s, roof, wall='#cdb48e', turn=1, lit=0, seed=0):
    """A small house: its lit gable, its long side in shade, and its roof."""
    a, b, h, r = .52 * s, .95 * s, .5 * s, .46 * s; t = turn
    side = [(x, y), (x + b * t, y - .1 * s), (x + b * t, y - .1 * s - h), (x, y - h)]; gab = [(x, y), (x, y - h), (x - a * .5 * t, y - h - r), (x - a * t, y - h - .06 * s), (x - a * t, y - .06 * s)]
    P.poly(side, hz(_dk(wall, .72), y)); P.poly(gab, hz(wall, y))
    P.poly([(x + .06 * s * t, y - h + .05 * s), (x + (b + .06 * s) * t, y - .1 * s - h + .05 * s), (x + (b - a * .5) * t, y - .1 * s - h - r), (x - a * .5 * t, y - h - r - .03 * s)], hz(roof, y))
    P.poly([(x + .06 * s * t, y - h + .05 * s), (x - a * .5 * t, y - h - r - .03 * s), (x - (a + .07 * s) * t, y - h + .02 * s), (x - (a) * t, y - h - .1 * s), (x - a * .5 * t, y - h - r + .09 * s)], hz(_dk(roof, .8), y))
    if lit:
        for q in [(x + b * .3 * t, y - .28 * s), (x + b * .68 * t, y - .32 * s)][:lit]: P.poly([(q[0], q[1] - .11 * s), (q[0] + .15 * s * t, q[1] - .125 * s), (q[0] + .15 * s * t, q[1] + .06 * s), (q[0], q[1] + .075 * s)], (255, 214, 128, 255))
def _dk(h, k): return '#%02x%02x%02x' % tuple(int(min(255, v * k)) for v in col(h))
def tree(P, x, y, s, c):
    for q in range(3): P.oval(x + (q - 1) * s * .3, y - s * (.5 + .16 * (q == 1)), s * .36, s * .34, hz(_dk(c, .8 + .14 * q), y))
def pine(P, x, y, s, c):
    for q in range(4): w = s * (.32 - .065 * q); b = y - s * (.08 + .22 * q); P.poly([(x - w, b), (x + w, b), (x, b - s * .38)], hz(_dk(c, .82 + .08 * q), y))

# ---------------------------------------------------------------- the land
def land():
    w, h = int(W * S), int((BOT - TOP) * S)
    X, Y = np.meshgrid(np.arange(w, dtype=np.float32) / S, np.arange(h, dtype=np.float32) / S + TOP)
    z = 1 / np.maximum((Y - HOR + 5) / 600, .008); U = (X - 1900) * z / 2600; V = z * .55
    # rolling hills, one behind another
    crest = [(HOR + 4, 3), (HOR + 20, 8), (HOR + 46, 13), (HOR + 84, 14), (HOR + 134, 12), (HOR + 205, 16), (HOR + 300, 34), (HOR + 420, 60)]
    which = np.full((h, w), -1, np.int8); under = np.full((h, w), 999, np.float32); line = X[0]
    for i, (b, a) in enumerate(crest):
        c = b - a * (.8 * noise(0, line / (520 + 190 * i) + i * .37, np.full(w, i * .21, np.float32)) * .8 + .25 * noise(1, line / (300 + 40 * i), np.full(w, i * .31, np.float32)))
        m = Y >= c[None]; which[m] = i; under = np.where(m, Y - c[None], under)
    n1 = noise(2, U * 1.1, V * 1.1); n2 = noise(3, U * 3.2, V * 6.4); n3 = noise(4, X / 260, Y / 90); fine = noise(1, U * 21, V * 21)
    # what each piece of ground is
    base = col('#6f7f45')[None, None] + 0 * X[..., None]
    base = base + (col('#8c8a4c') - base) * smooth(-.4, 1.2, n1)[..., None]
    base = base + (col('#4c6638') - base) * smooth(-.6, 2.4, n2 - .3 * n1)[..., None] * .6
    def biome(cx, cy, rx, ry, c, soft=.35, rag=.16):
        q = np.hypot((X - cx) / rx, (Y - cy) / ry) + rag * n3; return smooth(1 + soft, 1 - soft, q)[..., None], col(c)
    def lay(m, c, mottle=.18): 
        nonlocal base; cc = c[None, None] * (1 + mottle * (.6 * n2 + .4 * fine)[..., None] * .5); base = base * (1 - m) + cc * m
    lay(*biome(640, 760, 520, 120, '#a08a5e')); lay(*biome(1420, 640, 420, 40, '#8e7a62'))
    lay(*biome(2300, 726, 560, 78, '#4a4044', .3)); lay(*biome(2420, 700, 330, 50, '#332c33', .3))
    lay(*biome(2960, 850, 470, 130, '#5f7a5a', .3)); lay(*biome(3080, 830, 330, 74, '#7d8a6a', .3))
    lay(*biome(3780, 860, 420, 330, '#dfe8f0', .22, .22)); lay(*biome(3760, 700, 300, 90, '#e4ecf4', .3, .2))
    # the light: low, from behind you, warm on what faces it
    gx = noise(2, U * 1.1 + .004, V * 1.1) - n1; shade = 1 + np.clip(gx * 6, -.16, .16)
    c = base * shade[..., None]
    size = np.array([a for _, a in crest], np.float32)[np.maximum(which, 0)]
    c *= (1.13 - .34 * smooth(0, 1, under / (size * 3.4)) + .16 * np.exp(-under / (size * .28)))[..., None]
    c = c * np.array([1.07, 1.0, .93]) 
    f = np.clip(far(Y) + .05, 0, 1)[..., None]; ice = smooth(3420, 3640, X + 40 * n3)[..., None]; c = c * (1 - f) + (HAZE * (1 - ice) + ICE * ice) * f
    alpha = np.where(which >= 0, np.clip(under * S, 0, 1), 0)
    im = Image.fromarray(np.dstack([np.clip(c, 0, 255), alpha * 255]).astype(np.uint8), 'RGBA')
    return im, X, Y, n3


# ---------------------------------------------------------------- what stands on it
ROAD_N = [(118, 672), (190, 684), (262, 702), (330, 728), (384, 752), (420, 772)]       # the stone road, away to the north
PRINTS = [(141, 664, 1), (196, 698, 1), (236, 682, 1), (300, 736, 1), (322, 706, 1), (404, 736, 1)]   # and what stepped over it
LAVA = [(2330, 652), (2350, 668), (2322, 684), (2290, 694), (2310, 708), (2380, 716), (2440, 728), (2500, 744)]
FARM, CAMP, VEGA = (2010, 792), (2200, 690), (2150, 726)
LIGHT = (3392, 770)
HALLA = (3110, 742)
STILTS = (2905, 868)
QUARRY = (640, 752)
HUB = (1650, 856)

def road(P, pts, wide, c='#b79a6c'):
    q = curve(pts)
    for a, b in zip(q, q[1:]): P.line([a, b], hz(c, a[1]), max(.8, (a[1] - 590) / 260 * wide))

def static(im, X, Y, n3):
    P = Piece(0, TOP, W, BOT, 1); r = np.random.default_rng(3)
    # the sea, behind the marsh
    q = [(2700, 606), (2760, 601), (3640, 601), (3640, 716), (3540, 752), (3430, 772), (3340, 762), (3260, 744), (3160, 716), (3040, 694), (2900, 662), (2780, 626)]
    P.poly(q, (255, 255, 255, 255)); m = np.asarray(P.im)[..., 3]; g = smooth(601, 740, np.linspace(TOP, BOT, P.im.height))[:, None, None]; c = np.array([206, 176, 178]) * (1 - g) + np.array([86, 118, 140]) * g
    P.im = Image.fromarray(np.dstack([np.broadcast_to(c, m.shape + (3,)), m]).astype(np.uint8), 'RGBA'); P.d = ImageDraw.Draw(P.im)
    for i in range(420):
        y = 606 + 156 * r.random() ** 1.3; x = 2740 + 860 * r.random()
        if Image.Image.getpixel(P.im, (min(P.im.width - 1, int(x * S)), int((y - TOP) * S)))[3] > 0: P.line([(x, y), (x + 6 + (y - 610) * .22, y)], (232, 196, 180, 70), .7)
    im.alpha_composite(P.im); P = Piece(0, TOP, W, BOT, 1)
    # the marsh: its great channel, the arms, the saltpans, reeds
    for w, c in ((15, '#46503e'), (12, '#6f98a4'), (6, '#93b4b8')):
        ch = curve([(3600, 900), (3420, 884), (3260, 902), (3120, 880), (2980, 886), (2860, 850), (2930, 812), (3060, 800), (3170, 778), (3270, 750)])
        for a, b in zip(ch, ch[1:]): P.line([a, b], hz(c, a[1]), w * (a[1] - 610) / 260)
        for arm in ([(2980, 886), (2900, 916), (2800, 918)], [(3120, 880), (3180, 930), (3290, 950)], [(3060, 800), (2990, 778), (2900, 770)], [(3260, 902), (3330, 850), (3310, 800), (3350, 770)]): P.line(curve(arm), hz(c, arm[1][1]), w * .32)
    for i in range(150):
        x = 2560 + 800 * r.random(); y = 730 + 220 * r.random(); a = (y - 600) / 260 * (6 + 18 * r.random()); P.oval(x, y, a, a * .17, hz('#7fa3a8', y, 190)); P.line([(x - a * .7, y - a * .05), (x + a * .5, y - a * .05)], (232, 204, 186, 120), .8)
    for i in range(12):
        x = 2650 + 34 * (i % 4) + 9 * (i // 4); y = 800 + 13 * (i // 4); P.poly([(x, y), (x + 29, y - 1), (x + 34, y + 9), (x + 3, y + 10)], hz(['#c9c2b2', '#b9c8c4', '#dcd4c6'][i % 3], y))
    for i in range(900):
        x = r.normal(3060, 190); y = r.normal(845, 48)
        if 740 < y < 960: h = (y - 600) / 260 * 9; P.line([(x, y), (x + r.normal() * 1.5, y - h)], hz(['#7f8050', '#94905c', '#5f6d42'][i % 3], y), .8)
    # the lighthouse's rock, Halla's hill
    P.poly(rough([(3340, 778), (3362, 766), (3400, 762), (3436, 768), (3452, 780), (3400, 787)], 1, 9), hz('#6e675e', 780))
    P.poly(rough([(3030, 766), (3062, 744), (3100, 734), (3150, 736), (3190, 752), (3214, 768), (3120, 776)], 1.2, 11), hz('#6f8050', 760)); P.poly(rough([(3150, 740), (3192, 753), (3214, 769), (3170, 772), (3146, 760)], 1, 12), hz('#8f8474', 760))
    # the village on stilts and its causeway
    P.line(curve([(2560, 846), (2700, 852), (2830, 866), (2905, 872), (2990, 862), (3050, 838)]), hz('#4a3a2c', 860), 3.4); P.line(curve([(2560, 844.6), (2700, 850.6), (2830, 864.6), (2905, 870.6), (2990, 860.6), (3050, 836.6)]), hz('#c0a076', 860), 2.2)
    # roads
    road(P, [(420, 772), (520, 800), (760, 836), (1060, 850), (1380, 852), (1650, 860)], 5.5)
    road(P, [(1650, 860), (1820, 830), (1990, 812), (2120, 780), (2260, 752), (2420, 742), (2540, 730)], 5)
    road(P, [(1650, 862), (1800, 900), (2010, 926), (2260, 900), (2560, 846)], 5)
    road(P, [(1650, 862), (1560, 930), (1430, 1000), (1330, 1090), (1290, 1200)], 5.5)
    q = curve(ROAD_N, 14)
    for a, b in zip(q, q[1:]): P.line([a, b], hz('#6d6558', a[1]), (a[1] - 600) / 13); 
    for a, b in zip(q, q[1:]): P.line([a, b], hz('#c9bfae', a[1]), (a[1] - 600) / 17)
    # what stepped over it: the same print, first on one side and then on the other
    for x, y, _ in PRINTS:
        k = (y - 600) / 100; a = 15 * k + 3; b = a * .27
        P.oval(x, y, a * 1.1, b * 1.12, hz('#a39a62', y)); P.oval(x, y - b * .1, a, b, hz('#434a2c', y)); P.oval(x + a * .1, y + b * .26, a * .82, b * .66, hz('#66703c', y))
        for t in (-.55, 0, .55): P.oval(x + a * (1.06 - .22 * abs(t)), y + b * t * 1.25, a * .2, b * .3, hz('#4a5130', y))
    # the quarry, in three steps
    x, y = QUARRY; r0 = 250
    for k, (e, dy, wall, floor) in enumerate(((1.0, 0, '#d9ccb2', '#b3a68c'), (.7, 13, '#b8ab94', '#8d8272'), (.42, 25, '#93887a', '#5d564f'))):
        a, b = r0 * e, 47 * e; cy = y + dy; ring = [(x + math.cos(t) * a * (1 + .05 * math.sin(5 * t + k)), cy + math.sin(t) * b * (1 + .06 * math.sin(3 * t + k * 2))) for t in np.linspace(0, TAU, 90)]
        ring = rough(ring, .7, 20 + k); P.poly(ring, hz(wall, cy - 6)); lip = [(p, q + 13 * (1 if q < cy + b * .3 else 0) * max(0, 1 - max(0, (q - cy) / (b * .3)))) for p, q in ring]
        P.poly([(p, max(q, 0)) for p, q in lip], hz(floor, cy)); 
        for i in range(0, len(ring) - 1):
            p, q = ring[i]
            if q < cy - b * .1 and i % 3 == 0: P.line([(p, q + 1), (p + .4, q + 11)], hz(_dk(wall, .8), cy, 130), .8)
            if q > cy + b * .25: P.line([ring[i], ring[i + 1]], hz('#efe4cc', q), 1.4)
    P.oval(x - 34, y + 38, 27, 4.4, hz('#3f9088', 790)); P.oval(x - 36, y + 37.2, 20, 2.6, hz('#6fb8aa', 790))
    for i in range(46): a = r.random() * TAU; e = .35 + .55 * r.random(); w = 3 + 5 * r.random(); u, v = x + math.cos(a) * r0 * e, y + 12 + math.sin(a) * 40 * e; P.poly([(u, v), (u + w, v - .6), (u + w, v - w * .6), (u, v - w * .55)], hz(['#d6cab4', '#a89c88'][i % 2], v))
    for i, u in enumerate((452, 478, 506, 536)): house(P, u, 822 + (i % 2) * 3, 12, ['#7c5a44', '#5e6470', '#84634a', '#6e5240'][i])
    # trees over the plains, thicker in the woods
    for i in range(1500):
        x = 60 + 2560 * r.random(); y = 640 + 420 * r.random() ** 1.2; d = noise(2, np.array([x / 900.]), np.array([y / 260.]))[0]
        if d < .35 or math.hypot((x - 640) / 300, (y - 760) / 64) < 1.1 or math.hypot((x - 1650) / 230, (y - 860) / 60) < 1 or (1950 < x and 670 < y < 800): continue
        s = (y - 596) / 260 * (12 + 8 * r.random()); (pine if d > 1.1 else tree)(P, x, y, s, ['#46603a', '#536b3c', '#3c5638'][i % 3])
    # Hollowmere's fields and its houses
    for i in range(34):
        x = 1360 + 620 * r.random(); y = 812 + 118 * r.random(); w = (y - 600) / 260 * (54 + 36 * r.random()); h = w * .19; sk = w * .3
        if abs(x + w / 2 - 1650) < 105 and abs(y - 862) < 34: continue
        c = ['#b0a050', '#8c9a48', '#c2aa5c', '#79874a', '#9a8450'][i % 5]; P.poly([(x + sk, y - h), (x + w + sk, y - h * 1.1), (x + w, y), (x, y + h * .1)], hz(c, y))
        for j in range(1, 7): t = j / 7; P.line([(x + sk + w * t, y - h), (x + w * t, y)], hz(_dk(c, .84), y, 150), .7)
    q = sorted([(HUB[0] + 96 * math.cos(a) * e, HUB[1] + 26 * math.sin(a) * e) for a, e in [(i * 2.4, .35 + .65 * ((i * .618) % 1)) for i in range(27)]], key=lambda v: v[1])
    for i, (x, y) in enumerate(q): house(P, x, y + 4, 19 + 4 * (i % 3 == 0), ['#a2503c', '#94483a', '#7d5a42', '#b06044', '#6c5a50'][i % 5], turn=1 if i % 2 else -1, lit=(1 + i % 2) if i % 3 else 0)
    # the volcano, and the range nobody crosses
    for pts, c in (([(2010, 668), (2060, 640), (2130, 628), (2180, 606), (2250, 620), (2300, 598), (2380, 610), (2520, 640), (2600, 668)], '#5b4a50'),):
        P.poly(rough(pts, 2, 31), hz(c, 640))
    vol = [(2196, 672), (2250, 634), (2302, 584), (2338, 540), (2362, 510), (2378, 503), (2396, 510), (2410, 506), (2428, 512), (2456, 552), (2500, 602), (2558, 640), (2620, 672)]
    P.poly(rough(vol, 1.4, 33), hz('#6b5057', 634)); P.poly(rough([(2404, 508), (2428, 512), (2456, 552), (2500, 602), (2558, 640), (2620, 672), (2490, 672), (2450, 610), (2420, 560)], 1.6, 34), hz('#4c3a44', 634))
    for i in range(80): t = r.random(); a = r.random(); y = 520 + 140 * t; m = 2384 + (a - .5) * (30 + 330 * t ** 1.2); P.line([(m, y), (m + (m - 2384) * .12, y + 8 + 14 * t)], hz(['#7d6066', '#54414a'][i % 2], 640, 150), 1)
    P.poly([(2360, 512), (2378, 505), (2396, 511), (2410, 507), (2428, 513), (2410, 519), (2376, 519)], (58, 34, 36, 255))
    # the valley: the stakes, Vegahonda's roofs, the river's bed, tents and farm
    bed = curve(LAVA)
    for a, b in zip(bed, bed[1:]): P.line([a, b], hz('#1f181b', a[1]), (a[1] - 610) / 9)
    P.oval(2520, 748, 46, 7.5, hz('#1f181b', 750))
    for i in range(11): x = VEGA[0] + (i * 37 % 90) - 45; y = VEGA[1] + (i % 4) * 4; P.poly([(x - 7, y), (x, y - 5), (x + 9, y - 5.6), (x + 14, y - .6)], hz(['#7b7276', '#6a5f64'][i % 2], y))
    P.poly([(VEGA[0] + 9, 729), (VEGA[0] + 9, 716), (VEGA[0] + 13, 716), (VEGA[0] + 13, 729)], hz('#8f8078', 726))
    for i in range(24): x = 2060 + i * 14; y = 789 - i * 1.7 - 3 * math.sin(i * .5); P.line([(x, y), (x, y - 6)], hz('#d8c49a' if i < 12 else '#7c716c', y), 1.3)
    im.alpha_composite(P.im); P = Piece(0, TOP, W, BOT, 1)
    # Rimewater: the snow, the foot of its glacier and the frozen lake
    P.poly(rough([(3520, 700), (3568, 660), (3622, 640), (3650, 604), (3700, 560), (3760, 526), (3806, 512), (3806, 800), (3560, 800), (3470, 768)], 2.2, 41), hz('#dbe5f0', 690, haze=ICE))
    for x0, y0, x1, y1 in ((3700, 566, 3650, 690), (3760, 534, 3726, 690), (3790, 524, 3790, 690)): P.line(rough([(x0, y0), ((x0 + x1) / 2 + 8, (y0 + y1) / 2), (x1, y1)], 2.4, x0, False), hz('#8fa8c8', 690, 170, ICE), 3)
    P.poly(rough([(3520, 868), (3600, 838), (3720, 826), (3806, 828), (3806, 904), (3700, 916), (3580, 908)], 1.4, 44), hz('#93bcd8', 860, haze=ICE)); P.poly(rough([(3560, 872), (3640, 850), (3740, 842), (3700, 862), (3620, 878)], 1.2, 46), (222, 240, 250, 190))
    for k in range(5): P.line(rough([(3560 + 50 * k, 900 - 5 * k), (3600 + 46 * k, 864 - 4 * k)], 2.4, 45 + k, False), (244, 251, 255, 200), 1.1)
    for i in range(110): x = 3380 + 420 * r.random() ** .8; y = 770 + 270 * r.random(); pine(P, x, y, (y - 596) / 260 * (17 + 9 * r.random()), ['#5d7a80', '#4c6a70', '#7d98a0'][i % 3])
    im.alpha_composite(P.im)
    return im
TAU = math.tau

# ---------------------------------------------------------------- behind it all, and close by
def back():
    """The sky with its bands (stretched by the game), and the far mountains."""
    y = np.linspace(0, 1, 640)[:, None]; stops = [(0, '#3f4f7c'), (.35, '#7a7499'), (.62, '#b98f98'), (.82, '#e2b094'), (1, '#f2d0a2')]
    sky = np.zeros((640, 32, 3), np.float32)
    for (a, c0), (b, c1) in zip(stops, stops[1:]): m = ((y >= a) & (y <= b)).astype(np.float32); t = (y - a) / (b - a); sky = np.where(m[..., None] > 0, (col(c0) * (1 - t[..., None]) + col(c1) * t[..., None]), sky)
    save_flat('sky', Image.fromarray(np.clip(sky, 0, 255).astype(np.uint8)), 0, 0, W, HOR + 30)
    P = Piece(0, 380, W, 640, 1); r = np.random.default_rng(8)
    def range_(x0, x1, base, top, n, c, dark, seed, snow=''):
        r = np.random.default_rng(seed); pts = []
        for i in range(n): x = x0 + (x1 - x0) * (i + .5 + .25 * r.normal() * .6) / n; k = math.sin(math.pi * min(1, max(0, (x - x0) / (x1 - x0)))) ** .55; pts.append((x, base - (base - top) * k * (.62 + .38 * r.random())))
        out = [(x0, base)]
        for a, b in zip(pts, pts[1:] + [(x1, base)]): out += [a, ((a[0] + b[0]) / 2 + r.normal() * 6, base - (base - (a[1] + b[1]) / 2) * .72)]
        P.poly(rough(out + [(x1, base)], 1.6, seed, True, 5), c)
        for (x, y) in pts:
            h = base - y; P.poly(rough([(x, y), (x + h * .34, y + h * .5), (x + h * .5, base), (x + h * .06, base), (x - h * .04, y + h * .45)], 1.3, int(x), True, 5), dark)
            if snow: P.poly(rough([(x, y), (x + h * .13, y + h * .22), (x + h * .03, y + h * .17), (x - h * .05, y + h * .27), (x - h * .13, y + h * .2)], .7, int(x) + 1, True, 4), snow)
    range_(900, 1960, 640, 512, 13, (164, 138, 158, 255), (148, 122, 146, 255), 3)            # the ring
    range_(1040, 1880, 640, 548, 11, (176, 150, 164, 255), (160, 132, 152, 255), 4)
    range_(3280, 3800, 640, 392, 7, (170, 168, 192, 255), (146, 146, 178, 255), 6, (232, 230, 238, 255))   # the glacier's
    for x0, x1, y in ((-20, 900, 598), (1900, 2900, 602)): P.poly(rough([(x0, 640), (x0, y), ((x0 + x1) / 2, y - 12), (x1, y), (x1, 640)], 1.2, int(y), True, 14), (190, 162, 174, 255))
    save('far', P.im, 0, 380)
def save_flat(name, im, x, y, w, h): im.save(f'{OUT}/lookout-{name}.webp', quality=92); PLACES[name] = [x, y, w, h]

def cloud(name, w, h, seed, c, flat=.62):
    """A long cloud of puffs, lit from below."""
    P = Piece(0, 0, w, h, 1); r = np.random.default_rng(seed)
    for i in range(70): t = r.random(); x = w * (.12 + .76 * t); k = math.sin(math.pi * t); a = h * (.1 + .2 * r.random()) * (.5 + k * .8); P.oval(x, h * flat - a * .5 * r.random() * 1.6 * k, a * 1.7, a * .62, c + (150,))
    P.blur(h * .05); a = np.asarray(P.im).astype(np.float32); yy = np.linspace(0, 1, a.shape[0])[:, None]; n = noise(1, np.linspace(0, w / 260, a.shape[1])[None].repeat(a.shape[0], 0) + seed * .13, yy.repeat(a.shape[1], 1) * h / 130)
    a[..., :3] = a[..., :3] * (.86 + .1 * n[..., None]) + np.array([40, 14, -16]) * smooth(.45, .75, yy)[..., None]; a[..., 3] *= np.clip(.95 + .25 * n, 0, 1); im = Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBA').resize((int(w * 1.25), int(h * 1.25)), Image.LANCZOS)
    im.save(f'{OUT}/lookout-{name}.webp', quality=88); PLACES[name] = [0, 0, w, h]

def near():
    """The post's own rail and eave, and under it the mountain's fall."""
    P = Piece(-40, 0, 1960, 1200, 1); r = np.random.default_rng(2)
    def plank(x0, y0, x1, y1, w, c, seed):
        a = math.atan2(y1 - y0, x1 - x0); nx, ny = -math.sin(a) * w / 2, math.cos(a) * w / 2; q = np.random.default_rng(seed)
        P.poly([(x0 + nx, y0 + ny), (x1 + nx, y1 + ny), (x1 - nx, y1 - ny), (x0 - nx, y0 - ny)], tuple(int(v) for v in col(c)) + (255,))
        for i in range(int(w / 2.6)):
            t = q.random() * 2 - 1; s0, s1 = sorted(q.random(2)); P.line([(x0 + (x1 - x0) * s0 + nx * t, y0 + (y1 - y0) * s0 + ny * t), (x0 + (x1 - x0) * s1 + nx * t + q.normal(), y0 + (y1 - y0) * s1 + ny * t)], tuple(int(v) for v in col(c) * (.7 if i % 3 else 1.28)) + (255,), 1 + q.random())
        P.line([(x0 - nx, y0 - ny), (x1 - nx, y1 - ny)] if ny > 0 else [(x0 + nx, y0 + ny), (x1 + nx, y1 + ny)], (150, 106, 78, 255), 2.4)
    for i in range(9): plank(-60 + i * 236, 22 + 7 * math.sin(i * 2.2), 190 + i * 236, 26 + 7 * math.sin(i * 1.7), 74, ['#3d2c26', '#46332a', '#38292a'][i % 3], i)
    plank(-60, 72, 1980, 64, 26, '#2f2220', 40)
    for x, t in ((92, 6), (1836, -5)): plank(x + t, 40, x, 1220, 46, '#3a2a25', int(x)); plank(x + t, 250, x + (110 if x < 900 else -110), 78, 26, '#35261f', int(x) + 1)
    plank(-60, 1052, 1980, 1064, 40, '#4a362b', 60)
    for x in (92, 1838):
        for k in range(5): P.line([(x - 27, 1036 + k * 8), (x + 27, 1040 + k * 8)], (176, 146, 104, 255), 5); P.line([(x - 27, 1039 + k * 8), (x + 27, 1043 + k * 8)], (92, 68, 46, 255), 1.6)
    P.d.rectangle((0, int(1086 * S), P.im.width, P.im.height), fill=(0, 0, 0, 0)) if False else None
    im = P.im.resize((int(P.im.width * .6), int(P.im.height * .6)), Image.LANCZOS); im.save(f'{OUT}/lookout-near.webp', quality=88); PLACES['near'] = [-40, 0, 2000, 1200]

# ---------------------------------------------------------------- under the post: the slopes, and La Calma on its crags
CRAGS = [(1080, 1010, 74), (1222, 968, 82), (1372, 1022, 78), (1520, 972, 86), (1668, 1016, 76), (1822, 986, 74)]
HOMES = [(1062, 1010, 0), (1204, 970, 0), (1246, 962, 1), (1376, 1022, 0), (1500, 976, 0), (1548, 966, 1), (1670, 1016, 1), (1822, 988, 0)]
HUES = ['#c2503a', '#d79a3c', '#3f7f92', '#c2503a', '#6f8f4a', '#d79a3c', '#3f7f92', '#b0567a']
def slopes():
    P = Piece(0, 960, 4200, 1210, 1); r = np.random.default_rng(21); X = np.linspace(0, 4200, 420)
    for k, (b, a, c) in enumerate(((1052, 34, '#5a5a3e'), (1108, 40, '#48482f'), (1160, 30, '#35352a'))):
        # (lower in the middle, where the village is)
        y = b - a * noise(0, X / 900 + k * .3, X * 0 + k * .2) * .6 + 74 * np.exp(-((X - 1460) / 600) ** 2) * (1 - k * .3)
        P.poly(list(zip(X, y)) + [(4200, 1210), (0, 1210)], tuple(int(v) for v in col(c)) + (255,))
        for i in range(330):
            x = 4200 * r.random(); yy = np.interp(x, X, y) + 60 * r.random() - 4; s = 30 + 26 * r.random() + 10 * k; q = r.random(); c1 = ['#3c5238', '#48603c', '#2f4634'][i % 3] if q < .6 else ['#c08a34', '#b0742e'][i % 2]
            P.line([(x, yy), (x, yy - s * .3)], (52, 38, 32, 255), 2)
            for m in range(4): w = s * (.3 - .06 * m); t = yy - s * (.12 + .21 * m); d = .6 + .12 * m + .06 * k * 0; P.poly([(x - w, t), (x + w, t), (x, t - s * .36)], tuple(int(v) for v in col(_dk(c1, d))) + (255,)); P.poly([(x - w, t), (x - w * .2, t), (x, t - s * .36)], tuple(int(min(255, v)) for v in col(_dk(c1, d * 1.35)) * np.array([1.1, 1, .85])) + (255,))
    save('slopes', P.im, 0, 960)
def calma():
    P = Piece(960, 860, 1940, 1210, 2); r = np.random.default_rng(23); flat = lambda c, k=1.0: tuple(int(v) for v in col(_dk(c, k))) + (255,)
    order = sorted(range(6), key=lambda i: CRAGS[i][1])
    for i in order:
        x, y, w = CRAGS[i]; n = 9; top = [(x + math.cos(t) * w * (1 + .07 * math.sin(3 * t + i)), y + math.sin(t) * w * .25) for t in np.linspace(0, TAU, 40)]
        low = [(a, b) for a, b in top if b >= y - 1]; low.sort(); foot = [(x + (a - x) * .8 + 4 * math.sin(a), 1210) for a, _ in reversed(low)]
        P.poly(rough(low, .8, i, False) + foot, flat('#7a6d66'))
        for k in range(26):                                             # its faces, lit from the left
            t = r.random(); a = x - w + 2 * w * t; y0 = np.interp(a, [q[0] for q in low], [q[1] for q in low]); b = 9 + 13 * r.random(); h = 40 + 170 * r.random(); P.poly([(a, y0 + 2), (a + b, y0 + 2 + r.random() * 3), (a + b * .7, y0 + h), (a + b * .2, y0 + h * .8)], flat('#94847a' if t < .45 else '#5a4f52', .92 + .2 * r.random()))
        P.poly(rough(top, .9, 50 + i), flat('#8a7f58')); P.poly(rough([(a, b - 2.4) for a, b in top], .8, 60 + i), flat('#a29a58')); P.poly(rough([(x + (a - x) * .7, y + (b - y) * .6 - 3) for a, b in top], 1, 70 + i), flat('#b3a665'))
    save('crags', P.done(), 960, 860)
    B = Piece(960, 860, 1940, 1210, 2)
    for a, b, n in ((0, 1, 0), (1, 2, 1), (2, 3, 2), (3, 4, 3), (4, 5, 4)):
        (x0, y0, w0), (x1, y1, w1) = CRAGS[a], CRAGS[b]; t = math.atan2((y1 - y0) * 3, x1 - x0); p = (x0 + math.cos(t) * w0 * .96, y0 + math.sin(t) * w0 * .24); q = (x1 - math.cos(t) * w1 * .96, y1 - math.sin(t) * w1 * .24)
        c = [(p[0] + (q[0] - p[0]) * k / 12, p[1] + (q[1] - p[1]) * k / 12 + 9 * math.sin(math.pi * k / 12)) for k in range(13)]
        B.line(c, flat('#4a3628'), 5.5); B.line([(u, v - 1) for u, v in c], flat('#a07c54'), 3.4)
        for d in (-7, -8.5): B.line([(u, v + d) for u, v in c], flat('#cbb084' if d < -8 else '#54402e'), 1)
        for u, v in c[::2]: B.line([(u, v), (u, v - 8)], flat('#7c6448'), .9)
    save('bridges', B.done(), 960, 860)
    global far; keep = far
    far = lambda y: 0 * y
    for i, (x, y, f) in enumerate(HOMES):
        t = -1 if f else 1; s = 41
        for torn in (0, 1):
            H = Piece(x - 60, y - 70, x + 60, y + 14, 2)
            H.oval(x + 6 * t, y - 2, 36, 7, (60, 50, 34, 90))
            if not torn: house(H, x, y, s, HUES[i], '#e2cda6', turn=t, lit=2)
            else:
                house(H, x, y, s, '#5b4a3c', '#c9b48e', turn=t, lit=0); H.poly([(x + 4 * t, y - 26), (x + 34 * t, y - 28), (x + 26 * t, y - 42), (x - 2 * t, y - 40)], (38, 28, 26, 255))
                for k in range(5): H.line([(x + (3 + 7 * k) * t, y - 25), (x + (-6 + 7 * k) * t, y - 41)], flat('#8a6a48'), 1.6)
            save(f'calma-{i}' + ('-torn' if torn else ''), H.done(), *H.o)
    far = keep

# ---------------------------------------------------------------- what depends on your game
def pieces():
    r = np.random.default_rng(12)
    P = Piece(2240, 630, 2590, 770, 2)                                   # the lava, running
    bed = curve(LAVA)
    for w, c in ((1.0, (214, 78, 26, 255)), (.62, (252, 142, 44, 255)), (.26, (255, 226, 140, 255))):
        for a, b in zip(bed, bed[1:]): P.line([a, b], c, w * (a[1] - 610) / 11)
        P.oval(2520, 748, 44 * w ** .5, 6.6 * w ** .5, c)
    P.save('lava')
    P = Piece(2240, 630, 2590, 770, 2)                                   # and gone cold
    for a, b in zip(bed, bed[1:]): P.line([a, b], hz('#3b3236', a[1]), (a[1] - 610) / 10)
    P.oval(2520, 748, 45, 7, hz('#3b3236', 750))
    for i in range(24): a = bed[int(r.random() * (len(bed) - 1))]; P.line([(a[0] - 3, a[1]), (a[0] + 5 * r.random(), a[1] + 1.4 * r.normal())], hz('#6a5d60', a[1]), .7)
    P.save('lava-cold')
    P = Piece(FARM[0] - 90, FARM[1] - 50, FARM[0] + 110, FARM[1] + 40, 3)     # the farm, in the last of the green
    P.oval(FARM[0], FARM[1] + 6, 66, 14, hz('#7c8f4a', 800)); P.poly([(FARM[0] + 20, FARM[1] + 2), (FARM[0] + 62, FARM[1]), (FARM[0] + 72, FARM[1] + 11), (FARM[0] + 22, FARM[1] + 13)], hz('#b5a254', 800))
    for i in range(1, 7): P.line([(FARM[0] + 20 + 6.4 * i, FARM[1] + 1), (FARM[0] + 22 + 7.4 * i, FARM[1] + 12)], hz('#8d8242', 800), .7)
    for x, y in ((-52, 2), (-44, 8), (-36, 0), (12, -3)): tree(P, FARM[0] + x, FARM[1] + y, 15, '#5a7440')
    house(P, FARM[0] - 14, FARM[1] + 5, 17, '#8c5a40', lit=2); house(P, FARM[0] + 8, FARM[1] + 9, 11, '#7a6450', turn=-1); P.save('farm')
    P = Piece(FARM[0] - 90, FARM[1] - 50, FARM[0] + 110, FARM[1] + 40, 3)     # under the black
    P.poly(rough([(FARM[0] - 60, FARM[1] + 10), (FARM[0] - 30, FARM[1] - 4), (FARM[0] + 30, FARM[1] - 8), (FARM[0] + 104, FARM[1] - 20), (FARM[0] + 108, FARM[1] - 6), (FARM[0] + 70, FARM[1] + 12), (FARM[0], FARM[1] + 20)], 1.4, 51), hz('#2a2226', 800))
    for i in range(26): x = FARM[0] - 40 + 130 * r.random(); y = FARM[1] - 4 + 16 * r.random(); P.line([(x, y), (x + 7, y + r.normal() * 1.5)], hz('#5c5054', y), .8)
    P.poly([(FARM[0] - 14, FARM[1] + 4), (FARM[0] - 7, FARM[1] - 4), (FARM[0] + 6, FARM[1] - 5), (FARM[0] + 10, FARM[1] + 2)], hz('#6d4634', 800)); P.save('farm-gone')
    P = Piece(CAMP[0] - 60, CAMP[1] - 30, CAMP[0] + 60, CAMP[1] + 24, 4)      # the ash gatherers' tents
    for i, (x, y) in enumerate(((-26, -2), (-8, -5), (12, -3), (-16, 6), (6, 7))): s = 8 if i < 3 else 9; X0, Y0 = CAMP[0] + x, CAMP[1] + y; P.poly([(X0 - s, Y0), (X0, Y0 - s * .95), (X0 + s * .2, Y0)], hz('#c8a882', Y0)); P.poly([(X0 + s * .2, Y0), (X0, Y0 - s * .95), (X0 + s, Y0 - 1.4)], hz('#8a6a56', Y0))
    P.save('tents')
    P = Piece(CAMP[0] - 60, CAMP[1] - 30, CAMP[0] + 60, CAMP[1] + 24, 4)
    P.poly(rough([(CAMP[0] - 40, CAMP[1] + 4), (CAMP[0] - 20, CAMP[1] - 8), (CAMP[0] + 26, CAMP[1] - 7), (CAMP[0] + 58, CAMP[1] + 8), (CAMP[0] + 20, CAMP[1] + 14)], .8, 52), hz('#241c20', 690)); P.save('tents-gone')
    P = Piece(1960, 690, 2560, 800, 2)                                   # grass on the ash, since it rains
    for i in range(2600):
        x = 1980 + 560 * r.random() ** 1.15; y = 700 + 94 * r.random(); 
        if noise(3, np.array([x / 300]), np.array([y / 90]))[0] > .1: P.line([(x, y), (x + 2 + 4 * r.random(), y - .4)], hz(['#7d9a48', '#93ab56', '#66843e'][i % 3], y, 210), 1.2)
    P.blur(.35); P.save('green')
    P = Piece(LIGHT[0] - 24, LIGHT[1] - 66, LIGHT[0] + 24, LIGHT[1] + 6, 4)  # the lighthouse
    x, y = LIGHT; P.poly([(x - 6.5, y), (x - 4.2, y - 44), (x + 4.2, y - 44), (x + 6.5, y)], hz('#e6dccb', 780)); P.poly([(x + 1, y), (x + .8, y - 44), (x + 4.2, y - 44), (x + 6.5, y)], hz('#a89c96', 780)); P.poly([(x - 5.9, y - 14), (x - 5.4, y - 22), (x + 5.4, y - 22), (x + 5.9, y - 14)], hz('#a4513f', 780)); P.poly([(x - 6, y - 44), (x + 6, y - 44), (x + 6, y - 46), (x - 6, y - 46)], hz('#54464a', 780)); P.poly([(x - 3.4, y - 46), (x + 3.4, y - 46), (x + 3.4, y - 53), (x - 3.4, y - 53)], hz('#6d7f8a', 780)); P.poly([(x - 5, y - 53), (x + 5, y - 53), (x, y - 59)], hz('#7a4038', 780)); house(P, x - 8, y + 1, 9, '#7a5c4c', turn=-1); P.save('lighthouse')
    for name, c in (('halla', '#7488a0'), ('halla-burnt', '')):
        P = Piece(HALLA[0] - 24, HALLA[1] - 30, HALLA[0] + 30, HALLA[1] + 8, 4)
        if c: house(P, HALLA[0], HALLA[1], 14, c, '#b8b0a4', lit=1)
        else: P.oval(HALLA[0] + 3, HALLA[1], 13, 2.6, (40, 32, 34, 230)); [P.line([(HALLA[0] + a, HALLA[1]), (HALLA[0] + a + b, HALLA[1] - h)], (44, 34, 36, 255), 1.4) for a, b, h in ((-5, 1, 9), (2, -1, 12), (8, 2, 7), (12, 0, 10))]
        P.save(name)
    for i in range(8):                                                 # the village on stilts, house by house
        x = STILTS[0] + (i % 4) * 27 - 48 + 8 * (i // 4); y = STILTS[1] + (i // 4) * 15 - 5; P = Piece(x - 20, y - 26, x + 26, y + 12, 4)
        for q in (-6, 0, 7, 13): P.line([(x + q, y - 1), (x + q, y + 6)], hz('#40332a', y), 1.2)
        house(P, x, y, 14.5, ['#6f7f86', '#8a6a4c', '#5f7078', '#94745a'][i % 4], lit=1 + i % 2); P.save(f'stilt-{i}')
    P = Piece(3005, 812, 3175, 872, 3)                                  # the reed bed, burnt
    P.oval(3090, 842, 78, 15, hz('#2b2626', 842, 235)); P.blur(2)
    for i in range(130): x = r.normal(3090, 34); y = r.normal(844, 6); P.line([(x, y), (x + r.normal(), y - 6 * r.random() - 1)], hz('#1c1818', y), .8)
    P.save('reeds-burnt')
    P = Piece(3190, 690, 3250, 740, 4)                                  # the salt ship, once there is a light to come in by
    x, y = 3218, 730; P.poly([(x - 16, y - 4), (x + 17, y - 5), (x + 12, y + 2), (x - 12, y + 2)], hz('#5a4034', 740)); P.line([(x - 2, y - 4), (x - 2, y - 32)], hz('#4a362c', 740), 1); P.poly([(x - 3, y - 30), (x - 13, y - 9), (x - 3, y - 7)], hz('#e8dcc6', 740)); P.poly([(x - 1, y - 28), (x + 14, y - 10), (x - 1, y - 7)], hz('#d2c0a8', 740)); P.save('ship')
    P = Piece(0, 0, 520, 300, 1)                                        # and a shape inside a cloud
    P.poly(rough([(40, 128), (120, 118), (250, 112), (400, 118), (476, 130), (420, 160), (350, 186), (300, 236), (262, 262), (232, 226), (170, 190), (90, 160)], 3, 61), (72, 70, 104, 255))
    for x, w, h in ((130, 16, 40), (164, 11, 66), (196, 20, 48), (232, 13, 92), (262, 22, 60), (300, 12, 78), (336, 18, 44), (372, 10, 58)): P.poly([(x, 122), (x, 118 - h), (x + w / 2, 104 - h - w * .7), (x + w, 118 - h), (x + w, 122)], (72, 70, 104, 255))
    for a, b, h in ((175, 238, 88), (238, 306, 82)): P.line([(a, h), ((a + b) / 2, h + 7), (b, h)], (72, 70, 104, 255), 2.4)
    P.blur(1.2); P.im = P.im.resize((520, 300), Image.LANCZOS); P.im.save(f'{OUT}/lookout-isle.webp', quality=88); PLACES['isle'] = [0, 0, 520, 300]

if __name__ == '__main__':
    pieces(); back(); near(); slopes(); calma()
    for i, (w, h, c) in enumerate(((900, 130, (222, 196, 204)), (640, 90, (206, 180, 196)), (1100, 110, (232, 200, 196)))): cloud(f'cloud-{i}', w, h, i + 1, c)
    im, X, Y, n3 = land(); im = static(im, X, Y, n3); half = im.width // 2
    for i in (0, 1): save(f'land-{i}', im.crop((i * half, 0, (i + 1) * half, im.height)), i * half / S, TOP)
    json.dump(PLACES, open(f'{OUT}/lookout.json', 'w'), indent=0)
    print(len(PLACES), 'pieces')

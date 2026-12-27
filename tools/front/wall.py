"""The frozen flood's wall, seen from the front (v0.155, "A drop"): the ice, two screens wide, with what lies deep in it; the five who can be
reached by eye, each a layer of its own, tinted by how deep they are; Ilse's drawing of her mother; and the snow and the frost that cover it all.
Stand-in art, drawn here.  python tools/front/wall.py [out folder]  ->  godot/assets/front/wall-*.webp"""
import math, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
from close import OUT, col, fog, image, save, Pic, masked

W, H = 3840, 1200
INK = (29, 18, 24, 255)
def rgb(h, k=1.0): return tuple(int(min(255, v * k)) for v in col(h)) + (255,)
def smooth(pts, n=10, closed=True):
    """A soft line through the points."""
    P = [np.array(p, float) for p in pts]; m = len(P); out = []
    for i in range(m if closed else m - 1):
        g = lambda j: P[j % m] if closed else P[max(0, min(m - 1, j))]
        a, b, c, d = g(i - 1), g(i), g(i + 1), g(i + 2)
        for k in range(n): t = k / n; out.append(tuple(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t * t + (3 * b - a - 3 * c + d) * t ** 3)))
    return out + ([] if closed else [tuple(P[-1])])

class Fig(Pic):
    """Somebody, 640 by 1000, in the manner of the portraits: thick outline, flat colour, a little shade on their right."""
    def __init__(s): super().__init__(640, 1000)
    def shape(s, pts, c, soft=True, w=13):
        q = smooth(pts) if soft else pts; s.line(q + q[:2], INK, w * 2); s.poly(q, rgb(c)); return q
    def shade(s, q, c, dx=-26, dy=-10):
        """What of the shape its own copy, moved up and left, doesn't cover."""
        a = Image.new('L', s.im.size); ImageDraw.Draw(a).polygon(s.q(q), fill=255); b = Image.new('L', s.im.size); ImageDraw.Draw(b).polygon(s.q([(x + dx, y + dy) for x, y in q]), fill=255)
        m = np.minimum(np.asarray(a), 255 - np.asarray(b)); s.im.paste(rgb(c, .78), (0, 0), Image.fromarray(m)); s.d = ImageDraw.Draw(s.im)
    def limb(s, pts, c, w=54, hand=None, r=27, cuff=None):
        q = smooth(pts, 12, False)
        s.line(q, INK, w + 25); [s.oval(*p, (w + 25) / 2, (w + 25) / 2, INK) for p in (q[0], q[-1])]
        if hand: s.oval(*hand, r + 12, r + 12, INK)
        s.line(q, rgb(c), w); [s.oval(*p, w / 2, w / 2, rgb(c)) for p in (q[0], q[-1])]
        s.line([(x + w * .24, y + w * .2) for x, y in q], rgb(c, .8), w * .3)
        if cuff: s.line([q[-3], q[-1]], rgb(cuff), w + 4)
        if hand: s.oval(*hand, r, r, rgb('#e8b88a'))
    def head(s, x, y, r, look=0, mouth='smile', brow=0, cheeks=True, skin='#e8b88a'):
        s.oval(x, y, r + 13, r * 1.04 + 13, INK); s.oval(x, y, r, r * 1.04, rgb(skin)); s.eyes = (x, y, r)
        for k in (-1, 1):
            ex = x + k * r * .36 + look * r * .2; ey = y + r * .06
            s.oval(ex, ey, r * .105, r * .15, INK); s.oval(ex + r * .035, ey - r * .06, r * .037, r * .042, (255,) * 4)
            s.line([(ex - r * .17, ey - r * (.30 + brow * k * .08)), (ex + r * .17, ey - r * (.30 - brow * k * .08))], (92, 62, 50, 255), r * .062)
            if cheeks: s.oval(x + k * r * .6 + look * r * .1, y + r * .36, r * .15, r * .12, (226, 140, 116, 255))
        mx = x + look * r * .2; my = y + r * .46
        if mouth == 'smile': s.line(smooth([(mx - r * .17, my - 4), (mx, my + r * .09), (mx + r * .17, my - 4)], 8, False), INK, r * .062)
        elif mouth == 'laugh': s.poly(smooth([(mx - r * .28, my - r * .08), (mx, my - r * .04), (mx + r * .28, my - r * .08), (mx + r * .17, my + r * .22), (mx, my + r * .28), (mx - r * .17, my + r * .22)]), INK); s.oval(mx, my + r * .16, r * .11, r * .07, (206, 104, 98, 255))
        elif mouth == 'o': s.oval(mx, my + r * .04, r * .085, r * .12, INK)
        elif mouth == 'flat': s.line([(mx - r * .15, my), (mx + r * .15, my + 3)], INK, r * .062)

def solveig(arm=True, low=False):
    f = Fig(); hair = '#7a4e2e'
    f.shape([(232, 180), (214, 260), (236, 372), (320, 402), (404, 372), (430, 262), (404, 176), (320, 140)], hair)
    for x in (270, 366): f.limb([(x, 850), (x, 930)], '#4b3a36', 46)
    if low: f.limb([(424, 470), (500, 560), (506, 470)], '#4f7fa8', 52, (506, 420), 30, '#e9e1d0')
    q = f.shape([(246, 420), (394, 420), (430, 520), (418, 610), (478, 780), (508, 880), (320, 906), (150, 880), (170, 780), (222, 610), (210, 520)], '#4f7fa8'); f.shade(q, '#4f7fa8')
    q = f.shape([(258, 560), (382, 560), (418, 700), (430, 846), (320, 862), (214, 846), (226, 700)], '#eae2cf', w=9); f.shade(q, '#eae2cf', -18)
    for x in (268, 318, 368): f.line([(x, 640), (x + (x - 318) * .22, 830)], rgb('#c9bfa8'), 5)
    f.shape([(222, 566), (418, 566), (416, 598), (224, 598)], '#d8cdb4', False, 8)
    f.shape([(236, 414), (320, 398), (404, 414), (372, 480), (320, 540), (268, 480)], '#b06a4e', w=9)      # her shawl
    f.limb([(222, 470), (166, 566), (206, 660)], '#4f7fa8', 52, (222, 690), 28, '#e9e1d0')
    f.head(320, 270, 108, .25, 'o', -.6)
    f.shape([(212, 262), (222, 190), (282, 146), (366, 146), (420, 196), (430, 262), (392, 214), (322, 206), (262, 222)], hair, w=11)
    f.shape([(270, 140), (284, 88), (326, 70), (368, 90), (376, 140), (322, 154)], hair, w=11)      # her bun, coming loose
    for a in ([(410, 190), (460, 176), (500, 196)], [(404, 164), (452, 136), (506, 144)], [(372, 104), (420, 88), (468, 98)]): f.line(smooth(a, 10, False), INK, 17); f.line(smooth(a, 10, False), rgb(hair), 8)
    return f

def hand():
    """Her arm, up, with its palm open toward you: a layer of its own, since it is what moves."""
    f = Fig(); s = '#e8b88a'
    f.limb([(420, 474), (506, 508), (524, 400)], '#4f7fa8', 52, None, 0, '#e9e1d0')
    palm = [(490, 356), (492, 312), (522, 298), (556, 312), (560, 352), (540, 384), (508, 384)]; F = [((500, 314), (488, 250)), ((518, 304), (514, 228)), ((536, 304), (542, 230)), ((553, 314), (570, 252)), ((494, 356), (456, 322))]
    for a, b in F: f.line([a, b], INK, 40); f.oval(*b, 20, 20, INK)
    f.shape(palm, s)
    for a, b in F: f.line([a, b], rgb(s), 20); f.oval(*b, 10, 10, rgb(s))
    f.poly(smooth(palm), rgb(s)); f.line(smooth([(504, 344), (526, 336), (546, 346)], 8, False), rgb(s, .8), 5); f.line(smooth([(502, 328), (520, 350), (522, 374)], 8, False), rgb(s, .8), 5)
    return f

def yrsa():
    f = Fig(); hair = '#b5532c'
    f.shape([(214, 190), (196, 300), (226, 420), (290, 400), (420, 400), (440, 300), (420, 180), (320, 136)], hair)
    for x in (276, 364): f.limb([(x, 850), (x, 930)], '#4b3a36', 46)
    q = f.shape([(240, 416), (400, 416), (432, 520), (414, 612), (486, 790), (500, 886), (320, 908), (146, 886), (160, 790), (226, 612), (208, 520)], '#5c8a4a'); f.shade(q, '#5c8a4a')
    f.shape([(218, 588), (422, 588), (424, 624), (216, 624)], '#8a5a32', False, 8)
    f.limb([(222, 462), (128, 530), (206, 612)], '#5c8a4a', 54, (218, 618), 28, '#e9e1d0')
    f.limb([(418, 462), (520, 500), (566, 430)], '#5c8a4a', 54, (578, 398), 28, '#e9e1d0'); f.line([(580, 396), (612, 342)], INK, 38); f.oval(612, 342, 19, 19, INK); f.line([(580, 396), (612, 342)], rgb('#e8b88a'), 18); f.oval(612, 342, 9, 9, rgb('#e8b88a'))
    f.head(320, 268, 110, -.2, 'laugh', .7)
    f.shape([(210, 270), (214, 186), (276, 140), (370, 140), (426, 190), (432, 268), (404, 206), (300, 190), (252, 214)], hair, w=11)
    br = [(222, 330), (196, 400), (214, 470), (186, 540)]
    f.line(smooth(br, 10, False), INK, 62)
    for i, (x, y) in enumerate(smooth(br, 3, False)): f.oval(x, y, 22, 17, rgb(hair, 1 - .12 * (i % 2)))
    f.oval(186, 552, 15, 12, rgb('#d9c27a'))
    return f

def carter():
    f = Fig(); coat = '#b98a3c'
    for x in (262, 378): f.limb([(x, 760), (x, 910)], '#5a4a44', 66); f.shape([(x - 44, 890), (x + 46, 890), (x + 50, 946), (x - 48, 946)], '#3b2c28')
    q = f.shape([(226, 414), (414, 414), (462, 520), (446, 640), (474, 820), (320, 846), (166, 820), (194, 640), (178, 520)], coat); f.shade(q, coat)
    f.line([(320, 430), (320, 838)], INK, 9); [f.oval(300, y, 9, 9, INK) for y in (520, 600, 680, 760)]
    f.shape([(196, 612), (444, 612), (446, 650), (194, 650)], '#5a3a26', False, 8); f.shape([(296, 604), (344, 604), (344, 658), (296, 658)], '#d3a94a', False, 7)
    f.limb([(206, 470), (134, 570), (190, 668)], coat, 62, (206, 700), 32)
    f.head(320, 270, 112, .35, 'flat', -.3)
    f.shape([(222, 296), (238, 352), (320, 330), (402, 352), (420, 296), (416, 380), (366, 430), (320, 440), (274, 430), (226, 380)], '#4a3428', w=10); f.line([(306, 366), (354, 366)], (222, 150, 124, 255), 9)
    f.shape([(120, 208), (220, 180), (420, 180), (520, 208), (430, 236), (320, 244), (210, 236)], '#6a5640'); f.shape([(224, 188), (232, 110), (276, 86), (366, 86), (410, 110), (416, 188), (320, 204)], '#6a5640'); f.line([(230, 176), (322, 192), (412, 176)], rgb('#a8472f'), 20)
    # the watch, open in his hand, on its chain
    f.limb([(434, 470), (512, 572), (440, 636)], coat, 62, (420, 640), 34)
    for i, (x, y) in enumerate(smooth([(392, 600), (350, 680), (290, 690), (262, 640)], 6, False)): f.oval(x, y, 8, 6, INK, 4)
    f.oval(408, 566, 50, 50, INK); f.oval(408, 566, 40, 40, rgb('#d9b04e')); f.oval(408, 566, 31, 31, rgb('#f3ecd9')); f.line([(408, 566), (408, 543)], INK, 5); f.line([(408, 566), (426, 574)], INK, 5); f.oval(388, 520, 32, 13, INK); f.oval(388, 519, 24, 7, rgb('#d9b04e'))
    return f

def osmund():
    f = Fig(); coat = '#8a5a48'
    f.line([(486, 170), (452, 930)], INK, 44); f.line([(486, 170), (452, 930)], rgb('#a07848'), 20); f.shape([(420, 60), (560, 70), (548, 190), (488, 226), (430, 182)], '#8d969c')
    for x in (262, 370): f.limb([(x, 760), (x, 910)], '#4c5560', 64); f.shape([(x - 44, 890), (x + 46, 890), (x + 50, 946), (x - 48, 946)], '#3b2c28')
    q = f.shape([(228, 420), (404, 420), (450, 540), (440, 800), (320, 822), (184, 800), (180, 540)], coat); f.shade(q, coat); f.line([(306, 430), (300, 812)], INK, 9)
    f.limb([(420, 480), (510, 580), (480, 480)], coat, 60, (474, 450), 32); f.limb([(212, 480), (240, 610), (420, 640)], coat, 60, (460, 640), 32)
    f.head(316, 276, 110, -.75, 'o', -.8)
    f.shape([(208, 306), (250, 344), (300, 362), (380, 350), (426, 300), (412, 400), (340, 452), (260, 430), (216, 380)], '#a9a39a', w=10); f.oval(280, 340, 14, 17, INK)
    f.shape([(206, 246), (212, 168), (276, 126), (370, 128), (424, 176), (430, 248), (320, 226)], '#55606c'); f.shape([(202, 236), (320, 212), (434, 238), (432, 270), (320, 248), (204, 268)], '#6d7a88', w=10)
    return f

def marte():
    f = Fig(); dress = '#7d5a86'
    for x in (270, 374): f.limb([(x, 860), (x, 930)], '#4b3a36', 48)
    q = f.shape([(226, 430), (414, 430), (470, 560), (478, 700), (530, 880), (320, 908), (112, 880), (166, 700), (170, 560)], dress); f.shade(q, dress)
    f.shape([(232, 600), (410, 600), (440, 850), (320, 866), (200, 850)], '#d9cfb6', w=9)
    f.limb([(214, 490), (128, 420), (150, 330)], dress, 60, (152, 296), 30)
    f.head(320, 290, 112, -.3, 'o', -.7)
    f.shape([(200, 300), (208, 200), (276, 146), (370, 146), (432, 202), (442, 300), (418, 262), (320, 216), (222, 262)], '#c04a40'); f.shape([(286, 402), (320, 386), (356, 402), (376, 452), (320, 428), (266, 456)], '#c04a40', w=10)
    # the hen, and the arm round it
    f.shape([(392, 540), (440, 500), (520, 520), (580, 470), (590, 560), (540, 640), (450, 650), (396, 610)], '#efe6d6'); f.shape([(404, 556), (374, 520), (384, 470), (424, 462), (444, 500), (440, 552)], '#efe6d6'); f.shape([(384, 466), (388, 440), (404, 452), (414, 436), (426, 464)], '#cc3f36', w=7); f.shape([(374, 496), (346, 508), (376, 518)], '#e0a03c', w=7); f.oval(396, 492, 6, 7, INK)
    for a in ([(476, 556), (516, 580), (548, 566)], [(470, 590), (504, 610), (540, 600)]): f.line(smooth(a, 8, False), rgb('#c4b8a2'), 7)
    f.limb([(430, 500), (500, 640), (420, 676)], dress, 60, (392, 672), 31)
    return f

def ice():
    Y, X = np.mgrid[0:H, 0:W].astype(np.float32); s = X + .42 * Y                                                        # it fell leaning to the right
    r = np.random.default_rng(155)
    def streak(cx, cy, seed):      # noise pulled out along the way it fell
        a = fog(W + 520, H, cx, cy, seed); i = np.clip(s, 0, W + 519).astype(int); return a[Y.astype(int), i]
    a = col('#1c5a70') + (col('#4fa9b8') - col('#1c5a70')) * np.clip(.5 + .34 * streak(260, 900, 1) + .20 * streak(60, 600, 2) - .30 * (Y / H - .4), 0, 1)[..., None]
    a += (col('#0d3648') - a) * (.55 * np.clip(fog(W, H, 700, 420, 3) + .1, 0, 1))[..., None]
    im = image(a).convert('RGBA')
    # what is farther in: only shadows of it
    deep = Image.new('L', (W, H)); d = ImageDraw.Draw(deep)
    def man(x, y, k, arm): 
        d.ellipse([x - 44 * k, y - 48 * k, x + 44 * k, y + 48 * k], fill=150); d.polygon([(x - 50 * k, y + 50 * k), (x + 50 * k, y + 50 * k), (x + 84 * k, y + 330 * k), (x - 84 * k, y + 330 * k)], fill=150); d.line([(x + 40 * k, y + 80 * k), (x + arm[0] * k, y + arm[1] * k)], fill=150, width=int(30 * k))
    for q in ((820, 420, .8, (120, -40)), (1500, 330, .62, (110, 160)), (2230, 300, .7, (-20, 170)), (3010, 360, .66, (130, 10)), (3660, 500, .8, (100, 150)), (150, 520, .8, (90, -60))): man(*q)
    d.line([(1560, 980), (2330, 700)], fill=190, width=46); d.line([(1700, 1130), (1790, 640)], fill=170, width=34); d.polygon([(3080, 860), (3260, 820), (3300, 1040), (3110, 1080)], fill=150)
    m = np.asarray(deep.filter(ImageFilter.GaussianBlur(15)), np.float32) * .62; im.paste((10, 42, 58), (0, 0), image(m).convert('L'))
    # the carter's wheel, and a chair, nearer
    near = Pic(W, H)
    c = (2990, 850)
    near.oval(*c, 190, 190, (44, 34, 34, 255), 44); near.oval(*c, 182, 182, (120, 86, 56, 255), 26)
    for i in range(8): t = i * math.pi / 4 + .2; near.line([c, (c[0] + 176 * math.cos(t), c[1] + 176 * math.sin(t))], (44, 34, 34, 255), 30); near.line([c, (c[0] + 176 * math.cos(t), c[1] + 176 * math.sin(t))], (126, 92, 60, 255), 15)
    near.oval(*c, 34, 34, (44, 34, 34, 255)); near.oval(*c, 23, 23, (126, 92, 60, 255))
    q = [(1450, 860), (1560, 800), (1610, 900), (1500, 960)]; near.line(q + q[:2], (44, 34, 34, 255), 24); near.poly(q, (138, 98, 62, 255))
    for a_, b_ in (((1450, 860), (1380, 720)), ((1560, 800), (1492, 662)), ((1500, 960), (1540, 1080)), ((1610, 900), (1660, 1010)), ((1412, 790), (1524, 730))): near.line([a_, b_], (44, 34, 34, 255), 26); near.line([a_, b_], (138, 98, 62, 255), 12)
    n = near.done().filter(ImageFilter.GaussianBlur(2.4)); z = np.asarray(n, np.float32).copy(); z[..., :3] = z[..., :3] * .48 + col('#2f7f96') * .52; z[..., 3] *= .8; im.alpha_composite(image(z).convert('RGBA') if z.shape[2] == 3 else Image.fromarray(np.clip(z, 0, 255).astype(np.uint8), 'RGBA'))
    save('wall-ice', im.convert('RGB'))
    # over everybody: veins, bubbles pulled long, cracks, and the light on its face
    a = np.zeros((H, W), np.float32); v = streak(34, 700, 7); a += 74 * np.clip(1 - np.abs(v - .1) / .05, 0, 1) * np.clip(fog(W, H, 500, 300, 8) + .5, 0, 1); a += 46 * np.clip(streak(420, 1100, 9) - .55, 0, 1)
    p = Pic(W, H)
    for _ in range(420):
        x, y, l = r.random() * W, r.random() * H, 6 + 40 * r.random() ** 2; w = 2.2 + 4 * r.random(); p.line([(x, y), (x - .42 * l, y + l)], (236, 252, 255, int(60 + 110 * r.random())), w)
    for _ in range(15):
        x, y = r.random() * W, r.random() * H; t = r.random() * 6.3; q = [(x, y)]
        for k in range(int(5 + 9 * r.random())): t += r.normal() * .5; x += 58 * math.cos(t); y += 58 * math.sin(t); q.append((x, y))
        p.line(q, (228, 250, 255, 120), 3.2); p.line([(u + 7, w + 6) for u, w in q], (12, 58, 76, 90), 5)
    q = np.asarray(p.done()).astype(np.float32); al = np.maximum(a, 0); out = np.dstack([np.where(q[..., 3:] > al[..., None], q[..., :3], np.array([226, 249, 255], np.float32)), np.maximum(al, q[..., 3])])
    save('wall-veins', Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), 'RGBA'))

def person(name, f, depth):
    """Under that much ice: bluer, softer and a little bent."""
    im = f.done(); a = np.asarray(im.convert('RGBa'), np.float32); h, w = a.shape[:2]; n = fog(w, h, 120, 170, 31); Y, X = np.mgrid[0:h, 0:w]
    u = np.clip(X + (2 + 8 * depth) * n, 0, w - 1).astype(int); v = np.clip(Y + (1 + 6 * depth) * fog(w, h, 150, 120, 32), 0, h - 1).astype(int); a = a[v, u]
    k = .16 + .62 * depth; al = a[..., 3:] / 255; a[..., :3] = a[..., :3] * (1 - k) * (1 - .12 * depth) + col('#2c7f96') * k * al
    a[..., 3] *= 1 - .34 * depth; a[..., :3] *= 1 - .34 * depth
    save('wall-' + name, Image.fromarray(np.clip(a, 0, 255).astype(np.uint8), 'RGBa').filter(ImageFilter.GaussianBlur(.5 + 3.2 * depth)).convert('RGBA'))

def drawing():
    """Ilse's: brown crayon on a page folded in four, her mother as she was in the wall twenty years ago, to the same size."""
    g = np.asarray(solveig(low=True).done().convert('L').filter(ImageFilter.GaussianBlur(1)), np.float32); al = np.asarray(solveig(low=True).done().split()[3], np.float32) / 255
    g = g * al + 238 * (1 - al); w, h = 640, 1000; gx = np.zeros_like(g); gy = gx.copy(); gx[:, 2:] = g[:, 2:] - g[:, :-2]; gy[2:] = g[2:] - g[:-2]
    e = np.clip((np.hypot(gx, gy) - 14) / 60, 0, 1); e = np.asarray(image(e * 255).convert('L').filter(ImageFilter.MaxFilter(3)).filter(ImageFilter.GaussianBlur(.8)), np.float32) / 255
    e *= np.clip(.72 + .55 * fog(w, h, 4, 4, 61), 0, 1); hatch = np.clip((130 - g) / 130, 0, 1) * al * (.5 + .5 * np.sin((np.mgrid[0:h, 0:w][0] + np.mgrid[0:h, 0:w][1]) / 3.4)) * .4; e = np.maximum(e, hatch)
    c = col('#eee0bd') * (1 + .05 * fog(w, h, 90, 90, 62) + .025 * fog(w, h, 4, 4, 63))[..., None]
    X, Y = np.meshgrid(np.arange(w), np.arange(h))
    for t, k in ((np.abs(X - 322), 1), (np.abs(Y - 497), 1)): c *= (1 - .20 * np.exp(-(t / 3.0) ** 2) + .07 * np.exp(-((t - 9) / 5.0) ** 2))[..., None]
    c = c * (1 - e[..., None]) + col('#5a3322') * e[..., None]; edge = np.minimum(np.minimum(X, w - 1 - X), np.minimum(Y, h - 1 - Y)) + 5 * fog(w, h, 24, 24, 64); m = np.clip((edge - 3) / 2, 0, 1); c *= (1 - .3 * np.exp(-edge / 9))[..., None]
    save('wall-paper', Image.fromarray(np.dstack([np.clip(c, 0, 255), 255 * m]).astype(np.uint8), 'RGBA'))

def cover():
    """The snow that has blown against it, and the frost of its face, each a tile that meets itself."""
    n = 1024; r = np.random.default_rng(5)
    def tile(k, seed):
        F = np.fft.fft2(np.random.default_rng(seed).normal(size=(n, n))); f = np.hypot(*np.meshgrid(np.fft.fftfreq(n) * n, np.fft.fftfreq(n) * n)); a = np.fft.ifft2(F * np.exp(-(f / k) ** 2) * (f > 0)).real; return a / a.std() / 2
    s = tile(7, 1) * .5 + tile(26, 2) * .35 + tile(120, 3) * .2; gx = np.roll(s, 2, 1) - np.roll(s, -2, 1); gy = np.roll(s, 2, 0) - np.roll(s, -2, 0)
    c = np.array([228, 239, 247], np.float32) + (120 * (-gx * .6 - gy))[..., None] * np.array([1, .85, .7]) + 7 * s[..., None]; save('wall-snow', image(c))
    x, y = np.meshgrid(np.arange(n), np.arange(n)); g = np.zeros((n * 2, n * 2)); im = Image.new('L', (n, n)); d = ImageDraw.Draw(im)
    def fern(x, y, a, l, k):
        px, py = x, y
        for i in range(int(l / 9)):
            a += r.normal() * .05; qx, qy = px + 9 * math.cos(a), py + 9 * math.sin(a)
            for ox in (-n, 0, n):
                for oy in (-n, 0, n): d.line([(px + ox, py + oy), (qx + ox, qy + oy)], fill=int(90 + 60 * k), width=3 if k else 2)
            if k: [fern(qx, qy, a + z * 1.0, (l - i * 9) * .42, k - 1) for z in (-1, 1)] if i % 2 == 0 and l - i * 9 > 24 else None
            px, py = qx, qy
    for _ in range(64): fern(r.random() * n, r.random() * n, r.random() * 6.3, 90 + 130 * r.random(), 2)
    f = np.asarray(im.filter(ImageFilter.GaussianBlur(.8)), np.float32) / 255; save('wall-frost', image(np.dstack([255 * np.clip(.5 + .3 * tile(9, 7) + .1 * tile(50, 8), 0, 1), 255 * f, 255 * np.clip(.5 + .4 * tile(16, 9), 0, 1)])))

if __name__ == '__main__':
    ice(); cover(); drawing()
    for q in (('solveig', solveig(), .10), ('hand', hand(), .06), ('yrsa', yrsa(), .62), ('carter', carter(), .34), ('osmund', osmund(), .52), ('marte', marte(), .44)): person(*q)

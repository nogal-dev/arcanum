"""The mountain in small, to try what the Galecrag needs before the whole zone is drawn (docs/zona-stormcrag.md, v0.141): ten heights, crags that
stand by themselves out of the cloud, rope bridges, an edge five heights high. From one plan in squares, like the other zones outside (land.py).

Usage: python tools/carto/gale.py <cartografo.html> [tile...]  draws it, in tiles -> godot/assets/maps/gale/<column>-<row>.webp, and writes its data
       python tools/carto/gale.py data                         only its data -> godot/zones/gale.json, and where the cloud lies -> godot/assets/maps/gale/cloud.png
       python tools/carto/gale.py plan                         a quick look at the plan -> test/gale-plan.png
"""
import json, math, os, random, re, sys, time
from concurrent.futures import ProcessPoolExecutor
import numpy as np, shapes, town as T
from town import ob, doc, inside
from land import *
W, H, TW, TH = 60, 96, 30, 32
BIG = T.BIG; U = lambda v: round(v * T.T, 1); BAND = .8; ONE = 2       # a height is drawn as a wall two of the Cartographer's drops high; BAND: what each one more adds, in squares
DEEP = lambda n: min(2.6, face_depth(ONE) + BAND * (n - 1))             # how much ground the wall of n heights takes up
OUT = 'godot/assets/maps/gale/'

# ---- the shape. Each terrace is a line from west to east, and up is north; in the east they all end at the same wall, over the low meadow
EAST = [(49.4, 81), (50.6, 74), (49.2, 66), (50.4, 58), (49.3, 50), (50.5, 42), (49.4, 34), (50.2, 26), (49.2, 18), (50.3, 9), (49.6, -4)]
def on_east(y): return next(a[0] + (b[0] - a[0]) * (a[1] - y) / (a[1] - b[1]) for a, b in zip(EAST, EAST[1:]) if a[1] >= y >= b[1])
def up_east(y0, y1): return [(on_east(y0), y0)] + sorted([p for p in EAST if y1 < p[1] < y0] + [(on_east(v), v) for v in (68, 56, 46.4, 37.8, 31.4, 14) if y1 < v < y0], key=lambda p: -p[1]) + [(on_east(y1), y1)]
SOUTHS = [[(-4, 80), (8, 81), (18, 79), (30, 81), (41, 79.4)], [(-4, 68.6), (10, 67), (22, 69), (36, 67.4)], [(-4, 57), (12, 57.6), (26, 55.4), (38, 57.2)], [(-4, 47), (10, 45.4), (24, 47.2), (38, 45.8)], [(-4, 38.4), (12, 37.6), (26, 38.8), (40, 37.4)]]
ENDS = [80, 68, 56, 46.4, 37.8]                                # where each meets the eastern wall
BACK = [(48.6, 31.4), (40, 30.2), (28, 31.6), (14, 30.4), (-4, 31.4)]
RAMPS = [dict(lv=1, c=(20, 79.4), w=4, len=6), dict(lv=2, c=(34, 67.7), w=4, len=6), dict(lv=3, c=(12, 57.5), w=3.4, len=6), dict(lv=4, c=(33, 46.4), w=3.4, len=6), dict(lv=5, c=(16, 38), w=3.4, len=5), dict(lv=9, c=(28, 8.4), w=3, len=4.6)]
def across(line, q):
    """A straight stretch where stairs come down."""
    x, y = q['c']; h = q['w'] / 2 + 1.3; return [p for p in line if p[0] < x - h - 1] + [(x - h, y), (x + h, y)] + [p for p in line if p[0] > x + h + 1]
south = lambda i: smooth(across(SOUTHS[i], RAMPS[i])[:1] + across(SOUTHS[i], RAMPS[i])[1:] + [(on_east(ENDS[i]), ENDS[i])], 1)
R8 = [(-4, 14.6), (10, 15.4), (22, 14), (34, 15.2), (44, 14.4)]; R9 = [(-4, 8.6), (12, 9)] + [(28 - 2.8, 8.4), (28 + 2.8, 8.4)] + [(38, 9), (43, 5.4), (44, -4)]
ISLES = [(blob(14.4, 23.6, 7.8, 3.3, 5, 15, .08), 6), (blob(36, 22.6, 6.6, 3.2, 6, 14, .08), 7)]
VOID = [(-5, 12), (46.6, 12), (46.6, 35), (-5, 35)]
RIDGE = (blob(48.4, 22.4, 2.5, 11, 4, 16, .1), 3)              # the shoulder of rock that shuts the drop off from the low meadow
# every step: (outline, its height, how many of its edges face south, whether it stands over the drop)
STEPS = [dict(q=south(i) + up_east(ENDS[i], -4)[1:] + [(-4, -4)], lv=i + 1, n=len(south(i)) - 1) for i in range(4)]
STEPS += [dict(q=VOID, lv=-1, n=0, void=True), dict(q=south(4) + up_east(ENDS[4], 31.4)[1:] + BACK, lv=5, n=len(south(4)) - 1)]
STEPS += [dict(q=q if turned(q) else q[::-1], lv=lv, n=0, alone=True) for q, lv in ISLES]
STEPS += [dict(q=R8 + up_east(14, -4) + [(-4, -4)], lv=8, n=0), dict(q=R9 + [(-4, -4)], lv=9, n=len(R9) - 1)]
def level(p):
    n = 0
    for s in STEPS:
        if inside(p, s['q']): n = s['lv']
    return n
def edge_walls(s):
    """How many heights each edge of a step falls (0 where nobody gets to it)."""
    q = s['q']; out = []; cw = turned(q)
    for a, b in zip(q, q[1:] + q[:1]):
        l = math.dist(a, b) or 1; n = ((b[1] - a[1]) / l * (1 if cw else -1), -(b[0] - a[0]) / l * (1 if cw else -1)); m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); o = (m[0] + n[0] * .3, m[1] + n[1] * .3); i = (m[0] - n[0] * .3, m[1] - n[1] * .3)
        lo = level(o); out.append(0 if not (0 <= m[0] <= W and 0 <= m[1] <= H) or level(i) != s['lv'] else 3 if lo < 0 else max(0, s['lv'] - lo))
    return out
for s in STEPS: s['walls'] = [] if s.get('void') else edge_walls(s)
BRIDGES = [((18.6, 31.5), (17, 26.2)), ((21.2, 23.2), (30.2, 22.8)), ((36.2, 20.1), (37, 14.2))]      # from the lower end to the higher
BW = 1.5
HILLS = [RIDGE]; HILLS = [(q if turned(q) else q[::-1], d) for q, d in HILLS]
lip = lambda n: n - face_depth(ONE)
WAYS = [([(30, 97), (28, 90), (21, 85), (20, 80), (20, 75), (27, 72), (34, 69), (34, 64), (27, 60), (14, 60), (12, 57), (12, 53), (22, 50.6), (32, 49), (33, 46), (33, 42.6), (24, 41), (16.4, 40), (16, 37), (17.4, 34.4), (18.6, 32)], 1.5),
        ([(17, 26), (18, 24), (21, 23.3)], 1), ([(30.6, 22.8), (34, 22.6), (36.2, 20.6)], 1), ([(37, 13.8), (33, 11.8), (28, 10.6), (28, 6), (28, 3)], 1.2), ([(29, 91), (44, 89), (54, 82), (55, 60), (54.6, 40), (55, 20), (55, -1)], 1.4)]
way_lines = [(smooth(p, 8), w) for p, w in WAYS]
SPAWN = (30, 92); NEST = (36, 3); LANDS = [(8, 42), (24, 42.6), (40, 42), (44, 34.4), (6, 34)]      # where whoever goes over the drop comes out of the cloud, below
PACKS = [(40, 73, 1), (24, 62, 1), (22, 52, 2), (42, 51, 2), (42, 35, 2), (12, 12, 2)]

# ---- what stands on it
THINGS, taken = [], []
def big(x, y, r): taken.append((x, y, r))
for q in RAMPS: big(*q['c'], q['len'] * .8)
for a, b in BRIDGES: big(*a, 1.6); big(*b, 1.6)
for x, y, _ in PACKS: big(x, y, 2.4)
for p in LANDS + [SPAWN]: big(*p, 1.5)
big(*NEST, 3)
def free(p, r):
    if any(math.dist(p, q[:2]) < r + q[2] for q in taken) or any(near(p, l) < r + w / 2 + .4 for l, w in way_lines) or any(inside(p, q) or near(p, q, True) < r + 1.2 for q, _ in HILLS): return False
    return not any(n and T.far(p, a, b) < r + (.5 if inside(p, s['q']) else DEEP(min(n, 3)) + .4) for s in STEPS for a, b, n in zip(s['q'], s['q'][1:] + s['q'][:1], s['walls'] or [0] * 99))
def scatter(t, n, lev, r=.5, turn=True, seed=0, where=None, **k):
    g = random.Random(f'{t}{n}{lev}{seed}'); done = 0; w, h = shapes.FOOT.get(t, (1, 1))
    for _ in range(n * 80):
        if done >= n: return
        x0, y0, x1, y1 = where or (.8, .8, W - .8, H - .8); p = (g.uniform(x0, x1), g.uniform(y0, y1))
        if level(p) not in lev or not free(p, r): continue
        big(*p, r); done += 1; THINGS.append(ob(t, p[0] - w / 2 + 3, p[1] - h / 2 + 3, g.randrange(4) if turn else 0, **(dict(w=w, h=h) if (w, h) != (1, 1) else {}), **k))
scatter('pine', 15, (1, 2), .8); scatter('treeA', 7, (0, 1), .85, seed=2); scatter('pine', 5, (0,), .8, seed=4); scatter('barePineTop', 9, (3, 4), .8)
scatter('bigRockA', 5, (3, 4), .95); scatter('bigRockA', 3, (1, 2), .95); scatter('bigRockA', 2, (5,), .95); scatter('bigRockA', 4, (8,), .95, rsnow='lots'); scatter('bigRockA', 2, (9,), .95, rsnow='lots'); scatter('bigRockA', 2, (6, 7), .9)
scatter('rock', 24, (0, 1, 2, 3, 4), .45); scatter('snowRock', 7, (8, 9), .45); scatter('cairn', 5, (3, 4), .4, turn=False); scatter('bush', 20, (0, 1, 2), .5); scatter('bush', 5, (5, 6, 7), .45, seed=3)
scatter('tallGrass', 60, (0, 1, 2), .35, turn=False); scatter('grassTuft', 46, (3, 4, 5, 6, 7), .3, turn=False); scatter('pebbles', 44, (2, 3, 4, 5, 6, 7), .3); scatter('snowPatch', 8, (5, 6, 7), .6)
assert all(o['t'] in shapes.SHAPE or o['t'] in ('bush', 'tallGrass', 'grassTuft', 'pebbles', 'snowPatch') for o in THINGS), 'something the game would walk through'

# ---- the pictures
APP = next((a for a in sys.argv[1:] if a.endswith('.html')), ''); FLOORS = 'üecqyds'
def jobs():
    j, at = [], {}; ask = lambda k, x: (at.__setitem__(k, len(j)), j.append(x)); st = lambda p, **o: dict(stamp=p, opt=dict(px=BIG, shadow=False, **o))
    for f in FLOORS: ask(('floor', f), dict(doc=doc(T.SHEET + 2, T.SHEET + 2, t=f * (T.SHEET + 2) ** 2), opt=dict(px=PX, area=dict(x=1, y=1, w=T.SHEET, h=T.SHEET))))
    for d in (2, 3):
        for c in ('none', 'ivy'):
            for i in range(4): ask(('wall', d, c, i), st('quarryWall', face='rough', len=40, drop=d, cover=c, seed=3 + i * 4))
    for i, q in enumerate(RAMPS): ask(('ramp', i), st('quarryRamp', width=q['w'], len=q['len'], drop=ONE, rails='none', seed=i + 2))
    all_ = doc(W + 6, H + 6, objs=THINGS)
    for x, y, w, h in tiles(W, H, TW, TH): ask(('things', x, y), dict(doc=all_, opt=dict(px=PX, bg='none', area=dict(x=x + 3, y=y + 3, w=w, h=h))))
    return j, at
TONE = {0: (1, 1, 1), 1: (1, 1, 1), 2: (1, .99, .96), 3: (.98, .97, .94), 4: (.99, .98, .97), 5: (1.06, 1.04, 1), 6: (1.08, 1.05, 1), 7: (1.08, 1.05, 1), 8: (1.08, 1.09, 1.12), 9: (1.1, 1.12, 1.16)}      # each height's rock: warmer and paler the higher, and cold at the top
def compose(files, at, tile):
    t0 = time.time(); x, y, w, h = tile; get = lambda k: Image.open(files[at[k]]).convert('RGBA'); s = Window(W, H, x, y, w, h, {f: sheet(files[at[('floor', f)]]) for f in FLOORS}); F_ = lambda size, seed: s.field(size, seed) - .5; yes = np.ones((s.ph, s.pw), np.float32)
    def ground(lv, m, i):
        """What each height is covered with: golden meadow, pine wood, damp rock with moss, bare rock, snow."""
        if lv <= 2: c = ((150, 137, 74), (138, 130, 70), (128, 122, 70))[lv]; s.over(('ü', c, .85), m, 1 + i); s.over(('e', (118, 122, 60), .8), m * np.clip((s.field(8, 3 + i) + .1 * F_(.6, 4) - .5 - .04 * lv) * 5, 0, 1) * .8, 5 + i); s.over(('c', (140, 130, 108)), m * np.clip((s.field(6, 7 + i) + .1 * F_(.6, 8) - .8 + .09 * lv) * 8, 0, 1), 9 + i)
        elif lv <= 4: s.over(('c', (124, 122, 112)), m, 1 + i); s.over(('q', (112, 112, 104), .9), m * np.clip((s.field(5, 3 + i) - .55) * 9, 0, 1) * .8, 5 + i); s.over(('e', (96, 112, 66), .75), m * np.clip((s.field(5, 7 + i) + .12 * F_(.6, 8) - .5) * 6, 0, 1) * .85, 9 + i)
        elif lv <= 7: s.over(('c', (168, 156, 130)), m, 1 + i); s.over(('ü', (164, 146, 84), .85), m * np.clip((s.field(5, 7 + i) + .12 * F_(.6, 8) - (.44 if lv > 5 else .52)) * 6, 0, 1) * .95, 9 + i); s.over(('y', (150, 140, 118)), m * np.clip((s.field(6, 11 + i) - .66) * 9, 0, 1) * .7, 13 + i)
        else: s.over(('c', (138, 140, 146)), m, 1 + i); s.over(('s', (232, 238, 245), .7), m * np.clip((s.field(6, 7 + i) + .14 * F_(.6, 8) - (.42 if lv == 8 else .3)) * 7, 0, 1), 9 + i)
    ground(0, yes, 0)
    for i, q in enumerate(STEPS):
        d = s.inward(q['q'])
        if d.max() <= -FAR: continue
        m = np.clip(d * 20 + .5, 0, 1)
        if q.get('void'): s.over(('c', (86, 90, 98)), m, 500)     # (rock far below, that nobody sees through the cloud)
        else: ground(q['lv'], m, 20 * i + 20); s.light(1 + .10 * np.clip(1 - np.abs(d - .22) / .2, 0, 1))
    s.light(1 + F_(13, 50) * .14 + F_(3.4, 51) * .07)
    for i, (l, wide) in enumerate(way_lines):
        Y = s.Y[:, None]; high = np.clip((40 - Y) / 6, 0, 1); snow = np.clip((14 - Y) / 3, 0, 1) if i == 3 else 0; s.way(l, wide, ('d', (156, 130, 90), .55), 200 + i * 10, wide > 1.3, .85 * (1 - snow * .55) * (1 - .25 * high))
    walls_ = {d: {c: strip(*(files[at[('wall', d, c, i)]] for i in range(4))) for c in ('none', 'ivy')} for d in (2, 3)}
    for i, q in enumerate(STEPS):
        if q.get('void') or s.inward(q['q']).min() >= FAR or s.inward(q['q']).max() <= -FAR: continue
        n = len(q['q']); gaps = [(r['c'], 90, (r['w'] + 2) / 2) for r in RAMPS if r['lv'] == q['lv']]
        k = 0
        while k < n:                                           # stretch by stretch, as high as each one stands
            v = q['walls'][k]; e = k
            while e < n and q['walls'][e] == v: e += 1
            if v:
                bands = max(1, min(4, v))
                if v < 4: s.dusk(q['q'], 1.1 + .35 * v, True, .34)
                for b in range(bands - 1, -1, -1): s.face(q['q'], ONE if b == 0 else 3, walls_[2 if b == 0 else 3]['ivy' if q['lv'] in (3, 4) else 'none'], gaps, hill=True, seed=30 + i + b * 5, dark=(1, .93, .86, .8)[b], tone=TONE[q['lv']], part=(k, e), shift=b * BAND)
            k = e
    for i, (q, drop) in enumerate(HILLS): s.over(('c', (128, 122, 112)), np.clip(s.inward(q) * 20 + .5, 0, 1), 700); s.dusk(q, 2.2, True); s.face(q, drop, walls_[3]['none'], hill=True, seed=60 + i)
    pic = T.Picture(Image.fromarray(np.clip(s.im, 0, 255).astype('uint8')), (-x, -y), None); shine = lambda im, k: Image.merge('RGBA', [*(c.point(lambda v, m=m: min(255, int(v * m))) for c, m in zip(im.split()[:3], k)), im.split()[3]])
    for i, q in enumerate(RAMPS): d = q['len'] / 2 - lip(q['len']); pic.lay(shine(get(('ramp', i)), TONE[q['lv']]), q['c'][0], q['c'][1] + d, 0)
    pic.over(get(('things', x, y))); os.makedirs(OUT, exist_ok=True); pic.im.save(f'{OUT}{x // TW}-{y // TH}.webp', 'WEBP', quality=84, method=2); return f'{x // TW}-{y // TH}', round(time.time() - t0)

# ---- the game's data, from the same plan
def data():
    X = lambda p: [U(p[0]), U(p[1])]; turned_, circles, tris = [], [], []; shape = lambda q, k: tris.extend([[c for p in t for c in X(p)] + [k] for t in triangles(q)])
    block_ = lambda x, y, w, l, turn, k: turned_.append([*X((x, y)), U(w), U(l), round(turn % 360, 2), k])
    for o in THINGS:
        if o['t'] in shapes.SHAPE: circles.extend([*X((x - 3, y - 3)), U(r), k] for x, y, r, k in shapes.circles(o))
    for q, d in HILLS: shape(q, 0)
    ways = []
    for q in RAMPS:                                            # its two banks, and the way itself
        x, y = q['c']; l = lip(q['len']); e = q['len'] - l; w = q['w'] / 2
        for s in (-1, 1): shape([(x + s * w, y - l), (x + s * w, y + e), (x + s * (w + 1), y + e)], 1)
        ways.append([*X((x, y + e)), *X((x, y - l)), U(q['w'])])
    for a, b in BRIDGES:                                       # its two ropes keep you on it
        l = math.dist(a, b); n = (-(b[1] - a[1]) / l, (b[0] - a[0]) / l); m = ((a[0] + b[0]) / 2, (a[1] + b[1]) / 2); turn = math.degrees(math.atan2(b[1] - a[1], b[0] - a[0]))
        for s in (-1, 1): block_(m[0] + n[0] * s * (BW / 2 + .1), m[1] + n[1] * s * (BW / 2 + .1), l + .5, .2, turn, 1)
        ways.append([*X(a), *X(b), U(BW)])
    out = dict(name='gale', tiles=dict(dir='res://' + OUT[6:], w=TW * T.T, h=TH * T.T, cols=math.ceil(W / TW), rows=math.ceil(H / TH)), w=W * T.T, h=H * T.T, rects=[], circles=circles, turned=turned_, tris=tris, places=[], roadEnds=[], exits=[], layout=None,
               heights=dict(w=W, h=H, top=0, ways=ways, cuts=[dict(pts=[c for p in q['q'] for c in X(p)], up=True, lv=q['lv'], wall=0, **(dict(void=True) if q.get('void') else dict(walls=[U(DEEP(min(n, 3))) if n else 0 for n in q['walls']]))) for q in STEPS]),
               peaks=dict(cloud='res://' + OUT[6:] + 'cloud.png', inside=[3, 4], nest=X(NEST), lands=[X(p) for p in LANDS], bridges=[[*X(a), *X(b), U(BW)] for a, b in BRIDGES]))
    # where the cloud lies: how far each point is from the heights it hides (red: from below; green: those that stand out of it, with their bridges; blue: without them)
    n = 6; lv = np.zeros((H * n, W * n), int)
    for q in STEPS: m = Image.new('L', (W * n, H * n), 0); ImageDraw.Draw(m).polygon([(a * n, b * n) for a, b in q['q']], fill=255); lv[np.asarray(m) > 0] = q['lv']
    def off(m):
        """How far inside m each cell is, in squares (outside, less than nothing), no further than 5."""
        e = m.copy(); e[1:-1, 1:-1] &= m[:-2, 1:-1] & m[2:, 1:-1] & m[1:-1, :-2] & m[1:-1, 2:]; ys, xs = np.nonzero(m & ~e); yy, xx = np.mgrid[0:H * n, 0:W * n]; best = np.full(m.shape, 1e9, np.float32)
        edge_ = (ys > 0) & (ys < H * n - 1) & (xs > 0) & (xs < W * n - 1); ys, xs = ys[edge_], xs[edge_]
        for a, b in zip(ys, xs): y0, y1, x0, x1 = max(0, a - 5 * n), a + 5 * n + 1, max(0, b - 5 * n), b + 5 * n + 1; best[y0:y1, x0:x1] = np.minimum(best[y0:y1, x0:x1], np.hypot(yy[y0:y1, x0:x1] - a, xx[y0:y1, x0:x1] - b))
        return np.clip(np.where(m, best, -best) / n, -5, 5)
    up, top = off((lv >= 3) | (lv < 0)), off(lv >= 5); os.makedirs(OUT, exist_ok=True); m = Image.new('L', (W * n, H * n), 0)
    for a, b in BRIDGES: ImageDraw.Draw(m).line([(a[0] * n, a[1] * n), (b[0] * n, b[1] * n)], fill=255, width=round((BW + .9) * n))
    over = off((lv >= 5) | (np.asarray(m) > 0))
    Image.fromarray(np.dstack([np.clip(128 + up * 25, 0, 255), np.clip(128 + over * 25, 0, 255), np.clip(128 + top * 25, 0, 255)]).astype('uint8')).save(OUT + 'cloud.png')
    import reach; out['heights']['links'] = reach.links(out); json.dump(out, open('godot/zones/gale.json', 'w')); print(len(turned_), 'turned', len(circles), 'circles', len(tris), 'triangles')
    print(json.dumps(dict(spawns=[(U(a), U(b), n) for a, b, n in PACKS], spawn=X(SPAWN))))
def plan():
    z = 10; im = Image.new('RGB', (W * z, H * z), '#a39a4c'); d = ImageDraw.Draw(im); P = lambda q: [(a * z, b * z) for a, b in q]; C = {-1: '#dfe9f0', 1: '#97904a', 2: '#8a8648', 3: '#7d7c68', 4: '#86847a', 5: '#a89a78', 6: '#b5a680', 7: '#bdaf88', 8: '#c3cad2', 9: '#eef3f7'}
    for q in STEPS: d.polygon(P(q['q']), fill=C[q['lv']], outline='#33302a', width=3)
    for q, _ in HILLS: d.polygon(P(q), fill='#4a4654')
    for l, w in way_lines: d.line(P(l), fill='#c8b080', width=int(w * z))
    for q in RAMPS: x, y = q['c']; d.rectangle([(x - q['w'] / 2) * z, (y - lip(q['len'])) * z, (x + q['w'] / 2) * z, (y + face_depth(ONE)) * z], fill='#ffe08a')
    for a, b in BRIDGES: d.line(P([a, b]), fill='#8a5a2a', width=int(BW * z))
    for x, y, r in taken: d.ellipse([(x - r) * z, (y - r) * z, (x + r) * z, (y + r) * z], outline='#d33')
    im.save('test/gale-plan.png')
if __name__ == '__main__':
    if 'plan' in sys.argv: plan(); sys.exit()
    data()
    if 'data' in sys.argv: sys.exit()
    j, at = jobs(); files = T.draw(APP, j); print('drawn', flush=True); want = [a for a in sys.argv[1:] if re.fullmatch(r'\d-\d', a)]; todo = [t for t in tiles(W, H, TW, TH) if not want or f'{t[0] // TW}-{t[1] // TH}' in want]
    with ProcessPoolExecutor(min(6, len(todo))) as pool:
        for r in pool.map(compose, [files] * len(todo), [at] * len(todo), todo): print(*r, flush=True)

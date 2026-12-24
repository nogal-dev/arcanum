"""What the capital is built with (docs/capital-acabado.md): places on a round hill, houses that look at their street, and the
layers their pictures are made of. The plan itself is in city.py.

Everything is in squares (48 units) from the hill's middle, y going down. at(r, a, d) is the point at r from the middle, a degrees
up from due west, and d aside of that ray, toward greater angles. A house is kept as if it stood straight, with its corner at
(0, 0), and a turn; place(h, x, y) says where one of its points is on the hill.
"""
import hashlib, json, math, os, random, subprocess, sys
T, PX, BIG = 48, 64, 128                                       # a square, in the game, in the map's picture and in a house's own
WALL, M = .15, 3                                               # half a wall; the empty squares round a house in its drawing
rad = math.radians
at = lambda r, a, d=0: (-r * math.cos(rad(a)) + d * math.sin(rad(a)), -r * math.sin(rad(a)) - d * math.cos(rad(a)))
aside = lambda x, y, a: x * math.sin(rad(a)) - y * math.cos(rad(a))
along = lambda x, y, a: -x * math.cos(rad(a)) - y * math.sin(rad(a))
polar = lambda x, y: (math.hypot(x, y), math.degrees(math.atan2(-y, -x)))
def arc(r, a0, a1, step=2.0):
    n = max(2, math.ceil(abs(a1 - a0) / step)); return [at(r, a0 + (a1 - a0) * i / n) for i in range(n + 1)]
sector = lambda r0, r1, a0, a1: arc(r0, a0, a1, 1) + arc(r1, a1, a0, 1)
def ray(a, r0, r1, d=0, step=2.0):
    n = max(1, math.ceil(abs(r1 - r0) / step)); return [at(r0 + (r1 - r0) * i / n, a, d) for i in range(n + 1)]
def inside(p, q):
    """Is a point in a polygon?"""
    x, y = p; c = False
    for (ax, ay), (bx, by) in zip(q, q[1:] + q[:1]):
        if (ay > y) != (by > y) and x < (bx - ax) * (y - ay) / (by - ay) + ax: c = not c
    return c
def far(p, a, b):
    """How far a point is from a stretch."""
    dx, dy = b[0] - a[0], b[1] - a[1]; u = max(0, min(1, ((p[0] - a[0]) * dx + (p[1] - a[1]) * dy) / ((dx * dx + dy * dy) or 1)))
    return math.hypot(p[0] - a[0] - u * dx, p[1] - a[1] - u * dy)

# ---- houses
ROOMS = json.load(open(os.path.join(os.path.dirname(__file__), 'rooms.json'), encoding='utf8'))      # what the ones you can enter hold
for _r in ROOMS.values():                                      # (walls of one stone or wood all round)
    for _k in ('wh', 'wv'): _r[_k] = [''.join(c if c in '.W' else _r['wall'] for c in line) for line in _r[_k]]
HOUSES = []
SIDES = {'e': 0, 's': 90, 'w': 180, 'n': -90}
AWAY = {'e': 'w', 'w': 'e', 'n': 's', 's': 'n'}
def base(a, want=None):
    """Which side of a straight house looks at the middle once it is turned, so that it turns 45 degrees at most (the light on its
    roof stays believable)."""
    return want or min('ens', key=lambda s: abs(a - SIDES[s]))
def stand(x, y, turn, w, h, front, **k):
    o = dict(x=x, y=y, turn=turn, w=w, h=h, front=front, room=None, n=len(HOUSES)); o.update(k); HOUSES.append(o); return o
def place(h, x, y):
    c, s = math.cos(rad(h['turn'])), math.sin(rad(h['turn'])); x -= h['w'] / 2; y -= h['h'] / 2
    return h['x'] + x * c - y * s, h['y'] + x * s + y * c
def back(h, x, y):
    """The other way round: a point of the hill, in the house's own squares."""
    c, s = math.cos(rad(h['turn'])), math.sin(rad(h['turn'])); x -= h['x']; y -= h['y']
    return x * c + y * s + h['w'] / 2, -x * s + y * c + h['h'] / 2
wings = lambda h: h.get('rr') or [[0, 0, h['w'], h['h']]]
box = lambda h, q, g=0: [place(h, *c) for c in ((q[0] - g, q[1] - g), (q[0] + q[2] + g, q[1] - g), (q[0] + q[2] + g, q[1] + q[3] + g), (q[0] - g, q[1] + q[3] + g))]
corners = lambda h, g=0: box(h, [0, 0, h['w'], h['h']], g)
def before(h, i=0, d=1.2):
    """A point before one of its doors, d squares out."""
    s, x, y = h['doors'][i]; u, v = {'e': (1, 0), 'w': (-1, 0), 's': (0, 1), 'n': (0, -1)}[s]; return place(h, x + u * d, y + v * d)
def door(f, w, h):
    """A door in the middle of side f: which side, and where."""
    return [(f, {'e': w, 'w': 0}.get(f, w // 2 + .5), {'s': h, 'n': 0}.get(f, h // 2 + .5))]
def apart(p, q):
    """How far apart two four-sided shapes are (less than nothing: one is over the other)."""
    best = -99
    for s in (p, q):
        for i in range(2):
            x, y = s[i + 1][0] - s[i][0], s[i + 1][1] - s[i][1]; l = math.hypot(x, y); f = lambda c: (c[0] * -y + c[1] * x) / l
            best = max(best, min(map(f, p)) - max(map(f, q)), min(map(f, q)) - max(map(f, p)))
    return best
def clash():
    """Every two houses of which one stands over the other."""
    out = []
    for i, h in enumerate(HOUSES):
        for o in HOUSES[:i]:
            if math.hypot(h['x'] - o['x'], h['y'] - o['y']) < 24:
                m = max(-99, min(apart(box(h, p, WALL), box(o, q, WALL)) for p in wings(h) for q in wings(o)))
                if m < -.02: out.append((h['name'], o['name'], round(-m, 2)))
    return out

def room(name):
    """The size a room keeps, and its shape."""
    r = ROOMS[name]; return dict(room=name, w=r['w'], h=r['h'], rr=r.get('rr'), doors=[tuple(d) for d in r['doors']])
def seg(name, front, out, dp, a_hi, a_lo, items, look, seed=0):
    """Houses side by side along a ring street, from a_hi down to a_lo. Each keeps to its own slice of the hill, wide enough for its
    narrow side (the one nearer the middle), so no wall is ever over another and their fronts together make the circle; the wedge
    left between two of them is a stone wall. out: beyond the street, looking at the middle. items: how long each is, or the name
    of its room; None fills the place with what fits; ('gap', n) leaves n squares."""
    rng = random.Random(f'{name}{seed}'); near = lambda d: front - WALL if out else front - d - WALL
    da = lambda ln, d: 2 * math.degrees(math.atan((ln / 2 + WALL) / near(d)))
    b = base((a_hi + a_lo) / 2); size = lambda q: (ROOMS[q]['w'], ROOMS[q]['h']) if b in 'ns' or ROOMS[q].get('base') else (ROOMS[q]['h'], ROOMS[q]['w'])
    def wide(q): return da(*size(q)) if isinstance(q, str) else math.degrees(q[1] / near(dp)) if isinstance(q, tuple) else da(q, dp)
    total = a_hi - a_lo; items = list(items)
    if None in items:
        i = items.index(None); room_ = total - sum(wide(q) for q in items if q is not None); fill = []
        while room_ > da(4, dp):
            can = [q for q in (4, 5, 5, 6, 6, 6, 7, 7, 8) if da(q, dp) <= room_]; q = rng.choice(can); rest = room_ - da(q, dp)
            if rest < da(4, dp): q = max(can)
            fill.append(q); room_ -= da(q, dp)
        if None in items[i + 1:]:                              # (two places to fill: what comes before a named house, and after)
            j = items.index(None, i + 1); k = round(len(fill) * look.get('split', .5)); items[j:j + 1] = fill[k:]; fill = fill[:k]
        items[i:i + 1] = fill
    slack = total - sum(map(wide, items)); grow = [i for i, q in enumerate(items) if isinstance(q, int)]
    while slack > 0 and grow:                                  # what is left over goes into the closed ones, a square at a time
        can = [i for i in grow if items[i] < 8 and da(items[i] + 1, dp) - da(items[i], dp) <= slack]
        if not can: break
        i = min(can, key=lambda i: items[i]); slack -= da(items[i] + 1, dp) - da(items[i], dp); items[i] += 1
    if slack < 0: print(f'!! {name}: {-slack * near(dp) / 57.3:.2f} squares short')
    a = a_hi - max(0, slack) / 2; row, prev = [], None
    for q in items:
        w_ = wide(q)
        if not isinstance(q, tuple):
            ln, d = size(q) if isinstance(q, str) else (q, dp); mid = a - w_ / 2; r = front + d / 2 if out else front - d / 2; x, y = at(r, mid)
            k = room(q) if isinstance(q, str) else {}; bb = ROOMS[q].get('base') if isinstance(q, str) else None; bb = base(mid, bb or b)
            w, h = (d, ln) if bb in 'ew' else (ln, d); f = bb if out else AWAY[bb]
            o = stand(x, y, mid - SIDES[bb], w, h, f, name=f'{name}{len(row)}', street=name, wedge=prev, **{'doors': door(f, w, h), **{a: v for a, v in k.items() if a not in 'wh'}}, look=look, slice=(a, a - w_), radial=(front, front + d if out else front - d), out=out)
            row.append(o); prev = o['n']
        else: prev = None
        a -= w_
    return row
def col(name, a, d0, sign, r0, dp, items, look):
    """Houses side by side along a straight street: the ray at a, d0 aside. sign 1: they stand on its side of greater angles, and
    look at it."""
    b = base(a); r = r0; row = []; toward = {('e', 1): 's', ('e', -1): 'n', ('n', 1): 'e', ('n', -1): 'w', ('s', 1): 'w', ('s', -1): 'e'}[b, sign]
    for q in items:
        if isinstance(q, tuple): r += q[1]; continue
        k = room(q) if isinstance(q, str) else {}; ln, d = ((k['w'], k['h']) if b == 'e' else (k['h'], k['w'])) if k else (q, dp)
        x, y = at(r + WALL + ln / 2, a, d0 + sign * d / 2); w, h = (ln, d) if b == 'e' else (d, ln)
        o = stand(x, y, a - SIDES[b], w, h, toward, name=f'{name}{len(row)}', street=name, wedge=None, **{'doors': door(toward, w, h), **{a: v for a, v in k.items() if a not in 'wh'}}, look=look)
        row.append(o); r += ln + 2 * WALL
    return row
def wedge(o):
    """The wall between a house and the one before it in its row, from the street to the back of the shallower."""
    p = HOUSES[o['wedge']]; d = min(p['w'] if p['front'] in 'ew' else p['h'], o['w'] if o['front'] in 'ew' else o['h']) + WALL; out = []
    for h, last in ((p, True), (o, False)):                    # (rows go down in angle: the first house's end meets the second's start)
        f = h['front']; toward = f if h['out'] else AWAY[f]; end = {'e': 's', 'n': 'e', 's': 'w', 'w': 'n'}[toward]; end = end if last else AWAY[end]
        for u in (-WALL, d):
            x = {'e': h['w'] - u, 'w': u}.get(f, {'e': h['w'], 'w': 0}.get(end)); y = {'n': u, 's': h['h'] - u}.get(f, {'s': h['h'], 'n': 0}.get(end)); out.append(place(h, x, y))
    return [out[0], out[1], out[3], out[2]]

# ---- the Cartographer's side: map files, drawn by the app and kept, so only what changes is drawn again
CACHE = 'test/city/cache/'
_n = [0]
def ob(t, x, y, r=0, **k):
    _n[0] += 1; return dict(id=f'c{_n[0]:05d}', k='p', t=t, x=round(x, 3), y=round(y, 3), r=r, **k)
def path(st, w, pts, **k):
    _n[0] += 1; return dict(id=f'c{_n[0]:05d}', k='r', st=st, w=w, pts=[[round(x, 2), round(y, 2)] for x, y in pts], **k)
def doc(w, h, t=None, wh=None, wv=None, objs=(), **k):
    z = '0' * (w * h)
    return dict(app='cartografo-de-mazmorras', version=1, name='capital', w=w, h=h, terrain=''.join(t or '.' * (w * h)), lk={}, wh=''.join(wh or '.' * (w * (h + 1))), wv=''.join(wv or '.' * ((w + 1) * h)), el=z, ck=z, fog='', objects=list(objs), order=1,
                combat={'on': False, 'round': 1, 'turn': None}, light={'dark': False, 'auto': True}, floor0='Ground', grid=False, amb={}, blend=1, foam=1, createdAt=0, updatedAt=0, **k)
def draw(app, jobs, hands=4):
    """Has the app draw every job ({doc, opt} or {doc, solids: True}) that isn't kept yet; gives back where each one is."""
    os.makedirs(CACHE, exist_ok=True); out, todo, seen = [], [], set(); kept = CACHE + 'stamp'
    if 'fresh' in sys.argv or not os.path.exists(kept): open(kept, 'w').write(str(os.path.getmtime(app)))
    stamp = open(kept).read()                                  # (the Cartographer as it was then: 'fresh' has a newer one draw it all again)
    for j in jobs:
        ids = {}; plain = dict(j, doc=dict(j['doc'], objects=[dict(o, id=ids.setdefault(o['id'], f'c{len(ids)}')) for o in j['doc']['objects']]))
        f = CACHE + hashlib.sha1((stamp + json.dumps(plain, sort_keys=True)).encode()).hexdigest()[:20] + ('.json' if j.get('solids') else '.png'); out.append(f)
        if f not in seen and not os.path.exists(f): todo.append(dict(plain, out=f)); seen.add(f)
    if not todo: return out
    if not app: sys.exit(f'{len(todo)} pictures to draw: give the path to cartografo.html')
    todo.sort(key=lambda j: -j['doc']['w'] * j['doc']['h']); hands = min(hands, len(todo)); print('drawing', len(todo), 'pictures', flush=True); run = []
    for i in range(hands):
        f = f'{CACHE}job{os.getpid()}-{i}.json'; json.dump(todo[i::hands], open(f, 'w', encoding='utf8')); run.append(subprocess.Popen(['node', 'tools/carto/city.cjs', app, f]))
    bad = [p.wait(timeout=560) for p in run]
    for i in range(hands): os.remove(f'{CACHE}job{os.getpid()}-{i}.json')
    if any(bad): sys.exit('the Cartographer could not draw it')
    return out

def house_docs(h):
    """A house's drawings, straight: its floor with what it holds, and its roof (a closed one, all in one)."""
    w, l = h['w'], h['h']; dw, dh = w + 2 * M, l + 2 * M; t, wh, wv = ['.'] * (dw * dh), ['.'] * (dw * (dh + 1)), ['.'] * ((dw + 1) * dh); inn = []
    if h['room']:
        r = ROOMS[h['room']]; mat = r['wall']
        for y in range(l):
            for x in range(w): t[(y + M) * dw + x + M] = r['floor'][y][x]
        for y in range(l + 1):
            for x in range(w): wh[(y + M) * dw + x + M] = r['wh'][y][x]
        for y in range(l):
            for x in range(w + 1): wv[(y + M) * (dw + 1) + x + M] = r['wv'][y][x]
        inn = [path(o['st'], o['w'], [(x + M, y + M) for x, y in o['pts']], **{k: v for k, v in o.items() if k not in ('k', 'st', 'w', 'pts')}) if o.get('k') == 'r' else
               ob(o['t'], o['x'] + M, o['y'] + M, o['r'], **{k: v for k, v in o.items() if k not in ('t', 'x', 'y', 'r')}) for o in r['things']]
    else:
        mat = h['wall']
        for y in range(l):
            for x in range(w): t[(y + M) * dw + x + M] = 'b'
        for x in range(w): wh[M * dw + x + M] = wh[(M + l) * dw + x + M] = mat
        for y in range(l): wv[(y + M) * (dw + 1) + M] = wv[(y + M) * (dw + 1) + M + w] = mat
        for s in ('ew' if h['front'] in 'ew' else 'ns') + h.get('free', ''):
            n = l if s in 'ew' else w
            for i in {1, n - 2} if n > 3 else ():
                if s in 'ew': wv[(i + M) * (dw + 1) + M + (w if s == 'e' else 0)] = 'W'
                else: wh[(M + (l if s == 's' else 0)) * dw + i + M] = 'W'
    for s, x, y in h['doors']:
        if s in 'ew': wv[(int(y) + M) * (dw + 1) + M + int(x)] = '.' if h['room'] else 'D'
        else: wh[(M + int(y)) * dw + int(x) + M] = '.' if h['room'] else 'D'
    rf = dict(h['roof']); kind = rf.pop('t', 'roofPoly'); top = ob(kind, M, M, w=w, h=l, **(dict(rr=wings(h), rw=w, rh=l) if kind == 'roofPoly' else {}), **{k: v for k, v in rf.items() if k != 'dye'})
    if not h['room']: return [doc(dw, dh, t, wh, wv, [top], nols=1)]
    return [doc(dw, dh, t, wh, wv, inn, nols=1), doc(dw, dh, objs=[top], nols=1)]

# ---- the picture, in layers: ground, floors, streets, water, what stands on it, the houses' shadows, the houses
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
Image.MAX_IMAGE_PIXELS = None
SHEET = 48                                                     # squares of floor drawn at a time
def sheet_docs(): return {f: doc(SHEET + 2, SHEET + 2, t=f * (SHEET + 2) ** 2) for f in 'nqade'}
def quarters(d, w, h, edge=2, **opt):
    """The four jobs that draw a large map, without the frame the app puts round it (edge: the squares left out on each side)."""
    w2, h2 = w // 2, h // 2
    return [dict(doc=d, opt=dict(px=PX, area=dict(x=edge + i % 2 * w2, y=edge + i // 2 * h2, w=w2, h=h2), **opt)) for i in range(4)]
def together(files, w, h, mode):
    im = Image.new(mode, (w * PX, h * PX))
    for i, f in enumerate(files): im.paste(Image.open(f).convert(mode), (i % 2 * (w // 2) * PX, i // 2 * (h // 2) * PX))
    return im
class Picture:
    """A zone's picture as it is being made. o: where the hill's middle is on it."""
    def __init__(s, im, o, sheets): s.im, s.o, s.sheets, s.W, s.H = im, o, sheets, im.width, im.height
    def P(s, p, z=1): return ((p[0] + s.o[0]) * PX * z, (p[1] + s.o[1]) * PX * z)
    def box(s, pts, g=0):
        """The part of the picture some points take up, g pixels more; None if it is off it."""
        q = [s.P(p) for p in pts]; x0, y0 = math.floor(min(p[0] for p in q)) - g, math.floor(min(p[1] for p in q)) - g; x1, y1 = math.ceil(max(p[0] for p in q)) + g, math.ceil(max(p[1] for p in q)) + g
        x0, y0, x1, y1 = max(0, x0), max(0, y0), min(s.W, x1), min(s.H, y1); return (x0, y0, x1, y1) if x0 < x1 and y0 < y1 else None
    def mask(s, pts, b, z=2):
        m = Image.new('L', ((b[2] - b[0]) * z, (b[3] - b[1]) * z), 0); ImageDraw.Draw(m).polygon([(x - b[0] * z, y - b[1] * z) for x, y in (s.P(p, z) for p in pts)], fill=255); return m.resize((b[2] - b[0], b[3] - b[1]), Image.BOX)
    def floor(s, pts, f, soft=False, seed=0):
        """Lay a floor inside a shape; soft: earth, grass or cinders, whose edge wanders."""
        b = s.box(pts, 24)
        if not b: return
        m = s.mask(pts, b); sh = s.sheets[f]; n = SHEET * PX; ax, ay = s.P(pts[0]); ax, ay = int(ax) - n // 2, int(ay) - n // 3
        fold = lambda v: np.where((v // n) % 2 == 0, v % n, n - 1 - v % n); xs, ys = fold(np.arange(b[0], b[2]) - ax), fold(np.arange(b[1], b[3]) - ay)
        if soft:
            r = np.random.default_rng(seed); w, h = m.size; noise = Image.fromarray(r.integers(0, 255, (h // 22 + 2, w // 22 + 2)).astype('uint8')).resize((w, h), Image.BICUBIC)
            a = np.asarray(m.filter(ImageFilter.GaussianBlur(11)), float) / 255 + (np.asarray(noise, float) / 255 - .5) * .5; m = Image.fromarray((np.clip((a - .5) * 7 + .5, 0, 1) * 255).astype('uint8'))
        s.im.paste(Image.fromarray(sh[np.ix_(ys, xs)]), b[:2], m)
        if not soft: s.edge(pts)
    def edge(s, pts, w=.05, c=(38, 32, 27)):
        b = s.box(pts, 8)
        if not b: return
        z = 2; m = Image.new('L', ((b[2] - b[0]) * z, (b[3] - b[1]) * z), 0); q = [(x - b[0] * z, y - b[1] * z) for x, y in (s.P(p, z) for p in [*pts, pts[0], pts[1]])]; ImageDraw.Draw(m).line(q, fill=190, width=round(w * PX * z), joint='curve')
        s.im.paste(c, b[:2], m.resize((b[2] - b[0], b[3] - b[1]), Image.BOX))
    def over(s, layer): s.im.paste(layer, (0, 0), layer)
    def lay(s, pic, x, y, turn, cut=None, cast=0):
        """A drawing (BIG pixels a square) turned and laid with its middle at x, y. cut: only this box of it (x, y, w, h, in its own
        squares). cast: how far its shadow falls, in squares, after its own outline."""
        if cut:
            k = Image.new('L', pic.size, 0); e = ImageDraw.Draw(k)
            for a, b, c, d in cut: e.rectangle([a * BIG, b * BIG, (a + c) * BIG - 1, (b + d) * BIG - 1], fill=255)
            pic = Image.composite(pic, Image.new('RGBA', pic.size, (0, 0, 0, 0)), k)
        q = pic.rotate(-turn, Image.BICUBIC, expand=True); X, Y = s.P((x, y)); X -= q.width * PX / BIG / 2; Y -= q.height * PX / BIG / 2; fx, fy = math.floor(X), math.floor(Y)
        if fx >= s.W or fy >= s.H or fx + q.width / 2 <= 0 or fy + q.height / 2 <= 0: return
        f = BIG // PX; pad = Image.new('RGBA', ((q.width // f + 2) * f, (q.height // f + 2) * f), (0, 0, 0, 0)); pad.paste(q, (round((X - fx) * f), round((Y - fy) * f))); q = pad.resize((pad.width // f, pad.height // f), Image.LANCZOS)
        if cast:
            n = round(cast * PX); a = q.getchannel('A').point(lambda v: 255 if v > 90 else 0); m = Image.new('L', (q.width + n + 12, q.height + n + 12), 0); step = max(3, n // 14)
            for i in range(0, n + 1, step): m.paste(255, (i, i), a)
            s.shade(m.filter(ImageFilter.GaussianBlur(2.2)).point(lambda v: v * 95 // 255), fx, fy)
        cx, cy = max(0, -fx), max(0, -fy); part = q.crop((cx, cy, min(q.width, s.W - fx), min(q.height, s.H - fy))); s.im.paste(part, (fx + cx, fy + cy), part)
    def shade(s, m, x, y):
        cx, cy = max(0, -x), max(0, -y); m = m.crop((cx, cy, min(m.width, s.W - x), min(m.height, s.H - y)))
        if m.width > 0 and m.height > 0: s.im.paste((10, 12, 20), (x + cx, y + cy), m)
    def shadows(s, shapes):
        """The shadows of houses and walls, all at once so they don't add up: [(corners, how far)]."""
        m = Image.new('L', s.im.size, 0); d = ImageDraw.Draw(m)
        for q, v in shapes:
            if not s.box(q, 90): continue
            d.polygon([s.P(p) for p in q], fill=95)
            for a, b in zip(q, q[1:] + q[:1]): d.polygon([s.P(p) for p in (a, b, (b[0] + v, b[1] + v), (a[0] + v, a[1] + v))], fill=95)
        for i in range(4):                                     # (blurred by parts: a quarter of the picture at a time)
            b = (i % 2 * s.W // 2, i // 2 * s.H // 2); c = (max(0, b[0] - 12), max(0, b[1] - 12), min(s.W, b[0] + s.W // 2 + 12), min(s.H, b[1] + s.H // 2 + 12)); p = m.crop(c).filter(ImageFilter.GaussianBlur(2.5)); p = p.crop((b[0] - c[0], b[1] - c[1], b[0] - c[0] + s.W // 2, b[1] - c[1] + s.H // 2)); s.im.paste((10, 12, 20), b, p)
    def mason(s, q, seed=0):
        """A wall seen from above, between two ends of any width: a coping of two slopes, one in the light."""
        b = s.box(q, 6)
        if not b: return
        z = 4; o = Image.new('RGBA', ((b[2] - b[0]) * z, (b[3] - b[1]) * z), (0, 0, 0, 0)); g = ImageDraw.Draw(o); S = PX * z; P = lambda p: (s.P(p, z)[0] - b[0] * z, s.P(p, z)[1] - b[1] * z)
        mix = lambda a, b_, k: (a[0] + (b_[0] - a[0]) * k, a[1] + (b_[1] - a[1]) * k); ln = math.hypot(q[1][0] - q[0][0], q[1][1] - q[0][1]); c = max(2, round(ln * 1.45)); f, e_ = mix(q[0], q[3], .5), mix(q[1], q[2], .5)
        for u, v in ((q[0], q[1]), (q[3], q[2])):
            lit = u[0] + u[1] < f[0] + f[1]
            for k in range(c):
                e = [mix(u, v, k / c), mix(u, v, (k + 1) / c), mix(f, e_, (k + 1) / c), mix(f, e_, k / c)]; t = ((k + seed) * 37 % 5 - 2) * 3 + (0 if lit else -52)
                g.polygon([P(p) for p in e], fill=(172 + t, 163 + t, 146 + t, 255)); g.line([P(e[1]), P(e[2])], fill=(84, 77, 67, 255), width=round(.025 * S))
        g.line([P(f), P(e_)], fill=(206, 198, 180, 255), width=round(.05 * S)); g.line([P(p) for p in (*q, q[0])], fill=(38, 32, 27, 255), width=round(.055 * S), joint='curve')
        o = o.resize((b[2] - b[0], b[3] - b[1]), Image.LANCZOS); s.im.paste(o, b[:2], o)
def dye(pic, h):
    """The tiles of a roof in its own colour, keeping their light. The Cartographer's tiles only come in red (asked for: tiles with a
    colour of their own), so until then it is done here: what is tile red, inside the walls and off the chimney."""
    col = h['roof'].get('dye')
    if not col: return pic
    a = np.asarray(pic).astype(float).copy(); r, g, b = a[..., 0], a[..., 1], a[..., 2]; yy, xx = np.mgrid[0:a.shape[0], 0:a.shape[1]] / BIG - M
    e = .13 if h['wall'] == 'm' else 0                          # (walls of wood are brown, near the red)
    red = (r > g * 1.18) & (r > b * 1.3) & (xx > e) & (yy > e) & (xx < h['w'] - e) & (yy < h['h'] - e)
    if h['roof'].get('chim'): red &= (abs(xx - h['roof']['chx']) > .17) | (abs(yy - h['roof']['chy']) > .17)
    k = (r * .3 + g * .59 + b * .11) / (180 * .3 + 88 * .59 + 58 * .11) * .92; c = [int(col[i:i + 2], 16) for i in (1, 3, 5)]; grey = c[0] * .3 + c[1] * .59 + c[2] * .11
    for i in range(3): a[..., i] = np.where(red, np.clip(k * (c[i] * .82 + grey * .18), 0, 255), a[..., i])
    return Image.fromarray(a.astype('uint8'), 'RGBA')
band = lambda pts, w: [s for a, b in zip(pts, pts[1:]) for s in [quad(a, b, w)]]
def quad(a, b, w):
    """A stretch as wide as w, as its four corners: a's left, b's left, b's right, a's right."""
    l = math.hypot(b[0] - a[0], b[1] - a[1]) or 1; nx, ny = -(b[1] - a[1]) / l * w / 2, (b[0] - a[0]) / l * w / 2
    return [(a[0] + nx, a[1] + ny), (b[0] + nx, b[1] + ny), (b[0] - nx, b[1] - ny), (a[0] - nx, a[1] - ny)]

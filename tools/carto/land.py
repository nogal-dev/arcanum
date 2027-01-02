"""The open country: a zone composed in layers from its plan (docs/zonas.md), as big as it needs to be. The plan is in a file of its
own (quarry.py); what is here draws it, window by window, so that a zone of any size comes out in tiles that meet without a seam.

Everything is in squares (48 units), y going down. A cut is a step in the ground: a closed outline, lower inside; a hill is the other
way round. What draws a wall, bends the Cartographer's straight strip of rock along the outline (Window.face).
"""
import functools, math, random, sys
import numpy as np, town as T
from PIL import Image, ImageDraw, ImageFilter
PX, FAR = T.PX, 3.2                                            # pixels a square; how far from an outline its distance is worked out
face_depth = lambda drop: min(1.38, .24 + .38 * drop)         # how much ground a wall takes up, from its lip to its foot
unit = lambda a: (math.cos(math.radians(a)), math.sin(math.radians(a)))

# ---- outlines
def ring(cx, cy, rx, ry, n, seed, wob=.22, lo=.93, hi=1.07):
    """A quarried outline: straight stretches at whatever angle the stone let them."""
    r = random.Random(seed); out = []
    for i in range(n): a = math.tau * (i + r.uniform(-wob, wob)) / n; f = r.uniform(lo, hi); out.append((cx + math.cos(a) * rx * f, cy + math.sin(a) * ry * f))
    return out
def hit(poly, a, c):
    """Where a ray from c, at an angle, meets an outline."""
    dx, dy = unit(a); best = None
    for (x1, y1), (x2, y2) in zip(poly, poly[1:] + poly[:1]):
        ex, ey = x2 - x1, y2 - y1; det = dx * -ey + ex * dy
        if abs(det) < 1e-9: continue
        t = ((x1 - c[0]) * -ey + ex * (y1 - c[1])) / det; u = (dx * (y1 - c[1]) - dy * (x1 - c[0])) / det
        if t > 0 and 0 <= u <= 1 and (best is None or t < best): best = t
    return c[0] + dx * best, c[1] + dy * best
def turned(poly): return sum(a[0] * b[1] - b[0] * a[1] for a, b in zip(poly, poly[1:] + poly[:1])) > 0      # (y down: clockwise on the screen)
def straighten(poly, c, down, half):
    """Leaves a straight stretch in an outline, half squares to each side of c, across the way down (degrees)."""
    n = unit(down); t = (-n[1], n[0]); k = max(range(len(poly)), key=lambda i: math.dist(poly[i], c)); q = poly[k:] + poly[:k]
    e = min(range(len(q)), key=lambda i: T.far(c, q[i], q[(i + 1) % len(q)])); a, b = q[e], q[(e + 1) % len(q)]; s = 1 if (b[0] - a[0]) * t[0] + (b[1] - a[1]) * t[1] > 0 else -1
    gone = lambda p: abs((p[0] - c[0]) * t[0] + (p[1] - c[1]) * t[1]) < half + 1.2 and math.dist(p, c) < half + 9
    return [p for p in q[:e + 1] if not gone(p)] + [(c[0] - s * half * t[0], c[1] - s * half * t[1]), (c[0] + s * half * t[0], c[1] + s * half * t[1])] + [p for p in q[e + 1:] if not gone(p)]
def nicks(poly, n, seed, keep, deep=(1.1, 2.1), wide=(3, 7)):
    """Notches where a block came out, away from the places in keep: [(x, y, r)]."""
    r = random.Random(seed); q = list(poly); done = 0
    for _ in range(400):
        if done == n: break
        i = r.randrange(len(q)); a, b = q[i], q[(i + 1) % len(q)]; L = math.dist(a, b); w = r.uniform(*wide)
        if L < w + 7: continue
        s = r.uniform(3.2, L - w - 3.2); ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L; d = r.uniform(*deep) * r.choice((1, 1, -1)); at = lambda u, v: (a[0] + ux * u - uy * v, a[1] + uy * u + ux * v); m = at(s + w / 2, 0)
        if any(math.dist(m, k[:2]) < k[2] + w / 2 + 1.5 for k in keep): continue
        e = r.uniform(.1, .5); q[i + 1:i + 1] = [at(s, 0), at(s + e, d), at(s + w - e, d), at(s + w, 0)]; done += 1; keep = keep + [(*m, w / 2 + 4)]
    return q
def smooth(pts, n=10, closed=False):
    """A curve through its points."""
    q = [pts[-1]] + pts + pts[:2] if closed else [pts[0]] + pts + [pts[-1]]; out = []
    for a, b, c, d in zip(q, q[1:], q[2:], q[3:]):
        for i in range(n): t = i / n; out.append(tuple(.5 * (2 * b[k] + (c[k] - a[k]) * t + (2 * a[k] - 5 * b[k] + 4 * c[k] - d[k]) * t * t + (3 * b[k] - a[k] - 3 * c[k] + d[k]) * t ** 3) for k in (0, 1)))
    return out if closed else out + [pts[-1]]
def blob(cx, cy, rx, ry, seed, n=12, wob=.16):
    r = random.Random(seed); return [(cx + math.cos(math.tau * i / n) * rx * r.uniform(1 - wob, 1 + wob * .7), cy + math.sin(math.tau * i / n) * ry * r.uniform(1 - wob, 1 + wob * .7)) for i in range(n)]
def near(p, l, closed=False): return min(T.far(p, a, b) for a, b in zip(l, l[1:] + (l[:1] if closed else [])))
def triangles(poly):
    """An outline cut into triangles, one ear at a time."""
    q = list(poly) if turned(poly) else list(poly)[::-1]; out = []; cross = lambda a, b, c: (b[0] - a[0]) * (c[1] - a[1]) - (b[1] - a[1]) * (c[0] - a[0])
    while len(q) > 3:
        for i in range(len(q)):
            a, b, c = q[i - 1], q[i], q[(i + 1) % len(q)]
            if cross(a, b, c) > 1e-9 and not any(p not in (a, b, c) and min(cross(a, b, p), cross(b, c, p), cross(c, a, p)) >= 0 for p in q): out.append((a, b, c)); del q[i]; break
        else: break
    return out + [tuple(q[:3])]

# ---- a window on the zone: every layer is worked out from where each pixel is, so what one tile draws goes on in the next
class Window:
    def __init__(s, W, H, x, y, w, h, sheets):
        s.W, s.H, s.x, s.y, s.w, s.h, s.sheets = W, H, x, y, w, h, sheets; s.pw, s.ph = w * PX, h * PX
        s.X, s.Y = (np.arange(s.pw, dtype=np.float32) + .5) / PX + x, (np.arange(s.ph, dtype=np.float32) + .5) / PX + y; s.im = np.zeros((s.ph, s.pw, 3), np.float32); s._d = {}
    def part(s, x0, y0, x1, y1):
        """The pixels between two corners, or None if they are off the window."""
        a, b, c, d = max(0, int((x0 - s.x) * PX)), max(0, int((y0 - s.y) * PX)), min(s.pw, int((x1 - s.x) * PX) + 1), min(s.ph, int((y1 - s.y) * PX) + 1); return (slice(b, d), slice(a, c)) if a < c and b < d else None
    def field(s, size, seed, parts=((1, .6), (2.3, .28), (6, .12))):
        """Lumps of so many squares, from 0 to 1."""
        r = np.random.default_rng(seed); f = 0; pw, ph = s.pw // 4, s.ph // 4      # (worked out small, and made larger: nothing in it is finer than that)
        for k, amp in parts:
            g = k / size; n = r.random((int((s.H + 8) * g) + 5, int((s.W + 8) * g) + 5)).astype(np.float32); o = 2 + 4 * g
            f = f + amp * np.asarray(Image.fromarray(n).resize((pw + 4, ph + 4), Image.BICUBIC, box=(o + (s.x - 2 * 4 / PX) * g, o + (s.y - 2 * 4 / PX) * g, o + (s.x + s.w + 2 * 4 / PX) * g, o + (s.y + s.h + 2 * 4 / PX) * g)))
        return np.asarray(Image.fromarray(np.ascontiguousarray(f)).resize((s.pw, s.ph), Image.BILINEAR, box=(2, 2, pw + 2, ph + 2)))
    def spread(s, f, seed, b=None):
        """A floor all over (or on part of the window): two copies of its sheet, one hiding the other's seams. f: a floor, or (floor,
        the colour it is brought to, how much of its own relief it keeps)."""
        f, to, much = (*f, 1)[:3] if isinstance(f, tuple) else (f, None, 1); r = random.Random(seed); sh = s.sheets[f]; n = sh.shape[0]; b = b or (slice(0, s.ph), slice(0, s.pw)); ys, xs = np.arange(b[0].start, b[0].stop) + s.y * PX, np.arange(b[1].start, b[1].stop) + s.x * PX
        def copy(ax, ay): fold = lambda v: np.where((v // n) % 2 == 0, v % n, n - 1 - v % n); return sh[np.ix_(fold(ys + ay), fold(xs + ax))].astype(np.float32)
        ax, ay = r.randrange(n), r.randrange(n); seam = lambda v: np.minimum(v % n, n - v % n).astype(np.float32) / PX; d = np.minimum(seam(ys + ay)[:, None], seam(xs + ax)[None, :]); o = copy(ax, ay)
        if d.min() < 6.3:
            if 'seams' not in s._d: s._d['seams'] = s.field(3, 77)
            m = np.clip((3.2 + (s._d['seams'][b] - .5) * 5 - d) / .6, 0, 1); yy, xx = np.nonzero(m); m = m[yy, xx, None]; fold = lambda v: np.where((v // n) % 2 == 0, v % n, n - 1 - v % n); o[yy, xx] = o[yy, xx] * (1 - m) + sh[fold(ys + ay + n // 2)[yy], fold(xs + ax + n // 2)[xx]] * m
        if to: to = np.array(to, np.float32); o *= to / mean(f, sh); o = o if much == 1 else o * much + to * (1 - much)
        return o
    def over(s, f, k, seed):
        """Lays a floor where k is 1 (or partly, in between)."""
        m = k > .004; ys, xs = np.flatnonzero(m.any(1)), np.flatnonzero(m.any(0))
        if not len(ys): return
        b = slice(int(ys[0]), int(ys[-1]) + 1), slice(int(xs[0]), int(xs[-1]) + 1); k = np.clip(k[b], 0, 1)[..., None].astype(np.float32); p = s.spread(f, seed, b); p -= s.im[b]; p *= k; s.im[b] += p
    def patches(s, f, size, much, seed, where=1., crisp=16):
        """A floor in patches, with frayed edges, over that much of the ground."""
        n = s.field(size, seed) + .10 * (s.field(.5, seed + 1, ((1, 1),)) - .5); s.over(f, np.clip((n - (1 - much)) * crisp, 0, 1) * where, seed + 100)
    def light(s, k): s.im *= k[..., None].astype(np.float32)
    def tint(s, c, k): k = np.clip(k, 0, 1)[..., None].astype(np.float32); s.im = s.im * (1 - k) + np.array(c, np.float32) * k

    def distance(s, line, closed=True):
        """How far each pixel is from an outline (up to FAR), how far along it is the nearest point, and which way that stretch goes."""
        key = (id(line), closed)
        if key in s._d: return s._d[key][1:]
        best = np.full((s.ph, s.pw), FAR + 5, np.float32); at = np.zeros_like(best); way = np.zeros((s.ph, s.pw), np.int16); S = 0; N = len(line) if closed else len(line) - 1
        for i in range(N):
            a, b = line[i], line[(i + 1) % len(line)]; L = math.dist(a, b)
            if L < 1e-6: continue
            p = s.part(min(a[0], b[0]) - FAR, min(a[1], b[1]) - FAR, max(a[0], b[0]) + FAR, max(a[1], b[1]) + FAR)
            if p:
                ux, uy = (b[0] - a[0]) / L, (b[1] - a[1]) / L; X, Y = s.X[p[1]][None, :] - a[0], s.Y[p[0]][:, None] - a[1]; u = X * ux + Y * uy; v = -X * uy + Y * ux; g = np.hypot(u - np.clip(u, 0, L), v); m = g < best[p] - 1e-4
                best[p] = np.where(m, g, best[p]); at[p] = np.where(m, S + u, at[p]); way[p] = np.where(m, i, way[p])
            S += L
        s._d[key] = (line, best, at, way); return best, at, way
    def mask(s, poly, z=1):
        m = Image.new('L', (s.pw * z, s.ph * z), 0); ImageDraw.Draw(m).polygon([((x - s.x) * PX * z, (y - s.y) * PX * z) for x, y in poly], fill=255); return (m if z == 1 else m.resize((s.pw, s.ph), Image.BOX))
    def inward(s, poly):
        """How far inside an outline each pixel is, in squares (outside, less than nothing), no further than FAR."""
        d = s.distance(poly)[0]; return np.clip(np.where(np.asarray(s.mask(poly)) > 0, d, -d), -FAR, FAR)

    def dusk(s, poly, far, hill=False, much=.42):
        """The shadow a high edge throws, to the south-east: into a cut, or out from a hill."""
        z = PX // 4; g = 8; m = Image.new('L', ((s.w + 2 * g) * z, (s.h + 2 * g) * z), 0); e = ImageDraw.Draw(m); P = lambda x, y: ((x - s.x + g) * z, (y - s.y + g) * z)
        for a, b in zip(poly, poly[1:] + poly[:1]): e.polygon([P(*p) for p in (a, b, (b[0] + far, b[1] + far), (a[0] + far, a[1] + far))], fill=255)
        k = Image.new('L', m.size, 0); ImageDraw.Draw(k).polygon([P(*p) for p in poly], fill=255); no = Image.new('L', m.size, 0); m = Image.composite(no, m, k) if hill else Image.composite(m, no, k)
        m = m.filter(ImageFilter.GaussianBlur(z * .16)).crop((g * z, g * z, (g + s.w) * z, (g + s.h) * z)).resize((s.pw, s.ph), Image.BICUBIC); s.tint((14, 14, 24), np.asarray(m, np.float32) / 255 * much)
    def face(s, poly, drop, strips, gaps=(), hill=False, seed=0, dark=1.0, tone=(1, 1, 1), part=None, shift=0, fade=None, till=None):
        """The wall of a cut (or a hill): the Cartographer's straight strips bent along its outline, with the light from the north-west.
        gaps: [(point, way down, half)] where a ramp opens it. dark: how much darker, the deeper it is. part: only the stretches from one
        to another; shift: a band of rock further down a high cliff, so many squares below its lip. fade: (from, to), squares below its lip
        between which it comes undone, and then it has no foot. till: how far south it goes before the ground rises over it."""
        d, at, way = s.distance(poly); lines = [(poly[i], poly[(i + 1) % len(poly)]) for i in range(len(poly))]; k_ = []
        cw = turned(poly) != hill                              # (the low side is to the right of the way it goes)
        for a, b in lines: L = math.dist(a, b) or 1; nx, ny = -(b[1] - a[1]) / L, (b[0] - a[0]) / L; k_.append((nx + ny) / math.sqrt(2) * (1 if cw else -1))
        ins = np.asarray(s.mask(poly)) > 0; d = np.where(ins != hill, d, -d) - shift; base = face_depth(drop); m = (d > -.35) & (d < (min(1.9, FAR - shift) if shift else 1.9))      # (further off than FAR nothing is measured)
        if part: m &= (way >= part[0]) & (way < part[1])
        foot_ = m.copy()                                       # (the shade at its foot goes on beside a ramp, as far as the way down)
        for c, down, half in gaps:
            p = s.part(c[0] - 9, c[1] - 9, c[0] + 9, c[1] + 9)
            if p: n = unit(down); X, Y = s.X[p[1]][None, :] - c[0], s.Y[p[0]][:, None] - c[1]; g, h = np.abs(-X * n[1] + Y * n[0]), np.abs(X * n[0] + Y * n[1]) < 3; m[p] &= ~((g < half) & h); foot_[p] &= ~((g < half - 1) & h)
        if not m.any(): return
        ao = np.clip(1 - np.abs(d - base) / .9, 0, 1) * (d > base * .8) * (fade is None); ao = ao * np.clip((till - s.Y[:, None]) * .7, 0, 1) if till else ao; s.light(1 - .34 * ao * foot_)                 # (the ground is darker at its foot)
        yy, xx = np.nonzero(m); k = np.array(k_, np.float32)[way[m]]; dd, u = d[m], at[m] + 400 + seed * 7.3; z = strips.shape[1] / 3; n = strips.shape[2]; one = strips; w = (u * z // n).astype(np.int64) * 5 % len(strips); acc = 0
        for du, dv in ((-.25, -.25), (.25, -.25), (-.25, .25), (.25, .25)):
            uu = (u if not cw else -u) + du / PX; v = np.clip(((1 + dd + dv / PX) * z).astype(np.int64), 0, one.shape[1] - 1); c = one[w, v, np.mod((uu * z).astype(np.int64), n)].astype(np.float32); a = c[:, 3:] / 255; acc = acc + np.concatenate([c[:, :3] * a, a], 1) / 4
        a = acc[:, 3:]; c = acc[:, :3] / np.maximum(a, 1e-3); foot = (dd > base) & (fade is None)
        if fade: a = a * np.clip((fade[1] - dd + np.sin(u * 2.1) * .07 + np.sin(u * 5.3 + 1) * .05) / (fade[1] - fade[0]), 0, 1)[:, None]
        if till: y_ = s.Y[yy]; a = a * np.clip((till - y_ + np.sin(s.X[xx] * 1.7) * .35 + np.sin(y_ * 2.3 + s.X[xx] * 3.1) * .2) * 1.6, 0, 1)[:, None]
        lit = np.where(foot, 1, 1.17 - .24 * k)[:, None] * dark; s.im[yy, xx] = s.im[yy, xx] * (1 - a) + np.clip(c * lit * np.array(tone, np.float32), 0, 255) * a
    def way(s, line, wide, f, seed, ruts=True, k=1., worn=None):
        """A beaten track: earth with a frayed edge, and the marks of the wheels."""
        d = s.distance(line, False)[0]
        if d.min() > FAR: return
        n = s.field(1.4, seed) - .5 + .35 * (s.field(.35, seed + 1, ((1, 1),)) - .5); e = min(1.6, wide); m = np.clip((wide / 2 - d + n * .55) * 6, 0, 1) * k * np.clip(np.minimum(np.hypot(s.X[None, :] - line[0][0], s.Y[:, None] - line[0][1]), np.hypot(s.X[None, :] - line[-1][0], s.Y[:, None] - line[-1][1])) / e, 0, 1); s.over(f, m * (1 if worn is None else worn), seed + 2); m = m * (1 if worn is None else worn); s.light(1 - .08 * m * np.clip(1 - np.abs(d - wide / 2 + .12 - n * .5) / .3, 0, 1))
        if ruts: r = np.clip(1 - np.abs(d - .52 + (s.field(3, seed + 3) - .5) * .3) / .13, 0, 1) * np.clip((s.field(2.2, seed + 4) - .32) * 5, 0, 1); s.light(1 - .2 * r * m)
    def water(s, d, f, seed, deep=(18, 70, 66), rim=(196, 228, 206), shore=None):
        """Water where d (how far in from its edge) is more than nothing."""
        if d.max() <= -1: return
        if shore: s.over(shore, np.clip((d + .9 + (s.field(1.2, seed + 5) - .5) * 1.1) * 3, 0, 1) * .85, seed + 6)
        s.light(1 - .35 * np.clip(1 + d / .55, 0, 1) * (d < 0)); m = np.clip(d * 26 + .5, 0, 1); s.over(f, m, seed); s.tint(deep, m * np.clip(d / 2.6, 0, 1) * .5); s.tint((20, 34, 30), m * np.clip(1 - np.abs(d - .02) / .07, 0, 1) * .9); w = .16 + (s.field(1.1, seed + 7) - .5) * .2; s.tint(rim, m * np.clip(1 - np.abs(d - w) / .05, 0, 1) * .75)

_means = {}
def mean(f, sh):
    if f not in _means: _means[f] = sh[::3, ::3].reshape(-1, 3).mean(0).astype(np.float32)
    return _means[f]
@functools.lru_cache(None)
def sheet(f): return np.asarray(Image.open(f).convert('RGB'))
@functools.lru_cache(None)
def strip(*files): return np.stack([np.asarray(Image.open(f).convert('RGBA')) for f in files])
def tiles(W, H, w, h): return [(x, y, min(w, W - x), min(h, H - y)) for y in range(0, H, h) for x in range(0, W, w)]

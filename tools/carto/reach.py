"""Can you walk where you should? Fills a zone's ground from where you come in, by its solids, heights and stairs, and says which
people, exits, doors and other places you can't get to. Usage: python tools/carto/reach.py <zone> [picture.png]   (what it can't reach is drawn red)
"""
import json, math, re, sys
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
CELL, BODY, BEAST = 8, 12, 15                                  # units a cell; the mage's body; and that of whoever looks for the way round
def ground(z):
    """What blocks, by cells; each cell's level; and which stairs it is on."""
    W, H = int(z['w'] // CELL), int(z['h'] // CELL); no = np.zeros((H, W), bool); ys, xs = np.mgrid[0:H, 0:W] * CELL + CELL / 2.0
    def part(x, y, r): return slice(max(0, int((y - r) // CELL)), max(0, int((y + r) // CELL) + 2)), slice(max(0, int((x - r) // CELL)), max(0, int((x + r) // CELL) + 2))
    def turn_box(cx, cy, w, h, deg):
        s = part(cx, cy, math.hypot(w, h) / 2 + BODY); c, n = math.cos(math.radians(deg)), math.sin(math.radians(deg)); dx, dy = xs[s] - cx, ys[s] - cy
        u, v = abs(dx * c + dy * n) - w / 2, abs(-dx * n + dy * c) - h / 2; no[s] |= np.hypot(np.maximum(u, 0), np.maximum(v, 0)) < BODY
    for q in z.get('turned', []): turn_box(*q[:5])
    for q in z['rects']: turn_box(q[0] + q[2] / 2, q[1] + q[3] / 2, q[2], q[3], 0)
    for x, y, r, *_ in z['circles']: s = part(x, y, r + BODY); no[s] |= np.hypot(xs[s] - x, ys[s] - y) < r + BODY
    t = Image.new('L', (W * 2, H * 2)); d = ImageDraw.Draw(t)
    for q in (t_ for t_ in z.get('tris', []) if t_[6] != 3): d.polygon([(q[i] * 2 / CELL, q[i + 1] * 2 / CELL) for i in (0, 2, 4)], fill=255)
    no |= np.asarray(t.filter(ImageFilter.MaxFilter(2 * round(BODY * 2 / CELL) + 1)).resize((W, H), Image.BOX)) > 127
    lv, way = np.zeros((H, W), int), np.full((H, W), -1); h = z.get('heights') or {}
    for r in h.get('rings', []): lv += np.hypot(xs - h['c'][0], ys - h['c'][1]) < r
    for i, (ax, ay, bx, by, w, *_) in enumerate(h.get('ways', [])):
        l = math.hypot(bx - ax, by - ay); u, v = (bx - ax) / l, (by - ay) / l; a = (xs - ax) * u + (ys - ay) * v; way[(a > -48) & (a < l + 72) & (abs(-(xs - ax) * v + (ys - ay) * u) < w / 2)] = i
    if 'water' in z:                                           # (a marsh at low water: what is deep, and has nothing over it, can't be walked)
        a = np.asarray(Image.open('godot' + z['water']['img'][5:]).resize((W, H), Image.BOX)).astype(float); no |= (z['water']['low'] - np.interp(a[..., 0], *z['water']['knots']) > z['water']['deep']) & (a[..., 1] < 110)
    if 'cuts' in h:                                            # a hill or a pit of any shape: a level less inside each cut, and nobody stands on its wall's face
        lv += h['top']; z = CELL / 2
        for c in h['cuts']:
            q = [(c['pts'][i] / z, c['pts'][i + 1] / z) for i in range(0, len(c['pts']), 2)]; a, b = Image.new('L', (W * 2, H * 2)), Image.new('L', (W * 2, H * 2)); ImageDraw.Draw(a).polygon(q, fill=255); e = ImageDraw.Draw(b); r = (c['wall'] + BODY / 2) / z; deep = c.get('walls') or [c['wall']] * len(q); hard = c.get('hard', len(q)); slope = Image.new('L', a.size, 0); hard < len(q) and ImageDraw.Draw(slope).line(q[hard:] + q[:1], fill=255, width=8)
            for (x0, y0), (x1, y1), r in list(zip(q, q[1:] + q[:1], ((v + BODY / 2) / z if v else 0 for v in deep)))[:hard]:
                if not r: continue
                l = math.hypot(x1 - x0, y1 - y0) or 1; n = (-(y1 - y0) / l * r, (x1 - x0) / l * r); e.polygon([(x0 + n[0], y0 + n[1]), (x1 + n[0], y1 + n[1]), (x1 - n[0], y1 - n[1]), (x0 - n[0], y0 - n[1])], fill=255); e.ellipse([x0 - r, y0 - r, x0 + r, y0 + r], fill=255)
            a, b, slope = (np.asarray(m.resize((W, H), Image.BOX)) > 127 for m in (a, b, slope)); up = c.get('up', False)
            if 'lv' in c: lv = np.where(a, c['lv'], lv)      # (a mountain says the height of each step, v0.141)
            else: lv = lv + a if up else lv - a
            if c.get('void'): continue
            no |= (~a if up else a) & b & (way < 0); way[slope & (way < 0)] = 900      # (a hill's gentle side is walked)
    no |= (lv < 0) & (way < 0)                                 # (over the drop there is only what crosses it)
    return no, lv, way
def links(z):
    """Which squares a creature can walk between, for the way round (world/heights.gd): a digit for each, 1 to the right, 2 down."""
    global BODY; was, BODY = BODY, BEAST; no, lv, way = ground(z); BODY = was; H, W = no.shape; k = 48 // CELL; w, h = W // k, H // k; m = k // 2; o = np.zeros((h, w), int)
    def open_(dy, dx):
        got = np.zeros((h, w), bool)
        for s in (-1, 0, 1):
            y0, x0 = np.arange(h)[:, None] * k + m + s * dx, np.arange(w)[None, :] * k + m + s * dy; ok = np.ones((h, w), bool)
            for i in range(k):
                a, b = (np.minimum(y0 + dy * i, H - 1), np.minimum(x0 + dx * i, W - 1)), (np.minimum(y0 + dy * (i + 1), H - 1), np.minimum(x0 + dx * (i + 1), W - 1)); ok &= ~no[a] & ~no[b] & ((lv[a] == lv[b]) | ((way[a] == way[b]) & (way[a] >= 0)))
            got |= ok
        return got
    r, d = open_(0, 1), open_(1, 0); r[:, -1] = False; d[-1] = False; o = r * 1 + d * 2; return ''.join(map(str, o.reshape(-1)))
def tiled(z):
    """A zone's picture in tiles, small."""
    t = z['tiles']; o = Image.new('RGB', (int(z['w'] / 6), int(z['h'] / 6)))
    for r in range(t['rows']):
        for c in range(t['cols']): p = Image.open(f"godot{t['dir'][5:]}{c}-{r}.webp"); o.paste(p.resize((round(p.width * .125), round(p.height * .125)), Image.BOX), (round(c * t['w'] / 6), round(r * t['h'] / 6)))
    return o
def fill(g, starts):
    no, lv, way = g; H, W = no.shape; seen = np.zeros_like(no); q = deque((int(y // CELL), int(x // CELL)) for x, y in starts)
    for c in q: seen[c] = True
    while q:
        y, x = q.popleft()
        for a, b in ((y, x + 1), (y, x - 1), (y + 1, x), (y - 1, x)):
            if 0 <= a < H and 0 <= b < W and not seen[a, b] and not no[a, b] and (lv[a, b] == lv[y, x] or way[a, b] == way[y, x] >= 0): seen[a, b] = True; q.append((a, b))
    return seen
if __name__ == '__main__':
    name = sys.argv[1]; z = json.load(open(f'godot/zones/{name}.json')); line = next(l for l in open('godot/data/world_data.gd', encoding='utf8') if l.startswith(f'\t"{name}": '))
    d = json.JSONDecoder().raw_decode(line[line.index('{'):])[0]; g = ground(z); seen = fill(g, [d['spawn']])
    near = lambda x, y, r=0: seen[max(0, int((y - r) // CELL)):int((y + r) // CELL) + 1, max(0, int((x - r) // CELL)):int((x + r) // CELL) + 1].any()
    for n in d['npcs']:
        if not near(n['x'], n['y']): print('can\'t stand where', n['id'], n['x'], n['y'], 'does; can talk to them:', bool(near(n['x'], n['y'], 40)))
    for e in d['exits']:
        if not near(e['x'] + e['w'] / 2, e['y'] + e['h'] / 2, 60): print('no way to', e['to'], e['x'], e['y'])
    for i, s in enumerate(d['spawns'] + ([d['boss']] if d.get('boss') else [])):
        if not near(s['x'], s['y'], 40): print('no way to pack', i, round(s['x'] / 48), round(s['y'] / 48), '(level %d)' % g[1][int(s['y'] // CELL), int(s['x'] // CELL)])
    for h in z.get('houses', []):
        for q in h['doors']:
            if q.get('lv'): continue                           # (a floor above has its own ground)
            a = math.radians(q['rot']); s = [near(q['x'] - math.sin(a) * k * 40, q['y'] + math.cos(a) * k * 40, 6) for k in (1, -1)]
            if not all(s): print('door of', h['id'], 'outside', bool(s[0]), 'inside', bool(s[1]))
    r = re.search(rf'const SPOTS := .*?"{name}": (\[\[.*?\]\])', open('godot/data/rumour_data.gd', encoding='utf8').read(), re.S)      # (where two nameless people stand talking)
    v = [float(q) * 48 for q in re.findall(r'-?\d*\.?\d+', r[1])] if r else []
    for x, y in zip(v[::3], v[1::3]):
        if not near(x, y, 30): print('no way to the talkers at', x / 48, y / 48)
    if len(sys.argv) > 2:
        im = Image.open('godot' + z['img'][5:]).convert('RGB').resize(seen.shape[::-1], Image.BOX) if z.get('img', '').startswith('res:') else tiled(z).resize(seen.shape[::-1], Image.BOX) if 'tiles' in z else Image.new('RGB', seen.shape[::-1]); a = np.asarray(im).astype(int); free = ~g[0] & ~seen
        a[free] = a[free] // 2 + np.array([120, 0, 0]); a[g[0]] = a[g[0]] * 2 // 3; a[seen] = a[seen] // 2 + np.array([40, 90, 40]); Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(sys.argv[2])

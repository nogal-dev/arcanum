"""Can you walk where you should? Fills a zone's ground from where you come in, by its solids, heights and stairs, and says which
people, exits, doors and other places you can't get to. Usage: python tools/carto/reach.py <zone> [picture.png]   (what it can't reach is drawn red)
"""
import json, math, re, sys
from collections import deque
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
CELL, BODY = 8, 12                                             # units a cell; the mage's body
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
    for q in z.get('tris', []): d.polygon([(q[i] * 2 / CELL, q[i + 1] * 2 / CELL) for i in (0, 2, 4)], fill=255)
    no |= np.asarray(t.filter(ImageFilter.MaxFilter(2 * round(BODY * 2 / CELL) + 1)).resize((W, H), Image.BOX)) > 127
    lv, way = np.zeros((H, W), int), np.full((H, W), -1); h = z.get('heights') or {}
    for r in h.get('rings', []): lv += np.hypot(xs - h['c'][0], ys - h['c'][1]) < r
    for i, (ax, ay, bx, by, w) in enumerate(h.get('ways', [])):
        l = math.hypot(bx - ax, by - ay); u, v = (bx - ax) / l, (by - ay) / l; a = (xs - ax) * u + (ys - ay) * v; way[(a > -48) & (a < l + 72) & (abs(-(xs - ax) * v + (ys - ay) * u) < w / 2)] = i
    return no, lv, way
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
    for h in z['houses']:
        for q in h['doors']:
            if q.get('lv'): continue                           # (a floor above has its own ground)
            a = math.radians(q['rot']); s = [near(q['x'] - math.sin(a) * k * 40, q['y'] + math.cos(a) * k * 40, 6) for k in (1, -1)]
            if not all(s): print('door of', h['id'], 'outside', bool(s[0]), 'inside', bool(s[1]))
    r = re.search(rf'const SPOTS := .*?"{name}": (\[\[.*?\]\])', open('godot/data/rumour_data.gd', encoding='utf8').read(), re.S)      # (where two nameless people stand talking)
    v = [float(q) * 48 for q in re.findall(r'-?\d*\.?\d+', r[1])] if r else []
    for x, y in zip(v[::3], v[1::3]):
        if not near(x, y, 30): print('no way to the talkers at', x / 48, y / 48)
    if len(sys.argv) > 2:
        im = Image.open('godot' + z['img'][5:]).convert('RGB').resize(seen.shape[::-1], Image.BOX) if z['img'].startswith('res:') else Image.new('RGB', seen.shape[::-1]); a = np.asarray(im).astype(int); free = ~g[0] & ~seen
        a[free] = a[free] // 2 + np.array([120, 0, 0]); a[g[0]] = a[g[0]] * 2 // 3; a[seen] = a[seen] // 2 + np.array([40, 90, 40]); Image.fromarray(np.clip(a, 0, 255).astype('uint8')).save(sys.argv[2])

"""Where each of the Forge's creatures can be hit, picture by picture, out of what their drawing says of itself (test/forge_foes.json, by
forge_foes.cjs): godot/assets/foes/forge/foes.json, in the game's units (48 a square) from the middle, looking north.
python tools/carto/forge_foes.py"""
import json, math
U = 48
book = json.load(open('test/forge_foes.json'))
r2 = lambda v: round(v * U, 1)
for id, b in book.items():
    out = []
    for f in b['frames']:
        a = -f['turn']
        t = lambda x, y: (r2(x * math.cos(a) - y * math.sin(a)), r2(x * math.sin(a) + y * math.cos(a)))
        hit = []
        for h in f['hit']:
            if h['shape'] == 'circle':
                if h['r'] * U >= 1.6: hit.append([*t(h['x'], h['y']), r2(h['r'])])
                continue
            half = h['thick'] / 2
            if half * U < 1.3: continue
            n = max(1, math.ceil(math.hypot(h['x2'] - h['x1'], h['y2'] - h['y1']) / (half * 1.9)))
            for i in range(n + 1):
                k = i / n
                hit.append([*t(h['x1'] + (h['x2'] - h['x1']) * k, h['y1'] + (h['y2'] - h['y1']) * k), r2(half)])
        # (those that lie wholly within another say nothing new)
        hit.sort(key=lambda c: -c[2])
        kept = []
        for c in hit:
            if not any(math.hypot(c[0] - o[0], c[1] - o[1]) + c[2] <= o[2] + .9 for o in kept): kept.append(c)
        q = {'hit': kept}
        if f.get('hands'): q['hands'] = [[r2(h['x']), r2(h['y'])] for h in f['hands']]
        if f.get('launch'): q['launch'] = [r2(sum(p[e] for p in f['launch']) / len(f['launch'])) for e in 'xy']
        out.append(q)
    b['frames'] = out
    print(id, 'at most', max(len(q['hit']) for q in out), 'circles,', [k for k, q in enumerate(out) if 'launch' in q])
json.dump(book, open('godot/assets/foes/forge/foes.json', 'w'), separators=(',', ':'))

# what goes in the bestiary until they have a portrait from the front: one picture of each, the golem with its crucibles hung on
from PIL import Image
F = 'godot/assets/foes/forge/'
def cell(id, clip, i):
    b = book[id]; n = b['clips'][clip]['at'] + i; c = b['cell']
    return Image.open(F + id + '.webp').convert('RGBA').crop((n % b['wide'] * c, n // b['wide'] * c, (n % b['wide'] + 1) * c, (n // b['wide'] + 1) * c)), b['frames'][n]
for id, clip, i in (('imp', 'walk', 2), ('cinderling', 'spit', 5), ('flarecaller', 'idle', 0), ('emberlancer', 'aim', 10), ('forgegolem', 'idle', 0)):
    b = book[id]; b.setdefault('px', 128); im, f = cell(id, clip, i)
    if id == 'forgegolem':
        S = 680; o = Image.new('RGBA', (S, S)); o.alpha_composite(im, (S // 2 - im.width // 2, S // 2 - im.height // 2)); im = o
        for (hx, hy), (cx, cy) in zip(f['hands'], ((-22, 27), (21, 28))):
            k = b['px'] / U; L = math.hypot(cx - hx, cy - hy); a = math.degrees(math.atan2(cy - hy, cx - hx))
            for j in range(5):
                q = Image.open(F + ('linkSide' if j % 2 else 'link') + '.webp').convert('RGBA').rotate(-a, Image.BICUBIC)
                t = (j + .5) / 5 * (L - 6) / L
                im.alpha_composite(q, (round(S / 2 + (hx + (cx - hx) * t) * k - q.width / 2), round(S / 2 + (hy + (cy - hy) * t) * k - q.height / 2)))
            q = Image.open(F + 'crucible.webp').convert('RGBA').rotate(90 - a, Image.BICUBIC)
            im.alpha_composite(q, (round(S / 2 + cx * k - q.width / 2), round(S / 2 + cy * k - q.height / 2)))
    im = im.crop(im.getbbox()); n = 256 / b['px']; im = im.resize((round(im.width * n), round(im.height * n)), Image.LANCZOS)
    im.save(F + 'page-' + id + '.webp', quality=94)

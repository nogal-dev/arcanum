"""Where each creature of the water can be hit, picture by picture, out of what its drawing says of itself (test/water_foes.json, by
water_foes.cjs): godot/assets/foes/water/foes.json, in the game's units (48 a square) from the middle, looking north. And one picture of
each for the bestiary, until they have a portrait from the front.
python tools/carto/water_foes.py"""
import json, math
from PIL import Image
U = 48
F = 'godot/assets/foes/water/'
book = json.load(open('test/water_foes.json'))
r2 = lambda v: round(v * U, 1)
for id, b in book.items():
    out = []
    for f in b['frames']:
        hit = []
        for h in f['hit']:
            if h['shape'] == 'circle':
                if h['r'] * U >= 1.3: hit.append([r2(h['x']), r2(h['y']), r2(h['r'])])
                continue
            half = h['thick'] / 2
            if half * U < 1.1: continue
            n = max(1, math.ceil(math.hypot(h['x2'] - h['x1'], h['y2'] - h['y1']) / (half * 1.9)))
            for i in range(n + 1):
                k = i / n
                hit.append([r2(h['x1'] + (h['x2'] - h['x1']) * k), r2(h['y1'] + (h['y2'] - h['y1']) * k), r2(half)])
        # (those that lie wholly within another say nothing new)
        hit.sort(key=lambda c: -c[2])
        kept = []
        for c in hit:
            if not any(math.hypot(c[0] - o[0], c[1] - o[1]) + c[2] <= o[2] + 1.2 for o in kept): kept.append(c)
        q = {'hit': kept}
        if f.get('launch'): q['launch'] = [r2(sum(p[e] for p in f['launch']) / len(f['launch'])) for e in 'xy']
        out.append(q)
    b['frames'] = out
    print(id, 'at most', max(len(q['hit']) for q in out), 'circles, at least', min(len(q['hit']) for q in out))
json.dump(book, open(F + 'foes.json', 'w'), separators=(',', ':'))

for id, clip, i in (('inkling', 'walk', 3), ('paperfrog', 'idle', 0), ('penfish', 'walk', 6), ('scrollsnake', 'strike', 11), ('octoreader', 'cast', 24), ('inkcrab', 'flick', 6),
                    ('droplet', 'idle', 0), ('eelstrike', 'walk', 4), ('jelly', 'idle', 0)):
    b = book[id]; n = b['clips'][clip]['at'] + i; c = b['cell']
    im = Image.open(F + id + '.webp').convert('RGBA').crop((n % b['wide'] * c, n // b['wide'] * c, (n % b['wide'] + 1) * c, (n // b['wide'] + 1) * c))
    im = im.crop(im.getbbox()); k = 300 / max(im.size)
    im.resize((round(im.width * k), round(im.height * k)), Image.LANCZOS).save(F + 'page-' + id + '.webp', quality=94)

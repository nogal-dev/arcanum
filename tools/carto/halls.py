"""The capital's big buildings, each a map of its own (docs/capital-edificios.md): composed here, square by square, drawn by
the Cartographer. You come in by a gate that Godot's world/portals.gd offers you, and go out by walking through it.

Usage: python3 tools/carto/halls.py <cartografo.html> [hall]   → godot/assets/halls/<hall>.webp, godot/zones/<hall>.json

A hall: size; rooms [x, y, w, h, floor] (the first ones under the later ones); gaps in the walls between and around them
[x, y, how long, 'h' across or 'v' down]; what stands there [piece, x, y, options]; channels of metal; the gate's threshold.
Squares are 48 units. Positions that matter in play match godot/data/hall_data.gd.
"""
import json, os, random, subprocess, sys
T, PX = 48, 64
HALLS = {
    'foundry': dict(
        size=(34, 25),
        rooms=[(3, 3, 21, 18, 'a'), (24, 3, 7, 8, 'b'), (24, 11, 7, 10, 'a')],
        worn=[(4, 7, 5, 3), (18, 7, 5, 3), (3, 12, 3, 5), (20, 14, 4, 4), (9, 8, 9, 1), (8, 11, 2, 1), (17, 11, 2, 1), (9, 17, 9, 1), (12, 18, 3, 3)],                 # cinders trodden into the floor
        gaps=[(12, 21, 3, 'h'), (24, 8, 2, 'v'), (24, 14, 3, 'v')], step=(12, 21, 3, 1),
        solid=[(13.5, 13, 3.0), (26, 12.5, .95), (28.5, 12.5, .95), (30.25, 14.45, .6), (30.2, 15.9, .45), (13.5, 4, 1.0), (21.5, 15.5, 1.35), (18.1, 15.1, .6), (4, 14.4, .9)],      # (what the Cartographer lets you walk over, and the pit)
        channels=[[[6.5, 8], [6.5, 13], [10.3, 13]], [[20.5, 8], [20.5, 13], [16.7, 13]]],
        things=[
            ('forgeFurnace', 4, 3, dict(efo='hot')), ('forgeFurnace', 18, 3, dict(efo='hot')), ('dwCrucible', 12.5, 3, {}),
            ('coal', 9, 3, {}), ('coal', 10, 3, {}), ('coal', 17, 3, {}), ('dwOreHeap', 16, 3, {}), ('dwOreHeap', 11, 3, {}), ('wheelbarrow', 9, 5, dict(r=1)),
            ('forgePillar', 8, 9, {}), ('forgePillar', 17, 9, {}), ('forgePillar', 8, 17, {}), ('forgePillar', 18, 17, {}),
            ('forgeBellows', 3.2, 7.3, {}), ('forgeBellows', 16, 5, dict(r=1)),
            ('greatAnvil', 3, 13.4, dict(w=2, h=2)), ('smithBench', 3, 17, dict(r=1)), ('quenchTub', 3, 19, {}), ('crate', 5, 20, {}), ('dwOreHeap', 6, 20, {}), ('barrel', 3, 20, {}), ('barrel', 8, 20, {}), ('crate', 10, 20, {}),
            ('ptCapstan', 17.2, 14.2, dict(w=1.8, h=1.8)), ('crate', 23, 11, {}), ('weightMould', 20, 14, {}), ('smithBench', 17, 20, dict(r=2)), ('crate', 19, 20, {}), ('dwOreCart', 21, 20, {}), ('sacks', 22, 20, {}), ('sacks', 23, 20, {}),
            # the pattern shop: a bell is a drawing, then wood, then clay
            ('carpenterBench', 25, 3, {}), ('carpenterBench', 28, 3, {}), ('shelf', 25, 10, dict(w=3, r=2)), ('amphorae', 28, 10, {}), ('barrel', 30, 10, {}), ('sacks', 29, 10, {}), ('sawhorse', 27, 6, {}),
            ('desk', 29, 7, dict(r=1)), ('crate', 30, 4, {}), ('plankStack', 24, 4, dict(r=1)), ('woodShavings', 27, 7, {}), ('bucket', 24, 10, {}),
            # the bells that wait for their cart
            ('churchBell', 25, 11.5, dict(w=2, h=2)), ('churchBell', 27.5, 11.5, dict(w=2, h=2)), ('churchBell', 29.6, 13.8, dict(w=1.3, h=1.3)), ('churchBell', 29.7, 15.4, {}),
            ('trDwWagon', 26, 16, {}), ('plankStack', 28, 20, {}), ('crate', 25, 20, {}), ('crate', 30, 20, {}), ('crate', 30, 19, {}), ('chainsFloor', 29, 18, {}), ('barrel', 30, 12, {}),
        ]),
}


def compose(name, h):
    W, H = h['size']; r = random.Random(name); n = [0]
    t = [['.'] * W for _ in range(H)]; room = [[-1] * W for _ in range(H)]
    for i, (x, y, w, d, f) in enumerate(h['rooms']):
        for b in range(y, y + d):
            for a in range(x, x + w): t[b][a] = f; room[b][a] = i
    for x, y, w, d in h.get('worn', []):
        for b in range(y, y + d):
            for a in range(x, x + w):
                if r.random() < (.55 if w < 9 else .3): t[b][a] = 'q'
    wh = [['.'] * W for _ in range(H + 1)]; wv = [['.'] * (W + 1) for _ in range(H)]
    at = lambda x, y: room[y][x] if 0 <= x < W and 0 <= y < H else -1
    for y in range(H + 1):
        for x in range(W):
            if at(x, y) != at(x, y - 1): wh[y][x] = 'W' if -1 in (at(x, y), at(x, y - 1)) and x % 4 == 1 else 'p'
    for y in range(H):
        for x in range(W + 1):
            if at(x, y) != at(x - 1, y): wv[y][x] = 'W' if -1 in (at(x, y), at(x - 1, y)) and y % 4 == 1 else 'p'
    for x, y, n_, way in h['gaps']:
        for i in range(n_):
            if way == 'h': wh[y][x + i] = '.'
            else: wv[y + i][x] = '.'
    x, y, w, d = h['step']                       # a piece of the street before the gate
    for b in range(y, y + d):
        for a in range(x, x + w): t[b][a] = 'm'
    objs = []
    for k, x, y, o in h['things']:
        n[0] += 1; objs.append(dict(dict(id=f'{name}{n[0]:03d}', k='p', t=k, x=x, y=y, r=0), **o))
    flat = lambda q: ''.join(''.join(row) for row in q)
    zero = '0' * (W * H)
    return dict(app='cartografo-de-mazmorras', version=1, name=name, w=W, h=H, terrain=flat(t), lk={}, wh=flat(wh), wv=flat(wv), el=zero, ck=zero, fog='', objects=objs, order=1,
                combat={'on': False, 'round': 1, 'turn': None}, light={'dark': False, 'auto': True}, floor0='Ground', grid=False, amb={}, blend=1, createdAt=0, updatedAt=0)


if __name__ == '__main__':
    only = sys.argv[2:]
    for name, h in HALLS.items():
        if only and name not in only: continue
        doc = compose(name, h); DIR = f'test/halls/{name}/'; os.makedirs(DIR, exist_ok=True); os.makedirs('godot/assets/halls', exist_ok=True)
        json.dump(dict(doc=doc, px=PX, channels=h.get('channels', [])), open(DIR + 'job.json', 'w'))
        subprocess.run(['node', 'tools/carto/halls.cjs', sys.argv[1], DIR], check=True, timeout=110)
        from PIL import Image
        im = Image.open(DIR + 'floor.png').convert('RGBA'); im.save(f'godot/assets/halls/{name}.webp', 'WEBP', quality=88, method=4)
        sol = json.load(open(DIR + 'solids.json')); U = lambda v: round(v * T, 1); rects, circles = [], []
        for x1, y1, x2, y2, k in sol['edges']: rects.append([U(x1 - .12), U(y1 - .12), U(x2 - x1 + .24), U(y2 - y1 + .24), 1 if k == 'low' else 0])
        for o in sol['objects']:
            k = 0 if o['kind'] == 'tall' else 1
            if o.get('shape') == 'circle': circles.append([U(o['cx']), U(o['cy']), U(o['r']), k])
            elif 'w' in o: rects.append([U(o['x']), U(o['y']), U(o['w']), U(o['h']), k])
        circles += [[U(x), U(y), U(r), 1] for x, y, r in h.get('solid', [])]
        W, H = h['size']
        json.dump(dict(name=name, img=f'res://assets/halls/{name}.webp', w=W * T, h=H * T, rects=rects, circles=circles, places=[], roadEnds=[], exits=[], layout=None), open(f'godot/zones/{name}.json', 'w'))
        print(name, len(rects), 'rects', len(circles), 'circles', sorted({o['what'] for o in sol['objects']}))

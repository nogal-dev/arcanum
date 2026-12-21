"""Turn a Dungeon Cartographer map (.json) and its rendered image into game data.

Usage: python3 tools/carto/convert.py <map.json> <render.png> <name> [unit] [px_per_square]

Writes src/assets/<name>.webp and godot/assets/maps/<name>.webp (the picture, scaled to px_per_square; the game loads it as its own file, maps/<name>.webp) and src/data/maps/<name>.ts (godot/zones/<name>.json for the Godot version):
the map size in game units, the solid shapes with their kind (tall, low or lava; see shapes.py), the buildings with their Cartographer names, and where roads reach the edge.
One Cartographer square is `unit` game units (default 48).
"""
import json, sys, os
from PIL import Image

src, png, name = sys.argv[1], sys.argv[2], sys.argv[3]
U = float(sys.argv[4]) if len(sys.argv) > 4 else 48
PX = int(sys.argv[5]) if len(sys.argv) > 5 else 64
d = json.load(open(src))
W, H = d['w'], d['h']

sys.path.insert(0, os.path.dirname(__file__))
from shapes import TALL, LOW, LAVA, ICE, TALL_FLOORS, LOW_FLOORS, LAVA_FLOORS, ICE_FLOORS, RIVER_KIND, circles as prop_circles

# Solids carry a kind: 0 tall (blocks walking and magic), 1 low (blocks walking), 2 lava (burns). See shapes.py.
rects, circles, places, ends, exits = [], [], [], [], []

R = lambda v: round(v * U, 1)
for o in d['objects']:
    t = o.get('t')
    if t == 'roofPoly':
        for rx, ry, rw, rh in o['rr']: rects.append([R(o['x'] + rx), R(o['y'] + ry), R(rw), R(rh), TALL])
    elif t and t.startswith('roof'):
        rects.append([R(o['x']), R(o['y']), R(o.get('w', 1)), R(o.get('h', 1)), TALL])
    elif t == 'trCoachTeam':  # coach and horses, about 4 by 1.5 squares; r 1 or 3 means it lies along x
        w, h = (4, 1.5) if o.get('r', 0) % 2 else (1.5, 4)
        rects.append([R(o['x']), R(o['y']), R(w), R(h), TALL])
    elif t == 'trFarmCart':
        rects.append([R(o['x'] + .2), R(o['y'] + .2), R(1.3), R(2.2), TALL])
    elif o.get('k') == 'p' and prop_circles(o):
        for x, y, r, k in prop_circles(o): circles.append([R(x), R(y), R(r), k])
    elif t == 'plc' and o.get('w'):
        places.append({'name': o.get('lbl', ''), 'x': R(o['x']), 'y': R(o['y']), 'w': R(o['w']), 'h': R(o['h'])})
    elif o.get('k') == 'r':
        for line in [o['pts']] + [b for b in o.get('br', [])]:
            for x, y in (line[0], line[-1]):
                if x <= .5 or y <= .5 or x >= W - .5 or y >= H - .5: ends.append([R(x), R(y)])

# Half squares (the Cartographer's 'lk' "d<x>,<y>": {hc, hd}): the corner hd (0 NW, 1 NE, 2 SE, 3 SW) of the square is
# floor hc, the rest the square's own floor. Such squares leave the rectangles below and become two triangles, each solid
# by its own floor (v0.68.1), so a diagonal shore blocks, burns or slides along the line you see.
terrain = d.get('terrain', '')
CORNERS = lambda x, y: [(x, y), (x + 1, y), (x + 1, y + 1), (x, y + 1)]
def floor_kind(ch):
    for kind, floors in ((TALL, TALL_FLOORS), (LOW, LOW_FLOORS), (LAVA, LAVA_FLOORS), (ICE, ICE_FLOORS)):
        if ch in floors: return kind
    return None
diag, tris = {}, []
for key, v in (d.get('lk') or {}).items():
    if not key.startswith('d') or not isinstance(v, dict) or 'hd' not in v: continue
    x, y = (int(n) for n in key[1:].split(','))
    if not (0 <= x < W and 0 <= y < H): continue
    k, cs = int(v['hd']) % 4, CORNERS(x, y)
    diag[(x, y)] = (k, v.get('hc', terrain[y * W + x]))
    for ch, pts in ((v.get('hc', ''), [cs[(k - 1) % 4], cs[k], cs[(k + 1) % 4]]), (terrain[y * W + x], [cs[(k + 1) % 4], cs[(k + 2) % 4], cs[(k + 3) % 4]])):
        kind = floor_kind(ch) if ch else None
        if kind is not None: tris.append([R(c) for p in pts for c in p] + [kind])

# Solid floor cells, merged into rectangles: runs along each row, then identical runs on following rows (one kind at a time).
for kind, floors in ((TALL, TALL_FLOORS), (LOW, LOW_FLOORS), (LAVA, LAVA_FLOORS), (ICE, ICE_FLOORS)):
    runs = {}
    for y in range(H):
        x = 0
        while x < W:
            if terrain[y * W + x] in floors and (x, y) not in diag:
                x0 = x
                while x < W and terrain[y * W + x] in floors and (x, y) not in diag: x += 1
                runs.setdefault((x0, x), []).append(y)
            else: x += 1
    for (x0, x1), ys in runs.items():
        start = prev = ys[0]
        for y in ys[1:] + [None]:
            if y is not None and y == prev + 1: prev = y; continue
            rects.append([R(x0), R(start), R(x1 - x0), R(prev - start + 1), kind])
            if y is not None: start = prev = y

# Rivers (water, lava...) are solid except where a bridge crosses them: circles along the stroke.
bridges = [o for o in d['objects'] if str(o.get('t', '')).startswith('bridge')]
# Bridges drawn as strokes (k 'r', st bridgeW / bridgeS): a corridor along the stroke.
spans = [o for o in d['objects'] if o.get('k') == 'r' and str(o.get('st', '')).startswith('bridge')]
def seg_dist(x, y, a, b):
    (ax, ay), (bx, by) = a, b
    L = (bx - ax) ** 2 + (by - ay) ** 2 or 1e-9
    t = max(0, min(1, ((x - ax) * (bx - ax) + (y - ay) * (by - ay)) / L))
    return ((x - ax - t * (bx - ax)) ** 2 + (y - ay - t * (by - ay)) ** 2) ** .5
on_bridge = lambda x, y: any(b['x'] - .5 <= x <= b['x'] + b.get('w', 1) + .5 and b['y'] - .5 <= y <= b['y'] + b.get('h', 1) + .5 for b in bridges) \
    or any(seg_dist(x, y, p, q) < o.get('w', 3) / 2 + .2 for o in spans for p, q in zip(o['pts'], o['pts'][1:]))
for o in d['objects']:
    if o.get('k') == 'r' and o.get('st') in RIVER_KIND:
        r, kind = o.get('w', 2) / 2 * .85, RIVER_KIND[o['st']]
        for pts in [o['pts']] + o.get('br', []):
            for (ax, ay), (bx, by) in zip(pts, pts[1:]):
                n = max(1, int(((bx - ax) ** 2 + (by - ay) ** 2) ** .5 / (r * .8)))
                for i in range(n):
                    x, y = ax + (bx - ax) * i / n, ay + (by - ay) * i / n
                    if not on_bridge(x, y): circles.append([R(x), R(y), R(r), kind])
    if o.get('t') == 'exit':
        exits.append([R(o['x']), R(o['y']), R(o.get('w', 2)), R(o.get('h', 3))])

# The composer's layout (maps/<name>.layout.json), if there is one: entry, exits, clearings and the boss arena.
lay_path = src.replace('.carto.json', '.layout.json')
layout = None
if os.path.exists(lay_path):
    L = json.load(open(lay_path))
    layout = {'exits': {e['id']: [R(e['x']), R(e['y']), R(e['w']), R(e['h'])] for e in L['exits']},
              'clearings': [[R(c['x']), R(c['y']), R(c['r'])] for c in L['clearings']],
              'boss': [R(L['boss']['x']), R(L['boss']['y']), R(L['boss']['r'])] if L.get('boss') else None}
    if L.get('sites'): layout['sites'] = {k: [R(c['x']), R(c['y']), R(c['r'])] for k, c in L['sites'].items()}

os.makedirs('src/data/maps', exist_ok=True)
im = Image.open(png).convert('RGB').resize((W * PX, H * PX), Image.LANCZOS)
im.save(f'src/assets/{name}.webp', 'WEBP', quality=80, method=6)
ts = f'''// Generated by tools/carto/convert.py from maps/{os.path.basename(src)} (Dungeon Cartographer). Do not edit by hand.
export const MAP = {{
  img: 'map:{name}.webp', w: {R(W)}, h: {R(H)},
  /** Solid rectangles (buildings, walls, water, lava): x, y, width, height, kind (0 tall, 1 low, 2 lava, 3 ice; see tools/carto/shapes.py). */
  rects: {json.dumps(rects)} as [number, number, number, number, number?][],
  /** Solid circles (trees, rocks, logs, rivers): x, y, radius, kind. */
  circles: {json.dumps(circles)} as [number, number, number, number?][],
  /** Buildings as the Cartographer named them, to give them our own names. */
  places: {json.dumps(places)},
  /** Where roads reach the edge of the map: candidates for exits. */
  roadEnds: {json.dumps(ends)} as [number, number][],
  /** The map's own exit markers: x, y, width, height. */
  exits: {json.dumps(exits)} as [number, number, number, number][],
  /** From the composer (tools/carto/compose.py): exits by name (x, y, w, h), open clearings and the boss arena (x, y, r). */
  layout: {json.dumps(layout)} as {{ exits: Record<string, [number, number, number, number]>; clearings: [number, number, number][]; boss: [number, number, number] | null }} | null,
}};
'''
open(f'src/data/maps/{name}.ts', 'w').write(ts)
# The Godot version reads the same data as JSON, with the picture beside it (see docs/godot-port.md).
os.makedirs('godot/zones', exist_ok=True); os.makedirs('godot/assets/maps', exist_ok=True)
# Heights (v0.68, Cartographer format): 'el' is each square's level (its two low bits), 'ck' how the HIGH square's edge
# is (0 a step and 4 a slope: you walk them; 1 rock, 2 earth, 3 ice, 5 quarry face: cliffs). Stairs, ramps, ladders and ropes are
# objects that go down from the high square, opposite to r (0 N, 1 E, 2 S, 3 W, the way up), h squares long: every
# square they cover is a way up along that line. The game gets {w, h, cells, open, ramps: [[x, y, dx, dy]...]}.
heights = None
if d.get('el') and any(ch != '0' for ch in d['el']):
    ck = d.get('ck') if d.get('ck') and len(d['ck']) == W * H else '1' * (W * H)
    PASS = ('ckStairs', 'ckRamp', 'stairsRock', 'stairsStone', 'ladder', 'rope', 'ckSlopeLong')
    UP = {0: (0, -1), 1: (1, 0), 2: (0, 1), 3: (-1, 0)}
    ramps = []
    for o in d['objects']:
        t = str(o.get('t', ''))
        if o.get('k') != 'p' or not (t in PASS or 'stair' in t.lower() or 'ramp' in t.lower()): continue
        dx, dy = UP.get(int(o.get('r', 0)) % 4, (0, -1))
        for k in range(int(o.get('h', 2))): ramps.append([int(o['x']) - dx * k, int(o['y']) - dy * k, dx, dy])
    cells = [ord(ch) & 3 for ch in d['el']]
    L = lambda x, y: cells[y * W + x] if 0 <= x < W and 0 <= y < H else 0
    # a half square on a high square: its corner triangle is down at the level of the squares beside that corner
    hdiag = {}
    for (x, y), (k, _) in diag.items():
        dx, dy = [(-1, -1), (1, -1), (1, 1), (-1, 1)][k]
        low = max(L(x + dx, y), L(x, y + dy))
        if low < L(x, y): hdiag[f'{x},{y}'] = [k, low]
    heights = {'w': W, 'h': H, 'cells': cells, 'open': ''.join('1' if ch in '04' else '0' for ch in ck), 'ramps': ramps, 'diag': hdiag}
json.dump({'name': name, 'img': f'res://assets/maps/{name}.webp', 'w': R(W), 'h': R(H), 'rects': rects, 'circles': circles, 'places': places,
           'roadEnds': ends, 'exits': exits, 'layout': layout, 'heights': heights, 'tris': tris}, open(f'godot/zones/{name}.json', 'w'))
im.save(f'godot/assets/maps/{name}.webp', 'WEBP', quality=80, method=6)
print(name, 'map', R(W), 'x', R(H), 'rects', len(rects), 'circles', len(circles), 'by kind', [sum(1 for c in rects + circles if c[-1] == k) for k in (0, 1, 2, 3)], 'places', len(places), 'road ends', ends,
      'exits', exits, 'image', os.path.getsize(f'src/assets/{name}.webp') // 1024, 'KB')

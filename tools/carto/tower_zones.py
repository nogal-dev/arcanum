"""Turn the guild tower's floors (godot/assets/tower/tower.json, from tower.cjs) into Godot zone maps.

Usage: python3 tools/carto/tower_zones.py       → godot/zones/tower<i>.json
       python3 tools/carto/tower_zones.py ash   → godot/zones/ash<i>.json (the dark guild's catacombs, v0.67)

Each floor is its own zone (a scene of its own; the stairs are exits between them). The map gives:
  - the picture (tower-<i>.png, transparent outside the walls), scaled so one square is UNIT game units;
  - the walls as thin TALL rectangles along the Cartographer's wall edges (door edges stay open: the door is an exit);
  - the furniture as rectangles, TALL or LOW as the Cartographer marks them ('free' ones, like the stairs, are skipped).
"""
import json, os, sys

UNIT = 48          # game units per square, as every zone
THICK = 14         # how thick a wall is, in game units
ASH = sys.argv[1:] == ['ash']
PRE, DIR = ('ash', 'ash') if ASH else ('tower', 'tower')
src = json.load(open(f'godot/assets/{DIR}/' + ('lair.json' if ASH else 'tower.json'), encoding='utf-8'))
KIND = {'tall': 0, 'low': 1}

for f in src['floors']:
    i = f.get('floor', src['floors'].index(f))
    rects = []
    for x1, y1, x2, y2, kind in f['walls']['edges']:
        if kind != 'wall': continue
        if y1 == y2:  # across
            rects.append([x1 * UNIT - THICK / 2, y1 * UNIT - THICK / 2, (x2 - x1) * UNIT + THICK, THICK, 0])
        else:         # down
            rects.append([x1 * UNIT - THICK / 2, y1 * UNIT - THICK / 2, THICK, (y2 - y1) * UNIT + THICK, 0])
    for s in f['solids']:
        if s['kind'] not in KIND: continue
        rects.append([s['x'] * UNIT, s['y'] * UNIT, s['w'] * UNIT, s['h'] * UNIT, KIND[s['kind']]])
    out = {'name': f'{PRE}{i}', 'img': f'res://assets/{DIR}/{PRE}-{i}.png', 'w': src['w'] * UNIT, 'h': src['h'] * UNIT,
           'rects': [[round(v, 1) for v in r[:4]] + [r[4]] for r in rects], 'circles': [], 'places': [], 'roadEnds': [], 'exits': [],
           'layout': None}
    os.makedirs('godot/zones', exist_ok=True)
    json.dump(out, open(f'godot/zones/{PRE}{i}.json', 'w', encoding='utf-8'))
    print(f'{PRE}{i}', f['name'], len(rects), 'solids')

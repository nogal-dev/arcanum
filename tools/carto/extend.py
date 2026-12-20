"""Take one branch of a composed map's road on to the edge, for a new exit, without composing the map again.

Usage: python3 tools/carto/extend.py <name> <branch> <x,y> [<x,y> ...] --exit <id> [--floor <code>] [--half <squares>]

Composing again with a longer branch would draw the whole map anew (the random stream shifts), moving every rock and
clearing the game relies on. This keeps maps/<name>.carto.json as it is and only:
  - adds the points to the end of branch <branch> (0 is the first branch, not the main road);
  - opens a corridor along the new stretch: walls (floor '9' and the like) become <floor>, objects in it are removed;
  - adds the exit marker where the branch meets the edge, and the exit to maps/<name>.layout.json.
First used for Stormcrag's way north to the Sunward Rise (v0.66).
"""
import json, math, sys

args = sys.argv[1:]
opt = lambda k, d: args[args.index(k) + 1] if k in args else d
name, branch = args[0], int(args[1])
pts = [tuple(float(v) for v in a.split(',')) for a in args[2:] if ',' in a and not a.startswith('--')]
exit_id, floor, half = opt('--exit', None), opt('--floor', 's'), float(opt('--half', 2.5))
WALLS = '90'  # rock and ice walls

doc = json.load(open(f'maps/{name}.carto.json', encoding='utf-8'))
lay = json.load(open(f'maps/{name}.layout.json', encoding='utf-8'))
W, H = doc['w'], doc['h']
road = next(o for o in doc['objects'] if o.get('k') == 'r' and o.get('br'))
br = road['br'][branch]
seg = [tuple(br[-1])] + pts
for p in pts: br.append([round(p[0], 2), round(p[1], 2)])


def dist(x, y):
    """Distance from (x, y) to the new stretch."""
    best = 1e9
    for (ax, ay), (bx, by) in zip(seg, seg[1:]):
        dx, dy = bx - ax, by - ay
        t = max(0, min(1, ((x - ax) * dx + (y - ay) * dy) / (dx * dx + dy * dy or 1)))
        best = min(best, math.hypot(x - ax - t * dx, y - ay - t * dy))
    return best


T = list(doc['terrain'])
opened = 0
for y in range(H):
    for x in range(W):
        if T[y * W + x] in WALLS and dist(x + .5, y + .5) < half + 1.5:
            T[y * W + x] = floor; opened += 1
doc['terrain'] = ''.join(T)
before = len(doc['objects'])
doc['objects'] = [o for o in doc['objects'] if not (o.get('k') == 'p' and o.get('t') != 'exit' and 'x' in o and dist(o['x'], o['y']) < half)]
removed = before - len(doc['objects'])

if exit_id:
    x, y = pts[-1]
    if x <= .5: rect = [0, y - 1.5, 2, 3]
    elif x >= W - .5: rect = [W - 2, y - 1.5, 2, 3]
    elif y <= .5: rect = [x - 1.5, 0, 3, 2]
    else: rect = [x - 1.5, H - 2, 3, 2]
    e = {'id': exit_id, 'x': round(rect[0], 2), 'y': round(rect[1], 2), 'w': rect[2], 'h': rect[3]}
    lay['exits'] = [x for x in lay['exits'] if x['id'] != exit_id] + [e]
    doc['objects'].append({'id': f'{name}-exit-{exit_id}', 'k': 'p', 't': 'exit',
                           'x': e['x'], 'y': e['y'], 'w': e['w'], 'h': e['h'], 'lbl': exit_id, 'btn': 'Seguir el camino'})

json.dump(doc, open(f'maps/{name}.carto.json', 'w', encoding='utf-8'), ensure_ascii=False)
json.dump(lay, open(f'maps/{name}.layout.json', 'w', encoding='utf-8'), indent=1)
print(name, 'branch', branch, 'now ends at', br[-1], 'opened', opened, 'squares,', 'removed', removed, 'objects', 'exit', exit_id)

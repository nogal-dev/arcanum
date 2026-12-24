"""The trial house (docs/pisos.md): a house whose floors are one over the other in the same map, with stairs you walk up. A stand-in
to feel how it plays before asking the Cartographer for its real pieces.

Usage: python3 tools/carto/storeys.py <cartografo.html>   → godot/assets/storeys/*.webp, godot/zones/floors.json

Squares are 48 units. The house: a room with a bedroom over it (MAIN), and a kitchen (WING) whose flat roof is the terrace the
bedroom opens onto. A wooden stair inside, a stone one from the yard to the terrace.
"""
import json, os, random, subprocess, sys
from PIL import Image, ImageDraw, ImageFilter
T, PX, W, H = 48, 64, 30, 22
MAIN, WING = (10, 6, 6, 7), (16, 8, 5, 5)                     # x, y, w, h
STAIR = dict(x=10, y=8, w=1, h=4, up=(0, -1))                 # inside, up to the north
STEPS = dict(x=21, y=9, w=4, h=1, up=(-1, 0))                 # outside, up to the west
DOOR, INNER, HIGH = (12, 13), (16, 11), (16, 10)              # the street door (south side), the gap to the kitchen, the bedroom's door
OUT = 'godot/assets/storeys/'; DIR = 'test/storeys/'
os.makedirs(OUT, exist_ok=True); os.makedirs(DIR, exist_ok=True)

n = [0]
def ob(t, x, y, r=0, **k):
    n[0] += 1; return dict(id=f'st{n[0]:03d}', k='p', t=t, x=x, y=y, r=r, **k)
def doc(name, t, wh, wv, objs, floor0='Ground'):
    flat = lambda q: ''.join(''.join(row) for row in q); zero = '0' * (W * H)
    return dict(app='cartografo-de-mazmorras', version=1, name=name, w=W, h=H, terrain=flat(t), lk={}, wh=flat(wh), wv=flat(wv), el=zero, ck=zero, fog='', objects=objs, order=1,
                combat={'on': False, 'round': 1, 'turn': None}, light={'dark': False, 'auto': True}, floor0=floor0, grid=False, amb={}, blend=1, createdAt=0, updatedAt=0)
grid = lambda f: ([[f] * W for _ in range(H)], [['.'] * W for _ in range(H + 1)], [['.'] * (W + 1) for _ in range(H)])
def room(q, box, floor, wall, win=()):
    t, wh, wv = q; x, y, w, h = box
    for b in range(y, y + h):
        for a in range(x, x + w): t[b][a] = floor
        wv[b][x] = 'W' if ('w', b) in win else wall; wv[b][x + w] = 'W' if ('e', b) in win else wall
    for a in range(x, x + w): wh[y][a] = 'W' if ('n', a) in win else wall; wh[y + h][a] = 'W' if ('s', a) in win else wall

# ---- the street, the yard, the neighbours, and the ground floor
base = grid('e'); t, wh, wv = base
for y in range(15, 19):
    for x in range(W): t[y][x] = 'd'
for y in range(13, 15):
    for x in range(8, 27): t[y][x] = 'q'
for y in range(7, 13):
    for x in range(21, 27): t[y][x] = 'q'
room(base, MAIN, 'b', 'z', {('w', 7), ('s', 14), ('n', 13)}); room(base, WING, 'a', 'z', {('s', 18), ('n', 18)})
wh[DOOR[1]][DOOR[0]] = '.'; wv[INNER[1]][INNER[0]] = '.'
for box, m in (((2, 5, 5, 8), 'p'), ((2, 0, 7, 3), 'z'), ((24, 0, 6, 5), 'z'), ((3, 20, 8, 2), 'z'), ((15, 20, 9, 2), 'p')): room(base, box, 'a', m)
S = STAIR
ground = [ob('stairsWoodRail', S['x'], S['y'], w=1, h=4, sides='both', rail='both'),
          ob('stairsStone', 21, 9, r=3, w=1, h=4),
          ob('fireplace', 13, 6, w=2), ob('tround', 13.4, 9), ob('chair', 12.4, 9, r=1), ob('chair', 14.4, 9, r=3), ob('shelf', 11, 6, w=2), ob('coatRack', 15, 12), ob('chest', 15, 6),
          ob('barrel', 20, 8), ob('sacks', 19, 8), ob('innCounter', 17, 8, w=2), ob('crate', 20, 12), ob('desk', 17, 12, r=2, w=2), ob('jug', 17.2, 12),
          ob('tree', 26, 10), ob('tree', 8, 3), ob('barrel', 22, 12), ob('crate', 23, 12), ob('bush', 8, 11), ob('bush', 27, 7), ob('fireLampPost', 9, 14), ob('fireLampPost', 21, 14)]
roofs = [ob('roofGable', 2, 5, w=5, h=8, rmat='slate'), ob('roofGable', 2, 0, w=7, h=3, rmat='tile'), ob('roofGable', 24, 0, w=6, h=5, rmat='shingle'),
         ob('roofGable', 3, 20, w=8, h=2, rmat='tile'), ob('roofGable', 15, 20, w=9, h=2, rmat='slate')]
BASE = doc('floors', t, wh, wv, ground + roofs)

# ---- the bedroom over the room: the same walls, a hole where the stair comes up
up = grid('.'); room(up, MAIN, 'b', 'z', {('w', 7), ('s', 12), ('s', 14), ('n', 12), ('n', 14)}); up[2][HIGH[1]][HIGH[0]] = '.'
for b in range(S['y'], S['y'] + S['h']): up[0][b][S['x']] = '.'
UP = doc('floors-up', *up, [ob('bedDouble', 13, 6), ob('desk', 15, 6, r=1), ob('shelf', 11, 12, r=2, w=2), ob('chest', 14, 12, r=2), ob('chair', 13, 9, r=2), ob('candles', 15, 7.2), ob('coatRack', 15, 12)])

# ---- roofs that come off: the main one, and the terrace, which is the kitchen's
MAINROOF = doc('floors-roof', *grid('.'), [ob('roofGable', MAIN[0], MAIN[1], w=MAIN[2], h=MAIN[3], rmat='tile', chim='yes', chx=3.6, chy=1.2)])
TER = dict(ob('roofPoly', WING[0], WING[1], w=WING[2], h=WING[3], rr=[[0, 0, WING[2], WING[3]]], rw=WING[2], rh=WING[3], rkind='flat', rtop='slab', rpot='yes', rtab='yes'), id='ter20')
TERRACE = doc('floors-terrace', *grid('.'), MAINROOF['objects'] + [TER])

json.dump(dict(px=PX, jobs=[['base', BASE, {}], ['up', UP, {'bg': 'none'}], ['roof', MAINROOF, {'layer': 'roof', 'bg': 'none'}], ['terrace', TERRACE, {'layer': 'roof', 'bg': 'none'}]], solids=dict(base=BASE, up=UP), roof=TER), open(DIR + 'job.json', 'w'))
if len(sys.argv) > 1: subprocess.run(['node', 'tools/carto/storeys.cjs', sys.argv[1], DIR], check=True, timeout=170)

# ---- the pictures, each piece cut out
pic = lambda name: Image.open(f'{DIR}{name}.png').convert('RGBA')
P = lambda *v: tuple(round(q * PX) for q in v)
def cut(im, box, m):
    x, y, w, h = box; return im.crop(P(x - m, y - m, x + w + m, y + h + m))
save = lambda im, name: im.save(f'{OUT}{name}.webp', 'WEBP', quality=90, method=4)
save(pic('base').convert('RGB'), 'base'); save(cut(pic('roof'), MAIN, 1), 'roof')
# the bedroom: what the Cartographer shades outside its walls is not wanted; the hole gets its depth and a rail
u = pic('up'); hole = (S['x'] + .12, S['y'], S['x'] + 1, S['y'] + S['h'])
u.paste((0, 0, 0, 0), P(hole[0], hole[1] - .02, hole[2], hole[3]))
c, r = HIGH; u.paste(u.crop(P(c - .5, r + .08, c - .2, r + .92)), P(c - .16, r + .08))       # (the bedroom's floor goes on under its door)
deep = Image.new('RGBA', u.size, (0, 0, 0, 0)); d = ImageDraw.Draw(deep)
for i in range(64):
    a, b = hole[1] + S['h'] * i / 64, hole[1] + S['h'] * (i + 1) / 64; d.rectangle(P(hole[0], a, hole[2] - .02, b), fill=(8, 5, 14, int(150 * (i / 63) ** 1.2)))
deep.alpha_composite(u); u = deep; d = ImageDraw.Draw(u)
def rail(x1, y1, x2, y2):
    across = y1 == y2; g = .075
    d.rectangle(P(x1 - (0 if across else g), y1 - (g if across else 0), x2 + (0 if across else g), y2 + (g if across else 0)), fill=(36, 23, 15, 255))
    d.rectangle(P(x1 - (0 if across else g - .03), y1 - (g - .03 if across else 0), x2 + (0 if across else g - .03), y2 + (g - .03 if across else 0)), fill=(139, 92, 52, 255))
    n = max(1, round(abs(x2 - x1) + abs(y2 - y1)))
    for i in range(n + 1):
        x, y = x1 + (x2 - x1) * i / n, y1 + (y2 - y1) * i / n; d.rectangle(P(x - .1, y - .1, x + .1, y + .1), fill=(36, 23, 15, 255)); d.rectangle(P(x - .065, y - .065, x + .065, y + .065), fill=(171, 120, 70, 255))
rail(S['x'] + 1.03, S['y'] + .1, S['x'] + 1.03, S['y'] + S['h']); rail(S['x'] + .16, S['y'] + S['h'], S['x'] + 1.03, S['y'] + S['h'])
save(cut(u, MAIN, .14), 'up')
# the terrace: its parapet opens where the bedroom's door and the steps come
t = pic('terrace')
def gap(x0, x1, y0, y1, frm): t.paste(t.crop(P(frm, y0, frm + x1 - x0, y1)).transpose(Image.FLIP_LEFT_RIGHT), P(x0, y0))
gap(16, 16.3, HIGH[1] + .08, HIGH[1] + .92, 16.32); gap(20.72, 21.02, STEPS['y'] + .1, STEPS['y'] + .9, 20.4)
save(cut(t, (WING[0] + .14, WING[1], WING[2] - .14, WING[3]), .14), 'terrace')

# ---- what is solid: on the ground, in the zone as ever; up there, by its storey
U = lambda v: round(v * T, 1)
def blocks(sol, bars, floor_only=None):
    rects, circles = [], []
    for x1, y1, x2, y2, k in sol['edges']: rects.append([U(x1 - .12), U(y1 - .12), U(x2 - x1 + .24), U(y2 - y1 + .24), 1 if k == 'low' else 0])
    for o in sol['objects']:
        k = 0 if o['kind'] == 'tall' else 1
        if o.get('shape') == 'circle': circles.append([U(o['cx']), U(o['cy']), U(o['r']), k])
        elif 'w' in o: rects.append([U(o['x']), U(o['y']), U(o['w']), U(o['h']), k])
    return rects + [[U(v) for v in q] + [1] for q in bars], circles
sol = {k: json.load(open(f'{DIR}solids-{k}.json')) for k in ('base', 'up', 'roof')}
b = .1
rects, circles = blocks(sol['base'], [(S['x'] + 1 - b / 2, S['y'], b, S['h']), (S['x'], S['y'] - b / 2, 1, b), (21, 9 - b / 2, 4, b), (21, 10 - b / 2, 4, b)])
r1, c1 = blocks(sol['up'], [(S['x'] + 1 - b / 2, S['y'], b, S['h']), (S['x'], S['y'] + S['h'] - b / 2, 1, b)])
for o in sol['roof']['solids']:
    if o['what'] != 'parapet': r1 += [[U(o['x']), U(o['y']), U(o['w']), U(o['h']), 1]] if 'w' in o else []; c1 += [[U(o['cx']), U(o['cy']), U(o['r']), 1]] if o.get('shape') == 'circle' else []
x, y, w, h = WING
r1 += [[U(v) for v in q] + [1] for q in ((x, y, w, .22), (x, y + h - .22, w, .22), (x + w - .22, y, .22, STEPS['y'] - y + .06), (x + w - .22, STEPS['y'] + .94, .22, y + h - STEPS['y'] - .94))]
box = lambda q, m=0: [U(q[0] - m), U(q[1] - m), U(q[2] + 2 * m), U(q[3] + 2 * m)]
stair = lambda s, a, b: dict(x=U(s['x']), y=U(s['y']), w=U(s['w']), h=U(s['h']), up=s['up'], lo=a, hi=b)
door = lambda c, side, lv: dict(x=U(c[0] + .5) if side in 'ns' else U(c[0]), y=U(c[1]) if side in 'ns' else U(c[1] + .5), rot={'s': 0, 'w': 90, 'n': 180, 'e': -90}[side], lv=lv)
house = dict(id='floors', roof='res://' + OUT[6:] + 'roof.webp', x=U(MAIN[0]), y=U(MAIN[1]), w=U(MAIN[2]), h=U(MAIN[3]), margin=T, wings=[box(MAIN)],
             doors=[door(DOOR, 's', 0), door(HIGH, 'e', 1)],
             under=[box(MAIN), box(WING)],              # its ground floor, all of it
             floors=[dict(lv=1, img='res://' + OUT[6:] + 'terrace.webp', box=box((WING[0] + .14, WING[1], WING[2] - .14, WING[3]), .14), area=[box(WING)], holes=[], open=True),
                     dict(lv=1, img='res://' + OUT[6:] + 'up.webp', box=box(MAIN, .14), area=[box(MAIN)], holes=[box((S['x'], S['y'], 1, S['h']))], open=False)],
             stairs=[stair(S, 0, 1), stair(STEPS, 0, 1)], solids={'1': dict(rects=r1, circles=c1)})
json.dump(dict(name='floors', img='res://' + OUT[6:] + 'base.webp', w=W * T, h=H * T, rects=rects, circles=circles, places=[], roadEnds=[], exits=[], layout=None, houses=[house]), open('godot/zones/floors.json', 'w'))
print(len(rects), 'rects', len(circles), 'circles;', len(r1), 'and', len(c1), 'upstairs')

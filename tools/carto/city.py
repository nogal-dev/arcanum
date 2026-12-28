"""The capital: a hill in round terraces, each quarter a sixth of the ring (docs/capital.md, docs/capital-acabado.md). One plan for the
whole of it, from which each quarter's zone is a window, so two that share an avenue show the same houses. Every house looks at its
street (owner, 24 December). What it is built with is in town.py; what the houses you can enter hold, in rooms.json.

Usage: python tools/carto/city.py plan                                  → test/city/plan-<zone>.png, a quick look at the plan
       python tools/carto/city.py <cartografo.html> [zone...]           → godot/assets/maps/<zone>.webp, assets/capital/*-roof-*.webp, zones/<zone>.json
       python tools/carto/city.py data [zone...]                        → only the zones' data, with the pictures there are

Angles are degrees up from due west: the west gate at 0, the avenues at 29, -29 and -90, the workshops' canal at -60.
"""
import re, sys, time
from town import *
import homes, town, upper
HILL, GATE = 128, 131.5                                        # inside the city wall; and outside it
L = [98, 60, 36]                                               # where each terrace begins; the last is the Crown's wall
ZONES = {'capgate': dict(o=(148, 67), w=116, h=134, prefix='gate'), 'workshops': dict(o=(118, -11), w=128, h=128, prefix='work')}

# ---- streets. The ring ones: radius, width; the ways up and the avenues: angle, half their width to the houses on each side
RINGS = [(117, 4.4), (88, 4), (69, 3.4), (53, 3.4)]
RAYS = {'avN': (29, 6, 6), 'avS': (-29, 3.3, 5.3), 'av90': (-90, 3.4, 3.4), 'can': (-60, 5.8, 5.8),
        'main': (-4, 3.6, 3.6), 'gate': (0, 3.6, 3.6), 'N1': (17.5, 1.35, 1.35), 'S1': (-20.4, 1.35, 1.35), 'main2': (1.8, 2.6, 2.6), 'S2': (-12.5, 1.35, 1.35),
        'W1': (-33.3, 1.35, 1.35), 'W2': (-44.9, 1.3, 1.3), 'E1': (-69.4, 1.3, 1.3), 'E2': (-75.2, 1.3, 1.3), 'E2b': (-71.9, 1.3, 1.3), 'E3': (-81, 1.3, 1.3),
        'F1': (45, 1.35, 1.35), 'F2': (50, 1.35, 1.35), 'dock': (-60, 7.3, 7.3)}
WIDE, HIGH_W, LOW_R, HIGH_R, CAN = 5.2, 3.8, 111.5, 79.5, -60   # the canals: down the hill, and along the terrace
DOCK, DOCK_R, QUAY = at(LOW_R, CAN), 6.8, 3.6                  # the round basin (owner, 23 December)
FALLS = [at(r, CAN) for r in L]
# the ways up: ray, aside, terrace, how wide, how long
STAIRS = [('main', 0, 0, 5, 5), ('N1', 0, 0, 1.8, 3), ('S1', 0, 0, 1.8, 3), ('avN', -4.1, 0, 1.8, 3), ('avN', 4.1, 0, 1.8, 3), ('avS', 0, 0, 4, 4), ('W1', 0, 0, 1.8, 3), (-49.5, 0, 0, 1.8, 3), ('can', -4.1, 0, 2, 3),
          ('E1', 0, 0, 1.8, 3), ('E2', 0, 0, 1.8, 3), ('av90', 0, 0, 5, 4), ('F1', 0, 0, 1.8, 3),
          ('main2', 0, 1, 3.4, 4), ('S2', 0, 1, 1.8, 3), ('avN', -4.1, 1, 1.8, 3), ('avN', 4.1, 1, 1.8, 3), ('avS', 0, 1, 4, 4), ('W2', 0, 1, 1.8, 3), ('can', 4.1, 1, 2, 3), ('E3', 0, 1, 1.8, 3), ('av90', 0, 1, 5, 4), ('F2', 0, 1, 1.8, 3)]
def way(s):
    """Where a stair starts and ends: its foot, and its head on the terrace's edge."""
    a = RAYS[s[0]][0] if isinstance(s[0], str) else s[0]; r = math.sqrt(L[s[2]] ** 2 - s[1] ** 2); return at(r + s[4], a, s[1]), at(r, a, s[1])

# ---- houses, row by row
RED, WORN, BRICK, CLAY, BROWN, EARTH = None, '#96705e', '#a5503a', '#ab6248', '#7a5a3e', '#8a6848'
tile = lambda c=None, **k: dict(rmat='tile', **({'col': c} if c else {}), **k)
LOOKS = {  # each quarter's roofs: most in its colour, some worn or of shingle (less money), some slate or with dormers (more)
    'west': [tile(RED)] * 3 + [tile(BRICK)] * 3 + [tile(CLAY)] * 3 + [tile(RED, rdorm='yes'), tile(BRICK, rskl='yes'), tile(CLAY, rdorm='yes')] + [tile(WORN)] * 2 + [dict(rmat='shingle'), dict(rmat='slate', rdorm='yes'), dict(rmat='slate')],
    'works': [dict(rmat='shingle')] * 4 + [tile(BROWN)] * 3 + [tile(EARTH)] * 3 + [dict(rmat='slate')] * 3 + [dict(rmat='shingle', rskl='yes'), dict(rmat='slate', rdorm='yes'), tile(WORN)],
    'north': [tile('#4d7f6a')] * 3 + [tile('#5b8c74')] * 2 + [tile(EARTH)] * 3 + [tile(CLAY)] * 3 + [dict(rmat='shingle')] * 2 + [tile('#4d7f6a', rdorm='yes')]}
def lim(q, side, r):
    """The angle where a street leaves room for houses, r from the middle: side 1, those at greater angles than it."""
    if not isinstance(q, str): return q
    a, up, down = RAYS[q]; return a + side * math.degrees(math.asin((up if side > 0 else down) / r))
OUT117, IN117, LANE, OUT88, IN88, OUT69, IN69, OUT53, IN53, LANE2 = (119.8, True, 6), (114.2, False, 6), (105, False, 5), (90.6, True, 5), (85.4, False, 6), (71.3, True, 5), (66.7, False, 5), (55.3, True, 4), (50.7, False, 5), (43.4, False, 5)
BEHIND = {OUT117: 127.7, LANE: 99.1, OUT88: 96.8, IN88: 77.85, OUT69: 77.85, IN69: 61.1, LANE2: 37.3}      # how far back the ground of each row goes
FOOT = {99.1: 98.5, 96.8: 97.6, 61.1: 60.5}                      # and the terrace's wall behind it, where the walls at its two ends arrive
ROWS = []
def row(name, band, hi, lo, items, look, dp=None, front=None, yard=0, **k):
    """A row of houses, and the ground behind them (yard: how far it goes, or None)."""
    f, out, d = band; d = dp or d; f = front or f; near = f - WALL if out else f - d - WALL
    r = seg(name, f, out, d, lim(hi, -1, near), lim(lo, 1, near), items, dict(q=look, **k)); ROWS.append((r, BEHIND.get(band) if yard == 0 else yard)); return r
def plan():
    """Every house on the hill, from the two avenues' corners to the gardens."""
    w, k, n = 'west', 'works', 'north'
    row('w1', OUT117, 'avN', 'gate', [None, 'barracks'], w); row('w2', OUT117, 'gate', 'avS', [None], w)
    row('w3', IN117, 'avN', 'N1', [None], w); row('w4', IN117, 'N1', 10.62, [5, 6], w)
    x, y = at(107.4, 7.4); stand(x, y, 7.4, 12, 11, 's', name='inn', street='yard', wedge=None, look=dict(q=w), **{a: v for a, v in room('inn').items() if a not in 'wh'})
    # the adventurers' guild (docs/aventureros.md), at the foot of the gate's stairs: the first big house you see, with the inn behind it
    stand(-106.7, -1.0, -3.6, 14, 9, 's', name='guild', street='main', wedge=None, doors=door('s', 14, 9), look=dict(q=w), kind='guild', wall='p')
    row('w7', IN117, -15.5, 'S1', [None], w); row('w8', IN117, 'S1', 'avS', ['baths'], w, yard=99.1)
    x, y = at(99.7, 13.9); stand(x, y, 13.9, 7, 6, 'w', name='cross', street='lane', wedge=None, look=dict(q=w), **{a: v for a, v in room('cross').items() if a not in 'wh'})
    row('w9', LANE, 'avN', 'N1', [None], w); row('w10', LANE, -16.1, 'S1', [None], w); row('w11', LANE, 'main', -15.7, [8, 'stable'], w, dp=4, front=103.2)
    row('w12', OUT88, 'avN', 'N1', [None], w); row('w13', OUT88, 11.85, 'main', ['cloth', 'home', None], w); row('w14', OUT88, 'main', 'S1', ['home1', 'shop', 'home2'], w); row('w15', OUT88, 'S1', 'avS', [None], w)
    col('w16', 14.7, 0, 1, 71.3, 6, ['bell', 'pass'], dict(q=w)); col('w17', -20, 0, -1, 71.3, 6, ['hall'], dict(q=w))
    row('w18', IN69, 'avN', 'main2', ['books', 7, 'baker'], w); row('w19', IN69, 'main2', 'S2', [5, 'herbs'], w); row('w20', IN69, 'S2', 'avS', [5, 'smith'], w)
    row('w21', OUT53, 'avN', 'main2', [None], w); row('w22', OUT53, 'S2', 'avS', [None], w)
    row('w23', IN53, 'avN', 'main2', [None], w); row('w24', IN53, 'main2', 'avS', [None], w); row('w25', LANE2, 'avN', 'main2', [None], w); row('w26', LANE2, 'main2', 'avS', [None], w)
    # the workshops, west of their canal
    row('k1', OUT117, 'avS', 'dock', [None, 'cutler', None], k, split=.25); row('k2', OUT117, -56.7, -63.3, [None], k, dp=4, front=122.7); row('k3', OUT117, 'dock', 'av90', [None, 'whome1', None], k)
    f = row('k4', IN117, 'W1', -45.1, [13, 'potter'], k, dp=9, yard=99.1)
    f[0].update(kind='foundry', wall='p')
    row('k5', OUT88, 'W1', -42.8, ['whome', 6], k)
    f = row('k6', IN88, 'avS', 'W2', ['keymid', 10], k, dp=8); f[1].update(kind='glass', wall='p')      # (it goes on to the next street: homes.big)
    row('k7', IN88, 'W2', 'can', ['rueda'], k, front=82, dp=8, yard=71.4)
    row('k9', IN69, 'avS', 'W2', [None], k); row('k10', IN69, 'W2', 'can', ['tools'], k); row('k11', OUT53, 'avS', 'W2', [None], k); row('k12', OUT53, 'W2', 'can', [None], k)
    row('k13', IN53, 'avS', 'can', [None], k); row('k14', LANE2, 'avS', 'can', [None], k)
    # and east of it
    row('k15', LANE, -65, 'E1', [None], k); row('k16', LANE, 'E1', 'E2', ['keylow'], k, dp=4); row('k17', LANE, 'E2', 'av90', ['wire'], k, dp=4)
    row('k18', OUT88, 'can', 'E1', [None], k); row('k19', OUT88, 'E1', 'E2', ['joiner'], k)
    f = row('k20', OUT88, 'E2', 'av90', ['canteen', 10], k); f[1].update(kind='proof', wall='p')
    row('k21', IN88, 'can', 'E2b', [4, ('gap', 1.3), 4], k, dp=3, yard=None); row('k22', IN88, 'E2b', 'E3', [5, ('gap', 4)], k, dp=3, yard=None); row('k23', IN88, 'E3', 'av90', [5], k, dp=3, yard=None)
    row('k24', OUT69, 'can', 'E2b', ['weaver'], k, yard=77); row('k25', OUT69, 'E2b', 'E3', ['dyers'], k, dp=4, yard=77); row('k26', OUT69, 'E3', 'av90', ['tanner'], k, yard=77)
    x, y = at(63.4, CAN, -6.05); stand(x, y, 30, 6, 6, 's', name='mill', street='mill', wedge=None, look=dict(q=k), **{a: v for a, v in room('mill').items() if a not in 'wh'})
    row('k27', IN69, -69.1, 'E3', [None], k); row('k28', IN69, 'E3', 'av90', [4], k); row('k29', OUT53, 'can', 'E3', [None], k)
    row('k30', IN53, 'can', 'av90', ['keytop', None], k); row('k31', LANE2, 'can', 'av90', ['whome2'], k, dp=6, yard=None)
    # the quarter north of the avenue, as far as it shows from here
    for i, band in enumerate((OUT117, IN117, LANE, OUT88, IN88, OUT69, IN69, OUT53, IN53, LANE2)):
        cut = 'F1' if i < 6 else 'F2'
        if band is OUT117 or band is IN53 or band is LANE2: row(f'n{i}', band, 70, 'avN', [None], n)
        else: row(f'n{i}a', band, cut, 'avN', [None], n); row(f'n{i}b', band, 70, cut, [None], n)
    for h in HOUSES:                                           # what each is made of
        r = random.Random('look' + h['name']); q = ROOMS.get(h['room'])
        if q: h['roof'], h['id'], h['wall'] = q['roof'], q['id'], q['wall']; continue
        h['id'] = None; h['wall'] = h.get('wall') or r.choice('mzzmzp'); h['roof'] = dict(r.choice(LOOKS[h['look']['q']]))
        if h['roof'].get('col') and h['wall'] == 'm' and r.random() < .5: h['wall'] = 'z'
    for h in HOUSES:
        if h['room']: homes.dress(h)
        elif h.get('kind'): homes.big(h)
        elif 'radial' not in h: homes.make(h, 0, [])           # (the ones along a straight street)
    for r_, _ in ROWS:
        for i, h in enumerate(r_):
            e = homes.low_end(h); h['ends'] = ([AWAY[e]] if i == 0 else []) + ([e] if i == len(r_) - 1 else [])
            if not h['room'] and not h.get('kind'): homes.make(h, wealth(h), h['ends'])

# ---- the plan at a glance
def glance(z, px=10):
    from PIL import Image, ImageDraw, ImageFont
    q = ZONES[z]; ox, oy = q['o']; im = Image.new('RGB', (q['w'] * px, q['h'] * px), '#5a7d3c'); d = ImageDraw.Draw(im); P = lambda p: ((p[0] + ox) * px, (p[1] + oy) * px); f = ImageFont.truetype('arial.ttf', 11)
    def band(pts, w, c): d.line([P(p) for p in pts], fill=c, width=round(w * px), joint='curve')
    for p, c in FLOORS: d.polygon([P(v) for v in p], fill={'n': '#cbb98f', 'q': '#8b8276', 'a': '#a8a29a', 'd': '#8a6b48', 'e': '#6a9348'}[c])
    for w, pts in KERB: band(pts, w, '#9a948a')
    for w, pts in COBBLE: band(pts, w, '#75716c')
    for w, pts in ((WIDE, ray(CAN, 36, 108)), (HIGH_W, arc(HIGH_R, CAN, -101)), (WIDE, arc(LOW_R, CAN, -101))): band(pts, w, '#2f6fae')
    d.ellipse([*P((DOCK[0] - DOCK_R, DOCK[1] - DOCK_R)), *P((DOCK[0] + DOCK_R, DOCK[1] + DOCK_R))], fill='#2f6fae')
    for r in L: band(arc(r, 75, -105, 1), .5, '#2d2a26')
    band(arc(129.5, 75, -105, 1), 3, '#8f877a')
    for s in STAIRS: band(way(s), s[3], '#e6e0d2')
    for h in HOUSES:
        for v in wings(h): d.polygon([P(p) for p in box(h, v)], fill='#c98a5a' if h['room'] else '#6b7a8c' if h.get('kind') else '#a05a44', outline='#201a16')
        for i in range(len(h['doors'])): x, y = P(before(h, i, 0)); d.ellipse([x - 3, y - 3, x + 3, y + 3], fill='#fff')
        x, y = P((h['x'], h['y'])); d.text((x, y), h['room'] or h.get('kind') or h['name'], font=f, fill='#fff', anchor='mm')
    im.save(f'test/city/plan-{z}.png')

# streets as strokes: the kerbs under all of them first, so they open onto each other
KERB, COBBLE, FLOORS = [], [], []
def street(w, pts, kerb=1.5):
    if kerb: KERB.append((w + kerb, pts))
    COBBLE.append((w, pts))
def square(r, a0, a1, w):
    """The end of a lane that stops, squared off (a stroke's own end is round): thin strokes side by side."""
    for i in range(round(w / .2) - 1): COBBLE.append((.4, arc(r - w / 2 + .2 + i * (w - .4) / (round(w / .2) - 2), a0, a1)))
ALL = (76, -106)
for r_, w_ in RINGS: street(w_, arc(r_, *ALL))
street(2.2, arc(106.3, 76, 17.5), 0); street(2.2, arc(106.3, -16.3, -20.4), 0); square(106.3, -16.3, -15.7, 2.2); street(2.4, arc(106.8, -65, -106), 0); street(.8, arc(107.95, -64.8, -88.4), 0); street(1.6, arc(44.4, 76, -52), 0); square(44.4, -52, -53.1, 1.6); street(1.6, arc(44.4, -67.5, -106), 0); square(44.4, -67.5, -66.4, 1.6)
for a_, r0_, r1_, w_ in ((-4, 88, 117, 6), (0, 119, 128.6, 6), (1.8, 37, 69, 4), (-29, 37, 125.6, 4.8), (-90, 37, 125.4, 5.6)): street(w_, ray(a_, r0_, r1_), 1.2)
for d_ in (4.1, -4.1): street(2.4, ray(29, 37, 126, d_), 1)
for q_, r0_, r1_ in (('N1', 88, 117), ('S1', 88, 117), ('S2', 53, 69), ('W1', 88, 117), ('W2', 53, 88), ('E1', 88, 107), ('E2', 88, 107), ('E2b', 69, 88), ('E3', 53, 88), ('F1', 69, 117), ('F2', 44, 69)): street(2.5, ray(RAYS[q_][0], r0_, r1_), 0)
FLOORS += [(sector(70, 87, 14.7, -20), 'n'), (sector(103.2, 115, -4, -15.6), 'q'), (sector(54.5, 60, 0, -11.2), 'a'), (sector(90, 98, 11.9, 16.6), 'a'), (sector(90, 98, -42.8, -57), 'n'), (sector(82, 86, -44, -57), 'n'), (sector(98, 115, -45.1, -56), 'q')]


# ---- what crosses the canals: from, to, how wide
BRIDGES = [(at(r, CAN, -4.1), at(r, CAN, 4.1), w) for r, w in ((88, 4), (69, 3.4), (53, 3.4))] + [(at(104.4, CAN, -3.8), at(104.4, CAN, 3.8), 1.8), (at(LOW_R - 3.8, -64.6), at(LOW_R + 3.8, -64.6), 1.8)]
BRIDGES += [(at(HIGH_R - 3, a), at(HIGH_R + 3, a), w) for a, w in ((-71.9, 2.4), (-81, 2.4), (-90, 5.6))] + [(at(LOW_R - 3.7, a), at(LOW_R + 3.7, a), w) for a, w in ((-75.2, 2.4), (-90, 5.6))]
by_dock = lambda f, r: (DOCK[0] - r * math.cos(rad(60 + f)), DOCK[1] + r * math.sin(rad(60 + f)))      # round the basin: f 0 is away from the hill, 90 down the low canal, 180 the canal that comes
BENCHES = [(by_dock(f, 9.45), f) for f in (-32, -12, 18, -100, -128, -154)]
CRANE = by_dock(132, 7.9)
FIRE = [(37.5, 51), (55, 67), (71, 85.7), (90.3, 114.5), (119.6, 128)]      # the fire wall: along the avenue, open where a street goes through

# ---- what stands outdoors. LAYER: what the Cartographer draws where it is (trees, lamps, walls); PIECES: drawn straight and turned
SIZE = {'veggiePatch': (3, 2), 'clothesline': (3, 1), 'pergola': (3, 2), 'gardenBench': (2, 1), 'barricade': (2, 1), 'trCoachTeam': (2, 5), 'trHorseCart': (2, 5), 'trFarmCart': (2, 3), 'trBarrelWagon': (2, 3), 'trDwWagon': (2, 3), 'greatAnvil': (3, 3),
        'dwOreStall': (3, 2), 'trough': (2, 1), 'tableBenches': (2, 2), 'questBoardTop': (3, 1), 'fountain': (2, 2), 'washtub': (1, 2), 'plankStack': (2, 1), 'chickenCoop': (2, 1), 'hayFeeder': (2, 1), 'marketCounter': (3, 1), 'marketRoof': (3, 2), 'tree': (2, 2), 'treeA': (2, 2), 'pine': (2, 2), 'mineWheel': (2, 2)}
CAST = {'trCoachTeam': .7, 'trHorseCart': .7, 'trFarmCart': .6, 'trBarrelWagon': .7, 'trDwWagon': .6, 'pergola': .7, 'stall': .9, 'statue': .9, 'greatAnvil': .4, 'dwOreStall': .4, 'questBoardTop': .7, 'fountain': .25, 'well': .5}      # how far each one's shadow falls; the rest, a little
LAYER, PIECES, LAMPS, TAKEN = [], [], [], []
def lay(t, x, y, turn=0, r=0, **k):
    """A thing with its middle at x, y, turned. r: a quarter turn the Cartographer gives it itself, with its light right."""
    PIECES.append(dict(t=t, x=x, y=y, turn=turn, r=r, k=k)); w, h = SIZE.get(t, (1, 1)); w, h = k.get('w', w), k.get('h', h); TAKEN.append((x, y, max(w, h) / 2))
def grow(t, x, y, big=1, **k):
    w, h = SIZE.get(t, (1, 1)); w, h = w * big, h * big; k = dict(k, w=w, h=h) if big != 1 else k; LAYER.append(ob(t, x - w / 2, y - h / 2, **k)); TAKEN.append((x, y, w / 2 - .1))
def lamp(x, y, off=0): LAYER.append(ob('fireLampPost', x - .5, y - .5, 1, **({'off': 1} if off else {}))); LAMPS.append((x, y, off)); TAKEN.append((x, y, .5))
def clear(x, y, r, houses=.3):
    """Is there room for something this wide (its half) here: off the houses and what is already there?"""
    if any(math.hypot(x - a, y - b) < r + q for a, b, q in TAKEN): return False
    return all(math.hypot(x - h['x'], y - h['y']) > 14 or max((max(abs(u - h['w'] / 2) - h['w'] / 2, abs(v - h['h'] / 2) - h['h'] / 2) for u, v in [back(h, x, y)])) > r + houses for h in HOUSES)
def off_street(x, y, r): return all(min(far((x, y), a, b) for a, b in zip(p, p[1:])) > w / 2 + .3 + r for w, p in COBBLE if len(p) > 1)
WALLS_, YARDS, COURTS = [], [], {}                             # garden walls (from, to, how thick); the ground behind each house: shape, floor; the courts neighbours share, by zone
PITS = []                                                      # bare earth round a tree that grows through paving
def fence(p, q, w=.34): WALLS_.append((p, q, w))
wealth = lambda h: 1 if h['radial'][0] < 75 else .4 if h['radial'][0] < 100 else 0      # the higher up, the more money
LAMPS_AT = lambda: [(x, y) for x, y, _ in LAMPS]
def keep_clear():
    """Where somebody or something of the game's stands, so nothing is put there: people, talkers, papers, lamps to come."""
    out = []; read = lambda f: open(f'godot/data/{f}.gd', encoding='utf8').read(); w = read('world_data'); r = read('rumour_data'); hu = read('hush_data')
    def sets(s, n): v = [float(q) for q in re.findall(r'-?\d*\.?\d+', s)]; return zip(*[iter(v)] * n)
    for z, q in ZONES.items():
        l = next(l for l in w.split('\n') if l.startswith(f'\t"{z}": ')); d = json.JSONDecoder().raw_decode(l[l.index('{'):])[0]; put = lambda x, y: out.append((x - q['o'][0], y - q['o'][1]))
        for n in d['npcs']: put(n['x'] / T, n['y'] / T)
        for e in d['exits']:
            if e.get('ask'): put((e['x'] + e['w'] / 2) / T, (e['y'] + e['h'] / 2) / T)
        for x, y, a in sets(re.search(rf'const SPOTS := .*?"{z}": (\[\[.*?\]\])', r, re.S)[1], 3):
            for k in (-.65, 0, .65): put(x + math.cos(a) * k, y + math.sin(a) * k)
        for m in re.findall(rf'"zone": "{z}", "at": \[([\d.]+), ([\d.]+)\]', r): put(*map(float, m))
        if z == 'capgate': [put(x, y) for x, y in sets(re.search(r'const NEW_LAMPS := (\[\[.*?\]\])', hu)[1], 2)]
    return out
PEOPLE = []
used = lambda x, y, r=.75: any(math.hypot(x - a, y - b) < r for a, b in PEOPLE)
def outdoors():
    """The market, the squares, the quays, the lamps and the trees."""
    # the market: two rows of stalls along the band, facing the walk between them
    lay('fountain', *at(79, 0), w=4, h=4); cols, i = ['red', 'blue', 'green', 'ochre', 'purple'], 0
    for r, f in ((74.6, 1), (83.4, 3)):
        for a in range(-18, 14, 4):
            if abs(a) < 3 or (r > 80 and a == 2): continue
            lay('stall', *at(r, a), a, f, col=cols[i % 5]); i += 1
            x, y = at(r, a + 2.1 * 57.3 / r); lay(['crate', 'barrel', 'sacks', 'fruitBasket'][i % 4], x, y, a)
    for a in (-17, -13, -9, -5.5, 5.5, 9.5):
        for t, d in (('bigPlanter' if a % 2 else 'flowerPlanter', -1.95), ('gardenBench', 0), ('flowerPlanter', 1.95)): x, y = at(79, a + d * 57.3 / 79); lay(t, x, y, a, 1) if t == 'gardenBench' else lay(t, x, y, a)
    lay('questBoardTop', *at(85, 5.6), 5.6, 1)
    # the carts' yard and the inn's; what stands by the gate
    for t, r, a, turn in (('trCoachTeam', 110.4, -7.2, -7), ('trFarmCart', 110.6, -9.6, -14), ('trBarrelWagon', 110.4, -11.6, -9), ('haybale', 104.4, -11, 0), ('haybale', 104.5, -11.6, 12), ('trough', 113, -13.6, -100), ('woodpile', 104.2, -5, -5), ('wheelbarrow', 105.2, -9.6, 30), ('crate', 113, -5, -5), ('barrel', 112, -4.9, 0),
                          ('tableBenches', 111.6, 6.1, 7), ('tableBenches', 109.2, 5.3, 7), ('haybale', 122.8, -3.9, 0)): lay(t, *at(r, a), turn)
    # the hidden court, behind the bell and the house you pass through
    for r, a in ((73.4, 21), (81.8, 21.4)): lamp(*at(r, a), 1)
    for t, r, a in (('treeA', 73.8, 21.9), ('bush', 72.6, 19.9), ('berryBush', 84.1, 18.6), ('tree', 83.4, 24.2), ('bush', 84.3, 22.4), ('bush', 77.4, 23.6)): grow(t, *at(r, a))
    lay('hatchIron', *at(78.6, 22.4), 21); lay('crate', *at(76.7, 20.5), 12); lay('barrel', *at(84.2, 16.4), 0)
    lay('bigPlanter', *at(91.6, 13.3), 13); lay('gardenBench', *at(94.2, 12.6), 12.6 + 90); lay('barrel', *at(104.4, 11.6), 0); lay('crate', *at(100.4, 11.3), 20)
    # the garden behind the exchange, and the view over the market
    for t, r, a in (('tree', 73.6, -25.2), ('treeA', 82.6, -26.0), ('bush', 78.4, -25.8), ('berryBush', 84.3, -24.4), ('bush', 84.6, -22.4)): grow(t, *at(r, a))
    lay('statue', *at(79.6, -25.4), -25); lay('gardenBench', *at(56.2, -4.4), -4.4, 1); lay('gardenBench', *at(56.2, -8.2), -8.2, 1); lay('bigPlanter', *at(56.2, -6.3), -6.3)
    # the workshops: the square over the kilns' yard, the Wheel's front, the basin, the dyers' cloth
    lay('greatAnvil', *at(92.6, -53.4), -53.4 + 90); lay('dwOreStall', *at(94, -45), -45 + 90); lay('trDwWagon', *at(91.8, -47), -47); lay('dwOreCart', *at(93.8, -47.2), -40)
    for r, a in ((95.6, -51.6), (95.6, -55.2)): lay('gardenBench', *at(r, a), a + 90, 2)
    lay('plankStack', *at(84.8, -55), 35); lay('churchBell', *at(115.2, -41.2), 0)
    x, y = DOCK
    for t, dx, dy in (('ptRopeCoil', 10.4, -4.6), ('crate', 10.6, -3.4), ('crate', 10.4, -2.4), ('sacks', 10.7, -1.4)): lay(t, x + dx, y + dy, 8)
    for a in (-74.6, -77.6): lay('clothesline', *at(76.2, a), a + 90)
    # the avenue of trees: two lanes, and between them trees, benches and lamps, with a hedge along the far side
    ways = [117, 88, 69, 53]
    for i in range(int(90 / .85)):
        r = 37.6 + i * .85
        if min(abs(r - q) for q in ways) > 2.5 and abs(r - 106.3) > 1.9 and all(not l < r < l + 3.4 for l in L): grow('bush', *at(r, 29, 1.9), r=i % 4)
    for i, r in enumerate(range(40, 127, 4)):
        if min(abs(r - q) for q in ways) < 3.4 or any(l - 1 < r < l + 2.4 for l in L): continue
        t = ('tree', 'gardenBench', 'treeA', 'lamp')[i % 4]; x, y = at(r, 29, 1.2 if t == 'gardenBench' else -1.75)
        lamp(x, y, 1) if t == 'lamp' else lay(t, x, y, 29) if t == 'gardenBench' else grow(t, x, y)
    for i in range(150):                                       # and flowers along the walk
        r = 38 + i * .6
        if i % 4 < 2 and not any(l - .6 < r < l + 2 for l in L) and min(abs(r - q) for q in ways) > 3.3 and abs(r - 106.3) > 2.1:
            for d in (-2.0, 1.0):
                x, y = at(r, 29, d)
                if clear(x, y, .4): lay('flowerPatch', x, y, 29)
    # stakes where a quarter isn't open yet
    for r in ways[:3]:
        for d in (-1.1, 1.1): lay('barricade', *at(r + d, 29 + math.degrees(1.9 / r)), 29, 1)
    for r in (117, 106.8, 88, 69, 53):
        for d in ((-1.1, 1.1) if r != 106.8 else (0,)): lay('barricade', *at(r + d, -90 - math.degrees(4 / r)), 0, 1)
    for i in range(int(90 / .85)):
        r = 38 + i * .85
        if min(min(abs(r - q) - w / 2 for q, w in RINGS), abs(r - 106.8) - 1.2, abs(r - HIGH_R) - 1.9, abs(r - LOW_R) - 2.6) > .7 and r < 127.4: grow('bush', *at(r, -90, -3.7), r=i % 4)
    rng = random.Random(7)
    for i in range(70):                                        # the gardens beyond the south avenue
        x, y = at(rng.uniform(40, 126), -90, -rng.uniform(5, 11)); r = polar(x, y)[0]
        if min(min(abs(r - q) - w / 2 for q, w in RINGS), abs(r - 106.8) - 1.2, abs(r - HIGH_R) - 1.9, abs(r - LOW_R) - 2.6, *(abs(r - l) for l in L)) > 1.7 and clear(x, y, 1.1): grow(rng.choice(['tree', 'treeA', 'tree', 'pine']), x, y)
    # lamps along the streets, on the kerb, off the doors and the corners; toward the north they have gone out
    doors = [before(h, i, .6) for h in HOUSES for i in range(len(h['doors']))]
    for f in (-22, 46, -114, -141): lamp(*by_dock(f, 9.7))
    for f in (-46, -75): lamp(*by_dock(f, 10.5))
    for (r, w), half in list(zip(RINGS, (2.65, 2.45, 2.1, 2.1))) + [((106.8, 0), 0)]:
        n = 0
        for a in [v / 10 for v in range(-880, 270)] if half else [v / 10 for v in range(-880, -660)]:
            for s in ((1, -1) if n % 2 else (-1, 1)) if half else (1,):
                if r == 117 and s == 1 and 1 < a < 22: continue    # (the wall street's outer side to the north has none: HushData.NEW_LAMPS, if the Wheel puts them up)
                x, y = at(r + s * (half or 1.05), a)
                if min((math.hypot(x - p, y - q) for p, q, _ in LAMPS), default=99) < (7.6 if r > 60 else 6.6) or any(math.hypot(x - p, y - q) < 1.35 for p, q in doors) or math.hypot(x - DOCK[0], y - DOCK[1]) < 12: continue
                if any(far((x, y), b[0], b[1]) < b[2] / 2 + .5 for b in BRIDGES) or abs(aside(x, y, CAN)) < 3 and r < 104 or any(min(far((x, y), a_, b_) for a_, b_ in zip(p, p[1:])) < v / 2 + .2 for v, p in COBBLE if p) or not clear(x, y, .1, -.25): continue
                lamp(x, y, 1 if a > 8 else 0); n += 1; break
    homes.fronts(sys.modules[__name__], PEOPLE); homes.life(sys.modules[__name__])
    # and a tree or a bush where there is room
    rng = random.Random(11); shapes = [p for p, _ in FLOORS + YARDS + sum(COURTS.values(), [])]
    for i in range(9000):
        a, r = rng.uniform(-90, 29), rng.uniform(38, 126); x, y = at(r, a)
        if 71 < r < 86 and 12 < a < 28: continue               # (the hidden court is kept clear: there is a fight in it)
        big = rng.random() < .55; g = 1.0 if big else .5
        if min(abs(r - l) for l in L) < 1.3 + g or abs(aside(x, y, -29)) < 5.6 or aside(x, y, 29) > -3 or aside(x, y, -90) < 3.6 or water(x, y) > -1.6 - g or any(math.hypot(x - p, y - q) < 1.3 + g for p, q in doors): continue
        if any(far((x, y), p, q) < g + .3 for p, q, _ in WALLS_) or not off_street(x, y, g - .1) or not clear(x, y, g + .15, .1) or any(inside((x, y), s) for s in shapes) or math.hypot(x - DOCK[0], y - DOCK[1]) < 12 + g or used(x, y, g + .5): continue
        if min(abs(r - l) for l in L) > 2.2 and not any(inside((x, y), s) for s, _ in SOIL): PITS.append((x, y, .75 if big else .5))
        grow(rng.choice(['tree', 'treeA']) if big else rng.choice(['bush', 'berryBush']), x, y, r=0 if big else rng.randrange(4))
    # the country outside the wall
    rng = random.Random(5)
    for i in range(420):
        x, y = rng.uniform(-150, 12), rng.uniform(-70, 142); r = polar(x, y)[0]
        if r > 133.5 and abs(y) > 4.5 and clear(x, y, 1.5): grow(rng.choice(['tree', 'treeA', 'tree', 'pine', 'bush']), x, y, big=1.5)
SOIL = [(sector(98.4, 114.4, 4.3, 10.6), 'd'), (sector(71.4, 85.3, 14.8, 27), 'd'), (arc(85.3, -20.2, lim('avS', 1, 85.4), 1) + arc(71.4, lim('avS', 1, 71.3), -20.2, 1), 'e')]      # where the ground is bare: the inn's yard, the hidden court; and the exchange's garden
PALES = []                                                     # the hidden court's fence, of stakes
def walls():
    """What closes the grounds no row of houses does."""
    edge = lambda r, q, side: lim(q, side, r)
    def curve(r, a0, a1, to=WALLS_):
        p = arc(r, a0, a1, 2)
        for a, b in zip(p, p[1:]): fence(a, b)
    fence(at(82.9, 14.75), at(85.4, 14.75), .4)
    e0, e1 = edge(85.4, 'avN', -1), edge(71.3, 'avN', -1); PALES.append(arc(85.4, 14.6, e0, 2) + ray(29, 85, 71.6, -6)[1:] + arc(71.3, e1, 19.4, 2))
    fence(at(82.6, -20.1), at(85.4, -20.1), .4); e0, e1 = edge(85.4, 'avS', 1), edge(71.3, 'avS', 1); curve(85.4, -20.1, e0); fence(at(85.4, e0), at(71.3, e1)); curve(71.3, e1, -24.6)      # the exchange's garden
    x = lim('main', 1, 107.8); fence(at(108.3, x), at(107.2, x)); fence(at(108.2, 4.15), at(105.4, 4.15))      # the neighbours' court, by the gate: a way in from the street, another from behind the inn
    fence(at(103, 15.6), at(103, edge(103, 'N1', -1))); fence(at(103, edge(103, 'N1', -1)), at(98.4, edge(98.4, 'N1', -1)))      # beside the house you pass through
    curve(71.4, -45.9, -55.5); curve(77.85, edge(77.85, 'avN', 1), 70)      # behind the Wheel; and between two rows back to back

# ---- the pictures
import numpy as np
OUTER = [(sector(127.9, 200, 100, -180), 'e')]
def water(x, y):
    """How far inside the water a point is, in squares: every canal and the basin as one."""
    r = np.hypot(x, y); c, s = math.cos(rad(CAN)), math.sin(rad(CAN)); main = np.minimum(np.minimum(WIDE / 2 - abs(x * s - y * c), r - 34.9), 108 - r)
    a = x * s - y * c; a = np.where(-x * c - y * s > 0, a, 99); main = np.where(-x * c - y * s > 0, main, -9)
    c1, s1 = math.cos(rad(-61)), math.sin(rad(-61)); high = np.minimum(HIGH_W / 2 - abs(r - HIGH_R), -a); low = np.minimum(WIDE / 2 - abs(r - LOW_R), -(x * s1 - y * c1))
    return np.maximum(np.maximum(main, high), np.maximum(low, DOCK_R - np.hypot(x - DOCK[0], y - DOCK[1])))
def wet(pic, tex):
    """Lay the water, by its distance to the nearest bank, so nothing shows where two canals meet."""
    tex = np.asarray(tex, np.float32)[PX:-PX, PX:-PX]; tex = np.concatenate([tex, tex[::-1]]); tex = np.concatenate([tex, tex[:, ::-1]], 1); tex = tex.mean(2, keepdims=True); tex = tex / tex.mean() - 1
    q0 = [pic.P(p) for p in (at(34, CAN), DOCK, at(HIGH_R, -92), at(LOW_R + 3, -92), at(LOW_R + 3, -101))]; x0, y0 = max(0, int(min(p[0] for p in q0)) - 900), max(0, int(min(p[1] for p in q0)) - 900); W_, H_ = pic.W, pic.H
    if x0 >= W_ or y0 >= H_: return
    xs = (np.arange(x0, W_, dtype=np.float32) + .5) / PX - pic.o[0]
    for y1 in range(y0, H_, 512):
        ys = (np.arange(y1, min(H_, y1 + 512), dtype=np.float32) + .5) / PX - pic.o[1]; x, y = np.meshgrid(xs, ys); d = water(x, y)
        if d.max() < -.1: continue
        t = np.clip(d / 1.9, 0, 1)[..., None]; t = t * t * (3 - 2 * t); c = np.array([64, 124, 160], np.float32) * (1 - t) + np.array([32, 78, 116], np.float32) * t
        c *= 1 + .9 * tex[np.ix_(np.arange(y1, y1 + len(ys)) % tex.shape[0], np.arange(x0, W_) % tex.shape[1])]
        c *= 1 - .34 * np.clip(-water(x - .42, y - .42) / .12 + .5, 0, 1)[..., None]      # the bank's own shadow, from the north-west
        rim = np.clip(1 - abs(d - .06) / .05, 0, 1)[..., None]; c = c * (1 - .75 * rim) + np.array([214, 236, 244], np.float32) * .75 * rim
        a = np.clip(d * PX / 1.5 + .5, 0, 1)[..., None]; line = np.clip(1 - abs(d + .05) / .05, 0, 1)[..., None] * .7
        b = (x0, y1, W_, y1 + len(ys)); o = np.asarray(pic.im.crop(b), np.float32); o = o * (1 - line) + np.array([26, 22, 18], np.float32) * line; pic.im.paste(Image.fromarray(np.clip(o * (1 - a) + c * a, 0, 255).astype('uint8')), b[:2])
def runs(l, house=False):
    """A terrace's wall, in stretches: it opens for each stair and for the canal (and, with house, for the pass house, which has its own bit of it inside)."""
    r = L[l]; gap = [(math.degrees(math.asin((s[1] - s[3] / 2 - .31) / r)) + (RAYS[s[0]][0] if isinstance(s[0], str) else s[0]), math.degrees(math.asin((s[1] + s[3] / 2 + .31) / r)) + (RAYS[s[0]][0] if isinstance(s[0], str) else s[0])) for s in STAIRS if s[2] == l]
    gap += [(CAN - math.degrees(math.asin((WIDE / 2 + .1) / r)), CAN + math.degrees(math.asin((WIDE / 2 + .1) / r)))]; out, a = [], 76
    if house and l == 0: gap += [(13.9 - math.degrees(math.asin(3.02 / r)), 13.9 + math.degrees(math.asin(3.02 / r)))]
    for lo, hi in sorted(gap, reverse=True): out.append((a, hi)); a = lo
    return [q for q in out + [(a, -106)] if q[0] - q[1] > .4]
def cut(pts, z, grow_=5):
    """The stretches of a line that come near a zone's window."""
    (ox, oy), w, h = z['o'], z['w'], z['h']; out, run = [], []
    for p in pts + [None]:
        if p and -grow_ < p[0] + ox < w + grow_ and -grow_ < p[1] + oy < h + grow_: run.append(p)
        else:
            if len(run) > 1: out.append(run)
            run = []
    return out
def seen(z, x, y, g): (ox, oy) = z['o']; return -g < x + ox < z['w'] + g and -g < y + oy < z['h'] + g
def sheet(z, what):
    """A drawing as large as a zone, on nothing: its streets, or what stands on it."""
    (ox, oy) = z['o']; ox, oy = ox + 2, oy + 2; objs = []
    def strokes(st, w, pts, **k): objs.extend(path(st, w, [(x + ox, y + oy) for x, y in q], **k) for q in cut(pts, z, 7))
    if what == 'streets':
        hoop = lambda r: [(DOCK[0] + r * math.cos(i / 40 * math.tau), DOCK[1] + r * math.sin(i / 40 * math.tau)) for i in range(41)]; strokes('paved', 1, hoop(DOCK_R + QUAY - .1), sm=1)
        strokes('dirt', 4, [(x, 0) for x in range(-156, -130, 2)], sm=0)
        for w, p in KERB: strokes('paved', w, p, sm=0)
        for w, p in COBBLE: strokes('cobble', w, p, sm=0)
        strokes('cobble', WIDE + 5.8, ray(CAN, 36, 106), sm=0); strokes('cobble', QUAY - .3, hoop(DOCK_R + QUAY / 2 - .3), sm=1); strokes('paved', 1.7, hoop(DOCK_R), sm=1); strokes('paved', WIDE + 1.4, ray(CAN, 36, 106), sm=0)
        strokes('paved', HIGH_W + 1.4, arc(HIGH_R, CAN, -106, 1), sm=0); strokes('paved', WIDE + 1.4, arc(LOW_R, -61.5, -106, 1), sm=0)
    else:
        for l in (0, 1):
            for a0, a1 in runs(l): strokes('terraceWallL', .5, arc(L[l], a0, a1, 1), ps='1p', sm=0, sd=3)
        for s in STAIRS: strokes('stairPathL', s[3], list(way(s)), ps='walls')
        for a, b, w in BRIDGES: strokes('bridgeS', w, [a, b], sm=0)
        strokes('bridgeS', 2.4, arc(L[2], 76, -106, 1), sm=0)
        for a0, a1 in ((76, .65), (-.65, -106)): strokes('bridgeS', 3, arc(129, a0, a1, 1), sm=0, nsh=0)
        for a, b in FIRE: strokes('bridgeS', 1.7, ray(-29, a, b, -4, 3), sm=0)
        for p in PALES: strokes('palisadeL', .6, p, sm=0)
        for o in LAYER:
            if seen(z, o['x'], o['y'], 4): objs.append(dict(o, x=round(o['x'] + ox, 3), y=round(o['y'] + oy, 3)))
    return doc(z['w'] + 4, z['h'] + 4, objs=objs)
def piece_doc(p):
    """A thing by itself, straight, with an empty square round it."""
    t, r, k = p['t'], p['r'], dict(p['k'])
    if t == 'stall':
        x, y = {1: (1, 0), 3: (3, 0)}[r]; return doc(5 + 2, 3 + 2, objs=[ob('marketCounter', 1 + (0 if r == 1 else 4) , 1, r, w=3, h=1, meal='full', **k), ob('marketRoof', 1 + (.5 if r == 1 else 2.5), 1, r, w=3, h=2, **k)], nols=1)
    w, h = SIZE.get(t, (1, 1)); w, h = k.pop('w', w), k.pop('h', h); big = {'w': w, 'h': h} if t in ('clothesline', 'fountain', 'tableBenches') else {}; w, h = (h, w) if r % 2 else (w, h)
    return doc(w + 2, h + 2, objs=[ob(t, 1, 1, r, **big, **k)], nols=1)
TOWERS = [(-26, 4), (-19.5, 4), (-13, 4), (-6.5, 4), (6.5, 4), (13, 4), (19.5, 4), (26.4, 4), (32.8, 4), (39.5, 4), (46, 4), (-32, 4), (-38, 4), (-45, 4), (-52, 4), (-59, 4), (-66, 4), (-73, 4), (-80, 4), (-86.5, 4), (-93.5, 4)]
GATE_TOWERS = [(-129.5, -5.5), (-129.5, 5.5)]
def tower_doc(n): return doc(n + 2 * M, n + 2 * M, objs=[ob('roofKeep', M, M, w=n, h=n)], nols=1)
def compose(name, app):
    """A zone's picture, from the ground up. ('draft': a quick one to look at, test/city/<zone>.jpg)"""
    t0 = time.time()
    z = ZONES[name]; ox, oy = z['o']; W_, H_ = z['w'], z['h']; full = lambda d, **k: quarters(d, W_, H_, bg='none', **k)
    houses = [h for h in HOUSES if seen(z, h['x'], h['y'], 9)]; pieces = [p for p in PIECES if seen(z, p['x'], p['y'], 4)]
    floors = dict(sheet_docs(), **{'\u00fc': doc(SHEET + 2, SHEET + 2, t='\u00fc' * (SHEET + 2) ** 2)}); jobs, at_ = [], {}
    def ask(key, *js): at_[key] = (len(jobs), len(js)); jobs.extend(js)
    for f, d in floors.items(): ask(('floor', f), dict(doc=d, opt=dict(px=PX, area=dict(x=1, y=1, w=SHEET, h=SHEET))))
    ask('tex', dict(doc=doc(34, 34, t='g' * 34 * 34), opt=dict(px=PX))); ask('streets', *full(sheet(z, 'streets'))); ask('things', *full(sheet(z, 'things')))
    for h in houses: ask(('house', h['n']), *[dict(doc=d, opt=dict(px=BIG, bg='none')) for d in homes.docs(h)])
    for h in houses:
        if h['room'] in upper.UP and mine(name, h): [ask(('up', h['n'], k), *js) for k, js in homes.upstairs(h).items()]
    for i, p in enumerate(pieces): ask(('piece', i), dict(doc=piece_doc(p), opt=dict(px=BIG, bg='none')))
    for n in (4, 5): ask(('tower', n), dict(doc=tower_doc(n), opt=dict(px=BIG, bg='none')))
    files = draw(app, jobs); get = lambda k, i=0: files[at_[k][0] + i]; pics = lambda k: files[at_[k][0]:at_[k][0] + at_[k][1]]
    pic = Picture(Image.new('RGB', (W_ * PX, H_ * PX)), (ox, oy), {f: np.asarray(Image.open(get(('floor', f))).convert('RGB')) for f in floors})
    pic.floor([(-ox - 1, -oy - 1), (W_ - ox + 1, -oy - 1), (W_ - ox + 1, H_ - oy + 1), (-ox - 1, H_ - oy + 1)], 'e')
    if name == 'capgate':                                      # the Rise's dry grass, by its road
        pic.floor([(-150, -14), (-143, -11), (-139, -5), (-135, -3.5), (-135, 3.5), (-140, 6), (-142, 13), (-150, 17)], '\u00fc', True, 1)
    pic.floor(sector(34, 128.4, 78, -108), 'a'); pic.floor(arc(37, 180, -180, 3)[:-1], 'a')
    for i, a in enumerate(range(-104, 72, 3)):                 # grass in patches where nobody treads
        r = random.Random(i); pic.floor(sector(125.4, 128.4, a, a + r.uniform(2, 3.4)), 'e', True, i)
    pic.floor(sector(36, 128.4, -91.8, -108), 'e'); pic.floor(quad(at(36, 29), at(128.4, 29), 5.2), 'e'); pic.floor(quad(at(36, 29, -.3), at(128.4, 29, -.3), 1.5), 'q', True, 3); pic.floor(quad(at(36, -29, -4.2), at(128.4, -29, -4.2), 2.3), 'e')
    for p, f in SOIL + YARDS + FLOORS + COURTS.get(name, []): pic.floor(p, f)
    for i, (x, y, r) in enumerate(PITS):
        if seen(z, x, y, 1): pic.floor([(x + r * math.cos(k / 14 * math.tau), y + r * math.sin(k / 14 * math.tau)) for k in range(14)], 'e', True, i)
    pic.over(together(pics('streets'), W_, H_, 'RGBA')); pic.floor(arc(35.6, 180, -180, 3)[:-1], 'a'); wet(pic, Image.open(get('tex')).convert('RGB')); pic.over(together(pics('things'), W_, H_, 'RGBA'))
    row_walls = [(wedge(h), 1.0) for h in houses if h.get('wedge') is not None]; thin = [quad(*w) for w in WALLS_ if seen(z, *w[0], 4)]
    pic.shadows([(q, homes.CAST_BY[h['tall']]) for h in houses for q in homes.outline(h)] + [(box(h, q), .5) for h in houses for k, o, q in homes.front_boxes(h)] + row_walls + [(q, .45) for q in thin] + [(corners(dict(x=x, y=y, w=5, h=5, turn=0)), 1.7) for x, y in GATE_TOWERS])
    for i, p in enumerate(pieces):                             # (the app draws five squares at the least: only the piece's own are its drawing)
        d = piece_doc(p); pic.lay(Image.open(get(('piece', i))).convert('RGBA').crop((0, 0, d['w'] * BIG, d['h'] * BIG)), p['x'], p['y'], p['turn'], cast=CAST.get(p['t'], .12))
    for i, q in enumerate(thin): pic.mason(q, i)
    for i, (q, _) in enumerate(row_walls): pic.mason(q, i)
    os.makedirs('godot/assets/capital', exist_ok=True)
    laid, tall = [], 1
    for h in sorted(houses, key=lambda h: h['tall']):          # (from the lowest up: a tall one's shadow falls on the roofs beside it)
        if h['tall'] > tall: tall = h['tall']; pic.onto([(q, .55 * (tall - 1)) for o in houses if o['tall'] == tall for q in homes.outline(o)], laid)
        laid += [box(h, v, WALL) for v in wings(h)]; whole = homes.cuts(h); nick = homes.nicks(h); low = Image.open(get(('house', h['n']))).convert('RGBA')
        pic.lay(low, h['x'], h['y'], h['turn'], cut=whole, nick=nick)
        if h['room'] and mine(name, h): p = Image.open(get(('house', h['n']), 2 if h['room'] in homes.TERRACE else 1)).convert('RGBA'); e = (M - 1) * BIG; p.crop((e, e, p.width - e, p.height - e)).resize(((h['w'] + 2) * PX, (h['h'] + 2) * PX), Image.LANCZOS).save(roof_of(name, h), 'WEBP', quality=90, method=4)
        elif h['room']: pic.lay(Image.open(get(('house', h['n']), 1)).convert('RGBA'), h['x'], h['y'], h['turn'], cut=whole)      # (its door is in the other quarter's map: here it is shut)
    for h in houses:                                           # (the floors above, each by itself: the game shows the one you are on)
        for k in homes.upstairs(h) if h['room'] in upper.UP and mine(name, h) else []: upper.cut_out(pics(('up', h['n'], k)), homes.spread(h, k), h['room'], int(k[0]) if k[0] != 't' else 1, k[0] == 't')[0].save(floor_of(name, h, k), 'WEBP', quality=90, method=4)
    t4, t5 = (Image.open(get(('tower', n))).convert('RGBA') for n in (4, 5))
    for a, n in TOWERS: x, y = at(129.6, a); pic.lay(t4, x, y, a - SIDES[base(a)], cut=[[M - .1, M - .1, n + .2, n + .2]], cast=1.6)
    for x, y in GATE_TOWERS: pic.lay(t5, x, y, 0, cut=[[M - .1, M - .1, 5.2, 5.2]])
    if 'draft' in sys.argv: pic.im.save(f'test/city/{name}.jpg', quality=90); print(name, 'draft', round(time.time() - t0)); return
    print('laid', round(time.time() - t0)); pic.im.save(f'godot/assets/maps/{name}.webp', 'WEBP', quality=80, method=2); print(name, round(time.time() - t0), 's', os.path.getsize(f'godot/assets/maps/{name}.webp') // 1024, 'KB', len(houses), 'houses', len(pieces), 'things', flush=True); return pic.im
def mine(name, h): return (aside(h['x'], h['y'], -29) > 0) == (name == 'capgate') and aside(h['x'], h['y'], 29) < 0
def roof_of(name, h): return f"godot/assets/capital/{ZONES[name]['prefix']}-roof-{h['id']}.webp"
def floor_of(name, h, key): return f"godot/assets/capital/{ZONES[name]['prefix']}-up-{h['id']}-{key}.webp"

# ---- the game's data, from the same plan: what blocks, heights, stairs, houses
U = lambda v: round(v * T, 1)
GRASS = {'tree', 'treeA', 'pine'}
def hall_walls(h):
    """The walls of a house you can enter, in its own squares: [x, y, wide, long]."""
    r = ROOMS[h['room']]; out = []; gone = {(s, int(x), int(y)) for s, x, y in h['doors']}
    for y, line in enumerate(r['wh']):
        x = 0
        while x < len(line):
            a = x
            while x < len(line) and line[x] != '.' and not any(('n' if y == 0 else 's', x, y) == g for g in gone): x += 1
            if x > a: out.append([a - .1, y - .1, x - a + .2, .2])
            x += 1
    for x in range(h['w'] + 1):
        y = 0
        while y < h['h']:
            a = y
            while y < h['h'] and r['wv'][y][x] != '.' and not any(('w' if x == 0 else 'e', x, y) == g for g in gone): y += 1
            if y > a: out.append([x - .1, a - .1, .2, y - a + .2])
            y += 1
    return out
def raised(name, h, x0, y0, sols):
    """What a house with floors above adds to its entry (godot/world/storeys.gd says what each thing is). It is told as if the house stood
    straight, with its corner at x0, y0 (in the map's squares). sols: what the app calls solid, floor by floor, and on its terrace."""
    q, t = upper.UP[h['room']], homes.TERRACE.get(h['room']); B = lambda b: [U(b[0] + x0), U(b[1] + y0), U(b[2]), U(b[3])]; g = upper.MARGIN; keys = list(homes.upstairs(h)); floors, solids = [], {}
    def pic(k):
        a = homes.spread(h, k); x, y = min(b[0] for b in a) - g, min(b[1] for b in a) - g; o = dict(lv=1 if k == 't' else int(k), img='res://' + floor_of(name, h, k)[6:], box=B((x, y, max(b[0] + b[2] for b in a) + g - x, max(b[1] + b[3] for b in a) + g - y)), area=[B(b) for b in a], holes=[], open=k == 't')
        alts = {n[len(k) + 1:]: 'res://' + floor_of(name, h, n)[6:] for n in keys if n.startswith(k + '-')}; return dict(o, **(dict(alts=alts) if alts else {}))
    if t: floors.append(pic('t'))
    for i, f in enumerate(q['floors']):
        o = pic(str(i + 1)); o['holes'] = [B(s[:4]) for s in q['stairs'] if s[5] == i] + ([B(b) for b in q['gallery']] if i == 0 and 'gallery' in q else []); floors.append(dict(o, **(dict(gallery=True) if 'gallery' in q else {})))
        rects = [[*B(w), 0] for w in upper.walls_of(f)] + [[*B(w), 1] for s in q['stairs'] for w in (upper.rails(s, True) if s[5] == i else upper.rails(s, False) if s[5] == i + 1 else [])]; circles = []
        if not t and i: rects += [[*B((x, y - .1, 1, .2) if k == 'h' else (x - .1, y, .2, 1)), 1] for k, x, y in upper.open_sides(f)]      # (a belfry's openings)
        rects += [[*B((min(e['x1'], e['x2']) - M - .06, min(e['y1'], e['y2']) - M - .06, abs(e['x2'] - e['x1']) + .12, abs(e['y2'] - e['y1']) + .12)), 1] for e in sols[i].get('rails', [])]
        for e in sols[i]['objects'] + (sols[-1]['solids'] if t and i == 0 else []):
            k = 0 if e['kind'] == 'tall' else 1
            if e.get('shape') == 'circle': circles.append([U(e['cx'] - M + x0), U(e['cy'] - M + y0), U(e['r']), k])
            elif e.get('shape') == 'segment':                  # (a parapet; not along the wall of the room beside it, where the door is)
                x, y = (e['x1'] + e['x2']) / 2 - M, (e['y1'] + e['y2']) / 2 - M
                if not any(a[0] - .3 < x < a[0] + a[2] + .3 and a[1] - .3 < y < a[1] + a[3] + .3 for a in homes.spread(h, '1')): c = e['thick'] / 2; rects.append([*B((min(e['x1'], e['x2']) - M - c, min(e['y1'], e['y2']) - M - c, abs(e['x2'] - e['x1']) + 2 * c, abs(e['y2'] - e['y1']) + 2 * c)), k])
            elif 'w' in e: rects.append([*B((e['x'] - M, e['y'] - M, e['w'], e['h'])), k])
        solids[str(i + 1)] = dict(rects=rects, circles=circles)
    stairs = [dict(zip('xywh', B(s[:4])), up=list(upper.WAY[s[4]]), lo=s[5], hi=s[5] + 1) for s in q['stairs']]; low = homes_floor(h)
    sills = [dict(x=U(x + x0), y=U(y + y0), out=list(upper.WAY[s]), lv=1) for s, x, y in [h['doors'][i] for i in q.get('sills', [])]]
    return dict(under=[B(b) for b in low], floors=floors, stairs=stairs, solids=solids, **(dict(sills=sills) if sills else {}))
def homes_floor(h):
    """The squares of a house's ground floor: all of it, but for the one that stands against the hill, and the inn's corner."""
    return [(0, 0, 5, 6)] if h['room'] == 'cross' else ROOMS[h['room']].get('rr') or [(0, 0, h['w'], h['h'])]
def data(name, app):
    """godot/zones/<name>.json"""
    z = ZONES[name]; ox, oy = z['o']; W_, H_ = z['w'], z['h']; houses = [h for h in HOUSES if seen(z, h['x'], h['y'], 9)]; pieces = [p for p in PIECES if seen(z, p['x'], p['y'], 2)]
    X = lambda p: [U(p[0] + ox), U(p[1] + oy)]; turned, circles, rects, tris = [], [], [], []
    def block(x, y, w, l, turn, k):                            # (nothing outside the map)
        if seen(z, x, y, max(w, l) / 2 + 1): turned.append([*X((x, y)), U(w), U(l), round(turn, 2), k])
    def fan(q, k): tris.extend([[c for p in t for c in X(p)] + [k] for t in ((q[0], a, b) for a, b in zip(q[1:], q[2:]))])
    def bar(a, b, w, k): block((a[0] + b[0]) / 2, (a[1] + b[1]) / 2, math.hypot(b[0] - a[0], b[1] - a[1]), w, math.degrees(math.atan2(b[1] - a[1], b[0] - a[0])), k)
    def disc(p, r, k):
        if seen(z, *p, r + 1): circles.append([*X(p), U(r), k])
    opened = [h for h in houses if h['room'] and mine(name, h)]
    sols = draw(app, [dict(doc=homes.docs(h)[0], solids=True) for h in opened] + [dict(doc=piece_doc(p), solids=True) for p in pieces])
    told = [json.load(open(f, encoding='utf8'))['objects'] for f in sols]; high = {}
    for h in opened:                                           # (and on the floors above)
        if h['room'] in upper.UP: g = homes.docs(h)[0]; high[h['n']] = [json.load(open(f, encoding='utf8')) for f in draw(app, [dict(doc=g, solids=True, floor=i + 1) for i in range(len(g['levels']))] + ([homes.terrace_job(h, {})] if h['room'] in homes.TERRACE else []))]
    for h in houses:
        for a, b, c, d in homes.in_the_way(h): block(*place(h, a + c / 2, b + d / 2), c, d, h['turn'], 1)
        if h.get('cuts'): [fan(q, 0) for q in homes.outline(h)]; continue
        if h not in opened:
            for a, b, c, d in wings(h): block(*place(h, a + c / 2, b + d / 2), c, d, h['turn'], 0)
            continue
        for a, b, c, d in hall_walls(h): block(*place(h, a + c / 2, b + d / 2), c, d, h['turn'], 0)
        for a, b, c, d, k in ROOMS[h['room']].get('solids', []): block(*place(h, a + c / 2, b + d / 2), c, d, h['turn'], k)
        for s in upper.UP.get(h['room'], {}).get('stairs', []):
            if s[5] == 0: [block(*place(h, a + c / 2, b + d / 2), c, d, h['turn'], 1) for a, b, c, d in upper.rails(s, False)]
        for o in told[opened.index(h)]:
            k = 0 if o['kind'] == 'tall' else 1
            if o.get('shape') == 'circle': disc(place(h, o['cx'] - M, o['cy'] - M), o['r'], k)
            elif 'w' in o: block(*place(h, o['x'] - M + o['w'] / 2, o['y'] - M + o['h'] / 2), o['w'], o['h'], h['turn'], k)
    for i, p in enumerate(pieces):
        d = piece_doc(p); q = dict(p, w=d['w'], h=d['h'])
        for o in told[len(opened) + i]:
            k = 0 if o['kind'] == 'tall' else 1
            if o.get('shape') == 'circle': disc(place(q, o['cx'], o['cy']), o['r'], k)
            elif 'w' in o: block(*place(q, o['x'] + o['w'] / 2, o['y'] + o['h'] / 2), o['w'] - .1, o['h'] - .1, p['turn'], k)
    for o in LAYER:
        if o['t'] in GRASS: disc((o['x'] + o.get('w', 2) / 2, o['y'] + o.get('h', 2) / 2), .42, 0)
        elif o['t'] in ('bush', 'berryBush'): disc((o['x'] + .5, o['y'] + .5), .3, 1)
    for h in houses:                                           # the walls between neighbours, and round the yards
        if h.get('wedge') is not None: q = wedge(h); tris += [[c for p in t for c in X(p)] + [0] for t in (q[:3], [q[0], q[2], q[3]])]
    for a, b, w in WALLS_: bar(a, b, w, 1)
    for p in PALES:
        for a, b in zip(p, p[1:]): bar(a, b, .5, 0)
    for l in (0, 1):                                           # the terraces' walls, with their parapet; the stairs' sides; the bridges'
        for a0, a1 in runs(l, True):
            p = arc(L[l] + .12, a0, a1, 1.5)
            for a, b in zip(p, p[1:]): bar(a, b, .85, 1)
    for s in STAIRS:
        a, b = way(s); q = quad(a, b, s[3] + .25); bar(q[0], q[1], .25, 1); bar(q[3], q[2], .25, 1)
    for a, b, w in BRIDGES: q = quad(a, b, w - .2); bar(q[0], q[1], .25, 1); bar(q[3], q[2], .25, 1)
    for a, b in FIRE: bar(at(a, -29, -4), at(b, -29, -4), 1.7, 0)
    for r, w, lo, hi in ((129, 3, -106, 76), (L[2], 2.4, -106, 76)):
        p = arc(r, lo, hi, 2 if r > 90 else 4)
        for a, b in zip(p, p[1:]):
            if r > 90 and abs((a[1] + b[1]) / 2) < 4: continue
            bar(a, b, w, 0)
    for a in (5.6, -5.6): bar(at(129, math.degrees(a / 129)), at(129, math.degrees(a * .62 / 129)), 3, 0)
    for a, n in TOWERS: x, y = at(129.6, a); block(x, y, n, n, a - SIDES[base(a)], 0)
    for x, y in GATE_TOWERS: block(x, y, 5, 5, 0, 0)
    for a, d in ((29, 2.2 + 40), (-90, -(3.4 + 20))):          # what isn't open yet
        x, y = at(83, a, d); block(x, y, 96, 80 if a > 0 else 40, a - SIDES[base(a)] if base(a) == 'e' else a + 90 - 90, 1)
    def on_bridge(p): return any(far(p, a, b) < w / 2 and -.1 < ((p[0] - a[0]) * (b[0] - a[0]) + (p[1] - a[1]) * (b[1] - a[1])) / ((b[0] - a[0]) ** 2 + (b[1] - a[1]) ** 2) < 1.1 for a, b, w in BRIDGES)
    def band_(pts, w):                                         # the water you can't walk on: the canals but for their bridges, and the basin
        for a, b in zip(pts, pts[1:]):
            if on_bridge(a) or on_bridge(b) or not seen(z, *a, 3): continue
            q = quad(a, b, w); tris.extend([[c for p in t for c in X(p)] + [1] for t in (q[:3], [q[0], q[2], q[3]])])
    band_(ray(CAN, 36, 108, 0, .3), WIDE); band_(arc(HIGH_R, CAN, -95, .3), HIGH_W); band_(arc(LOW_R, -62, -95, .25), WIDE)
    rim = [(DOCK[0] + DOCK_R * math.cos(i / 24 * math.tau), DOCK[1] + DOCK_R * math.sin(i / 24 * math.tau)) for i in range(25)]
    if seen(z, *DOCK, 8): tris += [[c for p in (DOCK, a, b) for c in X(p)] + [1] for a, b in zip(rim, rim[1:])]
    # where the townsfolk walk: along the ring streets, round the basin, up the hill
    def round_dock(p): dx, dy = p[0] - DOCK[0], p[1] - DOCK[1]; k = max(1, (DOCK_R + 1.5) / (math.hypot(dx, dy) or 1)); return DOCK[0] + dx * k, DOCK[1] + dy * k
    lines = [arc(r, 23, -24, 3) for r in (116.2, 117.8, 87.2, 70.6, 69, 53)] + [[(-136, 0), (-122, -.2), (-117, 4), at(107, -4), at(94, -4), at(88, -4)], ray(17.5, 116, 89), ray(-20.4, 116, 89), [at(88, -4), at(79, -4.4), at(74, 1.6), at(68, 1.8), at(54, 1.8)]] if name == 'capgate' else \
        [[round_dock(p) for p in arc(r, -29 - 7 * 57.3 / r, -88, 1 if r > 110 else 3)] for r in (116.2, 117.8, 87.2, 88.8, 69, 53)] + [ray(a, r0, r1) for a, r0, r1 in ((-33.3, 116, 89), (-44.9, 87, 54), (-75.2, 116, 89), (-90, 41, 122), (-81, 87, 54))] + [ray(-90, 122, 41, .8)]
    ways = [way(s) + (s[3],) for s in STAIRS]
    hs = [dict(id=h['id'], roof='res://' + roof_of(name, h)[6:], x=U(h['x'] + ox - h['w'] / 2), y=U(h['y'] + oy - h['h'] / 2), w=U(h['w']), h=U(h['h']), margin=T, turn=round(h['turn'], 2), wings=[[U(h['x'] + ox - h['w'] / 2 + a), U(h['y'] + oy - h['h'] / 2 + b), U(c), U(d)] for a, b, c, d in wings(h) + [q for k, o, q in homes.front_boxes(h) if k == 'porchWood']],
               doors=[dict(zip('xy', X(place(h, x, y))), rot=round({'s': 0, 'w': 90, 'n': 180, 'e': -90}[s] + h['turn'], 2), **(dict(lv=lv, **(dict(sill=True) if i < len(h['doors']) else {})) if lv else {}))
                      for i, (s, x, y, lv) in enumerate([(*d, 1 if i in upper.UP.get(h['room'], {}).get('sills', []) else 0) for i, d in enumerate(h['doors'])] + upper.UP.get(h['room'], {}).get('doors', []))], **(raised(name, h, h['x'] + ox - h['w'] / 2, h['y'] + oy - h['h'] / 2, high[h['n']]) if h['n'] in high else {})) for h in opened]
    out = dict(name=name, img=f'res://assets/maps/{name}.webp', w=W_ * T, h=H_ * T, walks=[[X(p) for p in q if seen(z, *p, 0)] for q in lines], rects=rects, circles=circles, turned=turned, tris=tris, places=[], roadEnds=[], exits=[], layout=None,
               heights=dict(w=W_, h=H_, c=X((0, 0)), rings=[U(r) for r in L], ways=[[*X(a), *X(b), U(w)] for a, b, w in ways if seen(z, *a, 3)]), houses=hs, lamps=[[*X((x, y)), o] for x, y, o in LAMPS if seen(z, x, y, 0)],
               shut=[[*X(place(h, a + c / 2, b + d / 2)), U(c), U(d), round(h['turn'], 2)] for h in houses if h not in opened for a, b, c, d in wings(h)])
    if name == 'capgate': hs.append(dict(id='gate', roof='res://assets/capital/gate-arch.webp', x=U(-132 + ox), y=U(-4 + oy), w=U(5), h=U(8), margin=T, wings=[[U(-132 + ox), U(-3 + oy), U(5), U(6)]], doors=[]))
    else:
        out['smoke'] = [X(place(h, *q)) for h in houses for q in homes.chimneys(h) if h['look']['q'] == 'works']
        out['flow'] = dict(canals=[dict(pts=[X(p) for p in q], w=U(w)) for q, w in ((ray(CAN, 35, 103, 0, 2), WIDE), (arc(HIGH_R, CAN - 1.6, -97, 2), HIGH_W), (arc(LOW_R, -64, -97, 2), WIDE))], dock=[*X(DOCK), U(DOCK_R)], crane=X(CRANE),
                           benches=[[*X(p), round(math.degrees(math.atan2(math.cos(rad(60 + f)), math.sin(rad(60 + f)))), 1)] for p, f in BENCHES], falls=[[*X(p), U(WIDE)] for p in FALLS], bridges=[[X(a), X(b), U(w)] for a, b, w in BRIDGES])
        disc(CRANE, .7, 0)
        for (x, y), f in BENCHES:
            for d in (-.65, 0, .65): disc((x + math.sin(rad(60 + f)) * d, y + math.cos(rad(60 + f)) * d), .4, 1)
    json.dump(out, open(f'godot/zones/{name}.json', 'w')); print(name, len(turned), 'turned', len(circles), 'circles', len(tris), 'triangles;', len(hs), 'open'); return out

if __name__ == '__main__':
    app = next((a for a in sys.argv[1:] if a.endswith('.html')), None); want = [n for n in ZONES if n in sys.argv] or list(ZONES)
    plan(); me = sys.modules[__name__]; PEOPLE += keep_clear(); homes.yards(me); homes.grounds(me); walls(); outdoors()
    print(len(HOUSES), 'houses;', sum(bool(h['room']) for h in HOUSES), 'open; one over another:', clash() or 'none')
    if 'plan' in sys.argv: [glance(n) for n in want]
    else:
        for n in want:
            if 'data' not in sys.argv: compose(n, app)
            data(n, app)

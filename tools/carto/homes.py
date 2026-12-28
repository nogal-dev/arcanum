"""What the capital's houses are made of, from the door to the yard behind (docs/capital-acabado.md, v0.113): their shapes, heights
and terraces, what stands before the door, and the ground at their back. Where each house is, city.py says; town.py turns it.

A house is told from its front: u runs along the front, v from the front into the house (fr). Its parts are its roofs, each with how
high it stands: [(box, or several boxes under one roof), the Cartographer's options, its height in metres].
"""
from town import *
from upper import UP, F, ends, looks, shut_out, stair_path
QUARTER = {'s': 0, 'w': 1, 'n': 2, 'e': 3}                     # a porch's turn: the house is at its top
CAST_BY = {1: 1.0, 2: 1.45, 3: 1.9}                            # how far a house's shadow falls, by its floors
HIGH, LOW = {1: '4', 2: '8', 3: '10'}, {1: '2', 2: '4', 3: '6'}      # how high its roof stands, and that of a lower part
def fr(h, u, v, w, d):
    """A rectangle told from the front, in the house's own squares."""
    return {'s': (u, h['h'] - v - d, w, d), 'n': (u, v, w, d), 'e': (h['w'] - v - d, u, d, w), 'w': (v, u, d, w)}[h['front']]
length = lambda h: h['w'] if h['front'] in 'ns' else h['h']
depth = lambda h: h['h'] if h['front'] in 'ns' else h['w']
def at_door(h): s, x, y = h['doors'][0]; return int(x if s in 'ns' else y)
def low_end(h):
    """Which side of a house in a row is the one at smaller angles."""
    f = h['front']; toward = f if h.get('out') else AWAY[f]; return {'e': 's', 'n': 'e', 's': 'w', 'w': 'n'}[toward]
def boxes(p): return p[0] if isinstance(p[0][0], tuple) else [p[0]]
def deepen(h, n):
    """Let a house grow n squares backward: its front, its door and its turn stay."""
    f = h['front']; dx, dy = {'e': (-n / 2, 0), 'w': (n / 2, 0), 's': (0, -n / 2), 'n': (0, n / 2)}[f]; c, s = math.cos(rad(h['turn'])), math.sin(rad(h['turn'])); h['x'] += dx * c - dy * s; h['y'] += dx * s + dy * c
    h['w' if f in 'ew' else 'h'] += n; h['doors'] = door(f, h['w'], h['h']); a, b = h['radial']; h['radial'] = (a, b + n * (1 if b > a else -1))

# ---- shapes
def take(h, parts, tall): h['parts'], h['tall'] = parts, tall; h['rr'] = [list(q) for p in parts for q in boxes(p)]
def make(h, rich, ends):
    """A closed house. rich: 0 by the city's wall, 1 up by the Crown. ends: which of its sides are at a street."""
    R = random.Random('home' + h['name']); n, d = length(h), depth(h); base_ = {k: v for k, v in h['roof'].items() if k in ('rmat', 'col')}; tall = R.choices([1, 2, 3], [5, 5, 1 + 2 * rich])[0]; hi, lo = HIGH[tall], LOW[tall]
    pitched = lambda **k: dict(base_, **dict(dict(rkind='gable'), **k)); flat = lambda **k: dict(rkind='flat', rtop=R.choice(['slab', 'tile', 'slab'] if rich == 1 else ['tile', 'tile', 'slab', 'wood']), **k); h['cuts'] = {}
    kind = 'corner' if ends and d > 4 and R.random() < .7 else R.choices(['plain', 'ell', 'back', 'side', 'flat'], [30, 26 if n > 5 and d > 4 else 0, 22 if d > 4 else 0, 12 if n > 6 else 0, 6 + 8 * rich])[0]
    if kind == 'plain': parts = [(fr(h, 0, 0, n, d - R.choice([0, 0, 1]) if d > 4 and not ends else d), pitched(), hi)]
    elif kind == 'ell': m = d - R.choice([2, 2, 3]) if d > 5 else d - 2; w = R.choice([3, max(3, n // 2)]); parts = [((fr(h, 0, 0, n, m), fr(h, R.choice([0, n - w]), 0, w, d)), pitched(), hi)]
    elif kind == 'back': m = max(3, d - R.choice([2, 2, 3])); w = n if n < 6 else R.choice([n, n - 2, n - 3]); parts = [(fr(h, 0, 0, n, m), pitched(), hi), (fr(h, R.choice([0, n - w]), m, w, d - m), flat(rpot='yes'), lo)]
    elif kind == 'side': u = R.choice([0, n - 3]); parts = [(fr(h, 0 if u else 3, 0, n - 3, d), pitched(), hi), (fr(h, u, 0, 3, d), flat(rpot='yes', rhat=R.choice(['yes', 'no'])), lo)]
    elif kind == 'flat': parts = [(fr(h, 0, 0, n, d), flat(rhat='yes', rpot='yes', rtab='yes' if n * d > 24 else 'no'), {1: '3', 2: '6', 3: '10'}[tall])]
    else:
        for e in ends: h['cuts'][''.join(sorted((h['front'], e), key='nsew'.index))] = 1 if n < 6 or R.random() < .5 else 2
        parts = [(fr(h, 0, 0, n, d), pitched(rkind='hip', **{'rc' + k: str(v) for k, v in h['cuts'].items()}), hi)]
    x, y, w, l = boxes(parts[0])[0]; o = parts[0][1]
    if o['rkind'] != 'flat':
        side = R.choice([-.9, .9])
        if R.random() < .85: o.update(chim='yes', chx=R.choice([.9, w - .9]) if w >= l else w / 2 + side, chy=l / 2 + side if w >= l else R.choice([.9, l - .9])); h['chimney'] = (x + o['chx'], y + o['chy'])
        if tall > 1 or R.random() < .3: o[R.choice(['rdorm', 'rdorm', 'rskl'])] = 'yes'
    take(h, parts, tall)
def big(h):
    """The two that grow: the foundry, with its yard, and the glassworks, from one street to the next. The proving house only stands taller."""
    F = lambda *q: fr(h, *q); S = lambda **k: dict(dict(rmat='slate', rkind='gable'), **k)
    if h['kind'] == 'foundry': deepen(h, 5); parts = [(F(0, 8, 5, 6), S(rmat='shingle', chim='yes', chx=2.5, chy=.9), '6'), (F(9, 8, 4, 4), S(rkind='flat', rtop='slab', rhat='yes'), '6'), (F(0, 0, 13, 8), S(rkind='hip', chim='no'), '8'), (F(3, 3, 7, 2), S(chim='no', rskl='yes'), '10')]
    elif h['kind'] == 'glass': deepen(h, 6); parts = [(F(6, 6, 4, 4), S(rkind='flat', rtop='tile', rpot='yes'), '3'), (F(0, 10, 9, 4), S(chim='yes', chx=.9, chy=.9, rskl='yes'), '6'), (F(0, 0, 10, 6), S(chim='yes', rdorm='yes', chx=1.8, chy=9), '10')]
    elif h['kind'] == 'guild': parts = [(F(0, 5, 5, 4), S(rkind='flat', rtop='slab', rhat='yes'), '6'), (F(8, 5, 6, 4), S(chim='yes', chx=2, chy=1), '6'), (F(0, 0, 14, 6), S(rkind='hip', rdorm='yes', chim='yes', chx=2.2, chy=1.2), '10')]
    else: parts = [(F(0, 0, length(h), depth(h)), S(rskl='yes', chim='no'), '10')]
    take(h, parts, 3)

# ---- the ones you can enter: which have a floor above (v0.114), with its terrace if it has one; and what is before the door
ABOVE = {'inn': 2, 'cross': 2, 'weaver': 2, 'cutler': 2, 'cloth': 2, 'books': 2, 'baker': 2, 'home': 2, 'herbs': 2, 'joiner': 2, 'rueda': 2, 'hall': 2, 'baths': 2, 'barracks': 2, 'bell': 3}
TERRACE = {'inn': ((0, 0, 4, 6), ((4, 0, 8, 6), (6, 0, 6, 11)), dict(rtop='wood', rtab='yes')), 'baker': ((0, 0, 5, 2), (0, 2, 5, 4), dict(rtop='tile')), 'cutler': ((0, 0, 6, 3), (0, 3, 6, 4), dict(rtop='slab')), 'cloth': ((0, 0, 2, 6), (2, 0, 4, 6), dict(rtop='tile', rpot='no')), 'home': ((0, 0, 5, 3), (0, 3, 5, 5), dict(rtop='wood'))}
PORCH = lambda deco='bench', **k: ('porchWood', dict(dict(pdeco=deco, prail='yes', pcov='yes'), **k))
STOOP = lambda c='grey', w=3: ('stoneStoop', dict(sstone=c, swall='yes', wide=w))
AWNING = lambda c: ('postCanopy', dict(pctop='stripes', col=c))
BEFORE = {'cloth': AWNING('blue'), 'shop': AWNING('green'), 'baker': AWNING('ochre'), 'herbs': PORCH('pots'), 'smith': AWNING('red'), 'books': STOOP('sand'), 'home': STOOP(), 'home1': PORCH('bench'), 'home2': STOOP(), 'hall': STOOP('sand', 5), 'baths': STOOP('sand', 5), 'cutler': AWNING('blue'), 'tools': AWNING('green'), 'potter': PORCH('pots'),
          'whome': STOOP(), 'whome1': PORCH('wood'), 'whome2': STOOP('sand'), 'joiner': PORCH('wood'), 'weaver': STOOP(), 'dyers': AWNING('purple'), 'rueda': STOOP('grey', 5), 'canteen': PORCH('bench')}
def dress(h):
    """An open house's height and roofs."""
    n = h['room']; h['tall'] = ABOVE.get(n, 1); t = TERRACE.get(n)
    if t:
        o = h['roof']; x, y = (t[1] if isinstance(t[1][0], int) else t[1][0])[:2]; k = dict(o); k.update({a: o[a] - b for a, b in (('chx', x), ('chy', y)) if a in o}); h['chimney'] = (o['chx'], o['chy']) if 'chx' in o else None; h['parts'] = [(t[1], k, '8'), (t[0], dict(dict(rkind='flat', rpot='yes'), **t[2]), '4')]

# ---- before the door, once all the rest is in its place: nothing stands on a lamp, on somebody or on a street too narrow for it
def fronts(C, people):
    """What each house has at its door (h['door_']: [piece, u, how wide, options]): steps of stone, a porch, an awning."""
    for h in HOUSES:
        R = random.Random('door' + h['name']); n, c = length(h), at_door(h); h['door_'] = []; lo, hi = ends_cut(h); f = h['radial'][0] if 'radial' in h else 0
        def room_for(u, w, solid):
            q = box(h, fr(h, u, -1, w, 1), .1); lit = C.LAMPS_AT()      # (somebody may stand on the steps, but not under a porch's roof nor where a stall is)
            if any(inside(p, box(h, fr(h, u, -1, w, 1), .2)) for p in lit) or solid is not None and any(inside(p, box(h, fr(h, u, -1, w, 1), .45)) for p in people): return False
            return not any(apart(q, box(o, v)) < 0 for o in HOUSES if o is not h and math.hypot(o['x'] - h['x'], o['y'] - h['y']) < 24 for v in wings(o)) and all(math.hypot(x - a, y - b) > .45 + r for i in range(w) for x, y in [place(h, *mid(fr(h, u + i, -1, 1, 1)))] for a, b, r in C.TAKEN if (a, b) not in lit)
        def put(kind, w, o, solid=False):
            """At the door, or beside it if it isn't to be walked on."""
            us = [c - w // 2] + ([c - w + 1, c] if h['room'] else []) if not solid else [u for u in (c + 1, c - w)]
            for u in us:
                if lo <= u and u + w <= n - hi and room_for(u, w, None if kind == 'stoneStoop' else solid): h['door_'].append((kind, u, w, o)); return True
        if h.get('kind') or f in (43.4,) or h['street'] in ('mill', 'lane', 'yard'): continue
        if h['room']:
            kind, o = BEFORE.get(h['room'], (None, {})); o = dict(o)
            if kind == 'stoneStoop': w = o.pop('wide'); put(kind, w, o) or put(kind, 3, o)
            elif kind == 'postCanopy': put(kind, 3, o, True) or put(kind, 2, o, True)
            elif kind: o['rmat'] = roof_like(h); put(kind, 3, o)
            continue
        r = R.random(); mat = roof_like(h)
        if f in (105,): r = max(r, .45)                        # (a lane: steps at the most)
        if n > 4 and r < .28: put('porchWood', 5 if n > 6 and R.random() < .5 else 3, dict(pcov=R.choice(['yes', 'yes', 'terrace', 'no']), pdeco=R.choice(['bench', 'barrels', 'wood', 'pots']), prail=R.choice(['yes', 'no']), rmat=mat))
        elif n > 4 and r < .42: put('postCanopy', 3, dict(pctop='stripes', col=R.choice(['red', 'blue', 'green', 'ochre'])))
        elif r < .72: put('stoneStoop', 3, dict(sstone=R.choice(['grey', 'sand', 'grey']), swall=R.choice(['yes', 'yes', 'no'])))
def ends_cut(h):
    """How much of a house's front its cut corners take, at each end."""
    f = h['front']; a, b = {'s': ('sw', 'se'), 'n': ('nw', 'ne'), 'e': ('ne', 'se'), 'w': ('nw', 'sw')}[f]; k = h.get('cuts') or {}; return k.get(a, 0), k.get(b, 0)
def roof_like(h):
    """What a porch's little roof is made of: tile only comes in its own red, so under tiles of another colour it is of shingle."""
    r = h['roof']; return 'shingle' if r.get('col') else r.get('rmat', 'tile')
mid = lambda q: (q[0] + q[2] / 2, q[1] + q[3] / 2)
front_boxes = lambda h: [(k, o, fr(h, u, -1, w, 1)) for k, u, w, o in h.get('door_', [])]
def in_the_way(h):
    """What before a house can't be walked on, in its own squares: a closed one's porch, any awning."""
    out = []
    for k, o, q in front_boxes(h):
        if k == 'postCanopy' or k == 'porchWood' and not h['room']: out.append(q)
        elif k == 'stoneStoop' and not h['room'] and o['swall'] == 'yes':      # (its two low walls)
            x, y, w, l = q; out += [(x, y, .24, l), (x + w - .24, y, .24, l)] if h['front'] in 'ns' else [(x, y, w, .24), (x, y + l - .24, w, .24)]
    return out
def life(C):
    """What people leave by their doors, and at the corner between the last house and the side street. A few things: they mustn't hide what can be used."""
    for h in HOUSES:
        f = h['radial'][0] if 'radial' in h else 0
        if h['room'] or h.get('kind') or f in (43.4, 105) or h['street'] == 'w5': continue
        R = random.Random('life' + h['name']); works = h['look']['q'] == 'works'; n = length(h); c = at_door(h) + .5; taken = [(u, u + w) for _, u, w, _ in h['door_']] + [(c - .9, c + .9)]
        stuff = ['crate', 'barrel', 'coal', 'sacks', 'woodpile', 'amphorae', 'dwOreHeap', 'bucket'] if works else ['flowerPlanter', 'bigPlanter', 'flowerPlanter', 'barrel', 'woodpile', 'sacks', 'fruitBasket', 'crate', 'flowerPlanter', 'cat']
        for u in range(n):
            x, y = place(h, *mid(fr(h, u, -.95, 1, 1)))
            if not any(a < u + .95 and u + .05 < b for a, b in taken) and R.random() < .3 and C.clear(x, y, .4, -.3) and not C.used(x, y): C.lay(R.choice(stuff), x, y, h['turn'])
        for e in h.get('ends', []):
            for v in [1.3 + k * 1.05 for k in range(depth(h) - 1)]:
                x, y = place(h, *{'e': (h['w'] + .75, v), 'w': (-.75, v), 's': (v, h['h'] + .75), 'n': (v, -.75)}[e])
                if R.random() < .45 and C.off_street(x, y, .15) and C.clear(x, y, .42, .1) and not C.used(x, y): C.lay(R.choice(stuff + ['bigPlanter'] * 3), x, y, h['turn'])

# ---- its drawings, straight
def outline(h):
    """What a house covers, as shapes: its wings, or the one with its corners cut off."""
    if not h.get('cuts'): return [box(h, v) for v in wings(h)]
    w, l = h['w'], h['h']; s = lambda k: h['cuts'].get(k, 0); p = [(s('nw'), 0), (w - s('ne'), 0), (w, s('ne')), (w, l - s('se')), (w - s('se'), l), (s('sw'), l), (0, l - s('sw')), (0, s('nw'))]
    return [[place(h, *q) for i, q in enumerate(p) if q != p[i - 1]]]
def chimneys(h):
    """Where they smoke, in the house's own squares."""
    return [(min(q[0] for q in boxes(p)) + p[1]['chx'], min(q[1] for q in boxes(p)) + p[1]['chy']) for p in h['parts'] if p[1].get('chim') == 'yes' and 'chx' in p[1]] if h.get('parts') else [(h['roof']['chx'], h['roof']['chy'])] if h['roof'].get('chim') else []
def nicks(h):
    """The corners cut off a house, to leave out of its picture (in its drawing's squares)."""
    out = []
    for key, s in (h.get('cuts') or {}).items():
        X, sx = (0, 1) if 'w' in key else (h['w'], -1); Y, sy = (0, 1) if 'n' in key else (h['h'], -1); k = s - WALL * 1.414 - .02; o = WALL + .02; out.append([(M + X - sx * o, M + Y - sy * o), (M + X + sx * (k + o), M + Y - sy * o), (M + X - sx * o, M + Y + sy * (k + o))])      # (no further out than its wall: there are steps right beside)
    return out
def cuts(h, roof=False): return [[M + a - WALL, M + b - WALL, c + 2 * WALL, d + 2 * WALL] for a, b, c, d in wings(h)] + [[M + x - .05, M + y - .05, a + .1, b + .1] for k, o, (x, y, a, b) in front_boxes(h)]
def docs(h):
    """A closed house, all in one; an open one: its floor with what it holds, and its roof."""
    w, l = h['w'], h['h']; dw, dh = w + 2 * M, l + 2 * M; t, wh, wv = ['.'] * (dw * dh), ['.'] * (dw * (dh + 1)), ['.'] * ((dw + 1) * dh); lk, inn, mat = {}, [], h['wall']
    if h['room']:
        r = ROOMS[h['room']]
        for y in range(l):
            for x in range(w): t[(y + M) * dw + x + M] = r['floor'][y][x]
        for y in range(l + 1):
            for x in range(w): wh[(y + M) * dw + x + M] = r['wh'][y][x]
        for y in range(l):
            for x in range(w + 1): wv[(y + M) * (dw + 1) + x + M] = r['wv'][y][x]
        inn = [path(o['st'], o['w'], [(x + M, y + M) for x, y in o['pts']], **{k: v for k, v in o.items() if k not in ('k', 'st', 'w', 'pts')}) if o.get('k') == 'r' else
               ob(o['t'], o['x'] + M, o['y'] + M, o['r'], **{k: v for k, v in o.items() if k not in ('t', 'x', 'y', 'r')}) for o in r['things']]
    else:
        own = {(xx, yy): i for i, p in enumerate(h['parts']) for x, y, a, b in boxes(p) for yy in range(y, y + b) for xx in range(x, x + a)}
        for (x, y), i in own.items():                          # walls round each part, with windows in the ones that look out
            t[(y + M) * dw + x + M] = 'b'
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if own.get((x + dx, y + dy)) == i: continue
                m = 'W' if (x + dx, y + dy) not in own and (x * 7 + y * 13 + h['n'] * 5) % 11 % 5 in (1, 3) and (x if dy else y) % 2 else mat
                if dx: wv[(y + M) * (dw + 1) + x + M + (dx > 0)] = m
                else: wh[(y + M + (dy > 0)) * dw + x + M] = m
        for key, s in (h.get('cuts') or {}).items():
            X, sx = (0, 1) if 'w' in key else (w - 1, -1); Y, sy = (0, 1) if 'n' in key else (l - 1, -1)
            for k in range(s):
                wh[(M + (0 if 'n' in key else l)) * dw + X + k * sx + M] = '.'; wv[(Y + k * sy + M) * (dw + 1) + M + (0 if 'w' in key else w)] = '.'; lk[f'd{X + (s - 1 - k) * sx + M},{Y + k * sy + M}'] = dict(dg=1 if key in ('nw', 'se') else 2, dm=mat)
            if s == 2: t[(Y + M) * dw + X + M] = '.'
    for s, x, y in h['doors']:
        if s in 'ew': wv[(int(y) + M) * (dw + 1) + M + int(x)] = '.' if h['room'] else 'D'
        else: wh[(M + int(y)) * dw + int(x) + M] = '.' if h['room'] else 'D'
    tops = []
    for p in h.get('parts') or [(None, h['roof'], None)]:
        o = dict(p[1]); kind = o.pop('t', 'roofPoly')
        if p[0] is None: tops.append(ob(kind, M, M, w=w, h=l, **(dict(rr=wings(h), rw=w, rh=l) if kind == 'roofPoly' else {}), **o)); continue
        q = boxes(p); x0, y0 = min(a[0] for a in q), min(a[1] for a in q); x1, y1 = max(a[0] + a[2] for a in q), max(a[1] + a[3] for a in q); tops.append(ob(kind, M + x0, M + y0, w=x1 - x0, h=y1 - y0, rr=[[a[0] - x0, a[1] - y0, a[2], a[3]] for a in q], rw=x1 - x0, rh=y1 - y0, lsh=p[2], **o))
    def before_(**k): return [ob(kind, M + x, M + y, QUARTER[h['front']], w=n, h=1, **dict(o, **(k if kind == 'porchWood' else {}))) for (kind, u, n, o), (_, _, (x, y, a, b)) in zip(h.get('door_', []), front_boxes(h))]
    if not h['room']: return [doc(dw, dh, t, wh, wv, tops + before_(), lk=lk, nols=1)]
    porch = [o for o in before_() if o['t'] == 'porchWood']; roofs = doc(dw, dh, objs=tops + porch, nols=1); q = UP.get(h['room'])
    if not q: return [doc(dw, dh, t, wh, wv, inn + before_(pcov='no'), nols=1), roofs]
    ground = doc(dw, dh, t, wh, wv, inn + [stair_path(s) for s in q['stairs'] if s[5] == 0] + before_(pcov='no'), nols=1, levels=levels(q['floors'], q['stairs']))
    return [ground, roofs, doc(dw, dh, objs=tops[:1] + porch, nols=1)]      # (and the roof without its terrace, which is a floor)
def levels(floors, stairs): return [f.level(f'F{i + 1}', [s for s in stairs if s[5] == i + 1]) for i, f in enumerate(floors)]
def upstairs(h):
    """The drawings of the floors above: {name: (job, the box it is cut to, in the house's squares)}. 1, 2: the floors; 1-<name>: as they come
    to be; t, t-<name>: the terrace, with what stands on it (the second drawing of two: the flat roof, and over it the floor's things)."""
    base_, out = docs(h)[0], {}; out_there = lambda f: [o for o in f.o if ter and ter[0][0] <= o[1] < ter[0][0] + ter[0][2] and ter[0][1] <= o[2] < ter[0][1] + ter[0][3] - .3]; q = UP[h['room']]; opt = dict(px=BIG, holes='clear', shadow='floor', bg='none', people=False); ter = TERRACE.get(h['room'])
    for name, floors in looks(h['room']).items():
        d = dict(base_, levels=levels(floors, q['stairs'])); tail = '-' + name if name else ''
        for i in range(len(floors)):
            if name and vars(floors[i]) == vars(q['floors'][i]): continue
            out[f'{i + 1}{tail}'] = [dict(doc=d, opt=dict(opt, floor=i + 1))]
        if ter and not (name and out_there(floors[0]) == out_there(q['floors'][0])): out[f't{tail}'] = [terrace_job(h, dict(opt=dict(px=BIG, floor=0, layer='roof', bg='none'))), dict(doc=d, opt=dict(opt, floor=1))]
    return out
def terrace_job(h, how):
    g = docs(h); q = UP[h['room']]; return dict(how, doc=dict(g[0], objects=g[1]['objects'] if 'opt' in how else g[0]['objects'], levels=levels(shut_out(q['floors'], q['doors']), q['stairs'])), **({} if 'opt' in how else dict(roof=g[1]['objects'][1])))
def spread(h, key):
    """Which squares of a house one of those pictures covers."""
    t = TERRACE.get(h['room']); return [(0, 0, h['w'], h['h'])] if not t else [t[0]] if key[0] == 't' else list(t[1]) if isinstance(t[1][0], tuple) else [t[1]]

# ---- the ground behind
SIZES = {'pergola': (3, 2), 'dwBarrelStack': (2, 2), 'slagHeap': (3, 3)}
KINDS = {'west': lambda r: [3, 3 + 3 * r, 3 + 2 * r, 1, 2 - 2 * r], 'works': lambda r: [2, 1, 2, 6, 2 - r], 'north': lambda r: [2, 4, 3, 1, 1]}      # how often: a vegetable garden, a garden, a paved yard, a working one, hens
DIRT = {'veg': 'e', 'garden': 'e', 'patio': 'a', 'work': 'q', 'hens': 'd'}
def square_(x, y, w, h, o): c, s = math.cos(rad(o)), math.sin(rad(o)); return [(x + a * c - b * s, y + a * s + b * c) for a, b in ((-w / 2, -h / 2), (w / 2, -h / 2), (w / 2, h / 2), (-w / 2, h / 2))]
def end_depth(h, side):
    """How deep a house is at one of its ends."""
    if not h.get('parts') or h['room']: return depth(h)
    n = length(h); u = 0 if side in 'wn' else n
    return max([v + d for v in range(depth(h)) for d in [1] if any(a <= x < a + c and b <= y < b + e for a, b, c, e in wings(h) for x, y, _, _ in [fr(h, min(u, n - 1), v, 1, 1)])], default=depth(h))
def yards(C):
    """Behind each house, a slice of ground walled off from the next one's."""
    C.SIZE.update(SIZES); done = []
    def put(t, x, y, o): q = round(o / 90); C.lay(t, x, y, o - 90 * q, q % 4)
    for r_, to in C.ROWS:
        if not to: continue
        ends = []
        for h in r_:
            f, b = h['radial']; a0, a1 = h['slice']
            if h.get('kind') in ('foundry', 'glass'): ends.append((a0, a1, f - depth(h) if h['kind'] == 'foundry' else to, h)); continue
            s = 1 if to > b else -1; R = random.Random('ground' + h['name']); rich = C.wealth(h); kind = R.choices(list(DIRT), KINDS[h['look']['q']](rich))[0]; start = f + s * 2.6 if h.get('parts') and not h['room'] else b - s * .3
            C.YARDS.append((sector(min(start, to), max(start, to), a1, a0), DIRT[kind])); ends.append((a0, a1, b, h)); own = [q for q in outline(h)]
            def fits(x, y, w, l, o):
                p = square_(x, y, w, l, o)
                for px, py in p:
                    r, a = polar(px, py)
                    if not (min(f, to) + .1 < r < max(f, to) - (.55 if to in C.FOOT else .25)) or not a1 + .22 / r * 57.3 < a < a0 - .22 / r * 57.3: return False
                return all(apart(p, e) > .12 for e in own) and all(apart(p, e) > .06 for e in done[-40:])
            few = lambda *t: (R.choice(t), 1)
            if h['room'] == 'dyers': continue                  # (their cloth hangs there)
            for t, n in {'veg': [('veggiePatch', 2), few('scarecrowSmall', 'beehive', 'bucket', 'wheelbarrow'), few('chickens', 'barrel'), ('berryBush', 1), ('flowerPatch', 1)],
                         'garden': [few('pergola', 'tree', 'treeA'), few('gardenBench', 'elBirdbath'), ('flowerPatch', 3), ('bush', 1), ('berryBush', 1), ('tree', 1)],
                         'patio': [few('tableBenches', 'pergola', 'tableBenches'), few('clothesline', 'well'), ('bigPlanter', 1), ('flowerPlanter', 2), ('barrel', 1)],
                         'work': [few('plankStack', 'dwBarrelStack', 'plankStack')] + [few('woodpile', 'coal', 'crate', 'barrel', 'dwOreHeap', 'sacks', 'amphorae', 'plankStack') for _ in range(6)] + [few('wheelbarrow', 'bucket')],
                         'hens': [('chickenCoop', 1), ('chickens', 2), few('trough', 'hayFeeder'), few('haybale', 'woodpile'), ('barrel', 1), ('bucket', 1)]}[kind]:
                w, l = C.SIZE.get(t, (1, 1)); w, l = (1.5, 1.5) if t in ('tree', 'treeA') else (w - .1, l - .1) if w > 1 else (.8, .8)
                for _ in range(n):
                    for i in range(60):
                        x, y = at(R.uniform(min(f + s * 2.6, to), max(f + s * 2.6, to)), R.uniform(a1, a0)); o = h['turn'] + R.choice([0, 90])
                        if not fits(x, y, w, l, o): continue
                        if t in ('tree', 'treeA', 'bush', 'berryBush'): C.grow(t, x, y, **({} if t[0] == 't' else dict(r=R.randrange(4))))
                        else: put(t, x, y, o)
                        done.append(square_(x, y, w, l, o)); break
        s = 1 if to > ends[0][2] else -1
        def edge(e, first):
            """Where the wall at the end of a row starts: at the back of the house there, however deep it is."""
            h = e[3]; return e[2] if h.get('kind') else h['radial'][0] + s * end_depth(h, AWAY[low_end(h)] if first else low_end(h))
        pairs = [(ends[0][0], edge(ends[0], True))] + [(p[1], (min if s > 0 else max)(p[2], q[2])) for p, q in zip(ends, ends[1:])] + [(ends[-1][1], edge(ends[-1], False))]
        for i, (a, b) in enumerate(pairs):
            end = C.FOOT.get(to, to) if i in (0, len(pairs) - 1) else to
            if abs(end - b) > .4: C.fence(at(b - s * .1, a), at(end, a))
def grounds(C):
    """The foundry's yard and the glassworks', and the two courts that neighbours share."""
    kind = lambda k: next(h for h in HOUSES if h.get('kind') == k)
    def layer(h):
        def spot(u, v): return place(h, *fr(h, u, v, 0, 0)[:2])
        def put(t, u, v, o=0): q = round((h['turn'] + o) / 90); C.lay(t, *spot(u, v), h['turn'] + o - 90 * q, q % 4)
        return spot, put
    spot, put = layer(kind('foundry')); C.YARDS.append(([spot(4, 7), spot(12.9, 7), spot(12.9, 14.9), spot(-.1, 14.9), spot(-.1, 13)], 'q'))
    for q in (('slagHeap', 7, 12.4), ('trDwWagon', 6.9, 9.4, 90), ('dwOreHeap', 5.6, 13.9), ('plankStack', 9.4, 13.6, 90), ('dwOreHeap', 11.8, 13.3, 10), ('dwOreHeap', 12.4, 12.6), ('barrel', 10.7, 12.7), ('coal', 5.6, 10.9), ('coal', 8.7, 10.8, 20)): put(*q)
    g = kind('glass'); spot, put = layer(g); C.YARDS.append(([spot(-.1, 5), spot(7, 5), spot(7, 11), spot(-.1, 11)], 'a')); C.fence(spot(.02, 6), spot(.02, 10))
    for q in (('sacks', .9, 6.7), ('sacks', 1.8, 6.6, 15), ('woodpile', .8, 9.3), ('woodpile', 1.8, 9.4), ('amphorae', 4.9, 6.7), ('well', 3.2, 8.1), ('crate', 5.3, 9.3, 8)): put(*q)
    # behind the street's houses, by the glassworks: the workshops' court, with its gap in the wall
    a0, a1 = C.lim('avS', -1, 77.85), g['slice'][0]; lo = C.lim('avS', -1, 71.5); C.COURTS['workshops'] = [(sector(71.5, 77.85, a1, lo), 'a')]
    gate = a1 + 57.3 * 1.75 / 71.5; C.fence(at(71.5, lo), at(71.5, gate)); C.fence(at(71.5, lo), at(77.85, a0)); C.fence(at(77.85, a0), at(77.85, a1)); mid_ = (lo + a1) / 2
    for t, r, d, o in (('well', 73.3, .9, 0), ('tableBenches', 76.3, .55, 0), ('clothesline', 74.7, 1.1, 90), ('bigPlanter', 77.1, -1.6, 0), ('flowerPlanter', 72.3, 1.6, 0), ('barrel', 77.2, 1.75, 0)): put_at(C, t, r, mid_ + d * 57.3 / r, mid_ + o)
    # between the houses by the gate and the inn's yard: the west quarter's
    C.COURTS['capgate'] = [(sector(98.4, 114.3, .7, 4.15), 'a')]
    for t, r, a, o in (('well', 101, 3.3, 0), ('clothesline', 104.2, 3.0, 90), ('tableBenches', 106.7, 3.1, 0), ('bigPlanter', 99.7, 1.4, 0), ('flowerPlanter', 107.6, 1.75, 0), ('barrel', 99.6, 3.85, 0)): put_at(C, t, r, a, a + o)
def put_at(C, t, r, a, o): q = round(o / 90); C.lay(t, *at(r, a), o - 90 * q, q % 4)

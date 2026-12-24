"""The floors over the capital's open houses (docs/capital-acabado.md, v0.114): what is up there, square by square, as if the house
stood straight; and what each house changes on its ground floor to make room for the stair is in rooms.json. homes.py puts them in the
house's drawing, city.py in the game.

F is one floor: squares ('ð' a hole, ',' nothing), walls, gaps for doors, things. UP[room] tells a house's:
  floors   F, from the first up. A terrace (homes.TERRACE) is on the first one: what stands on it is told there too
  stairs   (x, y, w, h, the way up, the storey it starts from), in squares
  doors    (the side it opens to, x, y, storey), besides the ones in rooms.json; which of those give onto a street from up here: `sills`
  gallery  the holes it looks down through, besides the stairs'
  alts     {name: a function that changes the floors}: the same floors as they are after something has happened
"""
import copy, json
from PIL import Image, ImageDraw
from town import ob, path, M, BIG, PX, T
class F:
    def __init__(s, w, h): s.w, s.h = w, h; s.t = [[','] * w for _ in range(h)]; s.wh = [['.'] * w for _ in range(h + 1)]; s.wv = [['.'] * (w + 1) for _ in range(h)]; s.o, s.holes = [], []
    def fill(s, x, y, w, h, c):
        for b in range(y, y + h):
            for a in range(x, x + w): s.t[b][a] = c
        return s
    def hole(s, x, y, w, h): s.holes.append((x, y, w, h)); return s.fill(x, y, w, h, 'ð')
    def across(s, y, x0, x1, c):
        for x in range(x0, x1): s.wh[y][x] = c
        return s
    def down(s, x, y0, y1, c):
        for y in range(y0, y1): s.wv[y][x] = c
        return s
    def box(s, x, y, w, h, c): return s.across(y, x, x + w, c).across(y + h, x, x + w, c).down(x, y, y + h, c).down(x + w, y, y + h, c)
    def put(s, c, *q):
        """Windows ('W') or gaps ('.'): 'h' a stretch of a wall across, 'v' of one down, at x, y."""
        for k, x, y in q: (s.wh if k == 'h' else s.wv)[y][x] = c
        return s
    win = lambda s, *q: s.put('W', *q)
    gap = lambda s, *q: s.put('.', *q)
    def add(s, *things):
        """(what, x, y, turn, options)"""
        for t, x, y, *r in things: s.o.append((t, x, y, r[0] if r and not isinstance(r[0], dict) else 0, r[-1] if r and isinstance(r[-1], dict) else {}))
        return s
    def out(s, *what): s.o = [o for o in s.o if o[0] not in what and (o[0], o[1], o[2]) not in what]; return s
    def level(s, name, stairs=()):
        """As the Cartographer wants it, with an empty margin round it. stairs: the ones that start here."""
        W, H = s.w + 2 * M, s.h + 2 * M; t, wh, wv = [','] * (W * H), ['.'] * (W * (H + 1)), ['.'] * ((W + 1) * H)
        for y in range(s.h): t[(y + M) * W + M:(y + M) * W + M + s.w] = s.t[y]; wv[(y + M) * (W + 1) + M:(y + M) * (W + 1) + M + s.w + 1] = s.wv[y]
        for y in range(s.h + 1): wh[(y + M) * W + M:(y + M) * W + M + s.w] = s.wh[y]
        return dict(name=name, w=W, h=H, terrain=''.join(t), wh=''.join(wh), wv=''.join(wv), lk={}, el='0' * (W * H), ck='0' * (W * H), fog='', objects=[ob(t, x + M, y + M, r, **k) for t, x, y, r, k in s.o] + [stair_path(q) for q in stairs])
WAY = {'n': (0, -1), 's': (0, 1), 'e': (1, 0), 'w': (-1, 0)}
def ends(q):
    """The foot and the head of a stair, in squares."""
    x, y, w, h, up, lo = q; dx, dy = WAY[up]; cx, cy = x + w / 2, y + h / 2; return (cx - dx * w / 2, cy - dy * h / 2), (cx + dx * w / 2, cy + dy * h / 2)
def stair_path(q): return path('stairPathL', .9, [(a + M, b + M) for a, b in ends(q)], ps='walls', sm=0)
UP = {}

# ---- the inn: a corridor with a guest's room, Berta's, the pantry, and your room over the fireplace; and its terrace
f = F(12, 11).fill(4, 0, 8, 6, '1').fill(6, 6, 6, 5, '1').hole(11, 6, 1, 4)
f.box(4, 0, 8, 6, 'z').box(6, 6, 6, 5, 'z').across(6, 11, 12, '.').down(11, 6, 10, 'z').across(10, 11, 12, 'z').across(4, 4, 12, 'z').down(7, 0, 4, 'z').down(10, 0, 4, 'z')
f.win(('h', 5, 0), ('h', 8, 0), ('h', 11, 0), ('v', 12, 5), ('h', 8, 11), ('v', 6, 9)).gap(('h', 5, 4), ('h', 8, 4), ('h', 10, 4), ('h', 8, 6), ('v', 4, 5))
f.add(('bedInn', 4, 0), ('bedInn', 6, 0), ('nightstand', 5, 0), ('washStand', 4, 3, 3), ('chest', 6, 3, 1),
      ('bedDouble', 7, 0), ('dresser', 9, 1, 1), ('washStand', 9, 3, 1), ('chest', 7, 3, 3),
      ('pantryJars', 10, 0), ('barrel', 11, 2, 1), ('sacks', 11, 1), ('crate', 10, 1),
      ('bedDouble', 8, 9, 2), ('nightstand', 7, 10, 2), ('rugRound', 8, 7), ('armchair', 6.05, 6.35, 3), ('desk', 10, 8, 1), ('chair', 9, 8, 1), ('wardrobe', 9, 6), ('coatRack', 11, 10, 2), ('washStand', 10, 10, 2))
UP['inn'] = dict(floors=[f], stairs=[(11, 6, 1, 4, 'n', 0)], doors=[('n', 5.5, 4, 1), ('n', 8.5, 4, 1), ('s', 8.5, 6, 1), ('w', 4, 5.5, 1)])

# ---- the house against the terrace: below, one room; above, a whole floor level with the high street
f = F(7, 6).fill(0, 0, 7, 6, 'b').hole(1, 5, 4, 1).box(0, 0, 7, 6, 'p').win(('v', 0, 2), ('h', 2, 0), ('h', 5, 6), ('v', 7, 3)).gap(('v', 7, 1))
f.add(('bed', 0, 0), ('chest', 1, 0), ('tsq', 2, 2), ('chair', 1, 2, 1), ('chair', 3, 2, 3), ('shelf', 4, 0, 0, dict(w=2)), ('coatRack', 6, 4, 1), ('sacks', 0, 4), ('rugRound', 4.5, 1.2))
UP['cross'] = dict(floors=[f], stairs=[(1, 5, 4, 1, 'e', 0)], doors=[], sills=[1])

# ---- Ines: her room behind the shop's roof, with the wheel she spins at; and the terrace where the cloth dries
f = F(6, 6).fill(2, 0, 4, 6, 'b').hole(2, 1, 1, 4).box(2, 0, 4, 6, 'z').win(('h', 4, 0), ('v', 6, 1)).gap(('v', 2, 5))
f.add(('bed', 5, 0), ('nightstand', 4, 0), ('chest', 5, 2, 1), ('spinningWheel', 4.6, 3.3), ('stool', 3.6, 3.3), ('dressForm', 5, 5, 2), ('fabricBolts', 4, 5, 2), ('rugRound', 3.8, 1.4),
      ('clothesline', .1, 1.4, 1, dict(w=3)), ('flowerPlanter', .3, 4.7))
UP['cloth'] = dict(floors=[f], stairs=[(2, 1, 1, 4, 'n', 0)], doors=[('w', 2, 5.5, 1)])

# ---- Wick's: two beds, and the terrace from which he looks over his lamps
f = F(5, 8).fill(0, 3, 5, 5, 'b').hole(1, 7, 3, 1).box(0, 3, 5, 5, 'z').win(('v', 5, 4), ('v', 0, 6)).gap(('h', 3, 3))
f.add(('bed', 4, 5, 2), ('coatRack', 4, 3, 1), ('bed', 1, 3, 0), ('stool', 2, 3), ('rugRound', 2.2, 4.6), ('lantern', 2, 3),
      ('bench', 1, .3), ('lantern', 3.1, .3), ('bucket', .3, 1.8))
def nit_gone(q): q[0].out(('stool', 2, 3), ('lantern', 2, 3)); q[0].add(('chest', 2, 3))
UP['home'] = dict(floors=[f], stairs=[(1, 7, 3, 1, 'w', 0)], doors=[('n', 3.5, 3, 1)], alts=dict(empty=nit_gone))

# ---- the bell tower: Brother Aum's room, and over it the bells, open on its four sides
f = F(5, 6).fill(0, 0, 5, 6, 'b').hole(0, 1, 1, 4).box(0, 0, 5, 6, 'p').win(('h', 2, 0), ('v', 5, 0), ('h', 2, 6))
f.add(('monkCot', 3, 1.3), ('nightstand', 3, 3.3), ('desk', 1.4, 5, 2), ('stool', 1.7, 4.1), ('bookPile', 3.3, 5), ('prayerRug', 1.6, 1.6))
g = F(5, 6).fill(0, 0, 5, 6, 'a').hole(4, 1, 1, 4).box(0, 0, 5, 6, 'p').gap(('h', 1, 0), ('h', 3, 0), ('h', 1, 6), ('h', 3, 6), ('v', 0, 1), ('v', 0, 4), ('v', 5, 0), ('v', 5, 5))
g.add(('pigeonCage', 0, 0), ('lantern', 0, 5))
UP['bell'] = dict(floors=[f, g], stairs=[(0, 1, 1, 4, 'n', 0), (4, 1, 1, 4, 's', 1)], doors=[])

# ---- Lorne: the reading room, over the shop
f = F(5, 6).fill(0, 0, 5, 6, 'b').hole(1, 5, 3, 1).box(0, 0, 5, 6, 'z').win(('h', 1, 0), ('h', 4, 0), ('v', 0, 1), ('v', 5, 1), ('v', 5, 4))
f.add(('archiveReadDesk', 1.8, 1.6), ('chair', 2, 3, 0), ('armchair', 0, 0, 3), ('shelf', 4, 2, 1, dict(w=2)), ('shelf', 0, 2, 3, dict(w=2)), ('bookPile', 0, 4, 3), ('globeStand', 4, 0), ('candStand', 1, 0), ('bookPile', 3, 0))
UP['books'] = dict(floors=[f], stairs=[(1, 5, 3, 1, 'e', 0)], doors=[])

# ---- Hanna: the dough rises by the oven's chimney; the terrace has her chairs
f = F(5, 6).fill(0, 2, 5, 4, '1').hole(4, 2, 1, 3).box(0, 2, 5, 4, 'z').win(('v', 0, 3), ('h', 2, 6)).gap(('h', 2, 2))
f.add(('bed', 0, 2, 0), ('nightstand', 1, 2), ('doughTable', 0, 4.2, 0), ('breadBasket', 2.1, 5, 2), ('sacks', 3, 2.05),
      ('tround', .6, .5), ('chair', 1.6, .5, 3), ('breadBasket', 3.6, .2))
UP['baker'] = dict(floors=[f], stairs=[(4, 2, 1, 3, 's', 0)], doors=[('n', 2.5, 2, 1)])

# ---- Sefa: the loft where her herbs dry, and the jars of water, one a week
f = F(5, 5).fill(0, 0, 5, 5, '2').hole(4, 1, 1, 3).box(0, 0, 5, 5, 'z').win(('v', 0, 1), ('h', 2, 5))
f.add(('bed', 0, 3, 0), ('nightstand', 1, 4, 2), ('herbBundles', 0, 0), ('herbBundles', 2, 0), ('mortar', 2, 4), ('rugRound', 1.6, 2.2), ('tsq', 3, 4, 2))
UP['herbs'] = dict(floors=[f], stairs=[(4, 1, 1, 3, 'n', 0)], doors=[])

# ---- Sorrel: her home, and a terrace by the city wall
f = F(6, 7).fill(0, 3, 6, 4, 'b').hole(2, 6, 3, 1).box(0, 3, 6, 4, 'z').win(('v', 0, 4), ('v', 6, 4), ('h', 5, 7)).gap(('h', 3, 3))
f.add(('bed', 5, 3), ('nightstand', 4, 3), ('wardrobe', 0, 3), ('tround', 2, 4.4), ('chair', 3, 4.4, 3), ('coatRack', 5, 6, 1), ('chest', 5, 5, 1),
      ('bench', 1, .3), ('grindstone', 4.6, .5))
def sheets(q): q[0].out('bed', 'tround', 'chair', 'nightstand', 'coatRack', 'grindstone').add(('sheetBed', 5, 3), ('sheetTable', 2, 4.4), ('sheetChair', 3, 4.4, 3), ('sheetChair', 4, 3))
UP['cutler'] = dict(floors=[f], stairs=[(2, 6, 3, 1, 'w', 0)], doors=[('n', 3.5, 3, 1)], alts=dict(sheets=sheets))

# ---- Linnet: her room over the loom, with a chair for her and one for whoever came on Sundays
f = F(6, 5).fill(0, 0, 6, 5, '1').hole(2, 4, 3, 1).box(0, 0, 6, 5, 'z').win(('h', 1, 0), ('h', 4, 0), ('v', 0, 1), ('v', 6, 1), ('v', 0, 4))
f.add(('bed', 0, 0), ('nightstand', 1, 0), ('dresser', 5, 0), ('fleece', 5, 2), ('rugRound', 2.6, 1.6), ('fabricBolts', 0, 3, 3), ('candStand', 3, 0), ('chair', 2.25, 1.55, 1), ('chair', 3.7, 1.55, 3))
def turned_away(q): q[0].out(('chair', 3.7, 1.55)); q[0].add(('chair', 4.6, 3, 1))
UP['weaver'] = dict(floors=[f], stairs=[(2, 4, 3, 1, 'e', 0)], doors=[], alts=dict(away=turned_away))

# ---- Corm: half a loft, where the wood dries, open over the workshop
f = F(5, 6).fill(0, 0, 5, 3, 'b').hole(0, 2, 1, 1).hole(0, 3, 5, 3).box(0, 0, 5, 6, 'z').win(('h', 1, 0), ('h', 4, 0), ('v', 0, 1), ('v', 0, 4), ('v', 5, 1), ('v', 5, 4), ('h', 1, 6), ('h', 4, 6))
f.add(('plankStack', 1, 0), ('plankStack', 3, 0), ('plankStack', 4, 1, 1), ('chair', 2, 1.7, 1), ('bucket', 2.9, 1.3))
UP['joiner'] = dict(floors=[f], stairs=[(0, 2, 1, 3, 'n', 0)], doors=[], gallery=[(0, 3, 5, 3)])

def shut_out(floors, doors):
    """The same floors with a door's mark where one gives onto the terrace: the Cartographer opens the parapet before it."""
    out = copy.deepcopy(floors)
    for s, x, y, lv in doors: (out[lv - 1].wh if s in 'ns' else out[lv - 1].wv)[int(y)][int(x)] = 'D'
    return out
def looks(room):
    """A house's floors as they are, and as they come to be: {'': [F], name: [F]}."""
    q = UP[room]; out = {'': q['floors']}
    for k, fn in q.get('alts', {}).items(): c = copy.deepcopy(q['floors']); fn(c); out[k] = c
    return out

# ---- the pictures, cut out: a stair's hole gets its depth, and one that looks onto the room below a little shade
MARGIN = .15                                                   # what a floor's picture shows round its squares: half its walls
def cut_out(files, area, room, lv, terrace):
    """A floor's picture, straight: `files` drawn one over the other, kept only where the floor is (area, in the house's squares)."""
    ims = [Image.open(f).convert('RGBA') for f in files]; im = ims[0]
    for o in ims[1:]: im.alpha_composite(o.crop((0, 0, *im.size)))
    P = lambda v: round((v + M) * BIG); x0, y0 = min(q[0] for q in area), min(q[1] for q in area); x1, y1 = max(q[0] + q[2] for q in area), max(q[1] + q[3] for q in area)
    if room == 'herbs': jars(im)
    if room == 'bell' and lv == 2: parapets(im)
    keep = Image.new('L', im.size); d = ImageDraw.Draw(keep)
    for x, y, w, h in area: d.rectangle([P(x - MARGIN), P(y - MARGIN), P(x + w + MARGIN) - 1, P(y + h + MARGIN) - 1], fill=255)
    if not terrace:
        dark = Image.new('RGBA', im.size); k = ImageDraw.Draw(dark); q = UP[room]
        for x, y, w, h in q.get('gallery', []): k.rectangle([P(x), P(y), P(x + w) - 1, P(y + h) - 1], fill=(8, 5, 14, 70))
        for s in q['stairs']:
            if s[5] != lv - 1: continue
            (ax, ay), (bx, by) = ends(s); x, y, w, h = s[:4]; n = 48      # (from its head, just under the floor, down to its foot)
            for i in range(n):
                a, b = i / n, (i + 1) / n; c = (8, 5, 14, int(165 * (1 - a) ** 1.15)); px0, px1 = (ax + (bx - ax) * a, ax + (bx - ax) * b); py0, py1 = (ay + (by - ay) * a, ay + (by - ay) * b)
                k.rectangle([P(min(px0, px1)), P(y), P(max(px0, px1)) - 1, P(y + h) - 1] if ay == by else [P(x), P(min(py0, py1)), P(x + w) - 1, P(max(py0, py1)) - 1], fill=c)
        dark.alpha_composite(im); im = dark
    im.putalpha(Image.composite(im.getchannel('A'), Image.new('L', im.size), keep)); g = MARGIN
    out = im.crop((P(x0 - g), P(y0 - g), P(x1 + g), P(y1 + g))); return out.resize((round((x1 - x0 + 2 * g) * PX), round((y1 - y0 + 2 * g) * PX)), Image.LANCZOS), (x0 - g, y0 - g, x1 - x0 + 2 * g, y1 - y0 + 2 * g)

def jars(im):
    """Sefa's water from the fountain, a jar a week, each a little darker than the last."""
    d = ImageDraw.Draw(im); Q = lambda v: (v + M) * BIG
    for i, c in enumerate([(150, 205, 224), (142, 190, 200), (134, 172, 168), (122, 150, 132), (106, 124, 98), (84, 92, 72)]):
        x, y, r = Q(3.24 + i % 3 * .26), Q(4.34 + i // 3 * .32), BIG * .1; d.ellipse([x - r + 4, y - r + 6, x + r + 5, y + r + 7], fill=(30, 18, 12, 255)); d.ellipse([x - r, y - r, x + r, y + r], fill=(228, 236, 238, 255), outline=(28, 22, 24, 255), width=2); k = r * .72
        d.ellipse([x - k, y - k, x + k, y + k], fill=c + (255,)); d.ellipse([x - k * .6, y - k * .65, x - k * .1, y - k * .2], fill=tuple(min(255, v + 50) for v in c) + (255,))
def open_sides(f):
    """The gaps in the walls round a floor: ('h' or 'v', x, y)."""
    return [('h', x, y) for y in (0, f.h) for x in range(f.w) if f.wh[y][x] == '.'] + [('v', x, y) for x in (0, f.w) for y in range(f.h) if f.wv[y][x] == '.']
def parapets(im):
    """The belfry's openings: a low wall of stone in each, thinner and darker than the pillars'."""
    d = ImageDraw.Draw(im); Q = lambda v: round((v + M) * BIG)
    for k, x, y in open_sides(UP['bell']['floors'][1]):
        a = (x + .13, y - .09, x + .87, y + .09) if k == 'h' else (x - .09, y + .13, x + .09, y + .87); d.rectangle([Q(v) for v in a], fill=(26, 24, 28, 255)); d.rectangle([Q(a[0]) + 3, Q(a[1]) + 3, Q(a[2]) - 3, Q(a[3]) - 3], fill=(104, 103, 106, 255))
        for i in (1, 2): d.line([(Q(a[0] + (a[2] - a[0]) * i / 3), Q(a[1])), (Q(a[0] + (a[2] - a[0]) * i / 3), Q(a[3]))] if k == 'h' else [(Q(a[0]), Q(a[1] + (a[3] - a[1]) * i / 3)), (Q(a[2]), Q(a[1] + (a[3] - a[1]) * i / 3))], fill=(58, 56, 62, 255), width=2)

# ---- what is solid up there, in the house's squares: walls, rails, furniture, parapets
def walls_of(f, doors=()):
    """The walls of a floor: [x, y, wide, long]. (A window stops you like the wall it is in.)"""
    out = []
    for y, line in enumerate(f.wh):
        x = 0
        while x < f.w:
            a = x
            while x < f.w and line[x] != '.': x += 1
            if x > a: out.append((a - .1, y - .1, x - a + .2, .2))
            x += 1
    for x in range(f.w + 1):
        y = 0
        while y < f.h:
            a = y
            while y < f.h and f.wv[y][x] != '.': y += 1
            if y > a: out.append((x - .1, a - .1, .2, y - a + .2))
            y += 1
    return out
def rails(q, above):
    """A stair's sides, and its end that isn't open: the head where you go up from, the foot where you come up to."""
    x, y, w, h, up, _ = q; b, dx = .1, .05; (fx, fy), (hx, hy) = ends(q); ex, ey = (fx, fy) if above else (hx, hy)
    if up in 'ns': return [(x - dx, y, b, h), (x + w - dx, y, b, h), (x, ey - dx, w, b)]
    return [(x, y - dx, w, b), (x, y + h - dx, w, b), (ex - dx, y, b, h)]

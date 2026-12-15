"""What blocks what, for Dungeon Cartographer objects and floors. Shared by compose.py and convert.py.

Three kinds of solid:
  TALL (0): blocks walking and magic (trees, boulders, walls, buildings). Gives cover.
  LOW  (1): blocks walking, magic flies over it (small rocks, stumps, logs, water, chasms).
  LAVA (2): you can walk in it, but it burns (lava floor, lava rivers, lava pits and vents).
  ICE  (3): you can walk on it, but you slide (ice floors, frozen rivers).
Anything not listed is decoration you walk over (grass, reeds, pebbles, bones, cracks, ash).
"""
TALL, LOW, LAVA, ICE = 0, 1, 2, 3

# Floors.
TALL_FLOORS = set('wKLYZ90αβγδε')   # walls and stone blocks
LOW_FLOORS = set('pgáéÍ')           # the abyss and deep water
LAVA_FLOORS = set('h')
ICE_FLOORS = set('tÉπ')             # ice and glacier: slippery
SOLID_FLOORS = TALL_FLOORS | LOW_FLOORS  # what the composer keeps props off

# Rivers drawn as path strokes.
RIVER_KIND = {'lava': LAVA, 'river': LOW, 'stream': LOW, 'foul': LOW, 'frozen': ICE, 'chasm': LOW, 'blood': LOW, 'ichor': LOW}

# The Cartographer's natural size of each object in squares (w, h); stretchable ones may carry their own w and h.
FOOT = {
    'bareTree': (2, 2), 'bareTreeA': (2, 2), 'bareLobed': (2, 2), 'pine': (2, 2), 'barePineTop': (2, 2), 'treeA': (2, 2), 'tree': (2, 2),
    'lobed': (2, 2), 'lobedA': (2, 2), 'ruffle': (2, 2), 'cursedTree': (2, 2), 'cursedTreeA': (2, 2), 'cursedLobed': (2, 2), 'palm': (2, 2),
    'willowTop': (3, 3), 'bigRockA': (2, 2), 'sfBoulder': (2, 2), 'rockMesa': (2, 2), 'bigRockB': (2, 1), 'rockSlab': (2, 1),
    'ckFallRocks': (2, 2), 'hollowLog': (3, 1), 'log': (3, 1), 'columnFallen': (3, 1), 'fallenWillow': (2, 2), 'fallenPine': (2, 2),
    'swampGas': (2, 2), 'snowDrift': (2, 1), 'sfLavaCrack': (2, 1), 'sfAshDrift': (2, 1), 'embers': (1, 1), 'well': (2, 2),
}

# Object -> (kind, shape, size). Shapes: ('c', r) one circle of radius r squares at the centre;
# ('line', r) circles of radius r along the long side; ('pile', f) a circle of f * the shorter side.
SHAPE = {}
for t in ('bareTree', 'bareTreeA', 'bareLobed', 'pine', 'barePineTop', 'treeA', 'tree', 'lobed', 'lobedA', 'ruffle',
          'cursedTree', 'cursedTreeA', 'cursedLobed', 'palm'):
    SHAPE[t] = (TALL, 'c', .7)
SHAPE.update({
    'willowTop': (TALL, 'c', .9), 'bigRockA': (TALL, 'c', .78), 'sfBoulder': (TALL, 'c', .74), 'rockMesa': (TALL, 'c', .8),
    'bigRockB': (TALL, 'line', .42), 'rockSlab': (TALL, 'line', .4), 'sfRockSpire': (TALL, 'c', .32), 'rockHoodoo': (TALL, 'c', .38),
    'glMenhir': (TALL, 'c', .36), 'stalag': (TALL, 'c', .32), 'statue': (TALL, 'c', .45), 'well': (TALL, 'c', .9), 'iceSpire': (TALL, 'c', .7),
    'rock': (LOW, 'c', .4), 'sfAlienRock': (LOW, 'c', .4), 'shGlBoulders': (LOW, 'c', .38), 'rockCluster': (LOW, 'c', .4),
    'cairn': (LOW, 'c', .36), 'stump': (LOW, 'c', .34), 'snowRock': (LOW, 'c', .4), 'oreRock': (LOW, 'c', .4), 'sfObsidian': (LOW, 'c', .3),
    'stalags': (LOW, 'c', .4), 'ckFallRocks': (LOW, 'pile', .4), 'hollowLog': (LOW, 'line', .38), 'log': (LOW, 'line', .35),
    'columnFallen': (LOW, 'line', .38), 'fallenWillow': (LOW, 'c', .6), 'fallenPine': (LOW, 'c', .6),
    'questBoardTop': (LOW, 'c', .35), 'signpost': (LOW, 'c', .3), 'trOx': (LOW, 'c', .5),
    'dwLavaPit': (LAVA, 'c', .42), 'sfLavaVent': (LAVA, 'c', .36),
    'iceBlock': (LOW, 'c', .42), 'iceSpikes': (LOW, 'c', .36), 'iceHole': (LOW, 'c', .4),
})


def foot(o):
    """An object's footprint in squares (w, h), turned if it lies on its side."""
    w, h = o.get('w'), o.get('h')
    fw, fh = FOOT.get(o['t'], (1, 1))
    w, h = w or fw, h or fh
    return (h, w) if o.get('r', 0) % 2 and w != h else (w, h)


def circles(o):
    """The solid circles of one object, in squares: [(x, y, r, kind)], or [] if you walk over it."""
    s = SHAPE.get(o['t'])
    if not s: return []
    kind, shape, size = s
    w, h = foot(o)
    cx, cy = o['x'] + w / 2, o['y'] + h / 2
    if shape == 'c': return [(cx, cy, size, kind)]
    if shape == 'pile': return [(cx, cy, size * min(w, h), kind)]
    # along the long side: enough circles to cover it
    L = max(w, h); n = max(2, round(L / (size * 1.6)))
    out = []
    for i in range(n):
        f = (i + .5) / n - .5
        out.append((cx + f * (L - size * 1.4) * (w >= h), cy + f * (L - size * 1.4) * (h > w), size, kind))
    return out

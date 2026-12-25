"""The gallery behind Greystone Quarry's north mouth (v0.117, godot/world/burrow.gd): carved and drawn like Stoneheart Deep
(deep.py), only small. Positions are in squares and match godot/data/burrow_data.gd.

    python tools/carto/burrow.py [<cartografo.html>]      (without it, the picture stays as it is)
"""
import json, re
import numpy as np
import deep as D

src = open('godot/data/burrow_data.gd', encoding='utf8').read()
data = lambda n: json.loads(re.search(rf'const {n} := (\[.*\])', src).group(1))
WAY, SIZE, WIDE = data('WAY'), data('SIZE'), data('WIDE')[0]
D.W, D.H = SIZE
rng = np.random.default_rng(117)
D.LINES = [([tuple(p) for p in WAY] + [(WAY[-1][0], SIZE[1] + 1)], WIDE)]
D.CIRCLES = [(WAY[0][0], WAY[0][1], 3.7), (WAY[0][0] + 2.4, WAY[0][1] + .6, 2.2)]
D.BOXES, D.LEDGE, D.GAP = [], (0, 0, 0, 0), [(-90, 0), (-90, 9)]
D.STEADY = [(0, SIZE[1] - 5, SIZE[0], SIZE[1])]
D.NOISE = [rng.uniform(-1, 1, (D.H // 3, D.W // 3)), rng.uniform(-1, 1, (D.H, D.W))]
rects = D.solids()
json.dump({'img': 'res://assets/deep/burrow.webp', 'w': D.W * D.T, 'h': D.H * D.T, 'rects': rects, 'circles': []}, open('godot/zones/burrow.json', 'w'), separators=(',', ':'))
if D.APP: D.picture('burrow', [([tuple(p) for p in WAY[1:]] + [(WAY[-1][0], SIZE[1])], 1.0)])
print(len(rects), 'boxes of rock')

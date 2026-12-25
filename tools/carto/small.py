"""Two small dark places under Greystone Quarry's hill (v0.120), carved and drawn as burrow.py does: the covered gallery (godot/data/signe_data.gd) and the
room under the ring of standing stones (godot/data/secret_data.gd). Positions are in squares and come from those two files.

    python tools/carto/small.py covered|under [<cartografo.html>]      (without it, the picture stays as it is)
"""
import json, re, sys
which = sys.argv.pop(1)
import numpy as np
import deep as D

f, pre = dict(covered=('signe_data', ''), under=('secret_data', 'ROOM_'))[which]
src = open(f'godot/data/{f}.gd', encoding='utf8').read()
data = lambda n: json.loads(re.search(rf'const {pre}{n} := (\[.*?\])(?: *#.*)?$', src, re.M).group(1))
WAY, SIZE, WIDE = data('WAY'), data('SIZE'), data('WIDE')[0]
D.W, D.H = SIZE
rng = np.random.default_rng(120)
D.LINES = [([tuple(p) for p in WAY] + [(WAY[-1][0], SIZE[1] + 1)], WIDE)]
D.CIRCLES = [(12.4, 7.4, 2.5)] if which == 'covered' else [(WAY[0][0], WAY[0][1], 5.4)]
D.BOXES, D.LEDGE, D.GAP = [], (0, 0, 0, 0), [(-90, 0), (-90, 9)]
D.STEADY = [(0, SIZE[1] - 5, SIZE[0], SIZE[1])] + ([(8, 10, 16, 16)] if which == 'covered' else [(0, 0, *SIZE)])
D.NOISE = [rng.uniform(-1, 1, (D.H // 3, D.W // 3)), rng.uniform(-1, 1, (D.H, D.W))]
rects = D.solids()
json.dump({'img': f'res://assets/deep/{which}.webp', 'w': D.W * D.T, 'h': D.H * D.T, 'rects': rects, 'circles': []}, open(f'godot/zones/{which}.json', 'w'), separators=(',', ':'))
if D.APP: D.picture(which, [([tuple(p) for p in WAY] + [(WAY[-1][0], SIZE[1])], .8)])
print(which, len(rects), 'boxes of rock')

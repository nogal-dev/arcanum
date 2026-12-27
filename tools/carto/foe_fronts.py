"""The creatures' portraits for the bestiary (v0.158.1): all cut to one same frame, never one by one, since their sizes beside each other are
part of the drawing (owner). Writes godot/assets/foes/front-<id>.webp.  python tools/carto/foe_fronts.py <folder with <id>.png> [id ...]
"""
import sys, os
from PIL import Image

TO = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'assets', 'foes')
IDS = sys.argv[2:] or ['pebble', 'spiker', 'brute', 'quaker']
pics = {i: Image.open(f'{sys.argv[1]}/{i}.png').convert('RGBA') for i in IDS}
boxes = [p.getbbox() for p in pics.values()]
x0, y0, x1, y1 = min(b[0] for b in boxes), min(b[1] for b in boxes), max(b[2] for b in boxes), max(b[3] for b in boxes)
side = max(x1 - x0, y1 - y0)          # (square, standing on its bottom edge)
x0 = (x0 + x1 - side) // 2
print('frame', x0, y1 - side, side, {i: p.getbbox() for i, p in pics.items()})
for i, p in pics.items(): p.crop((x0, y1 - side, x0 + side, y1)).resize((512, 512), Image.LANCZOS).save(os.path.join(TO, f'front-{i}.webp'), quality=92)

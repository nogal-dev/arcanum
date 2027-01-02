# The ground that the auras of earth and sand lift and split (v0.215): python tools/carto/auras.py <the delivery's folder (entrega/auras)>
# Its pictures as they came, made smaller, and the corners of sand's plates, into godot/assets/spells/auras (AuraSoil). The rest of that folder: auras.cjs.
import json, os, sys
from PIL import Image
src = os.path.join(sys.argv[1], 'suelo')
out = os.path.join(os.path.dirname(__file__), '..', '..', 'godot', 'assets', 'spells', 'auras')
for name, of, size in (('side', 'tierra/canto', (1536, 768)), ('hole', 'tierra/agujero', (1536, 768)), ('cap_stone', 'tierra/tapa', (1536, 768)), ('cracks', 'arena/solo-grietas', (864, 864))):
    Image.open(os.path.join(src, of + '.png')).convert('RGBA').resize(size, Image.LANCZOS).save(os.path.join(out, name + '.webp'), quality=92, method=6)
plates = json.load(open(os.path.join(src, 'arena', 'mosaico.json'), encoding='utf8'))['trozos']
json.dump([[t['centro'], [[round(v, 3) for v in p] for p in t['cerrado']]] for t in plates], open(os.path.join(out, 'plates.json'), 'w'), separators=(',', ':'))
print(len(plates), 'plates')

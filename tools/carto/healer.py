"""The healer's hut on the Galecrag (v0.180, world/sickles.gd): one room, and its roof apart; and the third weasel's pictures without her jar.

Usage: python tools/carto/healer.py <cartografo.html>   -> godot/assets/crag/healer.webp, healerroof.webp, godot/assets/foes/night/sicklebare.webp
"""
import json, sys
import numpy as np, town as T, homes
from PIL import Image, ImageFilter
APP, BIG = sys.argv[1], T.BIG
PX = 96                                                        # pixels a square, as the Galecrag's other loose pieces
W, H = 5, 4
T.ROOMS['healer'] = T.holds('z', '2', [[0, 0, W, H]], W, H, {('n', 4), ('w', 2)}, [('rugRound', 2, 2, 0, dict(col='#6f7f5a')), ('bed', 0, 0, 0), ('fireplace', 1, 0, 0, dict(w=2, off=True, lit=False, efo='dormant')), ('tsq', 4, 0, 0), ('chair', 3, 0, 1), ('barrel', 0, 3, 0), ('chest', 1, 3, 2)])
h = T.stand(0, 0, 0, W, H, 'e', name='healer', id='healer', room='healer', doors=T.door('e', W, H), wall='z', parts=[((0, 0, W, H), dict(rmat='shingle', rkind='gable', chim='yes', chx=1, chy=1), '4')], tall=1, rr=[[0, 0, W, H]])
f = T.draw(APP, [dict(doc=d, opt=dict(px=BIG, bg='none')) for d in homes.docs(h)]); e = (homes.M - 1) * BIG
for p, n in zip(f[:2], ('healer', 'healerroof')):
    im = Image.open(p).convert('RGBA').crop((e, e, e + (W + 2) * BIG, e + (H + 2) * BIG)).resize(((W + 2) * PX, (H + 2) * PX), Image.LANCZOS)
    a = np.asarray(im).copy(); b = round(.84 * PX); a[:b] = a[-b:] = 0; a[:, :b] = a[:, -b:] = 0; im = Image.fromarray(a)      # (none of the ground it was drawn on)
    im.save(f'godot/assets/crag/{n}.webp', 'WEBP', quality=90, method=4)
# the jar, off: its green and the cord and rim round it, over with the fur beside it
a = np.asarray(Image.open('godot/assets/foes/night/sicklejar.webp').convert('RGBA')).astype(np.int16).copy(); r, g, b, al = (a[..., i] for i in range(4))
green = (g > r + 8) & (g > b - 6) & (al > 200); m = np.asarray(Image.fromarray((green * 255).astype('uint8')).filter(ImageFilter.MaxFilter(9))) > 0
C = json.load(open('godot/assets/foes/night/foes.json'))['sicklejar']; c = C['cell']; fur = np.array([206, 186, 150])
solid = np.asarray(Image.fromarray(((al > 200) * 255).astype('uint8')).filter(ImageFilter.MinFilter(5))) > 0
a[m & solid, :3] = fur; a[green & ~solid, 3] = 0
Image.fromarray(a.clip(0, 255).astype('uint8')).save('godot/assets/foes/night/sicklebare.webp', 'WEBP', quality=92, method=4)

"""Which part of each mage's picture is the head (v0.224, what goes over an armour): python tools/carto/heads.py
What is the same whatever the colour of the robe, from the middle out. Ten masks side by side (human, elf, dwarf, halfling, orc; men above, women below) in godot/assets/people/heads.png. Run it again after redrawing the mages."""
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
D = 'godot/assets/people/'
pic = lambda m: Image.fromarray((m * 255).astype("uint8")).copy()
out = Image.new('L', (700, 280))
y, x = np.mgrid[:140, :140]
d = np.hypot(x - 70, y - 70.5)
for r, race in enumerate(['', 'elf-', 'dwarf-', 'halfling-', 'orc-']):
    for g, sex in enumerate(['', 'f-']):
        A = [np.asarray(Image.open(f'{D}mage-{sex}{race}{c}-rest1.png').convert('RGBA')).astype(int) for c in ['red', 'blue', 'green', 'gold', 'purple']]
        same = np.max([np.abs(a[..., :3] - A[0][..., :3]).max(-1) for a in A[1:]], 0) < 14
        same &= (A[0][..., 3] > 120) & (d < 40)
        # not the line round the robe: what is left after thinning and growing back, joined to the middle
        core = np.asarray(pic(same).filter(ImageFilter.MinFilter(5)).filter(ImageFilter.MaxFilter(5))) > 127
        core = core & same | (same & (d < 15))
        im = pic(core)
        ImageDraw.floodfill(im, (70, 70), 128)
        m = np.asarray(im) == 128
        m |= (np.asarray(pic(m).filter(ImageFilter.MaxFilter(3))) > 127) & same
        out.paste(pic(m).resize((560, 560), Image.BICUBIC).filter(ImageFilter.GaussianBlur(2.2)).resize((140, 140), Image.LANCZOS), (r * 140, g * 140))
out.save(D + 'heads.png')

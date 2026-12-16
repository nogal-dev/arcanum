"""Takes the staff out of the mage sprites (the grimoire floats over a hand instead, v0.54.5).
The Cartographer's top-view wizard holds the staff on its left; the body is symmetric, so the left side is
replaced by a mirror of the right side. Run after tools/carto/people.cjs:  python tools/carto/unstaff.py <dir>
(a sprite already done is left alone: it is marked with a text chunk)."""
import sys, glob, os
from PIL import Image, PngImagePlugin

d = sys.argv[1] if len(sys.argv) > 1 else 'godot/assets/people'
for p in sorted(glob.glob(os.path.join(d, 'mage-*.png'))):
    im = Image.open(p)
    if im.info.get('unstaffed'): continue
    im = im.convert('RGBA'); src = im.copy(); px = im.load(); sp = src.load()
    W, H = im.size
    for y in range(H):
        for x in range(0, 60):
            m = 141 - x
            px[x, y] = sp[m, y] if 0 <= m < W else (0, 0, 0, 0)
    meta = PngImagePlugin.PngInfo(); meta.add_text('unstaffed', '1')
    im.save(p, pnginfo=meta)
    print('unstaffed', os.path.basename(p))

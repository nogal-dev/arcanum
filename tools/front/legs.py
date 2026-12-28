"""The mage's lower half, for the drawing beside a creature in the bestiary: a stand-in until the Cartographer has people from the front down to
their feet. It goes under the bust of their portrait. Writes godot/assets/front/legs.webp.  python tools/front/legs.py
"""
from PIL import Image, ImageDraw

W, H, S = 620, 540, 3
im = Image.new('RGBA', (W * S, H * S)); d = ImageDraw.Draw(im)
INK, ROBE, SHADE, BOOT = '#1c1016', '#a79a92', '#857870', '#5b4636'
def shape(pts, fill, line=15):
    q = [(x * S, y * S) for x, y in pts]
    d.polygon(q, fill=fill); d.line(q + q[:2], fill=INK, width=line * S, joint='curve')
for m in (1, -1):          # the boots
    x = lambda v: W / 2 + m * v
    shape([(x(30), 420), (x(30), 512), (x(48), 526), (x(138), 526), (x(150), 508), (x(136), 484), (x(118), 474), (x(114), 420)], BOOT)
shape([(118, 0), (502, 0), (512, 120), (532, 300), (548, 452), (470, 466), (400, 456), (310, 468), (220, 456), (150, 466), (72, 452), (88, 300), (108, 120)], ROBE)
for a, b in (((206, 60), (176, 452)), ((414, 60), (444, 452)), ((310, 0), (310, 460)), ((262, 210), (246, 456)), ((362, 210), (378, 456))): d.line([(a[0] * S, a[1] * S), (b[0] * S, b[1] * S)], fill=SHADE if a[1] else INK, width=(9 if a[1] else 10) * S)
im.resize((W, H), Image.LANCZOS).save('godot/assets/front/legs.webp', quality=92)

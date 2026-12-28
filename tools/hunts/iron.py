"""The iron salamander's two sheets, out of the ordinary one's (v0.170): cold iron with the fire dim in its holes, and red hot.
    python tools/hunts/iron.py"""
import numpy as np
from PIL import Image
D = "godot/assets/foes/forge/"
im = np.asarray(Image.open(D + "imp.webp").convert("RGBA")).astype(float) / 255
rgb, a = im[..., :3], im[..., 3:]
v = rgb.max(-1); s = (v - rgb.min(-1)) / np.maximum(v, 1e-4)
L = (rgb * [.3, .55, .15]).sum(-1)
fire = np.clip((v - .62) / .2, 0, 1)[..., None]          # its spots, eyes and throat
def ramp(x, stops):
    xs = [q[0] for q in stops]
    return np.stack([np.interp(x, xs, [q[1][i] / 255 for q in stops]) for i in range(3)], -1)
skin = np.clip((L - .02) / .36, 0, 1)
grain = np.random.default_rng(4).normal(0, .02, L.shape)
iron = ramp(skin + grain, [(0, (18, 18, 22)), (.18, (30, 32, 38)), (.5, (92, 99, 108)), (.72, (128, 137, 146)), (1, (196, 205, 212))])
hot = ramp(skin, [(0, (46, 10, 8)), (.18, (92, 20, 10)), (.5, (222, 74, 22)), (.72, (246, 124, 36)), (1, (255, 214, 120))])
dim = rgb * [.92, .55, .42]
def out(n, skin_, spots):
    o = np.concatenate([np.clip(skin_ * (1 - fire) + spots * fire, 0, 1), a], -1)
    Image.fromarray((o * 255 + .5).astype(np.uint8)).save(D + n + ".webp", lossless=True)
out("ironimp", iron, dim); out("ironimp-hot", hot, np.clip(rgb * [1, 1.08, 1.5], 0, 1))
for n in ["ironimp"]:
    p = np.asarray(Image.open(D + n + ".webp"))[0:152, 0:152]
    Image.fromarray(p).resize((608, 608), Image.LANCZOS).save(D + "page-" + n + ".webp", quality=92)

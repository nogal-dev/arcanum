"""Render the game's people (villagers and the player's mage) from the Dungeon Cartographer, with true transparency.

Usage: python3 tools/carto/people.py <path to cartografo.html>
Writes src/assets/person-<name>.png: 140 x 140 px (two map squares), seen from above, facing up, body centred at
(71, 72); the mage's staff gem is at (41.4, 41.4) for a human (render.ts tints it; other races hold it elsewhere, see GEM in render.ts).

How: the Cartographer draws its people with code, so we place them on an empty map and render it twice with the
app itself, once on its usual dark background and once on a white one (a patched copy of the app). Comparing the
two gives each pixel's true colour and transparency (difference matting), shadows included. The mage is the
Cartographer's "Mago" without his hat and beard (also patched in the copies), in each robe colour.
"""
import json, os, subprocess, sys, tempfile
import numpy as np
from PIL import Image

APP = sys.argv[1]
HERE = os.path.dirname(os.path.abspath(__file__))
PEOPLE = [('tobin', 'npcCaptainTop', {'col': 'blue'}), ('maren', 'npcElderWomanTop', {'col': 'blue'}), ('ysolde', 'npcTavernMaidTop', {'col': 'red'}),
          ('pell', 'npcFarmerTop', {}), ('harl', 'npcGuardTop', {'col': 'red'}), ('bram', 'npcBoyTop', {'col': 'ochre'})]
ROBES = {'purple': '#6b4aa8', 'blue': '#3d6fb0', 'red': '#a83a3a', 'green': '#3d7a4a', 'teal': '#2f8a8a', 'black': '#2e2836', 'white': '#d8d2c4', 'gold': '#b48a3e'}
# The player's mage: one sprite per robe colour for each race you can play (human keeps the plain names).
RACES = ['human', 'elf', 'dwarf', 'halfling', 'orc']
PEOPLE += [('mage-' + (k if r == 'human' else f'{r}-{k}'), 'npcWizardTop', {'col': v, **({} if r == 'human' else {'race': r}), **({'skin': 'green'} if r == 'orc' else {})}) for r in RACES for k, v in ROBES.items()]
DARK, WHITE = np.array([35, 34, 42.]), np.array([255, 255, 255.])  # the app's empty-map colour, and our replacement
P = 70  # pixels per square in the app's image export for a small map

tmp = tempfile.mkdtemp()
src = open(APP, encoding='utf8').read()
wiz = "wizard:   {name:'Mago',       tor:'col',     hair:['#e6e6e6','long'],   beard:'long',     hat:'wizard', prop:'staff',  robe:true},"
assert wiz in src, 'the Mago definition changed in the Cartographer'
nohat = src.replace(wiz, "wizard:   {name:'Mago',       tor:'col',     hair:['#4a3020','short'],   beard:'none',     hat:null, prop:'staff',  robe:true},")
white = nohat.replace("const VOID='#23222a'", "const VOID='#ffffff'").replace("themeVoid='#23222a'", "themeVoid='#ffffff'")
assert white != nohat, 'the empty-map colour changed in the Cartographer'
apps = {'dark': os.path.join(tmp, 'dark.html'), 'white': os.path.join(tmp, 'white.html')}
open(apps['dark'], 'w', encoding='utf8').write(nohat); open(apps['white'], 'w', encoding='utf8').write(white)

objs, spots = [], []
for i, (name, t, opts) in enumerate(PEOPLE):
    x, y = 2 + (i % 7) * 4, 2 + (i // 7) * 4
    objs.append({'id': f's{i}', 'k': 'p', 't': t, 'x': x, 'y': y, 'r': 0, **opts}); spots.append((name, x, y))
W, H = 30, 4 * ((len(PEOPLE) + 6) // 7) + 2
doc = {'app': 'cartografo-de-mazmorras', 'version': 1, 'name': 'people', 'w': W, 'h': H, 'terrain': '.' * (W * H), 'fog': '', 'objects': objs,
       'order': 1, 'combat': {'on': False, 'round': 1, 'turn': None}, 'light': {'dark': False, 'auto': True}, 'floor0': 'Planta baja', 'grid': True, 'blend': 0}
sheet = os.path.join(tmp, 'people.json'); json.dump(doc, open(sheet, 'w'))

imgs = {}
for k, app in apps.items():
    out = os.path.join(tmp, k + '.png')
    for _ in range(3):  # the app sometimes needs a second try to start
        if subprocess.run(['node', os.path.join(HERE, 'render.cjs'), app, sheet, out], env={**os.environ, 'KEEP_NPC': '1'}).returncode == 0: break
    imgs[k] = np.asarray(Image.open(out).convert('RGB')).astype(float)

A, B = imgs['dark'], imgs['white']
alpha = np.clip(1 - (B - A).mean(axis=2) / (WHITE - DARK).mean(), 0, 1)
F = np.zeros_like(A); m = alpha > .004
F[m] = (A[m] - (1 - alpha[m])[:, None] * DARK) / alpha[m][:, None]
im = Image.fromarray(np.dstack([np.clip(F, 0, 255), alpha * 255]).astype(np.uint8), 'RGBA')
for name, x, y in spots:
    im.crop((int((x - .5) * P), int((y - .5) * P), int((x + 1.5) * P), int((y + 1.5) * P))).save(f'src/assets/person-{name}.png', optimize=True)
    print('wrote', f'src/assets/person-{name}.png')

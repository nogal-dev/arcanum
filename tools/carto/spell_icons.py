"""The spells' icons (v0.158; the Cartographer's para-arcanum-iconos-hechizos.md): brings them from where it left them, at the size the game
needs. Writes godot/assets/spells/<element>-<form>.png (in colour, not to be tinted), godot/assets/spells/fly-<element>.png (the orbs in the
air, from above, facing north) and the 21 basic ones into godot/data/icons_data.gd. After importing, `mip` turns their mipmaps on: import again.
python tools/carto/spell_icons.py <folder of its out/> | mip
"""
import sys, os, glob, json, re
from PIL import Image

HERE = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot')
TO = os.path.join(HERE, 'assets', 'spells')
if sys.argv[1] == 'mip':
    for f in glob.glob(TO + '/*.import'):
        s = open(f, encoding='utf8').read()
        open(f, 'w', encoding='utf8', newline='\n').write(s.replace('mipmaps/generate=false', 'mipmaps/generate=true'))
    sys.exit()
os.makedirs(TO, exist_ok=True)
for f in glob.glob(sys.argv[1] + '/icons/*.png'):
    Image.open(f).convert('RGBA').resize((256, 256), Image.LANCZOS).save(os.path.join(TO, os.path.basename(f).replace('_', '-')))
for f in glob.glob(sys.argv[1] + '/flight/*.png'):
    Image.open(f).convert('RGBA').resize((128, 128), Image.LANCZOS).save(os.path.join(TO, 'fly-' + os.path.basename(f)))
b = json.load(open(sys.argv[1] + '/basics.json', encoding='utf8'))
p = os.path.join(HERE, 'data', 'icons_data.gd')
s = open(p, encoding='utf8', newline='').read()
n = '\r\n' if '\r\n' in s else '\n'
i = s.index('const ICON_PATHS := {')
j = s.index('}', i)
s = s[:i] + 'const ICON_PATHS := {' + n + ''.join(f'\t"{k}": "{v}",{n}' for k, v in b.items()) + s[j:]
open(p, 'w', encoding='utf8', newline='').write(s)

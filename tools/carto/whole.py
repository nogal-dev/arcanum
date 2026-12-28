"""The mage from the front down to the feet, as the game keeps it: cut to itself, in webp, with whole.json beside.
First: node tools/carto/people.cjs <cartografo.html> <folder> whole [race] (Cartographer v1134+). Then: python tools/carto/whole.py <folder>
whole.json: px, how many pixels a metre is (the same for all), and for each race, man or woman, where its crown was over the soles, in metres."""
import glob, json, os, sys
from concurrent.futures import ThreadPoolExecutor
from PIL import Image
src, out = os.path.join(sys.argv[1], 'whole'), 'godot/assets/people/whole'
os.makedirs(out, exist_ok=True)
frames = {}
for f in glob.glob(src + '/frames-*.json'): frames.update(json.load(open(f)))
h = frames['human-m']
px = (h['feet']['y'] - h['crown']['y']) / 1.75
def one(f):
    im = Image.open(f).convert('RGBA')
    im.crop(im.getbbox()).save(os.path.join(out, os.path.basename(f)[:-4] + '.webp'), quality=90, method=4)
    # (small and with mipmaps: in a book they are seen at a third of their size)
    i = os.path.join(out, os.path.basename(f)[:-4] + '.webp.import')
    if not os.path.exists(i): open(i, 'w').write('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.88\nmipmaps/generate=true\n')
with ThreadPoolExecutor(6) as x: n = len(list(x.map(one, glob.glob(src + '/*.png'))))
json.dump({'px': round(px, 2), 'high': {k: round((v['feet']['y'] - v['crown']['y']) / px, 3) for k, v in frames.items()}}, open(out + '/whole.json', 'w'))
print(n, 'whole mages')

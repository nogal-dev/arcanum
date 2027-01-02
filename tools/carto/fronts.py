"""The portraits from the front of the bestiary (v0.212), out of what the Cartographer left in encargos/arcanum-retratos-criaturas: each on its
own square canvas, smaller, to godot/assets/foes/front/<id>.webp (<id>_b, its second design), and where the close-up of each is, in hundredths
of that canvas, to front.json. The four first of stone have theirs from foe_fronts.py, whose files keep them all at one scale; here only their
close-ups are set.
python tools/carto/fronts.py <the Cartographer's encargos folder>"""
import sys, os, json
from PIL import Image
SIDE = 720
WHERE = os.path.join(sys.argv[1], 'arcanum-retratos-criaturas', 'out')
OUT = 'godot/assets/foes/front/'
# id: [file, close-up in its 1280 pixels: x, y, width]
LIST = {
    'imp': ['lote2/salamander', 200, 390, 900], 'wisp': ['lote2/lantern', 290, 560, 740], 'lurker': ['lote2/trap', 60, 20, 1160], 'archer': ['lote2/archer', 200, 60, 800],
    'cinderling': ['lote3/slag', 190, 330, 860], 'flarecaller': ['lote3/pot', 200, 120, 900], 'emberlancer': ['lote3/mantis', 300, 130, 700], 'forgegolem': ['lote3/golem', 330, 300, 620],
    'ironimp': ['lote4/ironsalamander', 130, 230, 760],
    'paperfrog': ['lote5/paperfrog', 300, 280, 680], 'scrollsnake': ['lote5/scrollsnake', 420, 40, 640], 'penfish': ['lote5/penfish', 230, 400, 760],
    'octoreader': ['lote5/octoreader', 270, 330, 740], 'inkling': ['lote5/inkling', 240, 390, 780], 'inkcrab': ['lote5/inkcrab', 180, 450, 860],
    'eelstrike': ['lote6/eelstrike', 350, 790, 500], 'jelly': ['lote6/jelly', 240, 40, 800], 'droplet': ['lote6/droplet', 160, 300, 960],
    'windweasel': ['lote8/windweasel', 230, 225, 680], 'nightjar': ['lote8/nightjar', 320, 430, 660],
    # (the three sickles share a page: the one that heals, who is the one you end up knowing)
    'sickles': ['lote8/jar', 250, 175, 740],
    'pebble_b': ['lote9/goblin', 330, 210, 640], 'brute_b': ['lote9/brute', 300, 170, 900], 'spiker_b': ['lote9/mole', 270, 330, 750], 'quaker_b': ['lote9/toad', 250, 180, 790],
    'wisp_b': ['lote10/boatlantern', 250, 560, 800], 'lurker_b': ['lote10/lotus', 190, 90, 900], 'archer_b': ['lote10/fox', 190, 20, 800],
    'imp_b': ['lote11/axolotl', 150, 360, 980], 'flarecaller_b': ['lote11/censer', 200, 130, 900], 'cinderling_b': ['lote11/greenslag', 170, 260, 900],
    'emberlancer_b': ['lote11/bluemantis', 300, 110, 700], 'forgegolem_b': ['lote11/kiln', 330, 300, 620],
    'paperfrog_b': ['lote12/mapfrog', 300, 280, 680], 'scrollsnake_b': ['lote12/starsnake', 420, 40, 640], 'penfish_b': ['lote12/koi', 230, 400, 760],
    'droplet_b': ['lote13/ponddrop', 160, 190, 960], 'eelstrike_b': ['lote13/glasseel', 340, 690, 620], 'jelly_b': ['lote13/manejelly', 240, 20, 800],
    'windweasel_b': ['lote14/summerweasel', 200, 225, 700], 'nightjar_b': ['lote14/ashjar', 310, 430, 680],
}
os.makedirs(OUT, exist_ok=True)
book = {}
for id, (file, x, y, w) in LIST.items():
    im = Image.open(os.path.join(WHERE, file + '.png')).convert('RGBA')
    assert im.size == (1280, 1280), (id, im.size)
    im.resize((SIDE, SIDE), Image.LANCZOS).save(OUT + id + '.webp', quality=90)
    book[id] = [round(v / 1280, 4) for v in (x, y, w)]
json.dump(book, open(OUT + 'front.json', 'w'), separators=(',', ':'))
print(len(book), 'portraits,', sum(os.path.getsize(OUT + i + '.webp') for i in book) // 1024, 'KB')

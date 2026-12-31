"""The drawings of what is conjured at the crossings (v0.196): the river, the lava and the chasm.

    python tools/carto/crossings.py <folder with rio, lava and sima> [pictures | pieces | ground]

Copies the Cartographer's pictures to godot/assets/crossings/ (whole crossings for 3 to 8 stretches, 128 pixels a square, and the
loose pieces) and writes pieces.json: the shape of every stone, floe, flake and slab, read from their own code, so that the game can
cut a whole picture along them and raise, sink or melt each one by itself. (The pictures take six
minutes.) "ground" is the plain ground laid over a chasm
that closes, out of each zone's own picture.
"""
import json, os, subprocess, sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "../../godot/assets/crossings")
WHOLE = {
    "rio": {"piedra": "stone", "acero": "steel", "raices": "roots", "raices-quemadas": "roots-char", "raices-tocones": "roots-stumps", "hielo": "ice",
            "hielo-roca": "icerock", "arena": "sand", "arena-gasta1": "sand-w1", "arena-gasta2": "sand-w2", "arena-gasta3": "sand-w3", "arena-gasta4": "sand-w4", "vidrio": "glass"},
    "lava": {"obsidiana": "obsidian", "obsidiana-%s-recorte": "obsidian-low", "losas-asentadas-%s-recorte": "settled-low", "costra-%s-recorte": "crust-low",
             "costra-rajada-%s-recorte": "crust-cracked-low", "enfriada-%s-recorte": "cooled-low"},
    "sima": {"acero-%s-recorte": "steel-low", "enredaderas": "vines", "enredaderas-%s-recorte": "vines-low", "hielo-%s-recorte": "ice-low", "cicatriz": "scar",
             "cicatriz-%s-recorte": "scar-low", "cicatriz-suelo": "scar-ground", "tocones": "vines-stumps"},
}
SHEETS = {"rio/sueltas/acero.png": "plates", "rio/sueltas/rio.png": "river", "lava/sueltas/losas.png": "slabs", "lava/sueltas/costra-juntas.png": "joints"}
# plain ground beside each chasm: a picture of its zone, left, top and side of the patch (its pixels)
GROUND = {"stormgap": ("maps/crag/1-4.webp", 870, 480, 230), "deepgap": ("deep/floor.webp", 4010, 2930, 240)}

CELLS = r"""
const TAU=Math.PI*2, lerp=(a,b,p)=>a+(b-a)*p, rnd=s=>{ const x=Math.sin(s*127.1+311.7)*43758.5453; return x-Math.floor(x); };
const fs=require('fs'), S=fs.readFileSync(process.argv[1],'utf8'), L=fs.readFileSync(process.argv[2],'utf8');
const cutUp=eval('const CELLS={};'+S.match(/function cells\([\s\S]*?return CELLS\[key\]=out; }/)[0]+';cells');
const slabP=eval('('+L.match(/const slabP=(.*?);\n/)[1]+')');
const O={}; for(const [k,a] of Object.entries({stone:[4,3,.035],ice:[3,4,.008,1.02,.27],obs:[2,3,.035,1.0]})) O[k]=[0,1,2,3].map(v=>cutUp(k,v,...a).map(c=>({x:c.x,y:c.y,r:c.r,sd:c.sd,P:c.P})));
/* m: the big one; s: two on the sides; t: a small one */ O.slab={}; for(let v=0;v<4;v++){ O.slab['m'+v]=slabP(v*5+1,.4+.04*rnd(v*3)); for(const m of [0,1]) O.slab['s'+v+m]=slabP(v*7+m*31+3,.37+.05*rnd(v*3+m)); O.slab['t'+v]=slabP(v*7+60,.19+.03*rnd(v)); }
console.log(JSON.stringify(O,(k,v)=>typeof v==='number'?Math.round(v*1e4)/1e4:v));
"""


def save(im, name):
    im.save(os.path.join(OUT, name + ".webp"), quality=92, method=6)


def ground():
    """A plain patch of the zone's own ground, its edges folded over each other so that it repeats with no seam."""
    for name, (f, x, y, side) in GROUND.items():
        im = Image.open(os.path.join(OUT, "..", f)).convert("RGB")
        fold = side // 4
        a = np.asarray(im.crop((x, y, x + side + fold, y + side + fold)), dtype=float)
        ramp = np.linspace(0, 1, fold)[:, None, None]
        # (what comes just after each edge is blended into the opposite one)
        a[:fold] = a[side:side + fold] * (1 - ramp) + a[:fold] * ramp
        a = a[:side].transpose(1, 0, 2).copy()
        a[:fold] = a[side:side + fold] * (1 - ramp) + a[:fold] * ramp
        a = a[:side].transpose(1, 0, 2)
        save(Image.fromarray(a.astype("uint8")), "ground-" + name)


def main():
    src = sys.argv[1]
    os.makedirs(OUT, exist_ok=True)
    only = sys.argv[2:] or ["pictures", "pieces", "ground"]
    if "pictures" in only:
        for part, names in WHOLE.items():
            for theirs, ours in names.items():
                for n in range(3, 9):
                    f = (theirs % n if "%s" in theirs else "%s-%d" % (theirs, n)) + ".png"
                    save(Image.open(os.path.join(src, part, "enteros", f)).convert("RGBA"), "%s-%d" % (ours, n))
        for f, ours in SHEETS.items(): save(Image.open(os.path.join(src, f)).convert("RGBA"), ours)
    if "pieces" in only:
        out = json.loads(subprocess.run(["node", "-e", CELLS, os.path.join(src, "rio/codigo/solids.js"), os.path.join(src, "lava/codigo/lava.js")], capture_output=True, text=True, check=True).stdout)
        out["slabs"] = {p["pieza"]: {"x": p["x"], "y": p["y"], "rect": p["rect"]} for p in json.load(open(os.path.join(src, "lava/piezas.json"), encoding="utf-8"))["losas"]}
        json.dump(out, open(os.path.join(OUT, "pieces.json"), "w"), separators=(",", ":"))
    if "ground" in only: ground()


main()

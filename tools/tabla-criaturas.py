# Dibuja docs/criaturas-tabla.jpg: qué criaturas comunes hay de cada elemento y cada forma, y qué huecos quedan.
#   python tools/tabla-criaturas.py        (desde la raíz; pide Pillow)
# Las del juego salen de godot/data/world_data.gd; lo demás, de docs/criaturas-tabla.txt.
import csv, glob, re
from PIL import Image, ImageDraw, ImageFont
EL = {"fire": "Fuego", "water": "Agua", "earth": "Tierra", "wind": "Viento", "lightning": "Rayo", "steel": "Acero", "plant": "Planta", "frost": "Hielo", "sand": "Arena", "steam": "Vapor", "light": "Luz", "dark": "Oscuridad"}
FO = {"orb": "Orbe", "lance": "Lanza", "nova": "Nova", "wave": "Ola", "trap": "Trampa", "chain": "Cadena", "channel": "Canalización", "shield": "Escudo", "beam": "Haz", "aura": "Aura", "orbit": "Órbita", "barrier": "Barrera", "ring": "Giratorios", "solo": "Sin forma"}
es = {r[1]: r[2] for f in glob.glob("godot/i18n/*.csv") for r in csv.reader(open(f, encoding="utf-8")) if len(r) > 2}
S, sec = {}, ""
for l in open("docs/criaturas-tabla.txt", encoding="utf-8"):
    l = l.strip()
    if not l or l[0] == "#": continue
    if l[0] == "[": sec = l[1:l.index("]")]; S[sec] = []
    else: S[sec].append(l)
words = lambda k: " ".join(S[k]).split()
cell = {}
def put(name, pairs, how):
    for el, fo in dict.fromkeys(pairs):
        assert el in EL and fo in FO, (name, el, fo)
        cell.setdefault((el, fo), []).append((name, how))
src = open("godot/data/world_data.gd", encoding="utf-8").read()
src = src[src.index("const ENEMIES"):src.index("const QUESTS")]
seen = set()
for m in re.finditer(r'"id":"(\w+)","name":"([^"]+)".*?"attacks":\[(.*)\]', src):
    seen.add(m[1])
    if m[1] in words("fuera"): continue
    at = [(a, c or (b if b in FO else "solo")) for a, b, c in re.findall(r'"el":"(\w+)","form":"(\w+)"(?:,"like":"(\w+)")?', m[3])]
    for l in S["cambian"]:
        if l.split("|")[0].strip() == m[1]: at = [tuple(l.split("|")[1].split())]
    put(es.get(m[2], m[2]), at, "unica" if m[1] in words("unicas") else "circulo" if m[1] in words("circulo") else "hecha")
for k in ("circulo", "unicas", "fuera"): assert set(words(k)) <= seen, set(words(k)) - seen
pairs = lambda t: [tuple(x.split()) for x in t.split(",")]
for l in S["comunes"]: n, a = l.split("=")[1].split("|"); put(n.strip(), pairs(a), "hecha")
for k in ("pensadas", "pedidas"):
    for l in S[k]: n, a, _ = l.split("|"); put(n.strip(), pairs(a), k[:-1])

font = lambda s, b=0: ImageFont.truetype("C:/Windows/Fonts/segoeui%s.ttf" % ("b" if b else ""), s)
ink = (42, 34, 32); F, B, H, h1 = font(21), font(21, 1), font(27, 1), font(46, 1)
CO = {"hecha": (ink, "● "), "circulo": ((178, 84, 20), "○ "), "pensada": ((44, 92, 170), "+ "), "pedida": ((120, 60, 150), "· "), "unica": ((140, 132, 124), "")}
probe = ImageDraw.Draw(Image.new("RGB", (9, 9)))
def wrap(t, f, w):
    out = [""]
    for p in t.split():
        if probe.textlength((out[-1] + " " + p).strip(), font=f) <= w: out[-1] = (out[-1] + " " + p).strip()
        else: out.append(p)
    return out
def lines(k, w):
    L = []
    for n, how in sorted(cell.get(k, []), key=lambda c: list(CO).index(c[1])):
        if how != "unica": L += [(t, CO[how][0]) for t in wrap(CO[how][1] + n, F, w)]
    u = [n for n, how in cell.get(k, []) if how == "unica"]
    if u: L += [(t, CO["unica"][0]) for t in wrap("Jefe: " + ", ".join(u), F, w)]
    return L
many = lambda k: len([1 for _, how in cell.get(k, []) if how != "unica"])
full = {f: any((e, f) in cell for e in EL) for f in FO}
X, x = {}, 190
for f in FO: X[f] = (x, 262 if full[f] else 176); x += X[f][1]
W = x + 30; rows = {e: max([len(lines((e, f), X[f][1] - 20)) for f in FO] + [2]) * 28 + 22 for e in EL}
o = Image.new("RGB", (W, 340 + sum(rows.values()) + 40), (253, 246, 230)); d = ImageDraw.Draw(o)
d.text((30, 14), "Qué criaturas hay de cada elemento y cada forma", font=h1, fill=ink)
total = lambda h: len({n for v in cell.values() for n, how in v if how == h} | ({n for n in S.get('golpe', [])} if h == 'hecha' else set()))
x = 30
for t, c in (("● Diseño hecho y en el juego (%d)" % total("hecha"), ink), ("○ En el juego, pero es una bola: falta el diseño (%d)" % total("circulo"), CO["circulo"][0]), ("+ Diseño elegido, aún no está en el juego (%d)" % total("pensada"), CO["pensada"][0]), ("Jefe: no cuenta", CO["unica"][0]), ("· Aprobada, falta elegir el diseño (%d)" % total("pedida"), CO["pedida"][0])):
    d.text((x, 84), t, font=font(25, 1), fill=c); x += probe.textlength(t, font=font(25, 1)) + 46
x = 30
for t, c in (("Dos o más", (205, 230, 196)), ("Solo una", (252, 232, 168)), ("Ninguna, ni bola ni diseño", (255, 253, 248))):
    d.rectangle((x, 126, x + 34, 156), c, ink, 2); d.text((x + 44, 124), t, font=font(25), fill=ink); x += 200
y = 180
for f in FO:
    d.rectangle((X[f][0], y, X[f][0] + X[f][1], y + 78), (232, 222, 204), ink, 2); m = X[f][0] + X[f][1] / 2
    n = sum(many((e, f)) for e in EL); d.text((m, y + 26), FO[f], font=H if f != "channel" else font(25, 1), fill=ink, anchor="mm"); d.text((m, y + 58), str(n), font=F, fill=(110, 90, 70), anchor="mm")
y += 78
for e in EL:
    d.rectangle((30, y, 190, y + rows[e]), (232, 222, 204), ink, 2); m = y + rows[e] / 2
    d.text((110, m - 12), EL[e], font=H, fill=ink, anchor="mm")
    d.text((110, m + 16), str(len({n for f in FO for n, how in cell.get((e, f), []) if how != "unica"})), font=F, fill=(110, 90, 70), anchor="mm")
    for f in FO:
        n = many((e, f)); d.rectangle((X[f][0], y, X[f][0] + X[f][1], y + rows[e]), (205, 230, 196) if n > 1 else (252, 232, 168) if n else (255, 253, 248), (120, 110, 100), 2)
        for i, (t, c) in enumerate(lines((e, f), X[f][1] - 20)): d.text((X[f][0] + 10, y + 8 + i * 28), t, font=F, fill=c)
    y += rows[e]
d.text((30, y + 14), "Solo golpe, sin elemento ni forma: " + ", ".join(S["golpe"]) + ".", font=font(25), fill=ink); y += 40
o = o.crop((0, 0, W, y + 30)); o.save("docs/criaturas-tabla.jpg", quality=90)
print(o.size)
for f in FO: print("%-13s" % FO[f], " ".join("%s:%d" % (EL[e], many((e, f))) for e in EL))

g = [e for e in EL if e not in ("light", "dark")]; print("casillas llenas:", sum(many((e, f)) > 0 for e in g for f in FO if f != "solo"), "de", 130)

"""The zones joined at one scale, to check that their borders meet.

python tools/planos/anillo.py bordes "Las rodadas" [out.png]     its four borders from close, with what is on the other side
python tools/planos/anillo.py meter "Las rodadas" plan.png       pastes its clean plan (no numbers, labels or frame) into the joined map
python tools/planos/anillo.py rotular                            writes docs/zonas/anillo-junto.jpg with the names

A new zone first goes in zonas.json: its box is [x, y, width, height] in squares, counted from Hollowmere's corner.
Pasting covers whatever was there: where two boxes overlap, paste the one that rules last.
"""
import json, sys
from PIL import Image, ImageDraw, ImageFont
Image.MAX_IMAGE_PIXELS = None
HERE = 'tools/planos/'
J = json.load(open(HERE + 'zonas.json', encoding='utf-8'))
K, MAP = J['px'], HERE + 'base/anillo.webp'
F = lambda z: ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf', z)
im = Image.open(MAP).convert('RGB')
T = lambda x, y: (int((x - J['origen'][0]) * K), int((y - J['origen'][1]) * K))

def zone(name):
    z = next((z for z in J['zonas'] if z['n'].lower() == name.lower()), None)
    return z or sys.exit(f'{name}: no está en zonas.json')

def meter(name, plan):
    global im
    x, y, w, h = zone(name)['caja']
    q = Image.open(plan).convert('RGB')
    if abs(q.width / q.height - w / h) > .02 * w / h: sys.exit(f'El plano es de {q.size} y la zona de {w}x{h}: recorta el marco y los rótulos')
    a, b = T(x, y), T(x + w, y + h)
    left, up = max(0, -a[0]), max(0, -a[1])
    W, H = max(im.width, b[0]) + left, max(im.height, b[1]) + up
    if (W, H) != im.size:
        o = Image.new('RGB', (W, H), (252, 244, 228)); o.paste(im, (left, up)); im = o
        J['origen'] = [J['origen'][0] - left / K, J['origen'][1] - up / K]
        with open(HERE + 'zonas.json', 'w', encoding='utf-8', newline='\n') as f:
            f.write('{"px": %d, "origen": %s, "zonas": [\n %s\n]}\n' % (K, json.dumps(J['origen']), ',\n '.join(json.dumps(z, ensure_ascii=False) for z in J['zonas'])))
    im.paste(q.resize((w * K, h * K), Image.LANCZOS), T(x, y))
    im.save(MAP, quality=94, method=4)

def bordes(name, out):
    x, y, w, h = zone(name)['caja']; R = 28; k = 2
    sides = (('Norte', x - 10, y - R, w + 20, 2 * R, 0), ('Sur', x - 10, y + h - R, w + 20, 2 * R, 0), ('Oeste', x - R, y - 10, 2 * R, h + 20, 1), ('Este', x + w - R, y - 10, 2 * R, h + 20, 1))
    pics = []
    for t, a, b, c, d, vert in sides:
        q = im.crop((*T(a, b), *T(a + c, b + d))).resize((c * K * k, d * K * k), Image.LANCZOS); e = ImageDraw.Draw(q)
        for i in range(0, max(c, d), 10):   # the coordinate along the border, every ten squares, counted in the zone's own map
            p = (R * K * k, i * K * k) if vert else (i * K * k, R * K * k); v = i - 10
            if 0 <= v <= (h if vert else w): e.line([p[0] - 14 * vert, p[1] - 14 * (not vert), p[0] + 14 * vert, p[1] + 14 * (not vert)], fill=(220, 30, 40), width=4); e.text((p[0] + 18, p[1] + 4), str(v), font=F(22), fill='white', stroke_width=3, stroke_fill=(30, 20, 18))
        e.text((14, 10), t, font=F(44), fill='white', stroke_width=5, stroke_fill=(30, 20, 18)); pics.append(q)
    n, s, o, e = pics; W = max(n.width, o.width + e.width + 20); P = Image.new('RGB', (W, n.height + s.height + o.height + 40), (252, 244, 228))
    P.paste(n, (0, 0)); P.paste(s, (0, n.height + 20)); P.paste(o, (0, n.height + s.height + 40)); P.paste(e, (o.width + 20, n.height + s.height + 40)); P.save(out); print(out, P.size)

def rotular():
    q = im.copy(); d = ImageDraw.Draw(q)
    for z in J['zonas']:
        new = z.get('plano')
        d.text(T(*z['rotulo']), z['n'], font=F(64 if new else 74), fill=(255, 222, 120) if new else 'white', anchor='mm', stroke_width=8, stroke_fill=(36, 26, 20))
    for x, y, t in ((10, 250, '1'), (84, 238, '2'), (-146, 38, '3'), (-192, 92, '4')):
        X, Y = T(x, y); d.ellipse([X - 52, Y - 52, X + 52, Y + 52], fill=(176, 28, 32), outline='white', width=8); d.text((X, Y - 4), t, font=F(64), fill='white', anchor='mm')
    d.text((60, 50), 'Las zonas juntas, a la misma escala', font=F(96), fill=(50, 38, 28))
    x0, y0 = T(235, 215); d.text((x0, y0), 'Lo que falta por casar (en mapas ya hechos):', font=F(62), fill=(50, 38, 28))
    for i, t in enumerate(('Marisma: quitar la nieve del oeste', 'Marisma: alargar el arroyo hacia arriba', 'Risco: abrir el cauce seco hasta el borde', 'Risco y Rimewater: la sierra que los une')):
        Y = y0 + 150 + i * 125; d.ellipse([x0, Y - 42, x0 + 84, Y + 42], fill=(176, 28, 32)); d.text((x0 + 42, Y - 4), str(i + 1), font=F(54), fill='white', anchor='mm'); d.text((x0 + 110, Y), t, font=F(54), fill=(50, 38, 28), anchor='lm')
    d.multiline_text((x0, y0 + 645), 'Nombre blanco: zona de antes (Hollowmere, en plano).\nNombre amarillo: zona nueva, en plano.\nGris oscuro: montaña que no se sube.', font=F(48), fill=(90, 74, 56), spacing=16)
    q.save('docs/zonas/anillo-junto.jpg', quality=88)

a = sys.argv[1:]
if a[:1] == ['bordes'] and len(a) > 1: bordes(a[1], a[2] if len(a) > 2 else 'test/bordes.png')
elif a[:1] == ['meter'] and len(a) == 3: meter(a[1], a[2])
elif a == ['rotular']: rotular()
else: print(__doc__)

"""Where each figure can be hit (v0.153, docs/golpes.md): measures the pictures themselves and writes godot/assets/hits.json, a handful of
circles for each, in the picture's own pixels, that cover what is solid in it and little else. Thin things (blades, bows, staffs) are left out
by themselves; a weapon with a body to it (a club, a lantern) is rubbed out first, in ERASE.
python tools/carto/hits.py [name ...] [--sheet out.jpg]
"""
import sys, os, glob, json, re
import numpy as np
from PIL import Image, ImageDraw

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'godot', 'assets')
OUT = os.path.join(ROOT, 'hits.json')
# where they are, how many pixels are one of the game's units, and the thinnest thing (half its width, in units) that counts
SETS = [
    ('people/foes/*.png', 1.4, 3.1), ('people/marsh/halla.png', 1.217, 3.1), ('people/marsh/halla-walk*.png', 1.217, 3.1), ('people/marsh/halla-push*.png', 1.217, 3.1),
    ('deep/mine/golem-stand.webp', 64 / 48, 4), ('deep/mine/golem-strike.webp', 64 / 48, 4), ('deep/mine/heart-*-body.webp', 64 / 48, 4),
    ('foes/pebble-[!f]*.webp', 128 / 48, 2.2), ('foes/pebble-front.webp', 128 / 48, 2.2), ('foes/spiker-*.webp', 128 / 48, 2.2), ('foes/brute-*.webp', 2, 3), ('foes/quaker-*.webp', 2, 2.5),
    ('foes/wisp-*.webp', 128 / 48, .8), ('foes/lurker-*.webp', 128 / 48, 1.2), ('foes/archer-*.webp', 128 / 48, 1),
    ('foes/pebble_b-[!f]*.webp', 128 / 48, .8), ('foes/pebble_b-front.webp', 128 / 48, .8), ('foes/spiker_b-*.webp', 128 / 48, .8), ('foes/brute_b-*.webp', 2, .8), ('foes/quaker_b-*.webp', 2, .8),
    ('foes/wisp_b-*.webp', 128 / 48, .8), ('foes/lurker_b-*.webp', 128 / 48, 1.2), ('foes/archer_b-*.webp', 128 / 48, 1),
    ('forge/mother-stand-c*.webp', 0, 4), ('forge/mother-raise-c*.webp', 0, 4),
    ('quarry/colossus-body-?.webp', 64 / 48, 4), ('quarry/colossus-left-*.webp', 64 / 48, 4), ('quarry/colossus-right-*.webp', 64 / 48, 4), ('quarry/colossus-sleep.webp', 64 / 48, 4), ('quarry/colossus-rise*.webp', 64 / 48, 4),
    ('marsh/crab.webp', 96 / 58, 4), ('marsh/crab-bruised.webp', 96 / 58, 4), ('marsh/crabclaw-*.webp', 96 / 58, 4), ('marsh/crableg-*.webp', 96 / 58, 3), ('marsh/bow-worn.webp', 2, 4), ('marsh/roofshell.webp', 1.92, 4),
    ('crag/lord-pull.webp', 2, 4), ('crag/lord-brace.webp', 2, 4), ('crag/lordarm-*.webp', 2, 4),
    ('ash/guard-body*.webp', 0, 4), ('ash/guard-closed.webp', 0, 4), ('ash/guard-kneel.webp', 0, 4), ('ash/arm.webp', 0, 4),
    ('quests/sip?-body.webp', 0, 1.5), ('quests/sip?-frozen.webp', 0, 1.5), ('quests/gulp-body.webp', 0, 1.5),
]
# weapons with a body: [x0, y0, x1, y1] in the picture's pixels
ERASE = {
    'foes/spiker-attack': [[30, 0, 84, 57], [92, 0, 150, 57]],      # (the earth it turns over)
    'people/foes/thug': [[85, 28, 115, 53]],
    'people/foes/lookout': [[34, 30, 59, 46]], 'people/foes/lookout-walk1': [[34, 30, 59, 46]], 'people/foes/lookout-walk2': [[34, 30, 59, 46]],
    'people/foes/rook-pick1': [[95, 78, 140, 100]],
}


# creatures whose own drawing says where they are solid (pieces.cjs writes it): circles and stretches, in squares from the middle
SAID = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), 'foe_hits.json')))


def said(name, im, k):
    q, big = SAID[name], 4
    m = Image.new('L', (im.width * big, im.height * big))
    d = ImageDraw.Draw(m)
    at = lambda x, y: ((im.width / 2 + x * q['px']) * big, (im.height / 2 + y * q['px']) * big)
    def dot(x, y, r):
        x, y = at(x, y)
        r *= q['px'] * big
        d.ellipse([x - r, y - r, x + r, y + r], fill=255)
    for h in q['hit']:
        if h['shape'] == 'circle': dot(h['x'], h['y'], h['r'])
        else:
            for i in range(41): dot(h['x1'] + (h['x2'] - h['x1']) * i / 40, h['y1'] + (h['y2'] - h['y1']) * i / 40, h['thick'] / 2)
    return np.array(m.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)) > 110


def far_from(mask):
    """How far each solid pixel is from the nearest that isn't."""
    h, w = mask.shape
    m = np.pad(mask, 1)
    inner = m[1:-1, 1:-1]
    edge = ~m
    near = np.zeros_like(m)
    near[1:] |= m[:-1]; near[:-1] |= m[1:]; near[:, 1:] |= m[:, :-1]; near[:, :-1] |= m[:, 1:]
    ys, xs = np.nonzero(edge & near)
    out = np.zeros((h, w), np.float32)
    py, px = np.nonzero(inner)
    for i in range(0, len(py), 4000):
        a, b = py[i:i + 4000, None] + 1, px[i:i + 4000, None] + 1
        out[py[i:i + 4000], px[i:i + 4000]] = np.sqrt(((a - ys) ** 2 + (b - xs) ** 2).min(1))
    return out


def fit(mask, thin):
    d = far_from(mask)
    h, w = mask.shape
    Y, X = np.mgrid[:h, :w]
    # opened: what is thinner than that isn't counted
    core = d >= thin
    solid = np.zeros_like(mask)
    if core.any():
        solid = mask & (far_from(~core) <= thin + .8)
    solid |= core
    total = solid.sum()
    left = solid.copy()
    taken = np.zeros_like(mask)
    out = []
    ds = far_from(solid)
    while total and len(out) < 16 and left.sum() > total * .05:
        cand = np.argwhere((ds >= thin * .9) & (Y % 2 == 0) & (X % 2 == 0))
        if len(cand) > 500: cand = cand[np.linspace(0, len(cand) - 1, 500).astype(int)]
        best = (0, None)
        for y, x in cand:
            for k in (1.0, 1.14):
                r = ds[y, x] * k
                a, b, c, e = max(0, int(y - r)), int(y + r) + 2, max(0, int(x - r)), int(x + r) + 2
                on = (Y[a:b, c:e] - y) ** 2 + (X[a:b, c:e] - x) ** 2 <= r * r
                s = (on & left[a:b, c:e]).sum() - 1.6 * (on & ~solid[a:b, c:e] & ~taken[a:b, c:e]).sum()
                if s > best[0]: best = (s, (y, x, r))
        if best[1] is None or best[0] < total * .006: break
        y, x, r = best[1]
        on = (Y - y) ** 2 + (X - x) ** 2 <= r * r
        left &= ~on
        taken |= on
        out.append((x, y, r))
    return out, solid, 1 - left.sum() / max(1, total), (taken & ~solid).sum() / max(1, total)


def main():
    args = sys.argv[1:]
    sheet = args[args.index('--sheet') + 1] if '--sheet' in args else None
    if sheet: del args[args.index('--sheet'):args.index('--sheet') + 2]
    old = json.load(open(OUT)) if os.path.exists(OUT) else {}
    tiles = []
    for pat, unit, thin in SETS:
        found = sorted(glob.glob(os.path.join(ROOT, pat)))
        if not found: print('nothing at', pat)
        for f in found:
            name = os.path.relpath(f, ROOT).replace('\\', '/').rsplit('.', 1)[0]
            if args and not any(a in name for a in args): continue
            im = Image.open(f).convert('RGBA')
            u = unit or max(im.size) / 110
            k = 1.25 / u if max(im.size) * 1.25 / u < 260 else 260 / max(im.size)      # (measured at a pixel and a quarter for each unit)
            small = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
            a = np.array(small)[:, :, 3] > 110
            for b in ERASE.get(name, []): a[int(b[1] * k):int(b[3] * k), int(b[0] * k):int(b[2] * k)] = False
            if name in SAID: a = said(name, im, k)
            circles, solid, cover, spill = fit(a, thin * u * k)
            old[name] = [[round(float((x + .5) / k), 1), round(float((y + .5) / k), 1), round(float(r / k), 1)] for x, y, r in circles]
            print('%-34s %2d circles, %3d%% covered, %2d%% over' % (name, len(circles), cover * 100, spill * 100), '' if cover > .9 and spill < .1 else '  <--')
            if sheet: tiles.append((name, im, old[name]))
    json.dump(old, open(OUT, 'w'), separators=(',', ':'), sort_keys=True)
    if sheet:
        n = 8
        S = Image.new('RGB', (n * 200, -(-len(tiles) // n) * 220), (74, 92, 60))
        for i, (name, im, cs) in enumerate(tiles):
            z = 190 / max(im.size) * (1.6 if name.startswith('people') else 1)
            t = Image.new('RGBA', (200, 200))
            s = im.resize((round(im.width * z), round(im.height * z)))
            ox, oy = 100 - s.width // 2, 100 - s.height // 2
            t.paste(s, (ox, oy))
            m = Image.new('L', (200, 200)); d = ImageDraw.Draw(m)
            for x, y, r in cs: d.ellipse([ox + (x - r) * z, oy + (y - r) * z, ox + (x + r) * z, oy + (y + r) * z], fill=120)
            S.paste(t, (i % n * 200, i // n * 220), t)
            S.paste((255, 40, 40), (i % n * 200, i // n * 220), m)
            ImageDraw.Draw(S).text((i % n * 200 + 4, i // n * 220 + 204), name.split('/', 1)[1], fill='white')
        S.save(sheet, quality=88)


main()

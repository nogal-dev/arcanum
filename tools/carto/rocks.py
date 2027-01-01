"""The big rocks of the zones in the Cartographer's new manner (boulders cut by planes), each laid over the old one painted in the zone's tiles, which it hides whole.

Usage: node tools/carto/stones.cjs <encargos folder>, which draws the ones to choose from, and then
       python tools/carto/rocks.py <cartografo.html> [zone ...]   -> godot/assets/rocks/<zone>.webp, <zone>-faces.webp and rocks.json

The old one is found in the zone's own tiles, along the outline the Cartographer gives it by itself; what grows over it stays over the new one, which takes the light of its ground. After drawing a zone's tiles again, run this for it.
"""
import importlib, json, os, sys
import numpy as np
from PIL import Image, ImageFilter
APP, WANT = sys.argv[1], sys.argv[2:]
ZONES = dict(quarry='quarry', marsh='marsh', ash='cinder', crag='crag', rime='rime', gale='gale')      # the script, and the folder of its tiles
KINDS = ('bigRockA', 'bigRockB'); SIDE = 3                     # squares of the picture of each (whole: the app draws whole squares)
OUT = 'godot/assets/rocks/'; FINE = 96                        # (the new ones are finer than the tiles)
PICK = 'test/stones/'; COUNT = 40; PPX = 160; SHADE = np.array([.9, .89, .88])

def fit(al, some, n, px):
    old = Image.fromarray(((al > .3) * 255).astype('u1')).filter(ImageFilter.MaxFilter(7)); ys, xs = np.nonzero(np.asarray(old)); way = []
    for k in range(COUNT):
        pic_, _ = some[k]; m_ = np.asarray(pic_)[..., 3] > 200; h_ = m_.shape[0]; got = None
        for sc in np.arange(.8, 1.2, .02):
            for ox in range(-8, 9, 2):
                for oy in range(-8, 9, 2):
                    u, v = ((xs - n / 2 - ox) / px / sc * PPX + h_ / 2).astype(int), ((ys - n / 2 - oy) / px / sc * PPX + h_ / 2).astype(int)
                    if (u < 0).any() or (v < 0).any() or (u >= h_).any() or (v >= h_).any(): continue
                    e = m_[v, u].mean()
                    if got is None or e > got[0]: got = (e, sc, ox, oy)
            if got and got[0] >= .999: break
        if got and got[0] >= .999: way.append((got[1], k, got[2], got[3]))
    return sorted(way)

def zone(name, folder):
    import town as T
    sys.argv = ['x', 'data']; m = importlib.import_module(name); px, off = T.PX, getattr(m, 'OFF', 3); n = round(SIDE * px)
    rocks = [o for o in m.THINGS if o['t'] in KINDS and 0 <= o['x'] - off <= m.W - o.get('w', 1) and 0 <= o['y'] - off <= m.H - o.get('h', 1)]; jobs, mid = [], []; over = os.path.isdir(f'godot/assets/maps/{folder}/over')
    for o in rocks:
        w, h = o.get('w', 1), o.get('h', 1); w, h = (h, w) if o['r'] % 2 and w != h else (w, h); c = (o['x'] - off + w / 2, o['y'] - off + h / 2); mid.append(c)
        # the same spot of a pixel as in the tile, or its edges would not fall in the same place
        x0, y0 = round((c[0] - SIDE / 2) * px) / px, round((c[1] - SIDE / 2) * px) / px
        q = dict(o, x=o['x'] - off - x0 + 4, y=o['y'] - off - y0 + 4)
        jobs.append(dict(doc=m.doc(11, 11, objs=[q]), opt=dict(px=px, bg='none', area=dict(x=4, y=4, w=SIDE, h=SIDE))))
    files = T.draw(APP, jobs); held = {}; cols = 10; N = SIDE * FINE; sheet = Image.new('RGBA', (cols * N, -(-len(rocks) // cols) * N)); look = Image.new('RGBA', sheet.size); told, worst, last = [], [], []; rng = np.random.default_rng(7); fits = {}
    some = [(Image.open(f'{PICK}{k}.png').convert('RGBA'), Image.open(f'{PICK}{k}-faces.png').convert('RGBA')) for k in range(COUNT)]
    def tile(a, b):
        if (a, b) not in held:
            held[a, b] = Image.open(f'godot/assets/maps/{folder}/{a}-{b}.webp').convert('RGBA')
            # (the marsh keeps what stands over its water in a layer of its own: that is where its rocks are, and their outline)
            if over: held[a, b] = Image.open(o).convert('RGBA') if os.path.exists(o := f'godot/assets/maps/{folder}/over/{a}-{b}.webp') else Image.new('RGBA', held[a, b].size)
        return held[a, b]
    for i, (c, f) in enumerate(zip(mid, files)):
        x0, y0 = round((c[0] - SIDE / 2) * px), round((c[1] - SIDE / 2) * px); pic = Image.new('RGBA', (n, n)); tw, th = m.TW * px, m.TH * px
        for a in range(max(0, x0 // tw), min(-(-m.W // m.TW) - 1, (x0 + n) // tw) + 1):
            for b in range(max(0, y0 // th), min(-(-m.H // m.TH) - 1, (y0 + n) // th) + 1): pic.paste(tile(a, b), (a * tw - x0, b * th - y0))
        own = np.asarray(Image.open(f).convert('RGBA')).astype(float); al = np.clip((own[..., 3] / 255 - .6) / .35, 0, 1); alone = np.asarray(pic)[..., 3].astype(float) / 255; pic = pic.convert('RGB'); there = np.asarray(pic).astype(float)
        raw = al
        # the app gives each thing a nudge of its own, which depends on the map it is in: the outline goes where the tile has the rock
        full = al > .98; ys, xs = np.nonzero(full); mine = own[ys, xs, :3]; best = None
        for dy in range(-12, 13):
            for dx in range(-12, 13):
                y, x = ys + dy, xs + dx; ok = (y >= 0) & (y < n) & (x >= 0) & (x < n)
                if ok.mean() < .9: continue
                d = there[y[ok], x[ok]] - mine[ok]; e = np.abs(d - np.median(d, axis=0)).mean()      # (the tile may have it in a shade)
                if best is None or e < best[0]: best = (e, dx, dy)
        al, own = (np.roll(v, (best[2], best[1]), (0, 1)) for v in (al, own)); d = there - own[..., :3]; d = np.abs(d - np.median(d[al > .98], axis=0)).max(-1)
        # what grows over it isn't rock
        other = np.asarray(Image.fromarray(np.clip(d, 0, 255).astype('u1')).filter(ImageFilter.BoxBlur(2))).astype(float); grown = (other > 48) & (al > .5) if not over else (alone < .5) & (al > .5)
        worst.append((round(best[0], 1), i, best[1:], int(grown.sum() * 100 / (al > .5).sum())))
        # the smallest of the new ones that hides it, each where it does so best, and not one of the last few
        kind = (rocks[i]['t'], rocks[i]['r'] % 4)
        if kind not in fits: fits[kind] = fit(raw, some, n, px)
        way = [v for v in fits[kind] if v[1] not in last]
        sc, k, ox, oy = way[int(rng.integers(0, min(8, len(way))))]; ox, oy = ox + best[1], oy + best[2]; last = (last + [k])[-10:]
        size = round(some[k][0].width / PPX * FINE * sc); at = (round(N / 2 + ox / px * FINE - size / 2), round(N / 2 + oy / px * FINE - size / 2)); new, fc = (Image.new('RGBA', (N, N)) for _ in '12')
        new.paste(some[k][0].resize((size, size), Image.LANCZOS), at); fc.paste(some[k][1].resize((size, size), Image.BILINEAR), at)
        # as light as the old one was there; its shade; and out of the way of what grew over the old one
        was = (np.median(there[al > .98], axis=0) + 1) / (np.median(own[..., :3][al > .98], axis=0) + 1); tint = np.clip(was.mean() * .6 + was * .4, .45, 1.05) * SHADE
        q = np.asarray(new).astype(float); q[..., :3] = np.clip(q[..., :3] * tint, 0, 255); new = Image.fromarray(q.round().astype('u1')); body = Image.fromarray(q[..., 3].astype('u1'))
        shade = Image.new('L', (N, N)); shade.paste(body, (round(.1 * FINE), round(.15 * FINE))); dark = Image.new('RGBA', (N, N), (13, 10, 7, 0)); dark.putalpha(shade.filter(ImageFilter.GaussianBlur(1)).point(lambda v: round(v * .3))); dark.alpha_composite(new)
        if grown.sum() > .06 * (al > .5).sum():
            cut = Image.fromarray((grown * 255).astype('u1')).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(7)).resize((N, N), Image.BILINEAR); dark.putalpha(Image.fromarray((np.asarray(dark)[..., 3] * (1 - np.asarray(cut) / 255.)).astype('u1')))
        sheet.paste(dark, (i % cols * N, i // cols * N)); look.paste(fc, (i % cols * N, i // cols * N)); told.append([(x0 + n / 2) / px * T.T, (y0 + n / 2) / px * T.T])
    os.makedirs(OUT, exist_ok=True); sheet.save(f'{OUT}{name}.webp', 'WEBP', quality=92, exact=True); look.save(f'{OUT}{name}-faces.webp', 'WEBP', quality=90, exact=True); print(name, len(rocks), sheet.size, flush=True); print('   least like their own:', sorted(worst)[-6:], flush=True)
    return dict(side=N, cols=cols, px=FINE, at=[[round(v, 1) for v in p] for p in told])

if __name__ == '__main__':
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); f = OUT + 'rocks.json'; all_ = json.load(open(f)) if os.path.exists(f) else {}
    for z in WANT or ZONES: all_[z] = zone(z, ZONES[z])
    json.dump(all_, open(f, 'w', newline='\n'), separators=(',', ':'))

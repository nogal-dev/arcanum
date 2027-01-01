"""The big rocks of the zones in the Cartographer's new manner (boulders cut by planes), each laid over the old one painted in the zone's tiles, which it hides whole.

Usage: node tools/carto/stones.cjs <encargos folder>, which draws the ones to choose from, and then
       python tools/carto/rocks.py <cartografo.html> [small] [zone ...]   -> godot/assets/rocks/<zone>.webp, <zone>-faces.webp, <zone>-small.webp and rocks.json
       ("small": only the stones and the pebbles, which take no marks)

The old one is found in the zone's own tiles, along the outline the Cartographer gives it by itself; what grows over it stays over the new one, which takes the light of its ground. After drawing a zone's tiles again, run this for it.
"""
import importlib, json, os, sys
import numpy as np
from PIL import Image, ImageFilter
APP, WANT = sys.argv[1], [v for v in sys.argv[2:] if v != 'small']; ONLY = 'small' in sys.argv[2:]
ZONES = dict(quarry='quarry', marsh='marsh', ash='cinder', crag='crag', rime='rime', gale='gale')      # the script, and the folder of its tiles
KINDS = ('bigRockA', 'bigRockB'); SIDE = 3                     # squares of the picture of each (whole: the app draws whole squares)
OUT = 'godot/assets/rocks/'; FINE = 96                        # (the new ones are finer than the tiles)
PICK = 'test/stones/'; COUNT = 40; PPX = 160; SHADE = np.array([.9, .89, .88])

def fit(al, some, n, px, ppx=PPX):
    old = Image.fromarray(((al > .3) * 255).astype('u1')).filter(ImageFilter.MaxFilter(7)); ys, xs = np.nonzero(np.asarray(old)); way = []
    for k in range(COUNT):
        pic_, _ = some[k]; m_ = np.asarray(pic_)[..., 3] > 200; h_ = m_.shape[0]; got = None
        for sc in np.arange(.8, 1.2 if ppx == PPX else 1.4, .02):
            for ox in range(-8, 9, 2):
                for oy in range(-8, 9, 2):
                    u, v = ((xs - n / 2 - ox) / px / sc * ppx + h_ / 2).astype(int), ((ys - n / 2 - oy) / px / sc * ppx + h_ / 2).astype(int)
                    if (u < 0).any() or (v < 0).any() or (u >= h_).any() or (v >= h_).any(): continue
                    e = m_[v, u].mean()
                    if got is None or e > got[0]: got = (e, sc, ox, oy)
            if got and got[0] >= .999: break
        if got and got[0] >= .999: way.append((got[1], k, got[2], got[3]))
    return sorted(way)

# ---- the small ones: what each is, the pictures to choose from, squares they take, pixels a square of those pictures
SMALL = {('rock', 1): ('small', 1.25, 320), ('snowRock', 1): ('cold', 1.25, 320), ('snowRock', 2): ('coldbig', 2.5, 160), ('pebbles', 1): ('bit', 1.25, 640)}

def islands(m):
    """The separate pieces of a mask: [(x, y, half its length), ...], in pixels."""
    left, out = m.copy(), []
    for y, x in zip(*np.nonzero(m)):
        if not left[y, x]: continue
        left[y, x] = False; todo, got = [(y, x)], []
        while todo:
            a, b = todo.pop(); got.append((a, b))
            for c, d in ((a + 1, b), (a - 1, b), (a, b + 1), (a, b - 1)):
                if 0 <= c < m.shape[0] and 0 <= d < m.shape[1] and left[c, d]: left[c, d] = False; todo.append((c, d))
        q = np.array(got, float); c = (q.max(0) + q.min(0)) / 2
        if len(got) > 12: out.append((c[1], c[0], np.hypot(*(q - c).T).max()))
    return out

def small(name, folder):
    import town as T
    sys.argv = ['x', 'data']; m = importlib.import_module(name); px, off = T.PX, getattr(m, 'OFF', 3); rng = np.random.default_rng(11); over = os.path.isdir(f'godot/assets/maps/{folder}/over'); held, olds, fine, fits, packs, last, items, far = {}, {}, {}, {}, {}, [], [], []
    def tile(a, b):
        if (a, b) not in held:
            f = f'godot/assets/maps/{folder}/{"over/" if over else ""}{a}-{b}.webp'; held[a, b] = Image.open(f).convert('RGBA') if os.path.exists(f) else Image.new('RGBA', (round(m.TW * px), round(m.TH * px)))
        return held[a, b]
    todo = [o for o in m.THINGS if (o['t'], o.get('w', 1)) in SMALL and 0 <= o['x'] - off <= m.W - o.get('w', 1) and 0 <= o['y'] - off <= m.H - o.get('h', 1)]
    # the old ones are four drawings of each, one for every quarter turn: as they are in the tiles, and three times as fine (the app draws no more than 240 a square)
    keys = sorted({(o['t'], o.get('w', 1), o['r'] % 4) for o in todo})
    for big, to in ((1, olds), (3, fine)):
        files = T.draw(APP, [dict(doc=m.doc(11, 11, objs=[dict(id='c0', k='p', t=t, x=5.5 - w / 2, y=5.5 - w / 2, r=r, **(dict(w=w, h=w) if w > 1 else {}))]), opt=dict(px=px * big, bg='none', area=dict(x=4, y=4, w=SIDE, h=SIDE))) for t, w, r in keys])
        for k, f in zip(keys, files): to[k] = np.asarray(Image.open(f).convert('RGBA')).astype(float)
    n = round(SIDE * px)
    for o in todo:
        w = o.get('w', 1); key = (o['t'], w, o['r'] % 4); kind, wide, ppx = SMALL[key[:2]]; own = olds[key]; al = np.clip((own[..., 3] / 255 - .6) / .35, 0, 1); c = (o['x'] - off + w / 2, o['y'] - off + w / 2)
        if kind not in packs: packs[kind] = [(Image.open(f'{PICK}{kind}-{k}.png').convert('RGBA'), None) for k in range(COUNT)]
        x0, y0 = round((c[0] - SIDE / 2) * px), round((c[1] - SIDE / 2) * px); pic = Image.new('RGBA', (n, n)); tw, th = m.TW * px, m.TH * px
        for a in range(max(0, x0 // tw), min(-(-m.W // m.TW) - 1, (x0 + n) // tw) + 1):
            for b in range(max(0, y0 // th), min(-(-m.H // m.TH) - 1, (y0 + n) // th) + 1): pic.paste(tile(a, b), (a * tw - x0, b * th - y0))
        # where the tile has it
        there = np.asarray(pic).astype(float); ys, xs = np.nonzero(al > .9); mine = own[ys, xs, :3]; best = None
        for dy in range(-14, 15):
            for dx in range(-14, 15):
                y, x = np.clip(ys + dy, 0, n - 1), np.clip(xs + dx, 0, n - 1); d = there[y, x, :3] - mine; e = np.abs(d - np.median(d, axis=0)).mean() + (there[y, x, 3] < 128).mean() * 60
                if best is None or e < best[0]: best = (e, dx, dy)
        e, dx, dy = best
        if e > 25: continue      # (there is none there: the reeds or the snow have it covered)
        d = np.abs((q := there[ys + dy, xs + dx, :3] - mine) - np.median(q, axis=0)).max(-1); grown = np.zeros((n, n), bool); grown[ys + dy, xs + dx] = d > 60 if not over else there[ys + dy, xs + dx, 3] < 128
        far.append((round(e, 1), o['t'], round(c[0]), round(c[1]), dx, dy, round(float(grown.sum() / len(ys)), 2)))
        N = round(wide * FINE); new = Image.new('RGBA', (N, N)); at = lambda u, v: (N / 2 + (u - n / 2 + dx) / px * FINE, N / 2 + (v - n / 2 + dy) / px * FINE)      # a pixel of its picture -> of the new one
        if kind == 'bit':
            # a new one over each, and a few more
            if key not in fits: p = fine[key]; fits[key] = islands((p[..., 3] > 240) & (p[..., :3].max(-1) > 62))
            lay = [(*at(u / 3, v / 3), (l / 3 / px + .014) * rng.uniform(1, 1.18)) for u, v, l in fits[key]]
            for _ in range(int(rng.integers(0, 4))): a, l = rng.uniform(0, 6.28), rng.uniform(.08, .3); lay.append((N / 2 + dx / px * FINE + np.cos(a) * l * FINE, N / 2 + dy / px * FINE + np.sin(a) * l * FINE, rng.uniform(.022, .034)))
            for u, v, l in lay: s_ = packs[kind][int(rng.integers(COUNT))][0]; q = round(.375 * FINE * l / .112); new.alpha_composite(s_.resize((q, q), Image.LANCZOS), (round(u - q / 2), round(v - q / 2)))
            drop = (.02, .03)
        else:
            if key not in fits: fits[key] = fit(al, packs[kind], n, px, ppx)
            way = [v for v in fits[key] if v[1] not in last]; sc, k, ox, oy = way[int(rng.integers(0, min(10, len(way))))]; last = (last + [k])[-8:]; s_ = packs[kind][k][0]; q = round(s_.width / ppx * FINE * sc); u, v = at(n / 2 + ox, n / 2 + oy); new.paste(s_.resize((q, q), Image.LANCZOS), (round(u - q / 2), round(v - q / 2))); drop = (.05 * w, .075 * w)
        was = (np.median(there[ys + dy, xs + dx, :3], axis=0) + 1) / (np.median(mine, axis=0) + 1); tint = np.clip(was.mean() * .6 + was * .4, .45, 1.05) * (SHADE if 'cold' not in kind else .94)
        q = np.asarray(new).astype(float); q[..., :3] = np.clip(q[..., :3] * tint, 0, 255); new = Image.fromarray(q.round().astype('u1'))
        if 'cold' in kind:      # its snow, the old one's, stays on it
            p = fine[key]; snow = ((p[..., 3] > 240) & (p[..., :3].mean(-1) > 196)).astype('u1') * 255; s_ = p.copy(); s_[..., :3] = np.clip(s_[..., :3] * tint / .94, 0, 255); s_ = Image.fromarray(s_.astype('u1')); s_.putalpha(Image.fromarray(snow).filter(ImageFilter.MaxFilter(5)).filter(ImageFilter.GaussianBlur(1.2))); z = round(SIDE * FINE); s_ = s_.resize((z, z), Image.LANCZOS); u, v = at(0, 0); wrap = Image.new('RGBA', (N, N)); wrap.paste(s_, (round(u), round(v))); dim = Image.new('RGBA', (N, N), (40, 48, 70, 0)); dim.putalpha(wrap.getchannel('A').filter(ImageFilter.GaussianBlur(1.5)).point(lambda v: round(v * .5))); low = Image.new('RGBA', (N, N)); low.paste(dim, (2, 3)); body = new.getchannel('A'); new.alpha_composite(low); new.alpha_composite(wrap); new.putalpha(Image.fromarray(np.minimum(np.asarray(new)[..., 3], np.asarray(body))))
        shade = Image.new('L', (N, N)); shade.paste(new.getchannel('A'), (round(drop[0] * FINE), round(drop[1] * FINE))); dark = Image.new('RGBA', (N, N), (13, 10, 7, 0)); dark.putalpha(shade.filter(ImageFilter.GaussianBlur(1)).point(lambda v: round(v * .3))); dark.alpha_composite(new)
        if grown.sum() > .06 * len(ys):
            z = round(SIDE * FINE); cut = Image.fromarray((grown * 255).astype('u1')).filter(ImageFilter.MinFilter(3)).filter(ImageFilter.MaxFilter(5)).resize((z, z), Image.BILINEAR); hole = Image.new('L', (N, N)); hole.paste(cut, (round(N / 2 - z / 2), round(N / 2 - z / 2))); dark.putalpha(Image.fromarray((np.asarray(dark)[..., 3] * (1 - np.asarray(hole) / 255.)).astype('u1')))
        items.append((N, dark, (x0 + n / 2) / px * T.T, (y0 + n / 2) / px * T.T))
    # in rows, the big ones last
    items.sort(key=lambda v: v[0]); wide, x, y, tall, out = 2400, 0, 0, 0, []
    for N, im, a, b in items:
        if x + N > wide or N != tall and tall: x, y = 0, y + tall
        out.append([round(a, 1), round(b, 1), x, y, N]); x, tall = x + N, N
    sheet = Image.new('RGBA', (wide, y + tall))
    for (N, im, *_), q in zip(items, out): sheet.paste(im, (q[2], q[3]))
    sheet.save(f'{OUT}{name}-small.webp', 'WEBP', quality=92, exact=True); far.sort(); print(name, len(items), 'small', sheet.size, 'least like their own:', far[-6:], 'most covered:', sorted(far, key=lambda v: v[-1])[-5:], flush=True)
    return out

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
    for z in WANT or ZONES:
        if not ONLY: all_[z] = zone(z, ZONES[z])
        all_[z]['small'] = small(z, ZONES[z])
    json.dump(all_, open(f, 'w', newline='\n'), separators=(',', ':'))

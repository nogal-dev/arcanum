"""The travellers' fields (v0.149): in each zone, a strip of trodden ground along the road where a company can stop: its stalls to the road,
its tents and its fire behind them, and its wagons at the back. Nobody is there yet: only the ruts of whoever left, where their tents
stood, and a cold fire. What each needs is worked out from its road, so that it goes with it; the zone's file keeps it as `field`."""
import math, random
import numpy as np
from PIL import ImageDraw
from town import inside
from land import near, smooth

class Field:
    def __init__(s, road, a, b, side, deep, gap=1.4, seed=1):
        """Along road, from the point of it nearest to a to the one nearest to b; side: 1 to the right of that way, -1 to its left;
        deep: how far back it goes, from one end to the other."""
        l = smooth(road, 12); i, j = (min(range(len(l)), key=lambda k: math.dist(l[k], q)) for q in (a, b)); l = l[i:j + 1] if i < j else l[j:i + 1][::-1]
        run = [0]
        for p, q in zip(l, l[1:]): run.append(run[-1] + math.dist(p, q))
        s.l, s.run, s.side, s.deep, s.gap = l, run, side, deep, gap; s.long = run[-1]; n = 26
        s.poly = [s.at(k / n, 0) for k in range(n + 1)] + [s.at(k / n, 1) for k in range(n, -1, -1)]
        # (each company left it its own way: one end or the other first, nothing quite in line)
        g = random.Random(seed); flip = (lambda t: t) if seed % 2 else (lambda t: 1 - t); j = lambda t, v, a=.022, b=.05: (min(.93, max(.07, flip(t) + g.uniform(-a, a))), v + g.uniform(-b, b)); s.seed = seed
        back = [j(t, v) for t, v in ((.1, .76), (.3, .84), (.5, .82), (.7, .86), (.9, .76))]; s.wagons = [s.spot(t, v, 9) for t, v in back]
        s.stalls = [s.spot(*j(t, .15, .03, .03), 3) for t in (.16, .39, .62, .84)]; s.tents = [s.spot(*j(t, v), 14) for t, v in ((.2, .52), (.4, .56), (.79, .52))]; s.fire = s.at(*j(.59, .53))
        s.slept = [(g.uniform(1.15, 1.75), g.uniform(.95, 1.3), g.uniform(.45, 1), g.randrange(1000)) for _ in s.tents]      # how big each was, and how long ago it went
        # the wagons come in by one end, go along between the stalls and the tents, and leave by the other; and each has backed into its place
        lane = [s.at(t, v) for t, v in ((-.05, -.22), (.05, .1), (.16, .3), (.33, .33), (.5, .3), (.7, .33), (.85, .3), (.95, .1), (1.05, -.22))]; s.ruts = [(smooth(lane, 8), .85)]
        for k, (t, v) in enumerate(back):
            u = (-1 if k % 2 else 1) * (1 if .2 < t < .8 else 1 if t < .5 else -1); r = 5.5 / s.long * g.uniform(.8, 1.25); s.ruts.append((smooth([s.at(t + r * u, .27), s.at(t + r * .62 * u, .33), s.at(t + r * .2 * u, .47), s.at(t + r * .03 * u, .65), s.at(t, v + .12)], 8), g.uniform(.45, .85)))
    def road(s, t):
        """That far along its stretch of road (0 to 1, and on past its ends), and which way it goes there."""
        u = t * s.long; k = max(0, min(len(s.l) - 2, next((i for i in range(len(s.run) - 1) if s.run[i + 1] >= u), len(s.l) - 2))); a, b = s.l[k], s.l[k + 1]; L = math.dist(a, b) or 1; v = u - s.run[k]
        # (which way, taken from a good stretch of it: a bend must not fold what lies along it)
        f = lambda q: s.l[max(0, min(len(s.l) - 1, min(range(len(s.run)), key=lambda i: abs(s.run[i] - q))))]; p, q = f(u - 5), f(u + 5); M = math.dist(p, q) or 1
        return (a[0] + (b[0] - a[0]) / L * v, a[1] + (b[1] - a[1]) / L * v), ((q[0] - p[0]) / M, (q[1] - p[1]) / M)
    def at(s, t, v):
        """A place in it: how far along, and how far back from the road (0 to 1)."""
        p, (ux, uy) = s.road(t); d = s.deep; w = max(0, min(1, t)) * (len(d) - 1); i = min(len(d) - 2, int(w)); far = s.gap + v * (d[i] + (d[i + 1] - d[i]) * (w - i)); return (p[0] - uy * s.side * far, p[1] + ux * s.side * far)
    def spot(s, t, v, wob):
        _, (ux, uy) = s.road(t); return (*s.at(t, v), round(math.degrees(math.atan2(uy, ux)) + random.Random(f'{t}{v}').uniform(-wob, wob), 1))
    def free(s, x, y, r=0): return not inside((x, y), s.poly) and near((x, y), s.poly, True) > r and all(math.dist((x, y), q[:2]) > 1.9 + r for q in s.wagons)
    def clear(s, things, off=3, size=lambda o: max(o.get('w', 1), o.get('h', 1))):
        """What was scattered over it before goes; the rest stays exactly where it was."""
        things[:] = [o for o in things if s.free(o['x'] - off + o.get('w', 1) / 2, o['y'] - off + o.get('h', 1) / 2, min(.95, .35 * size(o)) + .3)]
    def data(s, U): return dict(fire=[U(v) for v in s.fire], wagons=[[U(x), U(y), a] for x, y, a in s.wagons], stalls=[[U(x), U(y), a] for x, y, a in s.stalls], tents=[[U(x), U(y), a] for x, y, a in s.tents], edge=[U(c) for p in s.poly for c in p])

    # ---- the ground
    def paint(s, w, earth, pale, seed=700, much=.8):
        """w: a window on the zone (land.Window). earth: the floor its trodden ground is of; pale: the grass that was under a tent."""
        if not any(w.x - 6 < a < w.x + w.w + 6 and w.y - 6 < b < w.y + w.h + 6 for a, b in s.poly): return
        F = lambda size, k: w.field(size, seed + k) - .5; X, Y = w.X[None, :], w.Y[:, None]; clip = np.clip; d = w.inward(s.poly) + F(3.2, 1) * 2.6 + F(.6, 2) * .7
        # beaten more along the lane, by the stalls and round the fire than in the corners
        lane = w.distance(s.ruts[0][0], False)[0]; hearth = np.hypot(X - s.fire[0], Y - s.fire[1]); beat = clip(.5 + F(4.5, 3) * 1.5 + .4 * clip(1 - lane / 2.2, 0, 1) + .5 * clip(1 - hearth / 3.2, 0, 1), .14, 1)
        w.over((earth[0], earth[1], .6), clip(d * .9, 0, 1) * beat * much, seed + 4); w.light(1 - .05 * clip(d, 0, 1) * beat)
        for i, (x, y, a) in enumerate(s.wagons):      # worn where each wagon stood and its horses waited, with some of their straw
            c, z = math.cos(math.radians(a)), math.sin(math.radians(a)); u, v = (X - x) * c + (Y - y) * z, -(X - x) * z + (Y - y) * c; g = np.hypot(u / 1.5, v / 2.1) + F(1.6, 40 + i) * 1.3
            if g.min() > 2: continue
            w.over((earth[0], earth[1], .6), clip((1.05 - g) * 1.6, 0, 1) * .5, seed + 50 + i); w.tint((206, 180, 104), clip((w.field(.22, seed + 60 + i, ((1, 1),)) - .72) * 9, 0, 1) * clip((1.5 - g) * 1.5, 0, 1) * clip(F(1.3, 70 + i) * 7, 0, 1) * .6)
        for i, ((x, y, a), (p, q, k, sd)) in enumerate(zip(s.tents, s.slept)):      # where they slept: flattened grass, the longer ago the fainter, and the holes of the pegs
            c, z = math.cos(math.radians(a)), math.sin(math.radians(a)); u, v = (X - x) * c + (Y - y) * z, -(X - x) * z + (Y - y) * c; g = ((np.abs(u) / p) ** 2.8 + (np.abs(v) / q) ** 2.8) ** (1 / 2.8) + F(1.1, 80 + i) * .42 + F(.35, 90 + i) * .16
            if g.min() > 3: continue
            w.over((pale[0], pale[1], .8), clip((1 - g) * 3.2, 0, 1) * clip(.75 + F(.9, 100 + i) * 1.4, 0, 1) * .62 * k, seed + 6 + i); w.light(1 - .09 * k * clip(1 - np.abs(g - 1.05) / .14, 0, 1) * clip(F(1.4, 110 + i) * 6 + .5, 0, 1))
            r = random.Random(sd)
            for m in range(8):
                b = math.tau * m / 8 + r.uniform(-.12, .12)
                if r.random() < .75: w.tint((52, 43, 34), clip((.075 - np.hypot(u - math.cos(b) * (p + .5), v - math.sin(b) * (q + .5))) * 22, 0, 1) * .65)
        for x, y, a in s.stalls:      # and where they sold: a long trodden patch before the board, and its four posts
            c, z = math.cos(math.radians(a)), math.sin(math.radians(a)); u, v = (X - x) * c + (Y - y) * z, -(X - x) * z + (Y - y) * c
            if np.hypot(u, v).min() > 4: continue
            w.over((earth[0], earth[1], .6), clip((1 - np.hypot(u / 1.9, v / 1.1) + F(1.2, 7) * .5) * 3, 0, 1) * .7, seed + 8)
            for p, q in ((-1.1, -.6), (1.1, -.6), (-1.1, .6), (1.1, .6)): w.tint((50, 41, 33), clip((.09 - np.hypot(u - p, v - q)) * 20, 0, 1) * .7)
        for i, (l, k) in enumerate(s.ruts):
            g = w.distance(l, False)[0]
            if g.min() > 3: continue
            # (they fade at both ends: a wheel leaves no mark where it turned off, nor where it stood)
            away = np.minimum(np.hypot(X - l[-1][0], Y - l[-1][1]), np.hypot(X - l[0][0], Y - l[0][1])); ends = clip((away - .75) / 1.6, 0, 1) if i else 1; m = clip(1 - np.abs(np.abs(g - .52) + F(.5, 9 + i) * .16) / .12, 0, 1) * clip((w.field(1.8, seed + 20 + i) - .36) * 5, 0, 1) * k * ends
            w.light(1 - .27 * m)
        # the fire, that nobody has lit for a while, and what was swept out of it
        g = hearth + F(1.1, 10) * .9; w.tint((54, 48, 46), clip((.72 - g) * 3, 0, 1) * .8); w.tint((172, 165, 158), clip((.46 - g) * 4, 0, 1) * .7); w.tint((70, 63, 58), clip((1.6 - g) * 1.2, 0, 1) * clip(F(.5, 11) * 5, 0, 1) * .4)
    def stones(s, pic):
        """The ring of stones round the fire, and what is left of its wood."""
        if not pic.box([s.fire], 90): return
        x, y = s.fire; g = random.Random(s.seed); draw = lambda f: f(ImageDraw.Draw(pic.im))
        for i in range(9):
            a = i / 9 * math.tau + g.uniform(-.16, .16); f = g.uniform(.66, .8); c = (x + math.cos(a) * f, y + math.sin(a) * f); k = g.randrange(118, 158); z = g.uniform(.13, .19); r = [g.uniform(.8, 1.15) for _ in range(6)]
            if g.random() < .12: continue
            sh = [pic.P((c[0] + .05 + math.cos(j * 1.05) * z, c[1] + .07 + math.sin(j * 1.05) * z * .9)) for j in range(6)]; q = [pic.P((c[0] + math.cos(j * 1.05) * z * r[j], c[1] + math.sin(j * 1.05) * z * .86 * r[j])) for j in range(6)]
            draw(lambda d: (d.polygon(sh, fill=(52, 46, 40)), d.polygon(q, fill=(k, k - 5, k - 12), outline=(62, 55, 50))))
        for a, l in ((.5, .56), (2.1, .42), (4.2, .5)): draw(lambda d: d.line([pic.P((x + math.cos(a) * .1, y + math.sin(a) * .1)), pic.P((x + math.cos(a) * l, y + math.sin(a) * l))], fill=(34, 28, 26), width=7))

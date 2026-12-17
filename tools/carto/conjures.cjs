// The art of conjurings in the Troubles' scenes (Cartographer v906+), added to godot/assets/troubles/art.json beside
// the spells' looks (run tools/carto/troubles.cjs first). For every stage of a scene and every element the
// Cartographer draws a conjuring for: the ground as the conjuring leaves it, and each conjured thing as a loose piece
// (the lever, the pump, each ramp, post or block), so Godot can grow them out of the circle. Look keys put "c:" before
// the element: "stuck--c:steel-100". A conjuring the Cartographer draws as its element's spell there gets that look
// (the wind herding rain over the field looks like water). Things that reach outside the scene are drawn here as
// strips and objects (the vine rope to a fresh stump, the channel to the stream) and kept as "extras" in squares.
// Usage: node tools/carto/conjures.cjs <path to cartografo.html> [farm]  (farm: only Pell's farmhouse)
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const app = process.argv[2];
if (!app) { console.error('Usage: node tools/carto/conjures.cjs <cartografo.html>'); process.exit(1); }
const OUT = 'godot/assets/troubles';
const SCENES = { cartmud: 'cartMud', dryfield: 'dryField', frozenwell: 'frozenWell', rockslide: 'rockslide', fogroad: 'foggyRoad' };

(async () => {
  const c = await openCarto(app);
  try {
    const art = JSON.parse(fs.readFileSync(path.join(OUT, 'art.json'), 'utf8'));
    const webp = src => c.call(async (C, src) => {
      if (!src) return null;
      const i = new Image(); await new Promise((ok, no) => { i.onload = ok; i.onerror = no; i.src = src; });
      const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
      return cv.toDataURL('image/webp', .85);
    }, src);
    for (const [id, scene] of Object.entries(process.argv[3] === 'farm' ? {} : SCENES)) {
      const out = art.scenes[id];
      const info = await c.call((C, k) => C.info().troubles[k], scene);
      const stages = Object.keys(out.looks).map(k => k.split('-')[0]).filter((s, i, a) => a.indexOf(s) === i);
      // a list in the parts ("ramps") is one piece per item of its part ("ramp0", "ramp1"...)
      const single = key => info.parts.find(p => key === p + 's' || key === p + 'es');
      for (const stage of stages) {
        for (const el of info.conjures) {
          const key = `${stage}--c:${el}-100`;
          const opts = { px: 70, seed: 1, dir: 'e', stage, conjure: el, amount: 1 };
          const raw = await c.call((C, k, o) => C.parts(k, o), scene, opts);
          const look = out.looks[key] = { parts: {} };
          const save = async (name, src) => {
            const png = await webp(src); if (!png) return;
            const file = `scenes/${id}-${stage}-c-${el}-${name}.webp`; savePng(png, path.join(OUT, file)); look[name] = file;
          };
          await save('ground', await c.call((C, k, o) => C.stamp(k, { ...o, pieces: false }), scene, opts));
          for (const [k, v] of Object.entries(raw)) {
            if (k === 'path') { look.path = v; continue; }
            const part = Array.isArray(v) ? single(k) : k;
            if (!part) { console.log('  (no part for', k + ')'); continue; }
            const items = Array.isArray(v) ? v.map((it, n) => [part + n, it, n]) : [[k, v, null]];
            for (const [name, it, n] of items) {
              if (!out.pieces.includes(name)) out.pieces.push(name);
              if (it === null || it.gone) { look.parts[name] = null; continue; }
              look.parts[name] = { rot: 0, ...it };
              await save(name, await c.call((C, k, o, p, n) => C.stamp(k, { ...o, part: p, ...(n === null ? {} : { n }) }), scene, opts, part, n));
            }
          }
          // the channel from the stream: its strip along the path the Cartographer gives
          if (look.path) {
            const s = await c.call((C, p) => C.strip('channel', { path: p, seed: 3, px: 70 }), look.path);
            const file = `scenes/${id}-${stage}-c-${el}-channel.webp`; savePng(await webp(s.png), path.join(OUT, file));
            look.extras = [{ file, x: s.x, y: s.y }];
          }
          console.log(' ', id, key, Object.keys(look.parts).length, 'pieces');
        }
        // drawn as that element's spell there
        for (const [el, as] of Object.entries(info.conjuresAsSpell || {})) {
          if (typeof as !== 'string') continue;
          const from = out.looks[`${stage}--${as}-100`];
          if (from) out.looks[`${stage}--c:${el}-100`] = from;
        }
      }
      // the cart pulled out by a vine rope tied to a stump that has just sprouted beside the road
      if (id === 'cartmud') for (const stage of stages) {
        const base = out.looks[`${stage}---`];
        const cart = base.parts.cart, at = [cart.x - 2.6, cart.y - 2.4];
        const rope = await c.call((C, p) => C.strip('vineRope', { path: p, seed: 2, px: 70 }), [[cart.x - .6, cart.y - .3], at]);
        const stump = await c.call(C => C.object('stump', { seed: 2, px: 70 }));
        const rf = `scenes/cartmud-${stage}-c-plant-rope.webp`, sf = `scenes/cartmud-c-plant-stump.webp`;
        savePng(await webp(rope.png), path.join(OUT, rf)); savePng(await webp(stump.png ?? stump), path.join(OUT, sf));
        out.looks[`${stage}--c:plant-100`] = { ...base, extras: [{ file: rf, x: rope.x, y: rope.y }, { file: sf, cx: at[0], cy: at[1] }] };
      }
      console.log('scene', id);
    }
    // Pell's farmhouse (v905): what earth, wind and steel leave on it, over each damage state, kept as what they
    // add to that state (like the spells' marks): the trench and heaps, the flattened grass, the steel beams
    const FARM = { id: 'farmfire', map: 'maps/hollowmere.carto.json', rects: [[3, 31, 7, 6]], seed: 7 };
    const doc = JSON.parse(fs.readFileSync(FARM.map, 'utf8'));
    const marks = art.buildings.farmfire.marks;
    const [mx, my, mw, mh] = marks.area;
    for (const st of ['intact', 'scorch', 'burnt']) for (const el of ['earth', 'wind', 'steel']) for (const layer of ['base', 'roof']) {
      const plain = st === 'intact' ? [] : [{ rects: FARM.rects, state: st, seed: FARM.seed }];
      const withEl = [{ rects: FARM.rects, ...(st === 'intact' ? {} : { state: st }), conjure: el, amount: 1, seed: FARM.seed }];
      const png = await c.call(async (C, d, o, p0, p1) => {
        const a = C.render(d, { ...o, damage: p0 }), z = C.render(d, { ...o, damage: p1 });
        const load = src => new Promise((ok, no) => { const i = new Image(); i.onload = () => ok(i); i.onerror = no; i.src = src; });
        const [A, Z] = await Promise.all([load(a), load(z)]);
        const cv = document.createElement('canvas'); cv.width = Z.width; cv.height = Z.height;
        const g = cv.getContext('2d'); g.drawImage(A, 0, 0); const pa = g.getImageData(0, 0, cv.width, cv.height);
        g.clearRect(0, 0, cv.width, cv.height); g.drawImage(Z, 0, 0); const pz = g.getImageData(0, 0, cv.width, cv.height);
        const da = pa.data, dz = pz.data;
        let any = false;
        for (let i = 0; i < dz.length; i += 4)
          if (Math.abs(da[i] - dz[i]) + Math.abs(da[i + 1] - dz[i + 1]) + Math.abs(da[i + 2] - dz[i + 2]) + Math.abs(da[i + 3] - dz[i + 3]) < 6) dz[i + 3] = 0;
          else any = true;
        if (!any) return null;
        g.putImageData(pz, 0, 0);
        return cv.toDataURL('image/webp', .82);
      }, doc, { px: 70, bg: 'none', area: { x: mx, y: my, w: mw, h: mh }, layer }, plain, withEl);
      if (!png) continue;
      const file = `marks/farmfire-mark-${st}-c-${el}-100-${layer}.webp`;
      savePng(png, path.join(OUT, file));
      marks.files[`${st}-c:${el}-100-${layer}`] = file;
    }
    console.log('farmhouse conjurings');
    // plant's malign conjuring: dry brambles from the farmhouse's corner to the neighbour's house (map squares)
    const route = [[9.6, 37.1], [10.4, 38.2], [11.5, 39.1]];
    art.buildings.farmfire.brambles = {};
    for (const state of ['dry', 'charred']) {
      const sp = await c.call((C, p, s) => C.strip('brambles', { path: p, state: s, seed: 4, px: 70 }), route, state);
      const file = `farmfire-brambles-${state}.webp`;
      savePng(await webp(sp.png), path.join(OUT, file));
      art.buildings.farmfire.brambles[state] = { file, x: sp.x, y: sp.y };
    }
    fs.writeFileSync(path.join(OUT, 'art.json'), JSON.stringify(art, null, 1));
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

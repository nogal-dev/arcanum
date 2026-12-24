// The art of the Troubles, from the Cartographer's export mode (v889 or later, CARTO.info().api 2):
// - a building's damage states: intact, scorch, burnt, ruin, each as two layers (base: everything but the roofs;
//   roof: only the roofs, with their soot and holes), cut to the building plus a margin, pixel-aligned with the zone
//   picture;
// - the loose stamps the aftermaths are made of: patches (wet ground, puddles, sand, frost, mud, ash) and rubble.
// - (Cartographer v890+) the marks each of the ten elements leaves on the building, over each damage state (intact,
//   scorch, burnt, ruin), at three amounts (a third, two thirds, all), and wind in eight directions: each kept only as
//   what it adds to that state (the pixels that differ from the plain state), a transparent layer, so 300 of them
//   stay small. They reach three squares out, past the walls (wind's streak, steel's blades).
// Usage: node tools/carto/troubles.cjs <path to cartografo.html> [scenes]
// Writes godot/assets/troubles/*.png and godot/assets/troubles/art.json (where each picture goes, in map squares).
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const app = process.argv[2];
const ONLY = process.argv[3];  // 'scenes': render only the scenes, keeping the rest of art.json as it is
if (!app) { console.error('Usage: node tools/carto/troubles.cjs <cartografo.html>'); process.exit(1); }
const OUT = 'godot/assets/troubles';
const ELEMENTS = ['fire', 'water', 'earth', 'wind', 'steel', 'plant', 'frost', 'lightning', 'steam', 'sand'];
const DIRS = ['n', 'ne', 'e', 'se', 's', 'sw', 'w', 'nw'];
const MARK_CUTS = [.34, .67, 1];
// The scenes (Cartographer v891+): troubles that are not a building but a whole little place, drawn as a stamp
// facing east. Each is rendered per stage (how bad it is), per element at the three amounts, and per state and its
// combinations, as ground (without its loose pieces) plus each loose piece (the cart, the mule...) and where the
// pieces go (CARTO.parts). Godot lays the ground and moves the pieces.
const SCENES = [
  { id: 'cartmud', scene: 'cartMud', seed: 5, stages: ['stuck', 'sinking'], pieces: ['cart', 'animal'],
    states: { frozen: ['fire', 'steam', 'water'] }, overdone: ['lightning'] },
  { id: 'dryfield', scene: 'dryField', seed: 3, stages: ['dry', 'dead'], pieces: [], states: { frosted: ['fire', 'steam'] } },
  { id: 'frozenwell', scene: 'frozenWell', seed: 4, stages: ['frozen'], pieces: ['winch'], states: { vined: ['fire'] },
    overdone: ['earth', 'lightning'] },
  // the big rocks are a list of pieces (rock0, rock1...): earth rolls them aside, lightning blasts them (gone)
  { id: 'rockslide', scene: 'rockslide', seed: 6, stages: ['blocked'], pieces: [], lists: { rock: 'rocks' },
    states: { frozen: ['fire', 'steam'], bound: ['fire'] } },
  // the fog itself is drawn by Godot; the scene is the road and what each element leaves on it
  { id: 'fogroad', scene: 'foggyRoad', seed: 2, stages: ['foggy'], pieces: [] },
];

// The buildings that can be in trouble: the map they are on, and their walls in map squares.
const BUILDINGS = [
  { id: 'farmfire', map: 'maps/hollowmere.carto.json', rects: [[3, 31, 7, 6]], seed: 7 },
];
// The stamps: every kind in a few shapes (w, h in squares; seeds give different ones).
const STAMPS = [
  ['patchWet', [[9, 8, 1]]],
  ['patchWater', [[2, 1.2, 1], [1.5, 1, 2], [2.5, 1.5, 3], [1.2, .8, 4]]],
  ['patchSand', [[7, 6, 1], [3, 1.6, 2], [2.4, 1.4, 3], [3.4, 2, 4]]],
  ['patchFrost', [[8, 7, 1], [2, 1.4, 2], [1.6, 1.2, 3]]],
  ['patchMud', [[8, 7, 1], [2.4, 1.4, 2], [2, 1.2, 3], [3, 1.8, 4]]],
  ['patchAsh', [[9, 8, 1], [3, 2, 2], [2, 1.5, 3]]],
  ['charredBeam', [[0, 0, 1], [0, 0, 2], [0, 0, 3]]],
  ['brokenPlanks', [[0, 0, 1], [0, 0, 2]]],
  ['roofBits', [[0, 0, 1], [0, 0, 2]]],
  ['ashPile', [[0, 0, 1], [0, 0, 2]]],
  ['bucketTipped', [[0, 0, 1]]],
  ['sandbag', [[0, 0, 1], [0, 0, 2]]],
  ['sandbags', [[0, 0, 1]]],
];

(async () => {
  const c = await openCarto(app);
  try {
    const info = await c.call(C => { const i = C.info(); return { api: i.api, build: i.build }; });
    if (!(info.api >= 2) || +String(info.build).replace(/\D/g, '') < 890) throw new Error(`the Cartographer must be v890 or later (this one is ${info.build})`);
    const art = ONLY === 'scenes' ? JSON.parse(fs.readFileSync(path.join(OUT, 'art.json'), 'utf8')) : { build: info.build, px: 70, buildings: {}, stamps: {} };
    for (const b of ONLY === 'scenes' ? [] : BUILDINGS) {
      const doc = JSON.parse(fs.readFileSync(b.map, 'utf8'));
      const xs = b.rects.map(r => r[0]), ys = b.rects.map(r => r[1]);
      const x0 = Math.min(...xs) - 1, y0 = Math.min(...ys) - 1;
      const area = { x: x0, y: y0, w: Math.max(...b.rects.map(r => r[0] + r[2])) + 1 - x0, h: Math.max(...b.rects.map(r => r[1] + r[3])) + 1 - y0 };
      art.buildings[b.id] = { area: [area.x, area.y, area.w, area.h], states: {} };
      const states = ['intact', 'scorch', 'burnt', 'ruin'];
      for (const state of states) {
        const st = state.includes('+') ? state.split('+') : state;
        const damage = state === 'intact' ? [] : [{ rects: b.rects, state: st, seed: b.seed }];
        for (const layer of ['base', 'roof']) {
          const png = await c.call((C, d, o) => C.render(d, o), doc, { px: 70, bg: 'none', area, layer, damage, ...(layer === 'base' ? { ground: 'inside' } : {}) });  // base: only inside the walls, the map gives the ground around (v925); the roof is already bare (asked for inside, it gets a black frame)
          const file = `${b.id}-${state}-${layer}.png`;
          savePng(png, path.join(OUT, file));
          art.buildings[b.id].states[`${state}-${layer}`] = file;
        }
      }
      console.log('building', b.id, area);
      // the marks: a wider area, then for each state the plain picture and, per element, the difference
      const m = { x: x0 - 2, y: y0 - 2, w: area.w + 4, h: area.h + 4 };
      const marks = art.buildings[b.id].marks = { area: [m.x, m.y, m.w, m.h], cuts: MARK_CUTS, files: {} };
      for (const st of ['intact', 'scorch', 'burnt', 'ruin']) {
        for (const el of ELEMENTS) for (const dir of el === 'wind' ? DIRS : ['']) for (const amount of MARK_CUTS) for (const layer of ['base', 'roof']) {
          const plain = st === 'intact' ? [] : [{ rects: b.rects, state: st, seed: b.seed }];
          const withEl = [{ rects: b.rects, state: st === 'intact' ? el : [st, el], amount, seed: b.seed, ...(dir ? { dir } : {}) }];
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
            return cv.toDataURL('image/webp', .82);  // lossy WebP: a fifteenth of the PNG's size, the marks look the same
          }, doc, { px: 70, bg: 'none', area: m, layer }, plain, withEl);
          if (!png) continue;  // this element adds nothing to this layer of this state (fire on a scorch, any roof of the ruins)
          const file = `${b.id}-mark-${st}-${el}${dir ? '-' + dir : ''}-${Math.round(amount * 100)}-${layer}.webp`;
          savePng(png, path.join(OUT, 'marks', file));
          marks.files[`${st}-${el}${dir ? '-' + dir : ''}-${Math.round(amount * 100)}-${layer}`] = 'marks/' + file;
        }
        console.log('marks', b.id, st);
      }
    }
    art.scenes = {};
    for (const sc of SCENES) {
      const info = await c.call((C, k) => C.info().troubles[k], sc.scene);
      // ground: the scene brings its own ground on purpose (the field, the well's frost); road: it lies on a road the map draws (v925)
      const out = art.scenes[sc.id] = { scene: sc.scene, w: info.w, h: info.h, ground: !!info.ground, road: !!info.road, cuts: MARK_CUTS, pieces: [...sc.pieces], looks: {} };
      const looks = [];
      for (const stage of sc.stages) {
        looks.push({ stage });
        for (const el of ELEMENTS) for (const amount of MARK_CUTS) looks.push({ stage, element: el, amount });
        for (const [st, els] of Object.entries(sc.states || {})) {
          looks.push({ stage, state: st });
          for (const el of els) for (const amount of MARK_CUTS) looks.push({ stage, state: st, element: el, amount });
        }
        for (const el of sc.overdone || []) looks.push({ stage, state: 'overdone', element: el, amount: 1 });
      }
      for (const o of looks) {
        const key = [o.stage, o.state || '', o.element || '', o.amount ? Math.round(o.amount * 100) : ''].join('-');
        const opts = { px: 70, seed: sc.seed, dir: 'e', ...o };
        const webp = src => c.call(async (C, src) => {
          if (!src) return null;
          const i = new Image(); await new Promise((ok, no) => { i.onload = ok; i.onerror = no; i.src = src; });
          const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
          return cv.toDataURL('image/webp', .85);
        }, src);
        const look = out.looks[key] = { parts: await c.call((C, k, oo) => C.parts(k, oo), sc.scene, opts) };
        // a list of pieces becomes one piece per item, named by its index; one that is gone is null
        const listed = [];
        for (const [part, list] of Object.entries(sc.lists || {})) {
          (look.parts[list] || []).forEach((it, n) => {
            look.parts[part + n] = it.gone ? null : { ...it, rot: 0 };  // (each comes already turned as in the scene)
            listed.push([part + n, part, n]);
            if (!out.pieces.includes(part + n)) out.pieces.push(part + n);
          });
          delete look.parts[list];
        }
        const save = async (name, src) => {
          const png = await webp(src); if (!png) return;
          const file = `scenes/${sc.id}-${key}-${name}.webp`; savePng(png, path.join(OUT, file)); look[name] = file;
        };
        await save('ground', await c.call((C, k, oo) => C.stamp(k, { ...oo, pieces: false }), sc.scene, opts));
        for (const part of sc.pieces) {
          if (look.parts[part] === null) continue;  // gone (the mule that bolted)
          await save(part, await c.call((C, k, oo, p) => C.stamp(k, { ...oo, part: p }), sc.scene, opts, part));
        }
        for (const [name, part, n] of listed) {
          if (look.parts[name] === null) continue;
          await save(name, await c.call((C, k, oo, p, n) => C.stamp(k, { ...oo, part: p, n }), sc.scene, opts, part, n));
        }
      }
      console.log('scene', sc.id, looks.length, 'looks');
    }
    for (const [t, shapes] of ONLY === 'scenes' ? [] : STAMPS) {
      art.stamps[t] = [];
      for (const [w, h, seed] of shapes) {
        const o = { px: 70, seed };
        if (w) { o.w = w; o.h = h; }
        if (t === 'roofBits') o.rmat = 'thatch';
        const png = await c.call((C, k, oo) => C.stamp(k, oo), t, o);
        const file = `stamp-${t}-${seed}.png`;
        savePng(png, path.join(OUT, file));
        art.stamps[t].push({ file, w, h });
      }
    }
    fs.writeFileSync(path.join(OUT, 'art.json'), JSON.stringify(art, null, 1));
    console.log('stamps', Object.keys(art.stamps).length, '→', OUT);
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

// Pell's farmhouse burnt and in ruins, and the loose pieces round the ruins, from the Cartographer's export mode (v889 or later): each state as two layers (base: everything
// but the roofs; roof: only the roofs, with their soot and holes), cut to the building plus a margin, pixel-aligned with the zone picture. How each trouble looks otherwise is
// slide.cjs, cart.cjs, well.cjs, field.cjs, fog.cjs and farm.cjs.
// Usage: node tools/carto/troubles.cjs <path to cartografo.html>
// Writes godot/assets/troubles/*.png and art.json (where each picture goes, in map squares).
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const app = process.argv[2];
if (!app) { console.error('Usage: node tools/carto/troubles.cjs <cartografo.html>'); process.exit(1); }
const OUT = 'godot/assets/troubles';
// The buildings that can be in trouble: the map they are on, and their walls in map squares.
const BUILDINGS = [
  { id: 'farmfire', map: 'maps/hollowmere.carto.json', rects: [[3, 31, 7, 6]], seed: 7 },
];
// The stamps: every kind in a few shapes (w, h in squares; seeds give different ones).
const STAMPS = [
  ['charredBeam', [[0, 0, 1], [0, 0, 2], [0, 0, 3]]],
  ['brokenPlanks', [[0, 0, 1], [0, 0, 2]]],
  ['roofBits', [[0, 0, 1], [0, 0, 2]]],
  ['ashPile', [[0, 0, 1], [0, 0, 2]]],
  ['bucketTipped', [[0, 0, 1]]],
];

(async () => {
  const c = await openCarto(app);
  try {
    const info = await c.call(C => { const i = C.info(); return { api: i.api, build: i.build }; });
    if (!(info.api >= 2) || +String(info.build).replace(/\D/g, '') < 890) throw new Error(`the Cartographer must be v890 or later (this one is ${info.build})`);
    const art = { build: info.build, px: 70, buildings: {}, stamps: {} };
    for (const b of BUILDINGS) {
      const doc = JSON.parse(fs.readFileSync(b.map, 'utf8'));
      const xs = b.rects.map(r => r[0]), ys = b.rects.map(r => r[1]);
      const x0 = Math.min(...xs) - 1, y0 = Math.min(...ys) - 1;
      const area = { x: x0, y: y0, w: Math.max(...b.rects.map(r => r[0] + r[2])) + 1 - x0, h: Math.max(...b.rects.map(r => r[1] + r[3])) + 1 - y0 };
      art.buildings[b.id] = { area: [area.x, area.y, area.w, area.h], states: {} };
      const states = ['burnt', 'ruin'];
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
    }
    for (const [t, shapes] of STAMPS) {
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

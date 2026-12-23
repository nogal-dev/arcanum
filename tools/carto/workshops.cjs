// The workshops' moving pieces (v0.99), for godot/world/workshops.gd: the barges, a rowing boat, the dock's crane, benches and fountain, and the stakes that shut the avenue.
// Transparent, 64 px a square. (The waterwheels turn, so they are drawn there by code, after the Cartographer's own.)
// Usage: node tools/carto/workshops.cjs <cartografo.html>
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/capital/', M = 4;
const doc = (t, w, h) => ({ app: 'cartografo-de-mazmorras', version: 1, name: t, w: w + 2 * M, h: h + 2 * M, terrain: '.'.repeat((w + 2 * M) * (h + 2 * M)),
  objects: [{ id: 'a', k: 'p', t, x: M, y: M, r: 0 }], order: 1, light: { dark: false, auto: true }, floor0: 'Ground', grid: false });
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    for (const [name, t, w, h, m] of [['barge', 'btBarge', 3, 5, 1], ['barge-iron', 'dwBarge', 3, 5, 1], ['rowboat', 'rowboat', 1, 3, 1], ['crane', 'ptCrane', 3, 3, 2], ['stakes', 'barricade', 2, 1, 1], ['bench', 'gardenBench', 2, 1, 1], ['lamp', 'fireLampPost', 1, 1, 1], ['fountain', 'fountain', 2, 2, 1]])
      savePng(await c.call((C, d, o) => C.render(d, o), doc(t, w, h), { px: 64, bg: 'none', area: { x: M - m, y: M - m, w: w + 2 * m, h: h + 2 * m } }), `${OUT}work-${name}.png`);
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

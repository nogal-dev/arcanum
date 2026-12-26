// The cupboard before the hole in Aldous's kitchen (v0.135), by itself, since it is pushed along the wall: godot/assets/halls/cupboard.webp
// Usage: node tools/carto/vega.cjs <cartografo.html>
const { openCarto, savePng } = require('./carto.cjs');
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    savePng(await c.call(async (C) => {
      const o = { id: 'a', k: 'p', t: 'wardrobe', x: 0, y: 0, w: 2, h: 1, r: 0 };
      return C.render({ app: 'cartografo-de-mazmorras', version: 1, name: 'cupboard', w: 2, h: 1, terrain: '..', lk: {}, wh: '....', wv: '...', el: '00', ck: '00', fog: '', objects: [o], order: 1, combat: { on: false, round: 1, turn: null }, light: { dark: false, auto: true }, floor0: 'Ground', grid: false, amb: {}, blend: 1, createdAt: 0, updatedAt: 0 }, { px: 128, bg: 'none' });
    }), 'test/cupboard.png');
  } finally { await c.close(); }
})();

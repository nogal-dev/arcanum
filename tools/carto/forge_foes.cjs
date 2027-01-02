// The Ember Forge's five creatures, whole movements (Cartographer v1135+): every picture of one creature in a single sheet, all on one
// middle, without shadow, 128 pixels a square; twice as many the golem and half as many again the mantis, that are drawn bigger. The golem comes bare: its crucibles and chains are the game's (world/forge_golem.gd).
// Writes godot/assets/foes/forge/*.webp and test/forge_foes.json, which forge_foes.py turns into godot/assets/foes/forge/foes.json.
// Usage: node tools/carto/forge_foes.cjs <cartografo.html> [id ...], and then python tools/carto/forge_foes.py
const { openCarto, savePng } = require('./carto.cjs');
const fs = require('fs'), PX = 128, OUT = 'godot/assets/foes/forge/';
const KINDS = {
  imp: ['forgeSalamander', { idle: 6, walk: 8, spit: 14 }],
  cinderling: ['forgeSlag', { idle: 6, walk: 10, spit: 16 }],
  flarecaller: ['forgePot', { idle: 6, walk: 10, shut: 6, heat: 10, burst: 11, cool: 8 }],
  emberlancer: ['forgeMantis', { idle: 6, walk: 8, aim: 11, throw: 8, grow: 16 }],
  // (its left throw is the right one the other way round; of the spin, only how it opens its arms: the turning is the game's)
  forgegolem: ['forgeAnvilGolem', { idle: 6, walk: 22, throwR: 54, spinR: 12 }, { part: 'bare' }],
};
// (id_b: its second design, v0.212; Cartographer v1178 to v1184)
for (const [id, design] of Object.entries({ imp: 'axolotl', cinderling: 'glass', flarecaller: 'censer', emberlancer: 'blued', forgegolem: 'brick' })) { const [piece, clips, more] = KINDS[id]; KINDS[id + '_b'] = [piece, clips, { ...more, design }]; }
const DENSE = { forgegolem_b: 256, emberlancer_b: 192, file: 192, clayCrucible: 256, clayLeaning: 256, clayPouring: 256, forgegolem: 256, emberlancer: 192, blade: 192, crucible: 256, leaning: 256, pouring: 256, link: 256, linkSide: 256 };
const BITS = ['fresh', 'warm', 'cold', 'blade', 'crucible', 'leaning', 'pouring', 'link', 'linkSide', 'file', 'clayCrucible', 'clayLeaning', 'clayPouring'];
(async () => {
  const only = process.argv.slice(3), c = await openCarto(process.argv[2]), book = only.length ? JSON.parse(fs.readFileSync('test/forge_foes.json')) : {};
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 1135)) throw new Error(`needs Cartographer v1135 or newer (this is ${v})`);
    for (const [id, [piece, clips, more]] of Object.entries(KINDS)) {
      if (only.length && !only.includes(id)) continue;
      const [url, said] = await c.call(async (C, piece, clips, more, PX) => {
        const pics = [], frames = [], where = {}, all = C.parts(piece, { stage: 'idle0', ...more }).clips; let half = 0;
        for (const [k, n] of Object.entries(clips)) {
          where[k] = { at: pics.length, n, ms: all[k].ms, loop: !!all[k].loop, strike: all[k].strike ?? -1 };
          for (let i = 0; i < n; i++) {
            const o = { stage: k + i, px: PX, shadow: false, ...more }, im = new Image(); im.src = await C.stamp(piece, o); await im.decode();
            const q = document.createElement('canvas'); q.width = im.width; q.height = im.height; const g = q.getContext('2d', { willReadFrequently: true }); g.drawImage(im, 0, 0);
            const d = g.getImageData(0, 0, q.width, q.height).data;
            for (let y = 0; y < q.height; y++) for (let x = 0; x < q.width; x++) if (d[(y * q.width + x) * 4 + 3] > 8) half = Math.max(half, Math.abs(x - q.width / 2), Math.abs(y - q.height / 2));
            pics.push(q); const p = C.parts(piece, o); frames.push({ hit: p.hit, launch: p.launch, hands: p.hands, turn: p.turn || 0 });
          }
        }
        const cell = 2 * Math.ceil(half + 5), n = Math.ceil(Math.sqrt(pics.length)), s = document.createElement('canvas'); s.width = cell * n; s.height = cell * Math.ceil(pics.length / n);
        const g = s.getContext('2d'); pics.forEach((q, i) => { g.save(); g.beginPath(); g.rect(i % n * cell, Math.floor(i / n) * cell, cell, cell); g.clip(); g.drawImage(q, i % n * cell + cell / 2 - q.width / 2, Math.floor(i / n) * cell + cell / 2 - q.height / 2); g.restore(); });
        return [s.toDataURL('image/webp', .92), { px: PX, cell, wide: n, clips: where, frames }];
      }, piece, clips, more || {}, DENSE[id] || PX);
      savePng(url, OUT + id + '.webp'); book[id] = said; console.log(id, said.cell, said.frames.length);
    }
    for (const b of BITS.filter(b => !only.length || only.includes(b))) savePng(await c.call(async (C, b, px) => { const i = new Image(); i.src = await C.stamp('forgeCastings', { stage: b, px, shadow: false }); await i.decode(); const q = document.createElement('canvas'); q.width = i.width; q.height = i.height; q.getContext('2d').drawImage(i, 0, 0); return q.toDataURL('image/webp', .94); }, b, DENSE[b] || PX), OUT + b + '.webp');
    fs.writeFileSync('test/forge_foes.json', JSON.stringify(book));
  } finally { await c.close(); }
})().catch(e => { console.error(e); process.exit(1); });

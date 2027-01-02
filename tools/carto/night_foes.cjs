// The creatures of the night (Cartographer v1172+), whole movements: as those of the water (water_foes.cjs), every picture of one creature in
// a single sheet, all on one middle, without shadow. Writes godot/assets/foes/night/*.webp and test/night_foes.json, which night_foes.py
// turns into godot/assets/foes/night/foes.json. Usage: node tools/carto/night_foes.cjs <cartografo.html> [id ...], then python tools/carto/night_foes.py
const { openCarto, savePng } = require('./carto.cjs');
const fs = require('fs'), OUT = 'godot/assets/foes/night/';
const KINDS = {
  windweasel: ['windWeasel', 120, ['idle', 'walk', 'leap', 'cut']],
  sicklepull: ['pullerSickle', 120, ['idle', 'walk', 'leap', 'cut', 'spin', 'look', 'shove']],
  sicklecut: ['bladeSickle', 120, ['idle', 'walk', 'leap', 'cut', 'spin', 'look']],
  sicklejar: ['jarSickle', 120, ['idle', 'walk', 'leap', 'cut', 'spin', 'look', 'heal']],
  nightjar: ['nightjar', 130, ['idle', 'wake', 'burst', 'walk']],
  // (Rimewater's, v0.212: Cartographer v1188+)
  frostworm: ['frostWorm', 128, ['idle', 'seek', 'warn', 'bite', 'hide', 'rise', 'melt']],
  frosthole: ['frostHole', 128, ['idle']],
  icespider: ['iceSpider', 128, ['idle', 'walk', 'weave', 'warn', 'bite', 'hang']],
  icethread: ['iceThread', 128, ['idle', 'grow', 'broken', 'melted']],
};
// (id_b: its second design, v0.212; Cartographer v1178 to v1184)
for (const [id, design] of Object.entries({ windweasel: 'summer', nightjar: 'ash' })) { const [piece, px, clips, more] = KINDS[id]; KINDS[id + '_b'] = [piece, px, clips, { ...more, design }]; }
(async () => {
  const only = process.argv.slice(3), c = await openCarto(process.argv[2]), book = only.length ? JSON.parse(fs.readFileSync('test/night_foes.json')) : {};
  fs.mkdirSync(OUT, { recursive: true });
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 1172)) throw new Error(`needs Cartographer v1172 or newer (this is ${v})`);
    for (const [id, [piece, px, clips, more]] of Object.entries(KINDS)) {
      if (only.length && !only.includes(id)) continue;
      const [url, said] = await c.call(async (C, piece, clips, more, PX) => {
        const pics = [], frames = [], where = {}, all = C.parts(piece, { stage: 'idle0', ...more }).clips; let half = 0;
        for (const k of clips) {
          const n = all[k].frames;
          where[k] = { at: pics.length, n, ms: all[k].ms, loop: !!all[k].loop, strike: all[k].strike ?? -1 };
          if (all[k].travel) Object.assign(where[k], { go: all[k].travel, moves: all[k].moves });
          for (let i = 0; i < n; i++) {
            const o = { stage: k + i, px: PX, shadow: false, ...more }, im = new Image(); im.src = await C.stamp(piece, o); await im.decode();
            const q = document.createElement('canvas'); q.width = im.width; q.height = im.height; const g = q.getContext('2d', { willReadFrequently: true }); g.drawImage(im, 0, 0);
            const d = g.getImageData(0, 0, q.width, q.height).data; let far = 0;
            for (let y = 0; y < q.height; y++) for (let x = 0; x < q.width; x++) if (d[(y * q.width + x) * 4 + 3] > 8) { half = Math.max(half, Math.abs(x - q.width / 2), Math.abs(y - q.height / 2)); far = Math.max(far, Math.hypot(x - q.width / 2, y - q.height / 2)); }
            pics.push(q); const p = C.parts(piece, o); frames.push({ hit: p.hit, launch: p.launch, eyes: p.eyes, mouth: p.mouth, far: far / PX });
          }
        }
        const cell = 2 * Math.ceil(half + 4), n = Math.ceil(Math.sqrt(pics.length)), s = document.createElement('canvas'); s.width = cell * n; s.height = cell * Math.ceil(pics.length / n);
        const g = s.getContext('2d'); pics.forEach((q, i) => { g.save(); g.beginPath(); g.rect(i % n * cell, Math.floor(i / n) * cell, cell, cell); g.clip(); g.drawImage(q, i % n * cell + cell / 2 - q.width / 2, Math.floor(i / n) * cell + cell / 2 - q.height / 2); g.restore(); });
        return [s.toDataURL('image/webp', .92), { px: PX, cell, wide: n, clips: where, frames }];
      }, piece, clips, more || {}, px);
      savePng(url, OUT + id + '.webp'); book[id] = said; console.log(id, said.cell, said.cell * said.wide, said.frames.length, Object.entries(said.clips).map(([k, q]) => k + ' ' + Math.max(...said.frames.slice(q.at, q.at + q.n).map(f => f.far)).toFixed(2)).join(', '));
    }
    fs.writeFileSync('test/night_foes.json', JSON.stringify(book));
  } finally { await c.close(); }
})().catch(e => { console.error(e); process.exit(1); });

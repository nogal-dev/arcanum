// The dark guild's places (Cartographer v940+): the ruined keep on Gallows Crag, an 'ashCastle' scene of 10 x 10 squares
// with transparent ground, and the reeds that hide the way south of Saltmarsh, a 'reedPass' of 4 x 2 in three stages
// (closed, parting, open: the same reeds moved, frames of one opening).
// Writes godot/assets/ash/keep.png, reeds-<stage>.png and ash.json (parts and solids of each).
// Usage: node tools/carto/ash.cjs <cartografo.html>
const path = require('path'), fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const app = process.argv[2];
const OUT = 'godot/assets/ash';
(async () => {
  const c = await openCarto(app);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    const out = {};
    savePng(await c.call((C) => C.stamp('ashCastle', { px: 70 })), path.join(OUT, 'keep.png'));
    const k = await c.call((C) => ({ parts: C.parts('ashCastle', {}), info: C.info().troubles.ashCastle }));
    out.keep = { w: k.info.w, h: k.info.h, parts: k.parts, solids: k.info.solids };
    out.reeds = {};
    for (const stage of ['closed', 'parting', 'open']) {
      savePng(await c.call((C, s) => C.stamp('reedPass', { px: 70, stage: s }), stage), path.join(OUT, `reeds-${stage}.png`));
      const r = await c.call((C, s) => ({ parts: C.parts('reedPass', { stage: s }), info: C.info().troubles.reedPass }), stage);
      out.reeds[stage] = { w: r.info.w, h: r.info.h, parts: r.parts, solids: r.info.solids };
    }
    fs.writeFileSync(path.join(OUT, 'ash.json'), JSON.stringify(out, null, 1));
    console.log('wrote the keep and the reeds');
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

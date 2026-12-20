// The outlaws' camp (Arcanum v0.65.1, Cartographer v933+): the 'camp' scene, live and broken, as two pictures with
// transparent ground, and its solids in squares of the scene (tall: tents, crates, barrel; low: palisade, log,
// the fallen tent). Usage: node tools/carto/camp.cjs <cartografo.html>  → godot/assets/camp/
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/camp';
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const info = await c.call((C) => C.info().troubles.camp);
    const out = { w: info.w, h: info.h, px: 70, solids: info.solids };
    fs.mkdirSync(OUT, { recursive: true });
    for (const stage of ['live', 'broken']) savePng(await c.call((C, s) => C.stamp('camp', { px: 70, stage: s, seed: 7 }), stage), path.join(OUT, `camp-${stage}.png`));
    fs.writeFileSync(path.join(OUT, 'camp.json'), JSON.stringify(out, null, 1));
    console.log('camp', info.w, 'x', info.h, Object.fromEntries(Object.entries(info.solids).map(([k, v]) => [k, v.length])));
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

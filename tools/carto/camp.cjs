// The outlaws' camps (Arcanum v0.65.3, Cartographer v934+): the 'campLarge' scene (10 x 10 squares), one per camp,
// with its way in facing where you come from (the seed turns the camp; we try seeds until it does). For each camp:
// camp-<zone>-live.png and -broken.png (transparent ground, 70 px a square) and <zone>.json with the parts of both
// stages (fire, entrance, watch, tents, solids...) in squares of the scene.
// Usage: node tools/carto/camp.cjs <cartografo.html>  → godot/assets/camp/
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/camp';
// the side of the camp that faces the zone's entry (from WorldData: the camp's pack and the zone's spawn)
const CAMPS = { quarry: 's', marsh: 'n' };
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    const info = await c.call((C) => C.info().troubles.campLarge);
    for (const [zone, side] of Object.entries(CAMPS)) {
      let seed = 1;
      for (; seed < 200; seed++) {
        const p = await c.call((C, s) => C.parts('campLarge', { stage: 'live', seed: s }), seed);
        if (p.entrance.side === side && (zone !== 'marsh' || seed > 1)) break;
      }
      // the second camp skips the first fitting seed, so the two don't share a layout
      const out = { w: info.w, h: info.h, px: 70, seed, stages: {} };
      for (const stage of ['live', 'broken']) {
        savePng(await c.call((C, s, sd) => C.stamp('campLarge', { px: 70, stage: s, seed: sd }), stage, seed), path.join(OUT, `camp-${zone}-${stage}.png`));
        out.stages[stage] = await c.call((C, s, sd) => C.parts('campLarge', { stage: s, seed: sd }), stage, seed);
      }
      fs.writeFileSync(path.join(OUT, `${zone}.json`), JSON.stringify(out, null, 1));
      console.log(zone, 'seed', seed, 'way in', side, out.stages.live.solids.length, 'solids');
    }
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

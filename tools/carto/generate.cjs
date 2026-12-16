// Generate a map with the Dungeon Cartographer's own generators (export mode, v880+) and save its map file (.json).
// Usage: node tools/carto/generate.cjs <cartografo.html> <kind> "<description>" <out.json> [seed]
//   kind: dungeon, town, tavern, road, ship or camp. The description can be in English or Spanish.
// Prints what the generator understood and what it could not do, and saves the seed beside the map
// (<out>.seed) so the same map can be made again: pass that seed to get it back.
// Example: node tools/carto/generate.cjs cartografo.html road "a swamp road with pools" maps/marsh2.carto.json
const fs = require('fs');
const { openCarto } = require('./carto.cjs');
const [app, kind, describe, out, seedArg] = process.argv.slice(2);
if (!app || !kind || !describe || !out) { console.error('Usage: node tools/carto/generate.cjs <cartografo.html> <kind> "<description>" <out.json> [seed]'); process.exit(1); }
(async () => {
  const c = await openCarto(app);
  try {
    const opts = { describe, ...(seedArg !== undefined ? { seed: isNaN(+seedArg) ? seedArg : +seedArg } : {}) };
    const r = await c.call((C, k, o) => C.generate(k, o), kind, opts);
    fs.writeFileSync(out, JSON.stringify(r.map));
    fs.writeFileSync(out + '.seed', String(r.seed) + '\n');
    console.log('generated', out, `${r.map.w}x${r.map.h}`, 'seed', r.seed);
    if (r.understood) console.log('understood:', typeof r.understood === 'string' ? r.understood : JSON.stringify(r.understood));
    if (r.notDone && (r.notDone.length ?? 1)) console.log('not done:', typeof r.notDone === 'string' ? r.notDone : JSON.stringify(r.notDone));
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

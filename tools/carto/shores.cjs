// The rivers, lava and chasms of the maps on their own, with nothing round them, for their exact outline (v0.86).
// Usage: node tools/carto/shores.cjs <path to cartografo.html> <out folder> [map ...]; then python tools/carto/shores.py <out folder>
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const [app, out, ...only] = process.argv.slice(2);
if (!app || !out) { console.error('Usage: node tools/carto/shores.cjs <cartografo.html> <out folder> [map ...]'); process.exit(1); }
const KINDS = { marsh: 'foul', cinder: 'lava', crag: 'chasm' };  // the stroke that is the crossing in each map
(async () => {
  const c = await openCarto(app);
  try {
    for (const name of only.length ? only : Object.keys(KINDS)) {
      const doc = JSON.parse(fs.readFileSync(`maps/${name}.carto.json`, 'utf8'));
      // ',' is a square drawn as nothing
      doc.terrain = ','.repeat(doc.w * doc.h);
      doc.objects = doc.objects.filter(o => o.k === 'r' && o.st === KINDS[name]);
      const png = await c.call((C, d) => C.render(d, { px: 32, bg: 'none' }), doc);
      savePng(png, path.join(out, name + '.png')); console.log('rendered', name, doc.objects.length);
    }
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

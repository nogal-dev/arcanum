// The trial house's pictures (docs/pisos.md): storeys.py writes the job and puts the result in the game; run it through there.
// Usage: node tools/carto/storeys.cjs <cartografo.html> <job folder>
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const DIR = process.argv[3] + '/';
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const { px, jobs, solids, roof } = JSON.parse(fs.readFileSync(DIR + 'job.json', 'utf8'));
    for (const [name, doc, o] of jobs) savePng(await c.call((C, d, o) => C.render(d, o), doc, { px, ...o }), `${DIR}${name}.png`);
    for (const [name, doc] of Object.entries(solids)) fs.writeFileSync(`${DIR}solids-${name}.json`, JSON.stringify(await c.call((C, d) => C.solids(d), doc)));
    fs.writeFileSync(`${DIR}solids-roof.json`, JSON.stringify(await c.call((C, o) => ({ solids: C.roof(o).solids }), roof)));
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

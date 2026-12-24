// Draws a list of small maps with the Cartographer, or asks it what is solid in them: [{doc, opt, out} or {doc, solids, out}].
// town.py writes the lists and keeps what comes out. Usage: node tools/carto/city.cjs <cartografo.html> <jobs.json>
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    for (const j of JSON.parse(fs.readFileSync(process.argv[3], 'utf8'))) {
      if (j.solids) fs.writeFileSync(j.out, JSON.stringify(await c.call((C, d) => C.solids(d), j.doc)));
      else savePng(await c.call((C, d, o) => C.render(d, o), j.doc, j.opt), j.out);
    }
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

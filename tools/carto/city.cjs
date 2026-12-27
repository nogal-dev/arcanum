// Draws a list of small maps with the Cartographer, or asks it what is solid in them: [{doc, opt, out}, {doc, solids, floor, out} or, of a roof in one, {doc, roof, out}].
// A piece along a line: {strip, opt, out}. A piece by itself: {stamp, opt, out}, or {stamp, opt, parts, out} for what it says of its own shape.
// town.py writes the lists and keeps what comes out. Usage: node tools/carto/city.cjs <cartografo.html> <jobs.json>
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    for (const j of JSON.parse(fs.readFileSync(process.argv[3], 'utf8'))) {
      if (j.parts) fs.writeFileSync(j.out, JSON.stringify(await c.call((C, p, o) => C.parts(p, o), j.stamp, j.opt)));
      else if (j.strip) savePng((await c.call((C, k, o) => C.strip(k, o), j.strip, j.opt)).png, j.out);
      else if (j.stamp) savePng(await c.call((C, p, o) => C.stamp(p, o), j.stamp, j.opt), j.out);
      else if (j.solids) fs.writeFileSync(j.out, JSON.stringify(await c.call((C, d, o) => C.solids(d, o), j.doc, j.floor ? { floor: j.floor } : {})));
      else if (j.roof) fs.writeFileSync(j.out, JSON.stringify(await c.call((C, o, d) => C.roof(o, d), j.roof, j.doc)));
      else savePng(await c.call((C, d, o) => C.render(d, o), j.doc, j.opt), j.out);
    }
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

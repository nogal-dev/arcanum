// The capital's pictures (v0.95): the ground with its closed houses, in four parts, each open house's roof by itself, and what
// the Cartographer says is solid. capital.py writes the job (test/capital/<quarter>/job.json) and puts the parts together.
// Run it through capital.py or workshops.py. Usage: node tools/carto/capital.cjs <cartografo.html> <job folder> [roofs]
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const DIR = process.argv[3] + '/';
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const { base, roofs, arch, over, tex, px } = JSON.parse(fs.readFileSync(DIR + 'job.json', 'utf8'));
    fs.writeFileSync(DIR + 'solids.json', JSON.stringify(await c.call((C, d) => C.solids(d), base)));
    const w = base.w >> 1, h = base.h >> 1;
    for (let i = 0; i < 4 && process.argv[4] !== 'roofs'; i++) savePng(await c.call((C, d, o) => C.render(d, o), base, { px, area: { x: i % 2 * w, y: (i >> 1) * h, w, h } }), `${DIR}base${i}.png`);
    for (let i = 0; i < roofs.length; i++) savePng(await c.call((C, d, o) => C.render(d, o), roofs[i], { px, layer: 'roof', bg: 'none' }), `${DIR}roof${i}.png`);
    // a quarter with canals: what goes over its water, by itself, and the water's grain (workshops.py lays the water)
    for (let i = 0; i < 4 && over && process.argv[4] !== 'roofs'; i++) savePng(await c.call((C, d, o) => C.render(d, o), over, { px, bg: 'none', area: { x: i % 2 * w, y: (i >> 1) * h, w, h } }), `${DIR}over${i}.png`);
    if (tex) savePng(await c.call((C, d, o) => C.render(d, o), tex, { px }), DIR + 'tex.png');
    if (arch) savePng(await c.call((C, d, o) => C.render(d, o), arch, { px, bg: 'none', area: { x: 2, y: 2, w: 7, h: 10 } })  /* (the map's own frame left out) */, DIR + 'arch.png');
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

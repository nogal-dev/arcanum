// The capital's big buildings (docs/capital-edificios.md): one hall's picture, with its channels of metal, and what is solid
// in it. halls.py writes the job and puts the result in the game; run it through there.
// Usage: node tools/carto/halls.cjs <cartografo.html> <job folder>
//        node tools/carto/halls.cjs <cartografo.html> pieces   → godot/assets/halls/: what moves (the bell, its table)
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const DIR = process.argv[3] + '/', OUT = 'godot/assets/halls/';
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    if (process.argv[3] === 'pieces') {
      savePng(await c.call((C) => C.stamp('spireBell', { px: 160, part: 'bell' })), OUT + 'bell.png');
      savePng(await c.call((C) => C.stamp('mineWheel', { px: 128 })), OUT + 'table.png');
      return;
    }
    const { doc, px, channels } = JSON.parse(fs.readFileSync(DIR + 'job.json', 'utf8'));
    fs.writeFileSync(DIR + 'solids.json', JSON.stringify(await c.call((C, d) => C.solids(d), doc)));
    savePng(await c.call(async (C, d, px, channels) => {
      const load = async s => { const i = new Image(); i.src = s; await i.decode(); return i; };
      // the floor with its channels, then the walls and everything that stands on it
      const bare = await load(await C.render({ ...d, objects: [] }, { px, bg: 'none' })), all = await load(await C.render(d, { px, bg: 'none' }));
      const cv = document.createElement('canvas'); cv.width = all.width; cv.height = all.height; const g = cv.getContext('2d');
      g.drawImage(all, 0, 0);
      for (const [i, path] of channels.entries()) { const s = await C.strip('forgeChannel', { px, path, state: 'cold', seed: i + 3 }); g.drawImage(await load(s.png), s.x * px, s.y * px); }
      return cv.toDataURL('image/png');
    }, doc, px, channels), DIR + 'floor.png');
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

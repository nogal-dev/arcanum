// Render a Dungeon Cartographer map file (.json) to a clean image, with the Cartographer's export mode (v880+).
// Usage: node tools/carto/render.cjs <path to cartografo.html> <map.json> <out.png>
// 70 px per square. Labels, exit markers and people are left out (the game draws its own); KEEP_NPC=1 keeps people.
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const [app, input, out] = process.argv.slice(2);
if (!app || !input || !out) { console.error('Usage: node tools/carto/render.cjs <cartografo.html> <map.json> <out.png>'); process.exit(1); }
(async () => {
  const c = await openCarto(app);
  try {
    const doc = JSON.parse(fs.readFileSync(input, 'utf8'));
    const png = await c.call((C, d, people) => C.render(d, { px: 70, people }), doc, !!process.env.KEEP_NPC);
    savePng(png, out); console.log('rendered', out);
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

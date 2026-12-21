// The rune chest (Cartographer v963+): a 1 x 1 'runeChest' piece with transparent ground, closed and open (empty: each
// rune is drawn on its own). Writes godot/assets/runes/chest-closed.png, chest-open.png and chest.json (its solids and
// the hole where a rune could be shown, in squares of the piece).
// Usage: node tools/carto/runes.cjs <cartografo.html>
const path = require('path'), fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const app = process.argv[2];
const OUT = 'godot/assets/runes';
(async () => {
  const c = await openCarto(app);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    for (const stage of ['closed', 'open']) savePng(await c.call((C, s) => C.stamp('runeChest', { px: 70, stage: s }), stage), path.join(OUT, `chest-${stage}.png`));
    const info = await c.call((C) => C.info().pieces.runeChest);
    fs.writeFileSync(path.join(OUT, 'chest.json'), JSON.stringify({ solids: info.solids, hole: info.hole }, null, 1));
    console.log('wrote the rune chest');
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

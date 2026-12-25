// Stoneheart Deep's ground in the Cartographer's art (v987+, instructions/stoneheart-mine.md there): its walls, from the
// outline that deep.py writes (test/deep/<name>.json), and its floors as fields. deep.py puts them together.
// Run it through deep.py. Usage: node tools/carto/deep.cjs <cartografo.html> <px> <name> [<name>...]
const fs = require('fs');
const { openCarto, savePng } = require('./carto.cjs');
const [app, pxs, ...names] = process.argv.slice(2), px = +pxs, DIR = 'test/deep/';
(async () => {
  const c = await openCarto(app);
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 987)) throw new Error(`needs Cartographer v987 or newer (this is ${v})`);
    for (const n of names) {
      const doc = JSON.parse(fs.readFileSync(DIR + n + '.json', 'utf8'));
      savePng(await c.call((C, d, px) => C.render(d, { px, bg: 'none' }), doc, px), DIR + n + '-walls.png');
      // (a field is 100 squares at most: pieces of the same seed join without a seam)
      for (const [out, piece, o] of [['rock', 'mineRock', {}], ['rubble', 'mineRubble', { fade: '' }], ['wornh', 'mineWorn', { fade: '', dir: 'h' }], ['wornv', 'mineWorn', { fade: '', dir: 'v' }]])
        savePng(await c.call(async (C, piece, o, W, H, px) => {
          const cv = document.createElement('canvas'); cv.width = W * px; cv.height = H * px;
          const g = cv.getContext('2d');
          for (let x = 0; x < W; x += 60) {
            const w = Math.min(60, W - x), i = new Image();
            i.src = await C.stamp(piece, { ...o, w, h: H, x, y: 0, px, seed: 87 }); await i.decode(); g.drawImage(i, x * px, 0);
          }
          return cv.toDataURL('image/png');
        }, piece, o, doc.w, doc.h, px), `${DIR}${n}-${out}.png`);
      console.log(n);
    }
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

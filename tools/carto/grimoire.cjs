// Your grimoire as you wear it and hold it, seen from above (Cartographer v1038+): the pieces world/held_book.gd puts together.
// Usage: node tools/carto/grimoire.cjs <cartografo.html> → godot/assets/book/held/<piece>-<age>.png
// Three ages, as it grows with your mastery. A piece with leather comes in two: <piece>-<age>-leather.png, grey, to be
// coloured (its body is #c4c4c4, so a colour times 255/196 comes out exact), and <piece>-<age>.png, all the rest, over it.
// All the pieces of an age share a square frame whose middle is the book's; the book is upright, its spine on the left.
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const app = process.argv[2], OUT = 'godot/assets/book/held', PX = 280;
const PIECES = ['spine', 'belt', 'beltEmpty', 'cover', 'clasp', 'claspLoose', 'open', 'inner', 'page'];
(async () => {
  const c = await openCarto(app);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    console.log(await c.call(C => String(C.grimoire).slice(0, 1500)));
    for (const age of [1, 2, 3]) for (const piece of PIECES) for (const layer of ['leather', 'rest']) {
      const r = await c.call((C, o) => C.grimoire(o), { piece, age, layer, px: PX });
      savePng(r.png || r.url || r, path.join(OUT, `${piece}-${age}${layer === 'leather' ? '-leather' : ''}.png`));
      if (age === 1 && layer === 'rest') console.log(piece, typeof r === 'string' ? 'png' : JSON.stringify({ ...r, png: undefined, url: undefined }).slice(0, 200));
    }
  } finally { await c.close(); }
})().catch(e => { console.error(String(e.message || e)); process.exit(1); });

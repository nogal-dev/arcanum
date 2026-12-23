// The Drowned Archive's baths, as they stand in the room (Cartographer v1007+, instructions/drowned-archive.md there): the
// mirror and the bookcase of the marked books, seen from above; from the front, each is a scene of its own (tools/front).
// Writes godot/assets/archive/<piece>.webp and baths.json. Usage: node tools/carto/baths.cjs <cartografo.html>
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/archive', PX = 70;
const PIECES = { mirror: ['archiveMirror', {}], bookcase: ['archiveBookShelf7', {}], bath: ['archiveBath', {}] };

(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const v = await c.call(C => C.info().build);
    if (!(parseInt(v.slice(1)) >= 1007)) throw new Error(`needs Cartographer v1007 or newer (this is ${v})`);
    const out = { px: PX, parts: {} };
    for (const [name, [piece, o]] of Object.entries(PIECES)) {
      savePng(await c.call(async (C, p, o) => {
        const i = new Image(); i.src = await C.stamp(p, o); await i.decode();
        const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
        return cv.toDataURL('image/webp', .92);
      }, piece, { px: PX, seed: 7, ...o }), path.join(OUT, name + '.webp'));
      out.parts[name] = await c.call((C, p, o) => C.parts(p, o), piece, o);
    }
    fs.writeFileSync(path.join(OUT, 'baths.json'), JSON.stringify(out, null, 1));
    console.log(v, JSON.stringify(out.parts));
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

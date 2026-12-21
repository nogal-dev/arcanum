// Settlements' pieces (Cartographer v972+, para-arcanum-v972.md there): the rustic houses and cottages, the wood shed
// (each with a base and a roof that goes over you), the ranch fence and its gate, and the quarryman's cart.
// Godot places them (world/settle.gd, where from data/settle_data.gd).
// Writes godot/assets/settle/*.webp and settle.json (each piece's size, margin, solids, door and chimney from CARTO.parts).
// Usage: node tools/carto/settle.cjs <cartografo.html>
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/settle';
const STYLES = ['plain', 'snow', 'ash'];
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const v = await c.call(C => C.info().build);
    if (!(v >= 'v972')) throw new Error(`needs Cartographer v972 or newer (this is ${v})`);
    fs.mkdirSync(OUT, { recursive: true });
    const webp = src => c.call(async (C, src) => {
      const i = new Image(); await new Promise((ok, no) => { i.onload = ok; i.onerror = no; i.src = src; });
      const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
      return cv.toDataURL('image/webp', .9);
    }, src);
    const stamp = (n, o) => c.call((C, n, o) => C.stamp(n, { px: 70, ...o }), n, o);
    const parts = (n, o) => c.call((C, n, o) => C.parts(n, o), n, o);
    const info = n => c.call((C, n) => C.info().pieces[n], n);
    const out = { px: 70, pieces: {} };
    const add = async (name, o, file) => {
      savePng(await webp(await stamp(name, o)), path.join(OUT, file));
      return file;
    };
    for (const name of ['house', 'cottage', 'woodShed']) {
      const i = await info(name);
      for (const style of STYLES) {
        const p = await parts(name, { style });
        out.pieces[`${name}-${style}`] = { w: i.w, h: i.h, margin: p.margin ?? i.margin, solids: p.solids, door: p.door, chimney: p.chimney,
          base: await add(name, { style, layer: 'base' }, `${name}-${style}-base.webp`), roof: await add(name, { style, layer: 'roof' }, `${name}-${style}-roof.webp`) };
      }
      console.log(name);
    }
    // fences turned (v973: rot in degrees clockwise, the long shadow drawn for that way): rails and gates both ways, corners all four
    const hasRot = (await info('fenceRail')).rot;
    for (const [name, rots, stages] of [['fenceRail', [0, 90], [null]], ['fenceCorner', [0, 90, 180, 270], [null]], ['fenceGate', [0, 90], ['closed', 'open']]]) {
      const i = await info(name);
      for (const rot of hasRot ? rots : [0]) for (const stage of stages) {
        const o = { rot, ...(stage ? { stage } : {}) };
        if (!hasRot) delete o.rot;
        const key = [name, stage, rot].filter(x => x !== null && x !== undefined).join('-');
        const p = await parts(name, o);
        out.pieces[key] = { w: i.w, h: i.h, margin: p.margin ?? i.margin, solids: p.solids, passage: p.passage, base: await add(name, o, `${key}.webp`) };
      }
    }
    for (const [name, stages] of [['quarryCart', ['loaded', 'empty']]]) {
      const i = await info(name);
      for (const stage of stages) {
        const p = await parts(name, { stage });
        out.pieces[`${name}-${stage}`] = { w: i.w, h: i.h, margin: p.margin ?? i.margin, solids: p.solids, base: await add(name, { stage }, `${name}-${stage}.webp`) };
      }
    }
    fs.writeFileSync(path.join(OUT, 'settle.json'), JSON.stringify(out, null, 1));
    console.log('wrote', Object.keys(out.pieces).length, 'pieces');
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

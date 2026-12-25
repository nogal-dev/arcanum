// Settlements' pieces (Cartographer v976+): the rustic houses and cottages (furnished, their furniture solid, the doorway
// empty), their door on its own (houseDoor, closed and open), the wood shed
// (each with a base and a roof that goes over you), the ranch fence and its gate, and the quarryman's cart.
// Godot places them (world/settle.gd, where from data/settle_data.gd).
// Writes godot/assets/settle/*.webp and settle.json (each piece's size, margin, solids, door and chimney from CARTO.parts).
// Usage: node tools/carto/settle.cjs <cartografo.html> [doors]   (doors: only the houses' doors, the rest kept as it is)
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/settle';
const STYLES = ['plain', 'snow', 'ash'];
const DOORS = process.argv[3] === 'doors';
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    const v = await c.call(C => C.info().build);
    if (!(+v.slice(1) >= 976)) throw new Error(`needs Cartographer v976 or newer (this is ${v})`);
    fs.mkdirSync(OUT, { recursive: true });
    const webp = src => c.call(async (C, src) => {
      const i = new Image(); await new Promise((ok, no) => { i.onload = ok; i.onerror = no; i.src = src; });
      const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
      return cv.toDataURL('image/webp', .9);
    }, src);
    const stamp = (n, o) => c.call((C, n, o) => C.stamp(n, { px: 70, ...o }), n, o);
    const parts = (n, o) => c.call((C, n, o) => C.parts(n, o), n, o);
    const info = n => c.call((C, n) => C.info().pieces[n], n);
    const out = DOORS ? JSON.parse(fs.readFileSync(path.join(OUT, 'settle.json'), 'utf8')) : { px: 70, pieces: {} };
    const add = async (name, o, file) => {
      savePng(await webp(await stamp(name, o)), path.join(OUT, file));
      return file;
    };
    for (const name of DOORS ? [] : ['house', 'cottage', 'woodShed']) {
      const i = await info(name);
      for (const style of STYLES) {
        // the houses without their door: it is a piece of its own, so it can open
        const gap = i.doors ? { door: 'none' } : {};
        const p = await parts(name, { style, ...gap });
        out.pieces[`${name}-${style}`] = { w: i.w, h: i.h, margin: p.margin ?? i.margin, solids: p.solids, door: p.door, doorPiece: p.doorPiece, chimney: p.chimney,
          base: await add(name, { style, layer: 'base', ...gap }, `${name}-${style}-base.webp`), roof: await add(name, { style, layer: 'roof' }, `${name}-${style}-roof.webp`) };
      }
      console.log(name);
    }
    // the door of each style: 1 x 1 squares, the wall along y = .5. The leaf and the jambs apart: Godot turns the closed leaf
    // on its hinge, under the jambs. openSolids: the leaf standing open
    const di = await info('houseDoor');
    for (const style of STYLES) {
      const p = await parts('houseDoor', { style, stage: 'closed' }), q = await parts('houseDoor', { style, stage: 'open' });
      if (!p.leafBox) throw new Error('houseDoor has no leafBox: this v976 is older than its final build');
      const pic = part => add('houseDoor', { style, stage: 'closed', part }, `houseDoor-${style}-${part}.webp`);
      out.pieces[`houseDoor-${style}`] = { w: di.w, h: di.h, margin: p.margin, solids: p.solids, openSolids: q.solids, hinge: p.hinge, swing: p.swing,
        leaf: await pic('leaf'), jambs: await pic('jambs') };
    }
    // fences turned (v973: rot in degrees clockwise, the long shadow drawn for that way): rails and gates both ways, corners all four
    const hasRot = (await info('fenceRail')).rot;
    for (const [name, rots, stages] of DOORS ? [] : [['fenceRail', [0, 90], [null]], ['fenceCorner', [0, 90, 180, 270], [null]], ['fenceGate', [0, 90], ['closed', 'open']]]) {
      const i = await info(name);
      for (const rot of hasRot ? rots : [0]) for (const stage of stages) {
        const o = { rot, ...(stage ? { stage } : {}) };
        if (!hasRot) delete o.rot;
        const key = [name, stage, rot].filter(x => x !== null && x !== undefined).join('-');
        const p = await parts(name, o);
        out.pieces[key] = { w: i.w, h: i.h, margin: p.margin ?? i.margin, solids: p.solids, passage: p.passage, base: await add(name, o, `${key}.webp`) };
      }
    }
    for (const [name, stages] of DOORS ? [] : [['quarryCart', ['loaded', 'empty']]]) {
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

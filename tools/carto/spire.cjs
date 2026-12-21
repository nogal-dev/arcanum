// The Sky Spire's pieces (Cartographer v964+, instructions/sky-spire.md there): each floor's ring, the turrets, the
// bridges, the puzzle's pieces and the sea of clouds. Godot places them (world/spire.gd); the floors' shapes must match
// FLOORS in godot/data/spire_data.gd (squares from the tower's axis, degrees clockwise from east).
// Writes godot/assets/spire/*.webp and spire.json (each piece's file, where it goes and its solids from CARTO.parts).
// Usage: node tools/carto/spire.cjs <cartografo.html>
const fs = require('fs'), path = require('path');
const { openCarto, savePng } = require('./carto.cjs');
const OUT = 'godot/assets/spire';
// the same floors as SpireData.FLOORS (keep them together)
const FLOORS = {
  1: { ring: { r: 24, shaft: 4, arches: [{ a: 90, w: 3.5 }, { a: 30, w: 2 }, { a: 150, w: 2 }, { a: 210, w: 2 }, { a: 270, w: 2 }, { a: 330, w: 2 }] } },
  2: {
    ring: { r: 22, shaft: 4, arches: [30, 90, 150, 210, 270, 330].map(a => ({ a, w: 2.5 })).concat([{ a: 0, w: 4 }]) },
    turrets: [{ at: [38.5, 0], r: 7, gaps: [{ a: 0, w: 2.5 }, { a: 180, w: 4 }] }],
    bridges: [{ path: [[21, 0], [32, 0]], rail: false, w: 4 }],
  },
  3: {
    ring: { r: 18, shaft: 4, arches: [30, 90, 150, 210, 330].map(a => ({ a, w: 2.5 })).concat([{ a: 270, w: 4 }]) },
    turrets: [{ at: [0, -38], r: 9, gaps: [{ a: 270, w: 2.5 }, { a: 90, w: 4 }, { a: 180, w: 2 }] }, { at: [-13, -38], r: 4.5, gaps: [{ a: 0, w: 2 }] }],
    bridges: [{ path: [[0, -17], [0, -26]], rail: false, w: 4 }],
  },
  4: {
    ring: { r: 16, shaft: 4, arches: [0, 90, 180, 270].map(a => ({ a, w: 2.5 })).concat([315, 45, 135, 225].map(a => ({ a, w: 3 }))) },
    turrets: [[315, 13.79, -13.79], [45, 13.79, 13.79], [135, -13.79, 13.79], [225, -13.79, -13.79]].map(([a, x, y]) => ({ at: [x, y], r: 5, gaps: [{ a, w: 2.5 }, { a: (a + 180) % 360, w: 3 }] })),
  },
  5: { summit: { r: 18, seed: 5 } },
};
(async () => {
  const c = await openCarto(process.argv[2]);
  try {
    fs.mkdirSync(OUT, { recursive: true });
    const webp = src => c.call(async (C, src) => {
      const i = new Image(); await new Promise((ok, no) => { i.onload = ok; i.onerror = no; i.src = src; });
      const cv = document.createElement('canvas'); cv.width = i.width; cv.height = i.height; cv.getContext('2d').drawImage(i, 0, 0);
      return cv.toDataURL('image/webp', .9);
    }, src);
    const put = async (src, file) => { savePng(await webp(src), path.join(OUT, file)); return file; };
    const stamp = (name, o) => c.call((C, n, o) => C.stamp(n, { px: 70, ...o }), name, o);
    const parts = (name, o) => c.call((C, n, o) => C.parts(n, o), name, o);
    const out = { px: 70, floors: {} };
    for (const [n, f] of Object.entries(FLOORS)) {
      const fl = out.floors[n] = { turrets: [], bridges: [] };
      if (f.ring) fl.ring = { file: await put(await stamp('spireRing', f.ring), `ring-${n}.webp`), parts: await parts('spireRing', f.ring) };
      if (f.summit) fl.summit = { file: await put(await stamp('spireSummit', f.summit), `summit.webp`), parts: await parts('spireSummit', f.summit) };
      for (const [i, t] of (f.turrets || []).entries()) {
        const o = { r: t.r, gaps: t.gaps };
        fl.turrets.push({ at: t.at, file: await put(await stamp('spireTurret', o), `turret-${n}-${i}.webp`), parts: await parts('spireTurret', o) });
      }
      for (const [i, b] of (f.bridges || []).entries()) {
        // the strip's path in squares from the axis, moved so it starts at 0 or more (v966: width, abutments tucked
        // into the rings, and its solids along the path we pass)
        const s = await c.call((C, p, b) => C.strip('spireBridge', { px: 70, path: p, w: b.w, rail: b.rail, ends: 'abutment' }), b.path.map(([x, y]) => [x + 50, y + 50]), b);
        const solids = (s.solids || []).map(sd => { const o = { ...sd }; for (const k of ['x', 'x1', 'x2', 'cx']) if (k in o) o[k] -= 50; for (const k of ['y', 'y1', 'y2', 'cy']) if (k in o) o[k] -= 50; return o; });
        fl.bridges.push({ path: b.path, w: b.w, file: await put(s.png, `bridge-${n}-${i}.webp`), x: s.x - 50, y: s.y - 50, solids });
      }
      console.log('floor', n);
    }
    out.mill = { base: await put(await stamp('windMill', { part: 'base' }), 'mill-base.webp'), blades: await put(await stamp('windMill', { part: 'blades' }), 'mill-blades.webp') };
    out.vane = { base: await put(await stamp('windVane', { part: 'base' }), 'vane-base.webp'), arrow: await put(await stamp('windVane', { part: 'arrow' }), 'vane-arrow.webp') };
    out.grille = {};
    for (const st of ['closed', 'open']) out.grille[st] = await put(await stamp('shaftGrille', { r: 4, stage: st }), `grille-${st}.webp`);
    out.waystone = {};
    for (const st of ['dormant', 'awake']) out.waystone[st] = await put(await stamp('waystone', { stage: st }), `waystone-${st}.webp`);
    // one field of clouds the size of a floor (100 squares, at 60 px: the most cloudField draws), never repeating
    out.clouds = { file: await put(await c.call(C => C.stamp('cloudField', { w: 100, h: 100, px: 60, seed: 7 })), 'clouds.webp'), px: 60, w: 100 };
    out.draw = {};
    for (const st of ['down', 'up']) out.draw[st] = await put(await stamp('spireDrawbridge', { stage: st }), `draw-${st}.webp`);
    out.door = {};
    for (const st of ['hidden', 'open']) out.door[st] = await put(await stamp('spireSecretDoor', { stage: st }), `door-${st}.webp`);
    out.rod = {};
    for (const st of ['dormant', 'charged']) out.rod[st] = await put(await stamp('lightningRod', { stage: st }), `rod-${st}.webp`);
    const bi = await c.call(C => C.info().pieces.spireBell);
    out.bell = { frame: await put(await stamp('spireBell', { part: 'frame' }), 'bell-frame.webp'), bell: await put(await stamp('spireBell', { part: 'bell' }), 'bell.webp'),
      ringing: await put(await stamp('spireBell', { part: 'bell', stage: 'ringing' }), 'bell-ringing.webp'), solids: Array.isArray(bi.solids) ? bi.solids : (bi.solids.still || []) };
    out.column = {};
    for (const st of ['standing', 'broken']) out.column[st] = await put(await stamp('spireColumn', { stage: st }), `column-${st}.webp`);
    fs.writeFileSync(path.join(OUT, 'spire.json'), JSON.stringify(out, null, 1));
    console.log('wrote the Sky Spire pieces');
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

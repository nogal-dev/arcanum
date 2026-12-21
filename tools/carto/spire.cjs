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
    ring: { r: 22, shaft: 4, arches: [30, 90, 150, 210, 270, 330].map(a => ({ a, w: 2.5 })).concat([{ a: 0, w: 4.5 }]) },
    turrets: [{ at: [38.5, 0], r: 7, gaps: [{ a: 0, w: 2.5 }, { a: 180, w: 4.5 }] }],
    // 4 wide: until spireBridge takes a width, one 2-wide strip the game stretches across (and draws the dark edge)
    bridges: [{ path: [[21, 0], [32, 0]], rail: false, w: 4 }],
  },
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
      fl.ring = { file: await put(await stamp('spireRing', f.ring), `ring-${n}.webp`), parts: await parts('spireRing', f.ring) };
      for (const [i, t] of (f.turrets || []).entries()) {
        const o = { r: t.r, gaps: t.gaps };
        fl.turrets.push({ at: t.at, file: await put(await stamp('spireTurret', o), `turret-${n}-${i}.webp`), parts: await parts('spireTurret', o) });
      }
      for (const [i, b] of (f.bridges || []).entries()) {
        // the strip's path in squares from the axis, moved so it starts at 0 or more; one lane per 2 squares of width
        const [[x0, y0], [x1, y1]] = b.path, L = Math.hypot(x1 - x0, y1 - y0), nx = -(y1 - y0) / L, ny = (x1 - x0) / L;
        const lanes = 1, br = { path: b.path, w: b.w, lanes: [] };
        for (let k = 0; k < lanes; k++) {
          const o = (k - (lanes - 1) / 2) * 2;
          const p = b.path.map(([x, y]) => [x + nx * o + 50, y + ny * o + 50]);
          const s = await c.call((C, p, rail) => C.strip('spireBridge', { px: 70, path: p, rail }), p, b.rail);
          br.lanes.push({ file: await put(s.png, `bridge-${n}-${i}-${k}.webp`), x: s.x - 50, y: s.y - 50 });
        }
        fl.bridges.push(br);
      }
      console.log('floor', n);
    }
    out.mill = { base: await put(await stamp('windMill', { part: 'base' }), 'mill-base.webp'), blades: await put(await stamp('windMill', { part: 'blades' }), 'mill-blades.webp') };
    out.vane = { base: await put(await stamp('windVane', { part: 'base' }), 'vane-base.webp'), arrow: await put(await stamp('windVane', { part: 'arrow' }), 'vane-arrow.webp') };
    out.grille = {};
    for (const st of ['closed', 'open']) out.grille[st] = await put(await stamp('shaftGrille', { r: 4, stage: st }), `grille-${st}.webp`);
    out.waystone = {};
    for (const st of ['dormant', 'awake']) out.waystone[st] = await put(await stamp('waystone', { stage: st }), `waystone-${st}.webp`);
    out.clouds = await put(await stamp('cloudSea', { w: 8, h: 8, seed: 7 }), 'clouds.webp');
    fs.writeFileSync(path.join(OUT, 'spire.json'), JSON.stringify(out, null, 1));
    console.log('wrote the Sky Spire pieces');
  } catch (e) { console.error(String(e.message || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

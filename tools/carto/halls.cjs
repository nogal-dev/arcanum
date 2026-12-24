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
      // the capstan Tam walks round (a furnishing, not a piece: drawn on a bare floor, and its shadow taken off, since it turns)
      savePng(await c.call(async (C) => {
        const z = '.'.repeat(4), w = '.'.repeat(6), o = { id: 'a', k: 'p', t: 'ptCapstan', x: 0, y: 0, w: 2, h: 2, r: 0 };
        const i = new Image(); i.src = await C.render({ app: 'cartografo-de-mazmorras', version: 1, name: 'capstan', w: 2, h: 2, terrain: z, lk: {}, wh: w, wv: w, el: '0000', ck: '0000', fog: '', objects: [o], order: 1, combat: { on: false, round: 1, turn: null }, light: { dark: false, auto: true }, floor0: 'Ground', grid: false, amb: {}, createdAt: 0, updatedAt: 0 }, { px: 128, bg: 'none' }); await i.decode();
        const cv = document.createElement('canvas'); cv.width = cv.height = 256; const g = cv.getContext('2d'); g.drawImage(i, 0, 0);
        const d = g.getImageData(0, 0, 256, 256);
        for (let k = 3; k < d.data.length; k += 4) if (d.data[k] < 150) d.data[k] = 0;
        g.putImageData(d, 0, 0); return cv.toDataURL('image/png');
      }), OUT + 'capstan.png');
      return;
    }
    const { doc, px, channels, soot } = JSON.parse(fs.readFileSync(DIR + 'job.json', 'utf8'));
    fs.writeFileSync(DIR + 'solids.json', JSON.stringify(await c.call((C, d) => C.solids(d), doc)));
    savePng(await c.call(async (C, d, px, channels, soot) => {
      const load = async s => { const i = new Image(); i.src = s; await i.decode(); return i; };
      // the floor and all that stands on it, then what we draw over it: the channels and the soot
      const all = await load(await C.render(d, { px, bg: 'none' }));
      const cv = document.createElement('canvas'); cv.width = all.width; cv.height = all.height; const g = cv.getContext('2d');
      g.drawImage(all, 0, 0);
      for (const [i, path] of channels.entries()) { const s = await C.strip('forgeChannel', { px, path, state: 'cold', seed: i + 3 }); g.drawImage(await load(s.png), s.x * px, s.y * px); }
      // soot: no two alike. Thrown out from where it burnt, more one way than another, with thin tongues and specks round it
      for (const [x, y, r, seed] of soot) {
        let s = seed * 7919 + 13; const R = () => (s = (s * 16807) % 2147483647) / 2147483647, N = () => (R() + R() + R()) / 1.5 - 1;
        const lean = R() * 6.28, flat = .45 + R() * .3, U = r * px;
        g.save(); g.translate(x * px, y * px); g.rotate(lean); g.scale(1, flat);
        const dab = (a, b, q, o) => { const G = g.createRadialGradient(a, b, 0, a, b, q); G.addColorStop(0, `rgba(16,12,11,${o})`); G.addColorStop(.55, `rgba(18,14,12,${o * .6})`); G.addColorStop(1, 'rgba(18,14,12,0)'); g.fillStyle = G; g.beginPath(); g.arc(a, b, q, 0, 7); g.fill(); };
        for (let k = 0; k < 34; k++) { const t = N(), u = N(); dab((t + .25 * t * t) * U * .8, u * U * .75, U * (.16 + R() * .36), .07 + R() * .1); }
        for (let k = 0; k < 11; k++) {                 // (tongues, longer on the side it leant to)
          const a = N() * 1.5 + (R() < .3 ? Math.PI : 0), len = U * (.5 + R() * .8), w = U * (.05 + R() * .09), c = Math.cos(a), n = Math.sin(a), b = (R() - .5) * .5;
          for (let j = 0; j < 9; j++) { const q = j / 8; dab(c * len * q - n * b * len * q * q, n * len * q + c * b * len * q * q, w * (1.5 - q), .2 * (1 - q * .7)); }
        }
        for (let k = 0; k < 16; k++) { const a = R() * 6.28, q = U * (.6 + R() * .8); g.fillStyle = `rgba(14,10,9,${.25 + R() * .3})`; g.beginPath(); g.ellipse(Math.cos(a) * q, Math.sin(a) * q, px * (.008 + R() * .022), px * (.006 + R() * .014), a, 0, 7); g.fill(); }
        g.restore();
      }
      return cv.toDataURL('image/png');
    }, doc, px, channels, soot), DIR + 'floor.png');
  } catch (e) { console.error(String(e.stack || e)); process.exitCode = 2; }
  finally { await c.close(); }
})();

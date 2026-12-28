// Rimewater's secrets (v0.167): the white fox and the big tree without its ice, for godot/world/rime_secret_art.gd. Transparent and without their shadow.
// Usage: node tools/carto/rime_secrets.cjs <cartografo.html>
const fs = require('fs');
const { openCarto } = require('./carto.cjs');
const OUT = 'godot/assets/rime/', M = 4;
const doc = (t, w) => ({ app: 'cartografo-de-mazmorras', version: 1, name: t, w: w + 2 * M, h: w + 2 * M, terrain: '.'.repeat((w + 2 * M) ** 2),
  objects: [{ id: 'a', k: 'p', t, x: M, y: M, w, h: w, r: 0 }], order: 1, light: { dark: false, auto: true }, floor0: 'Ground', grid: false });
(async () => {
  const c = await openCarto(process.argv[2]);
  const sizes = JSON.parse(fs.readFileSync(OUT + 'pieces.json', 'utf8'));
  try {
    for (const [name, t, w, px] of [['fox', 'arcticFox', 1, 160], ['oak', 'treeA', 4, 64]]) {
      const url = await c.call(async (C, d, o) => {
        const src = await C.render(d, o), im = new Image();
        im.src = src; await im.decode();
        const cv = document.createElement('canvas'); cv.width = im.width; cv.height = im.height;
        const g = cv.getContext('2d'); g.drawImage(im, 0, 0);
        const q = g.getImageData(0, 0, cv.width, cv.height);
        for (let i = 0; i < q.data.length; i += 4) if (q.data[i + 3] < 200 && Math.max(q.data[i], q.data[i + 1], q.data[i + 2]) < 40) q.data[i + 3] = 0;
        g.putImageData(q, 0, 0);
        return cv.toDataURL('image/webp', .93);
      }, doc(t, w), { px, bg: 'none', area: { x: M, y: M, w, h: w } });
      fs.writeFileSync(OUT + name + '.webp', Buffer.from(url.split(',')[1], 'base64'));
      sizes[name] = [px];
    }
    fs.writeFileSync(OUT + 'pieces.json', JSON.stringify(sizes));
  } finally { await c.close(); }
})();

// The front views' stand-in art (docs/vista-de-frente.md): draws each scene by code and writes it in layers to
// godot/assets/front/<scene>-<part>.webp, with each part's place in the 1920x1200 scene in front.json. The final art
// comes in the same shape, so it only has to replace the files. Usage: node tools/front/export.cjs
const fs = require('fs'), path = require('path');
const { launch } = require('../pw.cjs');
const OUT = 'godot/assets/front', K = 1.5;
const SIGNS = ['cup', 'horns', 'goblet', 'moon', 'moonback', 'moondot', 'fork', 'forkbar', 'forkdown'];
(async () => {
  const b = await launch();
  try {
    const pg = await b.newPage();
    const places = Object.fromEntries(Object.entries(JSON.parse(fs.readFileSync(path.join(OUT, 'front.json'), 'utf8'))).filter(([k]) => k.startsWith('ledger-')));      // (its art is final: ledger.cjs)
    pg.on('pageerror', e => { console.error(e.stack); process.exitCode = 1; });
    await pg.goto('file:///' + __dirname.replace(/\\/g, '/') + '/page.html');
    fs.mkdirSync(OUT, { recursive: true });
    const save = (name, r) => { fs.writeFileSync(path.join(OUT, name + '.webp'), Buffer.from(r.url.split(',')[1], 'base64')); if (r.at) places[name] = r.at; };
    const draw = async (name, src) => save(name, await pg.evaluate(([s, K]) => layer((0, eval)('()=>{' + s + '}'), K), [src, K]));
    for (const p of ['wall', 'reflection', 'glass', 'frame']) await draw('mirror-' + p, `MIRROR.${p}()`);
    places['mirror-hole'] = await pg.evaluate(() => [gx, gy + 60, gw, gh]);
    await draw('shelf-case', `shelf('case')`);
    for (const k of SIGNS) for (const out of [false, true]) await draw(`shelf-${k}${out ? '-out' : ''}`, `shelf({k:'${k}',out:${out}})`);
    await draw('book', 'grimoire(892)');
    await draw('hands-sleeve', 'sleeves()');
    await draw('hands-skin', 'skins()');
    for (const k of [...SIGNS, 'book']) save('finger-' + k, await pg.evaluate(([k, K]) => finger(k, K, k === 'book' ? 14 : 19, k === 'book' ? 78 : 86), [k, K]));
    fs.writeFileSync(path.join(OUT, 'front.json'), JSON.stringify(places, null, 1));
    console.log(Object.keys(places).length, 'places;', fs.readdirSync(OUT).filter(f => f.endsWith('.webp')).map(f => `${f} ${Math.round(fs.statSync(path.join(OUT, f)).size / 1024)}K`).join(', '));
  } finally { await b.close(); }
})();

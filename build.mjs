// Bundles src/main.ts and inlines it (and the small images in src/assets) into src/index.html. Writes two pages:
// - dist/index.html, with the zone pictures as separate files in dist/maps/ (smaller; for publishing or serving);
// - dist/arcanum.html, one self-contained file with the zone pictures inside it too, which plays from anywhere
//   (opened as a file, from a data: URL, copied alone to another machine), and can take deed pictures even from file://.
import { build } from 'esbuild';
import fs from 'node:fs';
// The version lives in package.json only; "0.48.0" shows as "0.48", "0.47.1" as "0.47.1".
const VERSION = JSON.parse(fs.readFileSync('package.json', 'utf8')).version.replace(/\.0$/, '');
const r = await build({ entryPoints: ['src/main.ts'], bundle: true, format: 'iife', target: 'es2020', write: false, define: { VERSION: JSON.stringify(VERSION) } });
const js = r.outputFiles[0].text;
// Images in src/assets are referenced as asset:name.png and inlined, so the game stays one self-contained file.
// Fonts are referenced as font:package/path and inlined from node_modules/@fontsource.
const inline = (t) => t.replace(/asset:([\w-]+)\.(png|svg|webp)/g, (_, f, x) => `data:image/${x === 'svg' ? 'svg+xml' : x};base64,` + fs.readFileSync(`src/assets/${f}.${x}`).toString('base64'))
  .replace(/font:([\w/.-]+\.woff2)/g, (_, f) => 'data:font/woff2;base64,' + fs.readFileSync('node_modules/@fontsource/' + f).toString('base64'));
const page = inline(fs.readFileSync('src/index.html', 'utf8')).replace('/*__SCRIPT__*/', () => inline(js)).replaceAll('__VERSION__', VERSION);
// Zone maps are large: in index.html, map:name.webp is copied to dist/maps/ and loaded from there.
fs.mkdirSync('dist/maps', { recursive: true });
const html = page.replace(/map:([\w-]+)\.webp/g, (_, f) => { fs.copyFileSync(`src/assets/${f}.webp`, `dist/maps/${f}.webp`); return `maps/${f}.webp`; });
fs.writeFileSync('dist/index.html', html);
// In arcanum.html they are inlined like the small images.
const single = page.replace(/map:([\w-]+)\.webp/g, (_, f) => 'data:image/webp;base64,' + fs.readFileSync(`src/assets/${f}.webp`).toString('base64'));
fs.writeFileSync('dist/arcanum.html', single);
const mb = (n) => (n / 1048576).toFixed(1) + ' MB';
console.log(`built v${VERSION}: dist/index.html ${mb(html.length)} (+ dist/maps/), dist/arcanum.html ${mb(single.length)} (self-contained)`);

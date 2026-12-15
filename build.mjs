// Bundles src/main.ts and inlines it (and the small images in src/assets) into src/index.html -> dist/index.html, plus dist/maps/
import { build } from 'esbuild';
import fs from 'node:fs';
const r = await build({ entryPoints: ['src/main.ts'], bundle: true, format: 'iife', target: 'es2020', write: false });
const js = r.outputFiles[0].text;
// Images in src/assets are referenced as asset:name.png and inlined, so the game stays one self-contained file.
// Fonts are referenced as font:package/path and inlined from node_modules/@fontsource.
const inline = (t) => t.replace(/asset:([\w-]+)\.(png|svg|webp)/g, (_, f, x) => `data:image/${x === 'svg' ? 'svg+xml' : x};base64,` + fs.readFileSync(`src/assets/${f}.${x}`).toString('base64'))
  .replace(/font:([\w/.-]+\.woff2)/g, (_, f) => 'data:font/woff2;base64,' + fs.readFileSync('node_modules/@fontsource/' + f).toString('base64'));
// Zone maps are large, so they stay separate files: map:name.webp is copied to dist/maps/ and loaded from there.
fs.mkdirSync('dist/maps', { recursive: true });
const maps = (t) => t.replace(/map:([\w-]+)\.webp/g, (_, f) => { fs.copyFileSync(`src/assets/${f}.webp`, `dist/maps/${f}.webp`); return `maps/${f}.webp`; });
const html = maps(inline(fs.readFileSync('src/index.html', 'utf8')).replace('/*__SCRIPT__*/', () => inline(js)));
fs.writeFileSync('dist/index.html', html);
console.log('built dist/index.html', html.length, 'bytes');

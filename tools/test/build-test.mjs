// Build a test copy of the game with window.__t (game state and functions) exposed, for Playwright checks.
// Usage (from the repo root): node tools/test/build-test.mjs [out.html]   (default: test/test.html)
// It bundles tools/test/entry.ts (the game plus the hooks) exactly as build.mjs bundles the game.
import { build } from 'esbuild';
import fs from 'node:fs';
import path from 'node:path';
const out = process.argv[2] || 'test/test.html';
const VERSION = JSON.parse(fs.readFileSync('package.json', 'utf8')).version.replace(/\.0$/, '') + '-test';
// Tests reset the module-level counters and timers between scenarios (parity runs), so they get a setter here;
// the game's own source is not touched.
const RESETS = {
  'combat.ts': 'export const __reset = () => { wildT = 0; stormT = 0; dashDodgeAt = -1; lavaWarnAt = -99; };',
  'spells.ts': 'export const __reset = () => { ballCount = 0; webId = 1; };',
};
const resets = { name: 'resets', setup(b) {
  b.onLoad({ filter: /src[\\/](combat|spells)\.ts$/ }, a => ({ contents: fs.readFileSync(a.path, 'utf8') + '\n' + RESETS[path.basename(a.path)], loader: 'ts' }));
} };
const r = await build({ entryPoints: ['tools/test/entry.ts'], bundle: true, format: 'iife', target: 'es2020', write: false, define: { VERSION: JSON.stringify(VERSION) }, plugins: [resets] });
const inline = (t) => t
  .replace(/asset:([\w-]+)\.(png|svg|webp)/g, (_, f, x) => `data:image/${x === 'svg' ? 'svg+xml' : x};base64,` + fs.readFileSync(`src/assets/${f}.${x}`).toString('base64'))
  .replace(/font:([\w/.-]+\.woff2)/g, (_, f) => 'data:font/woff2;base64,' + fs.readFileSync('node_modules/@fontsource/' + f).toString('base64'));
const od = path.dirname(out); fs.mkdirSync(od + '/maps', { recursive: true });
const maps = (t) => t.replace(/map:([\w-]+)\.webp/g, (_, f) => { fs.copyFileSync(`src/assets/${f}.webp`, `${od}/maps/${f}.webp`); return `maps/${f}.webp`; });
fs.writeFileSync(out, maps(inline(fs.readFileSync('src/index.html', 'utf8')).replace('/*__SCRIPT__*/', () => inline(r.outputFiles[0].text)).replaceAll('__VERSION__', VERSION)));
console.log('wrote', out);

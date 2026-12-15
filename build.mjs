// Bundles src/main.ts and inlines it into src/index.html -> dist/index.html
import { build } from 'esbuild';
import fs from 'node:fs';
const r = await build({ entryPoints: ['src/main.ts'], bundle: true, format: 'iife', target: 'es2020', write: false });
const js = r.outputFiles[0].text;
const html = fs.readFileSync('src/index.html', 'utf8').replace('/*__SCRIPT__*/', () => js);
fs.mkdirSync('dist', { recursive: true });
fs.writeFileSync('dist/index.html', html);
console.log('built dist/index.html', html.length, 'bytes');

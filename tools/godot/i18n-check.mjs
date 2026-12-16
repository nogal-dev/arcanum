// Lists the player-facing strings of the Godot version that have no row in godot/i18n/strings.csv: every literal
// passed to tr(), TranslationServer.translate() or Run.txt(), plus the data names shown through tr(variable)
// (elements, forms, combos). Usage: node tools/godot/i18n-check.mjs   (exit 1 when something is missing)
import fs from 'node:fs';
import path from 'node:path';

const csv = fs.readFileSync('godot/i18n/strings.csv', 'utf8').replace(/\r\n/g, '\n');
const keys = new Set();
for (const line of csv.split('\n').slice(1)) {
  if (!line.trim()) continue;
  const m = line.match(/^"((?:[^"]|"")*)"/) || line.match(/^([^,]*)/);
  keys.add(m[1].replace(/""/g, '"'));
}
const used = new Map();
const walk = d => { for (const f of fs.readdirSync(d)) { const p = path.join(d, f); if (fs.statSync(p).isDirectory()) { if (!/\.godot|tests/.test(f)) walk(p); } else if (p.endsWith('.gd') && !/_data\.gd$/.test(p)) scan(p); } };
const scan = p => {
  const s = fs.readFileSync(p, 'utf8');
  for (const re of [/\btr\("((?:[^"\\]|\\.)*)"\)/g, /TranslationServer\.translate\("((?:[^"\\]|\\.)*)"\)/g, /Run\.txt\([^,]+,[^,]+,\s*"((?:[^"\\]|\\.)*)"/g, /\bif \w+ else "([A-Z][^"]*)"/g])
    for (const m of s.matchAll(re)) if (!/^\d*$/.test(m[1])) used.set(m[1], p);
};
walk('godot');
// data names shown through tr(variable)
const data = fs.readFileSync('godot/data/magic_data.gd', 'utf8');
for (const block of ['ELEMENTS', 'FORMS']) {
  const b = data.slice(data.indexOf(`const ${block} := {`)); const end = b.indexOf('\n}');
  for (const m of b.slice(0, end).matchAll(/^\t"\w+": \{"id":"\w+","name":"([^"]+)"/gm)) used.set(m[1], `magic_data ${block}`);
}
const cb = data.slice(data.indexOf('const COMBOS := ['));
for (const m of cb.slice(0, cb.indexOf('\n]')).matchAll(/"name":"([^"]+)".*"desc":"([^"]+)"/g)) { used.set(m[1], 'magic_data COMBOS'); used.set(m[2], 'magic_data COMBOS'); }
// creature names, kinds of control, seals (shown through tr(variable))
const wd = fs.readFileSync('godot/data/world_data.gd', 'utf8');
const block = (src, name) => { const i = src.indexOf(`const ${name} := {`); return src.slice(i, src.indexOf('\n}', i)); };
for (const m of block(wd, 'ENEMIES').matchAll(/"name":"([^"]+)"/g)) used.set(m[1], 'world_data ENEMIES');
for (const m of block(wd, 'SEALS').matchAll(/"name":"([^"]+)","desc":"([^"]+)"/g)) { used.set(m[1], 'world_data SEALS'); used.set(m[2], 'world_data SEALS'); }
for (const m of block(data, 'CC_NAME').matchAll(/: "([^"]+)"/g)) used.set(m[1], 'magic_data CC_NAME');
const missing = [...used].filter(([k]) => !keys.has(k));
for (const [k, p] of missing) console.log(`${JSON.stringify(k)}  (${p})`);
console.log(`\n${used.size} strings in use, ${missing.length} without a translation.`);
process.exit(missing.length ? 1 : 0);

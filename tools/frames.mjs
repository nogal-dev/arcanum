// The frames a video is put together from, left behind in test/, once grew to 9 GB (29 December). This takes away the old ones.
// Only numbered series of forty or more pictures (f0001.png, f0002.png...) inside test/, never anything else there: not the
// loose pictures, the videos or the Cartographer's drawings kept in test/city/cache.
// tools/godot/test.mjs calls it on every run. By hand: node tools/frames.mjs [days, 2 if not said]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const TEST = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', 'test');
export function sweep(days = 2) {
  if (!fs.existsSync(TEST)) return [0, 0];
  const series = new Map(), old = Date.now() - days * 864e5;
  const walk = d => { for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) { if (!['cache', '.pw-tmp'].includes(e.name)) walk(p); continue; }
    const m = e.name.match(/^(.*?)[-_]?\d+\.(png|jpg)$/);
    if (m) { const k = path.join(d, m[1] + '#'); series.has(k) ? series.get(k).push(p) : series.set(k, [p]); }
  } };
  walk(TEST);
  let n = 0, bytes = 0;
  for (const l of series.values()) if (l.length >= 40) for (const p of l) try {
    const s = fs.statSync(p);
    if (s.mtimeMs <= old) { fs.unlinkSync(p); n++; bytes += s.size; }
  } catch { }      // (somebody else is using it: next time)
  return [n, bytes];
}
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const [n, b] = sweep(process.argv[2] === undefined ? 2 : Number(process.argv[2]));
  console.log(`${n} old frames taken away, ${(b / 2 ** 30).toFixed(2)} GB.`);
}

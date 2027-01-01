// The frames a video is put together from, left behind in test/, once grew to 9 GB (29 December). This takes away the old ones.
// Numbered series of forty or more pictures (f0001.png, f0002.png...) inside test/, never the Cartographer's drawings kept in test/city/cache.
// Since 1 January the videos go too (22 GB by then): frames in test/look after six hours, loose captures and videos after the days said.
// tools/godot/test.mjs calls it on every run. By hand: node tools/frames.mjs [days, 2 if not said]
import fs from 'node:fs';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const TEST = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..', 'test');
export function sweep(days = 2) {
  if (!fs.existsSync(TEST)) return [0, 0];
  const series = new Map(), clips = [], old = Date.now() - days * 864e5;
  const walk = d => { for (const e of fs.readdirSync(d, { withFileTypes: true })) {
    const p = path.join(d, e.name);
    if (e.isDirectory()) { if (!['cache', '.pw-tmp'].includes(e.name)) walk(p); continue; }
    if (/\.(mp4|webm|avi|gif)$/.test(e.name) || d === TEST && /\.(png|jpg)$/.test(e.name)) clips.push(p);
    const m = e.name.match(/^(.*?)[-_]?\d+\.(png|jpg)$/);
    if (m) { const k = path.join(d, m[1] + '#'); series.has(k) ? series.get(k).push(p) : series.set(k, [p]); }
  } };
  walk(TEST);
  let n = 0, bytes = 0;
  const gone = (p, when) => { try { const s = fs.statSync(p); if (s.mtimeMs <= when) { fs.unlinkSync(p); n++; bytes += s.size; } } catch { } };      // (somebody else is using it: next time)
  for (const [k, l] of series) if (l.length >= 40) for (const p of l) gone(p, k.startsWith(path.join(TEST, 'look')) ? Math.max(old, Date.now() - 216e5) : old);
  for (const p of clips) gone(p, old);
  return [n, bytes];
}
if (process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  const [n, b] = sweep(process.argv[2] === undefined ? 2 : Number(process.argv[2]));
  console.log(`${n} old frames taken away, ${(b / 2 ** 30).toFixed(2)} GB.`);
}

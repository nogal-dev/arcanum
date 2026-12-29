// Compares the data tables of the two versions while both exist (docs/godot-port.md, Testing): the TypeScript tables
// in src/data/ and the GDScript ones in godot/data/ (and the zone maps in godot/zones/). Prints every difference.
// Usage: node tools/godot/check-data.mjs [path to the Godot executable]   (default: $GODOT, then a Godot console exe in
// C:\Tools\Godot, then godot on the PATH)
import { execFileSync } from 'node:child_process';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { loadData, MODULES, splitZones } from './data-lib.mjs';

const tools = 'C:/Tools/Godot', exe = fs.existsSync(tools) && fs.readdirSync(tools).find(f => /^Godot.*console\.exe$/.test(f));
const godot = process.argv[2] || process.env.GODOT || (exe ? `${tools}/${exe}` : 'godot');
const out = path.join(os.tmpdir(), `arcanum-gd-data-${process.pid}.json`);
// (Godot may crash as it shuts down, with the file already written: only a missing file is a failure)
try { execFileSync(godot, ['--headless', '--path', 'godot', '--script', 'res://tests/dump_data.gd', '--', out], { stdio: ['ignore', 'ignore', 'inherit'] }); }
catch (e) { if (!fs.existsSync(out)) throw e; }
const G = JSON.parse(fs.readFileSync(out, 'utf8'));
fs.rmSync(out);

const D = await loadData();
const T = {};
for (const mod of Object.keys(MODULES)) {
  T[mod] = {};
  for (const [k, v] of Object.entries(D[mod])) if (typeof v !== 'function') T[mod][k] = k === 'ZONES' ? splitZones(v) : v;
}
T.maps = {};
for (const [name, m] of Object.entries(D.maps)) { const { img, ...rest } = m; T.maps[name] = { name, img: `res://assets/maps/${name}.webp`, ...rest }; }

const diffs = [];
// What the Godot version has added since the browser froze at v0.48 (v0.57: the scene troubles, Corbin and his cart).
// Data only in Godot under these paths is expected; anything else that differs still counts.
const GODOT_ONLY = ['data.troubles.CONJURE', 'data.troubles.WHEEL', 'data.troubles.BLESSINGS', 'data.troubles.BLESS_TIME', 'data.troubles.KINDS.fire.conjure', 'data.world.VILLAGER_LINES.corbin', 'data.world.ZONES.marsh.npcs', 'data.troubles.KINDS.mud', 'data.troubles.TROUBLES.1',
  'data.troubles.KINDS.drought', 'data.troubles.KINDS.ice', 'data.troubles.TROUBLES.2', 'data.troubles.TROUBLES.3', 'data.troubles.KINDS.rocks', 'data.troubles.KINDS.fog', 'data.troubles.TROUBLES.4', 'data.troubles.TROUBLES.5',
  'data.world.VILLAGER_LINES.dunstan', 'data.world.VILLAGER_LINES.odo', 'data.world.ZONES.quarry.npcs', 'data.world.ZONES.crag.npcs',
  'data.world.VILLAGER_LINES.wenna', 'data.world.VILLAGER_LINES.ilse', 'data.world.ZONES.cinder.npcs', 'data.world.ZONES.rime.npcs',
  'data.world.ZONES.cinder.spawns.1',  // the imps moved off Wenna's field (v0.58)
  'data.magic.ELEMENTS.sand.status', 'data.magic.ELEMENTS.sand.desc', 'data.magic.ELEMENTS.sand.miles', 'data.magic.LANCE_SIG', 'data.magic.ORB_LONG', 'data.magic.ORB_SIG.sand', 'data.magic.TRAVEL.lance',  // sand is Mired, a slow only (v0.60.3)
  'data.magic.ELEMENTS.wind.status', 'data.magic.ELEMENTS.wind.desc', 'data.magic.ELEMENTS.wind.miles', 'data.magic.ORB_SIG.wind', 'data.magic.ORB_SIG.fire.splash', 'data.magic.ORB_SIG.water.cone', 'data.world.SEALS.gales.desc',  // wind is Eroded, flat damage per hit (v0.60.4)
  'data.magic.ELEMENTS.water.miles.3',  // Geyser is Upwelling, the name kept for steam's conjuring (v0.86.1)
  'data.magic.LATE', ...['ELEMENTS', 'ORB_SIG', 'EL_SPEED', 'NEIGH'].flatMap(k => ['light', 'dark'].map(e => `data.magic.${k}.${e}`)),  // light and darkness (v0.177)
  'data.magic.EL_POOL.1',  // the status by its name in the option texts (v0.60.5)

  ...['color', 'danger', 'lost_after', 'lost_line', 'razed_line', 'lost_title', 'razed_title'].map(k => 'data.troubles.KINDS.fire.' + k)];
function cmp(a, b, p) {
  if (GODOT_ONLY.some(g => p === g || p.startsWith(g + '.'))) return;
  if (diffs.length > 200) return;
  if (typeof a === 'number' && typeof b === 'number') { if (Math.abs(a - b) > 1e-9 * Math.max(1, Math.abs(a))) diffs.push(`${p}: ts ${a}, gd ${b}`); return; }
  if (a === null || b === null || typeof a !== 'object' || typeof b !== 'object') { if (a !== b) diffs.push(`${p}: ts ${JSON.stringify(a)}, gd ${JSON.stringify(b)}`); return; }
  if (Array.isArray(a) !== Array.isArray(b)) { diffs.push(`${p}: array in one only`); return; }
  for (const k of new Set([...Object.keys(a), ...Object.keys(b)])) {
    if (!(k in a)) { if (!GODOT_ONLY.some(g => `${p}.${k}` === g || `${p}.${k}`.startsWith(g + '.'))) diffs.push(`${p}.${k}: only in gd`); }
    else if (!(k in b)) diffs.push(`${p}.${k}: only in ts`);
    else cmp(a[k], b[k], `${p}.${k}`);
  }
}
// Through JSON, as Godot sees it: keys holding undefined disappear. The browser's ball is Godot's orb (v0.101.1).
const orbs = t => t.replace(/\b([Aa]) ball\b/g, (_, a) => `${a}n orb`).replace(/\bBALL_SIG\b/g, 'ORB_SIG').replace(/\bball(s?)\b/g, 'orb$1').replace(/\bBall(s?)\b/g, 'Orb$1');
cmp(JSON.parse(orbs(JSON.stringify(T))), G, "data");
if (diffs.length) { console.log(`${diffs.length} difference(s):\n  ` + diffs.join('\n  ')); process.exit(1); }
console.log(`The data tables match: ${Object.keys(MODULES).length} modules and ${Object.keys(T.maps).length} zone maps.`);

// Lists the player-facing strings of the Godot version that have no row in godot/i18n/strings.csv, bestiary.csv, people.csv or rumours.csv: every literal
// passed to tr(), TranslationServer.translate() or Run.txt(), plus the data names shown through tr(variable)
// (elements, forms, combos). Usage: node tools/godot/i18n-check.mjs   (exit 1 when something is missing)
import fs from 'node:fs';
import path from 'node:path';

const keys = new Set();
for (const line of ['strings', 'bestiary', 'people', 'rumours', 'hush', 'homes', 'quarry', 'door', 'purse'].flatMap(f => fs.readFileSync(`godot/i18n/${f}.csv`, 'utf8').replace(/\r\n/g, '\n').split('\n').slice(1))) {
  if (!line.trim()) continue;
  const m = line.match(/^"((?:[^"]|"")*)"/) || line.match(/^([^,]*)/);
  keys.add(m[1].replace(/""/g, '"'));
}
const used = new Map();
const walk = d => { for (const f of fs.readdirSync(d)) { const p = path.join(d, f); if (fs.statSync(p).isDirectory()) { if (!/\.godot|tests/.test(f)) walk(p); } else if (p.endsWith('.gd') && !/_data\.gd$/.test(p)) scan(p); } };
const scan = p => {
  const s = fs.readFileSync(p, 'utf8');
  for (const re of [/\bT\("((?:[^"\\]|\\.)*)"\)/g, /\btr\("((?:[^"\\]|\\.)*)"\)/g, /TranslationServer\.translate\("((?:[^"\\]|\\.)*)"\)/g, /Run\.txt\([^,]+,[^,]+,\s*"((?:[^"\\]|\\.)*)"/g, /\bif \w+ else "([A-Z][^"]*)"/g])
    for (const m of s.matchAll(re)) if (!/^\d*$/.test(m[1])) used.set(m[1], p);
};
walk('godot');
// the bestiary's notes, lines and questions: every text in its table with a space or a capital in it
for (const m of fs.readFileSync('godot/data/bestiary_data.gd', 'utf8').matchAll(/^(?!const \w+ := Color).*$/gm)) if (!m[0].startsWith('##')) for (const q of m[0].matchAll(/"((?:[^"\\]|\\.)*)"/g)) if (/^[A-Z]/.test(q[1])) used.set(q[1], 'bestiary_data');
// data names shown through tr(variable)
const data = fs.readFileSync('godot/data/magic_data.gd', 'utf8').replace(/\r\n/g, '\n');
for (const block of ['ELEMENTS', 'FORMS']) {
  const b = data.slice(data.indexOf(`const ${block} := {`)); const end = b.indexOf('\n}');
  for (const m of b.slice(0, end).matchAll(/^\t"\w+": \{"id":"\w+","name":"([^"]+)"/gm)) used.set(m[1], `magic_data ${block}`);
}
const cb = data.slice(data.indexOf('const COMBOS := ['));
for (const m of cb.slice(0, cb.indexOf('\n]')).matchAll(/"name":"([^"]+)".*"desc":"([^"]+)"/g)) { used.set(m[1], 'magic_data COMBOS'); used.set(m[2], 'magic_data COMBOS'); }
// the words of the dungeons and of what is conjured right here: sentences kept as constants, shown through T(DeepData.X)
for (const f of ['forge_data', 'deep_data', 'hearth_data', 'grip_data', 'archive_data', 'master_data']) for (const l of fs.readFileSync(`godot/data/${f}.gd`, 'utf8').split(/\r?\n/)) {
  const one = l.match(/^const [A-Z_]+ := "([^"]+)"/), row = l.match(/^\t"\w+": "([^"]+)",?$/);
  if (one || row) used.set((one || row)[1], f);
}
// the people of the Journal: every text of theirs that is a sentence or a name ("line" is said elsewhere)
for (const m of fs.readFileSync('godot/data/people_data.gd', 'utf8').matchAll(/^(?!##).*$/gm)) for (const w of m[0].matchAll(/"((?:[^"\\]|\\.)*)"/g)) if (/[ A-Z]/.test(w[1])) used.set(w[1].replace(/\\"/g, '"'), 'people_data');
// what creatures are made of (world/natures.gd): every sentence or word that starts with a capital
for (const m of fs.readFileSync('godot/data/nature_data.gd', 'utf8').matchAll(/^[^#\n]*$/gm)) for (const w of m[0].matchAll(/"([A-Z][^"]*)"/g)) used.set(w[1], 'nature_data');
// the big buildings and their commissions: every sentence that starts with a capital
for (const f of ['rune_data', 'orbit_data', 'nova_data', 'lance_data', 'channel_data', 'shield_data', 'chain_data', 'hall_data', 'glass_data', 'proof_data', 'wire_data', 'kiln_data', 'start_data', 'hush_words', 'cage_words', 'seek_words', 'sickle_words', 'home_data', 'quarry_words', 'burrow_data', 'door_words', 'sight_data']) for (const m of fs.readFileSync(`godot/data/${f}.gd`, 'utf8').matchAll(/^[^#\n]*$/gm)) for (const w of m[0].matchAll(/"([A-Z](?:[^"\\]|\\.)*)"/g)) used.set(w[1].replace(/\\"/g, '"'), f);
// creature names, kinds of control, seals (shown through tr(variable))
const wd = fs.readFileSync('godot/data/world_data.gd', 'utf8').replace(/\r\n/g, '\n');
const block = (src, name) => { const i = src.indexOf(`const ${name} := {`); return src.slice(i, src.indexOf('\n}', i)); };
for (const m of block(wd, 'ENEMIES').matchAll(/"name":"([^"]+)"/g)) used.set(m[1], 'world_data ENEMIES');
for (const m of block(wd, 'SEALS').matchAll(/"name":"([^"]+)","desc":"([^"]+)"/g)) { used.set(m[1], 'world_data SEALS'); used.set(m[2], 'world_data SEALS'); }
for (const m of block(data, 'CC_NAME').matchAll(/: "([^"]+)"/g)) used.set(m[1], 'magic_data CC_NAME');
// the world: zone names (dungeon floors through their "{name}, floor {n}" template), exits, signs, people, quests, lines
const zb = block(wd, 'ZONES');
for (const m of zb.matchAll(/"name":"([^"]+)"/g)) { const f = m[1].match(/^(.*), floor \d$/); used.set(f ? f[1] : m[1], 'world_data ZONES'); }
for (const m of zb.matchAll(/"label":"([^"]+)"/g)) used.set(m[1], 'world_data exits');
for (const m of zb.matchAll(/\[\d+,\d+,"([^"]+)"\]/g)) used.set(m[1], 'world_data signs');
for (const m of zb.matchAll(/"role":"([^"]+)"/g)) used.set(m[1], 'world_data npcs');
const qb = wd.slice(wd.indexOf('const QUESTS := ['), wd.indexOf('\n]', wd.indexOf('const QUESTS := [')));
for (const k of ['name', 'desc', 'reward']) for (const m of qb.matchAll(new RegExp(`"${k}":"([^"]+)"`, 'g'))) used.set(m[1], 'world_data QUESTS');
for (const m of block(wd, 'VILLAGER_LINES').matchAll(/"((?:[^"\\]|\\.)+?)"(?=[,\]])/g)) used.set(m[1], 'world_data VILLAGER_LINES');
const db = wd.slice(wd.indexOf('const DUNGEONS := ['), wd.indexOf('\n]', wd.indexOf('const DUNGEONS := [')));
for (const k of ['name', 'bossRoom']) for (const m of db.matchAll(new RegExp(`"${k}":"([^"]+)"`, 'g'))) used.set(m[1], 'world_data DUNGEONS');
// the grimoire: what elements and forms do, their milestones and level choices, signatures, races, the character
// tree, landmarks, insight rewards and robe colours
const strs = (src, from, to) => [...src.slice(from, to).matchAll(/"((?:[^"\\]|\\.)*)"/g)].map(m => m[1]);
for (const name of ['ELEMENTS', 'FORMS']) {
  const b = block(data, name);
  for (const k of ['status', 'tag', 'desc']) for (const m of b.matchAll(new RegExp(`"${k}":"([^"]+)"`, 'g'))) used.set(m[1], `magic_data ${name}`);
  for (const m of b.matchAll(/"miles":(\[\[.*?\]\])\}/g)) for (const x of JSON.parse(m[1]).flat()) if (typeof x === 'string') used.set(x, `magic_data ${name} miles`);
}
for (const name of ['ORB_SIG']) for (const m of block(data, name).matchAll(/"desc":"([^"]+)"/g)) used.set(m[1], `magic_data ${name}`);
for (const f of ['lance', 'nova', 'trap']) for (const m of fs.readFileSync(`godot/data/${f}_data.gd`, 'utf8').matchAll(/"desc": "([^"]+)"/g)) used.set(m[1], `${f}_data`);
for (const name of ['EL_POOL', 'FORM_POOL', 'SHIELD_POOL']) {
  const i = data.indexOf(`const ${name} := [`);
  for (const m of data.slice(i, data.indexOf('\n]', i)).matchAll(/"\w+","([^"]+)"\]/g)) used.set(m[1], `magic_data ${name}`);
}
const rd = fs.readFileSync('godot/data/races_data.gd', 'utf8').replace(/\r\n/g, '\n');
for (const k of ['name', 'trait', 'desc']) for (const m of block(rd, 'RACES').matchAll(new RegExp(`"${k}":"([^"]+)"`, 'g'))) used.set(m[1], 'races_data RACES');
const nb = wd.slice(wd.indexOf('const CHAR_NODES := ['), wd.indexOf('\n]', wd.indexOf('const CHAR_NODES := [')));
for (const k of ['name', 'desc']) for (const m of nb.matchAll(new RegExp(`"${k}":"([^"]+)"`, 'g'))) used.set(m[1], 'world_data CHAR_NODES');
for (const m of wd.match(/const BRANCHES := \[(.*)\]/)[1].matchAll(/"([^"]+)"/g)) used.set(m[1], 'world_data BRANCHES');
const rules = fs.readFileSync('godot/core/rules.gd', 'utf8').replace(/\r\n/g, '\n');
const lb = rules.slice(rules.indexOf('var LANDMARKS := ['), rules.indexOf('\n]', rules.indexOf('var LANDMARKS := [')));
for (const k of ['name', 'desc', 'req']) for (const m of lb.matchAll(new RegExp(`"${k}": "([^"]+)"`, 'g'))) used.set(m[1], 'rules LANDMARKS');
for (const m of rules.matchAll(/"label": "([^"]+)"/g)) used.set(m[1], 'rules INSIGHT_CYCLE');
for (const m of rules.match(/const ROBES := \{(.*)\}/)[1].matchAll(/"(\w+)": "#/g)) used.set(m[1][0].toUpperCase() + m[1].slice(1), 'rules ROBES');
// the book's sections and tabs, and the slot keys on the Spells page
const bk = fs.readFileSync('godot/ui/book.gd', 'utf8').replace(/\r\n/g, '\n');
const sb = bk.slice(bk.indexOf('const SECS := {'), bk.indexOf('\n}', bk.indexOf('const SECS := {')));
for (const m of sb.matchAll(/"name": "([^"]+)"/g)) used.set(m[1], 'book SECS');
for (const m of sb.matchAll(/\["\w+", "([^"]+)"\]/g)) used.set(m[1], 'book SECS tabs');
const bp = fs.readFileSync('godot/ui/book_pages.gd', 'utf8').replace(/\r\n/g, '\n');
for (const m of bp.match(/const KEYS := \[(.*)\]/)[1].matchAll(/"([^"]+)"/g)) used.set(m[1], 'book_pages KEYS');
// troubles: every text of a kind (bar, lines, what people say, what each element did) and of a place
const td = fs.readFileSync('godot/data/troubles_data.gd', 'utf8').replace(/\r\n/g, '\n');
const deep = (v, src) => { if (typeof v === 'string') { if (/[A-Za-z]{2}/.test(v) && !/^#|^[a-z]+$/.test(v)) used.set(v, src); } else if (Array.isArray(v)) v.forEach(x => deep(x, src)); else if (v && typeof v === 'object') for (const [k, x] of Object.entries(v)) if (!['id', 'kind', 'zone', 'who', 'fit', 'react'].includes(k)) deep(x, src); };
deep(JSON.parse(td.match(/const KINDS := (\{.*\})\n/)[1]), 'troubles_data KINDS');
const ti = td.indexOf('const TROUBLES := [');
for (const line of td.slice(ti, td.indexOf('\n]', ti)).split('\n').slice(1)) if (line.trim()) deep(JSON.parse(line.trim().replace(/,$/, '')), 'troubles_data TROUBLES');
for (const m of block(td, 'FIT_NAME').matchAll(/: "([^"]+)"/g)) used.set(m[1], 'troubles_data FIT_NAME');
// the names of the spells, and what is said when you make one
const spd = fs.readFileSync('godot/data/spell_data.gd', 'utf8').replace(/\r\n/g, '\n');
for (const m of block(spd, 'NAMES').matchAll(/"\w+": "([^"]+)"/g)) used.set(m[1], 'spell_data NAMES');
for (const m of spd.slice(spd.indexOf('const MANY'), spd.indexOf('}', spd.indexOf('const MANY'))).matchAll(/: "([^"]+)"/g)) used.set(m[1], 'spell_data MANY');
for (const m of spd.matchAll(/^const [A-Z_]+ := "([^"]+)"/gm)) used.set(m[1], 'spell_data');
// and a net for whatever the lists above don't know: any phrase in the code without a row (v0.118: six had slipped by)
const NOT_TEXT = /res:\/\/|shader|uniform|https?:|\[\/?(b|i|color|font_size)\b|^%d|^LB \/ RB|, floor \d$/;
// (the papers have their line breaks inside the row)
const rows = new Set(fs.readdirSync('godot/i18n').filter(f => f.endsWith('.csv')).flatMap(f => [...fs.readFileSync(`godot/i18n/${f}`, 'utf8').replace(/\r\n/g, '\n').matchAll(/(?:^|\n)"((?:[^"]|"")*)",/g)].map(m => m[1].replace(/""/g, '"').replace(/\n/g, '\\n'))));
const net = d => { for (const f of fs.readdirSync(d)) {
  const p = path.join(d, f);
  if (fs.statSync(p).isDirectory()) { if (!/^(\.godot|tests|assets|i18n)$/.test(f)) net(p); continue; }
  if (!p.endsWith('.gd') || /debug_panel|icons_data|names(_data)?\.gd/.test(p)) continue;
  for (const l of fs.readFileSync(p, 'utf8').split(/\r?\n/)) if (!/^\s*#|\bprint\(|push_(error|warning)|printerr|assert\(/.test(l)) for (const m of l.matchAll(/"((?:[^"\\]|\\.)*)"/g)) {
    const t = m[1].replace(/\\"/g, '"');
    if (/ /.test(t) && (t.match(/[A-Za-z']{2,}/g) || []).length > 1 && !NOT_TEXT.test(t) && !keys.has(t) && !rows.has(t)) used.set(t, p);
  }
} };
net('godot');
const missing = [...used].filter(([k]) => !keys.has(k));
for (const [k, p] of missing) console.log(`${JSON.stringify(k)}  (${p})`);
console.log(`\n${used.size} strings in use, ${missing.length} without a translation.`);
process.exit(missing.length ? 1 : 0);

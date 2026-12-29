// El índice de conexiones del juego: docs/conexiones/*.txt (cómo se escribe, en docs/conexiones/LEEME.md).
//   node tools/conexiones.mjs wenna            todo lo que toca a algo (nombre o identificador)
//   node tools/conexiones.mjs si mision:witch  qué se mueve detrás si lo cambias, paso a paso
//   node tools/conexiones.mjs falta [tipo]     lo que está en el juego y sigue sin apuntar
//   node tools/conexiones.mjs repaso           falla si algo nuevo no está apuntado o algo apuntado ya no es verdad
//   node tools/conexiones.mjs pagina           docs/conexiones/buscador.html, para buscar con el ratón
// tools/godot/test.mjs hace el repaso antes de cada prueba: sin apuntarlo en el índice, no se prueba nada.
import fs from 'node:fs';
import path from 'node:path';
import { execFileSync } from 'node:child_process';
import { fileURLToPath } from 'node:url';

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..'), DIR = path.resolve(ROOT, process.env.CONEXIONES || 'docs/conexiones');      // (CONEXIONES: otra carpeta, para trabajar en una copia)
const PENDING = 'por-apuntar.txt', STATES = ['hecha', 'aprobada', 'idea'];
const cache = {};
const read = f => cache[f] ??= fs.existsSync(path.join(ROOT, f)) ? fs.readFileSync(path.join(ROOT, f), 'utf8').replace(/\r/g, '') : null;
const note = f => fs.existsSync(path.join(DIR, f)) ? fs.readFileSync(path.join(DIR, f), 'utf8').replace(/\r/g, '') : '';
const code = f => read(f.startsWith('docs/') ? f : 'godot/' + f);
const flat = s => s.replace(/\s+/g, ' ');
const plain = s => s.normalize('NFD').replace(/[\u0300-\u036f]/g, '').toLowerCase();

// ---------------------------------------------------------------- lo apuntado

export function load() {
  const all = {}, bad = [];
  for (const file of fs.readdirSync(DIR).filter(f => f.endsWith('.txt') && f !== PENDING)) {
    let it = null;
    note(file).split('\n').forEach((line, i) => {
      const at = `${file}:${i + 1}`, head = line.match(/^\[([a-z]+:[\w-]+)\] (.+)$/);
      if (!line.trim() || line.startsWith('#')) return;
      if (head) {
        if (all[head[1]]) bad.push(`${at}  ${head[1]} está apuntado dos veces`);
        return void (it = all[head[1]] = { id: head[1], name: head[2], at, links: [], ends: [] });
      }
      if (!it) return void bad.push(`${at}  línea suelta, fuera de una ficha`);
      if (line.startsWith('> ')) {
        const [to, when, what, proof] = line.slice(2).split(' | ').map(s => s.trim());
        if (!proof) return void bad.push(`${at}  faltan partes: > destino | condición | qué pasa | prueba`);
        return void it.links.push({ to, when, what, proof, at });
      }
      const kv = line.match(/^(final [\w-]+|[a-z]+): (.+)$/);
      if (!kv) bad.push(`${at}  no lo entiendo: ${line}`);
      else if (kv[1].startsWith('final ')) it.ends.push([kv[1].slice(6), kv[2]]);
      else it[kv[1]] = kv[2];
    });
  }
  // quién lo da y dónde está también son conexiones
  for (const it of Object.values(all)) for (const [k, what] of [['da', 'da esta misión'], ['sitio', 'está aquí']])
    for (const to of (it[k] || '').split(', ').filter(Boolean)) it.links.push({ to, when: 'siempre', what: k === 'da' ? 'te la da' : 'vive o está ahí', proof: '', at: it.at, own: k, what2: what });
  return { all, bad };
}

const pending = () => note(PENDING).split('\n').map(l => l.split('#')[0].trim()).filter(Boolean);

// ---------------------------------------------------------------- lo que hay en el juego

export function inventory() {
  const out = {}, add = (k, id) => { out[`${k}:${id}`] = 1; };
  const data = fs.readdirSync(path.join(ROOT, 'godot/data')).filter(f => f.endsWith('.gd'));
  const each = (f, re, k) => { for (const m of code('data/' + f).matchAll(re)) add(k, m[1]); };
  const block = (f, name) => { const s = code('data/' + f), i = s.search(new RegExp(`^const ${name}\\b`, 'm')); return i < 0 ? '' : s.slice(i, s.indexOf('\n}', i) < 0 ? undefined : s.indexOf('\n}', i)); };
  for (const l of block('purse_data.gd', 'PAY').split('\n').slice(1)) for (const m of l.replace(/#.*/, '').replace(/\{[^}]*\}/g, '0').matchAll(/"(\w+)":/g)) add('mision', m[1]);
  for (const f of data) each(f, /^const QUEST\w* := "(\w+)"/gm, 'mision');
  each('world_data.gd', /^\t"(\w+)": \{"id": ?"\w+", ?"name": ?"[^"]*", ?(?:"map": ?"\w+", ?)?"w"/gm, 'zona');
  each('world_data.gd', /^\t"(\w+)": \{"name": ?"Seal/gm, 'sello');
  const g = code('data/people_data.gd'), i = g.indexOf('const GROUPS');
  for (const m of g.slice(i, g.indexOf('\n]', i)).matchAll(/\[((?:"\w+"(?:, )?)+)\]/g)) for (const p of m[1].matchAll(/"(\w+)"/g)) add('persona', p[1]);
  each('artifact_data.gd', /^\t"(\w+)": \{"name"/gm, 'artefacto');
  each('treasure_data.gd', /^\t"(\w+)": \{"name"/gm, 'tesoro');
  each('rune_data.gd', /"rune": ?"(\w+)"\}/g, 'runa');
  each('troubles_data.gd', /^\t\{"id": ?"(\w+)", ?"kind"/gm, 'problema');
  each('rumour_data.gd', /^\t\{"id": ?"(\w+)", ?"title"/gm, 'rumor');
  for (const f of data) each(f, /"(\w+)": ?\{"id": ?"\1", ?"name": ?"[^"]*", ?"c": ?"#\w+", ?"r"/g, 'criatura');
  each('adventurer_data.gd', /^\t"(\w+)": \{"kind"/gm, 'encargo');
  return Object.keys(out).sort();
}

// ---------------------------------------------------------------- el repaso

export function check() {
  const { all, bad } = load(), inv = inventory(), have = new Set(inv), wait = pending(), waits = new Set(wait);
  const say = (at, s) => bad.push(`${at}  ${s}`);
  for (const k of ['mision', 'zona', 'persona', 'artefacto', 'tesoro', 'problema', 'rumor', 'encargo', 'sello', 'criatura', 'runa'])
    if (!inv.some(x => x.startsWith(k + ':'))) say('tools/conexiones.mjs', `no encuentro ningún «${k}» en el juego: habrá cambiado cómo se escriben sus datos`);
  for (const id of inv) if (!all[id] && !waits.has(id)) say('NUEVO', `${id} está en el juego y no en el índice`);
  for (const id of wait) if (all[id]) say(PENDING, `${id} ya está apuntado: quítalo de la lista`); else if (!have.has(id)) say(PENDING, `${id} ya no está en el juego: quítalo de la lista`);
  // la lista de lo antiguo solo puede encoger
  try {
    const was = new Set(execFileSync('git', ['show', `HEAD:docs/conexiones/${PENDING}`], { cwd: ROOT, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).split(/\r?\n/).map(l => l.split('#')[0].trim()));
    for (const id of wait) if (!was.has(id)) say(PENDING, `${id} se ha añadido a la lista de lo antiguo: lo nuevo se apunta en el índice`);
  } catch { /* aún no está en git */ }
  const linked = (a, b) => all[a]?.links.some(l => l.to === b) || all[b]?.links.some(l => l.to === a);
  const files = fs.readdirSync(path.join(ROOT, 'godot/world')).filter(f => f.endsWith('.gd')).map(f => 'world/' + f);
  for (const it of Object.values(all)) {
    if (!STATES.includes(it.estado)) say(it.at, `${it.id}: estado tiene que ser ${STATES.join(', ')}`);
    const [kind] = it.id.split(':');
    if (it.estado === 'hecha' && kind !== 'sitio' && !have.has(it.id)) say(it.at, `${it.id} pone «hecha» y no está en el juego`);
    if (it.estado !== 'hecha' && have.has(it.id)) say(it.at, `${it.id} pone «${it.estado}» y ya está en el juego`);
    if (kind === 'mision' && it.estado === 'hecha' && !(it.codigo && it.da && it.ends.length)) say(it.at, `${it.id}: una misión hecha lleva codigo, da y sus finales`);
    if (!it.links.length && !Object.values(all).some(o => o.links.some(l => l.to === it.id))) say(it.at, `${it.id} no conecta con nada`);
    for (const l of it.links) {
      if (!all[l.to] && !have.has(l.to)) say(l.at, `${l.to} no existe`);
      if (!l.proof) continue;
      const [f, bit] = l.proof.split(' ~ ');
      if (code(f) === null) say(l.at, `no existe el archivo ${f}`);
      else if (bit && !flat(code(f)).includes(flat(bit))) say(l.at, `la prueba ya no está en ${f}: ${bit}`);
      else if (!bit && !f.startsWith('docs/')) say(l.at, `falta el trozo de código: archivo ~ trozo`);
    }
    // lo que el código dice y el índice calla (tomar prestada una función de dibujar o de colocar no es una conexión)
    if (!it.codigo || it.codigo === 'general') continue;      // (general: la llevan los archivos de siempre, Quests o Guild)
    const cls = it.codigo, own = files.filter(f => new RegExp(`^(?:class_name ${cls}(?:Talk|Art)?)\\b`, 'm').test(code(f)));
    if (!own.length) { say(it.at, `${it.id}: no hay ninguna clase ${cls}`); continue; }
    const text = own.map(f => code(f).split(/\n(?=(?:static )?func )/).filter(b => !/^static func rehearse\b/.test(b)).join('\n')).join('\n');
    for (const o of Object.values(all)) if (o.codigo && o !== it && new RegExp(`\\b${o.codigo}\\.(?!_(?!d\\b|of\\b|g\\b)|(?:pic|sq|rehearse|died)\\b)\\w`).test(text) && !(it.ajeno || '').split(', ').includes(o.id) && !Object.values(all).some(x => x.codigo === o.codigo && Object.values(all).some(y => y.codigo === it.codigo && linked(y.id, x.id)))) say(it.at, `el código de ${it.id} mira a ${o.id} y no están conectadas`);
    for (const m of text.matchAll(/People\.add\("(\w+)"/g)) if (!linked(it.id, 'persona:' + m[1])) say(it.at, `${it.id} le apunta algo a persona:${m[1]} y no están conectadas`);
    for (const m of text.matchAll(/Artifacts\.give\("(\w+)"\)/g)) if (!linked(it.id, 'artefacto:' + m[1])) say(it.at, `${it.id} da artefacto:${m[1]} y no están conectados`);
  }
  return [...new Set(bad)];
}

// ---------------------------------------------------------------- buscar

const label = (all, id) => all[id] ? `${all[id].name} [${id}]${all[id].estado === 'hecha' ? '' : ' (' + all[id].estado + ')'}` : `[${id}] (sin ficha todavía)`;
const back = (all, id) => Object.values(all).flatMap(o => o.links.filter(l => l.to === id).map(l => ({ ...l, from: o.id })));
function find(all, q) {
  if (all[q]) return [q];
  const p = plain(q), ids = Object.keys(all), exact = ids.filter(i => i.split(':')[1] === p || plain(all[i].name) === p);
  return exact.length ? exact : ids.filter(i => plain(all[i].name).includes(p));
}
function card(all, id) {
  const it = all[id], out = [label(all, id)];
  for (const k of ['que', 'da', 'sitio', 'codigo', 'doc']) if (it[k]) out.push(`  ${k}: ${it[k]}`);
  for (const [k, s] of it.ends) out.push(`  final ${k}: ${s}`);
  const go = it.links.filter(l => !l.own), come = back(all, id);
  if (go.length) out.push('  LO QUE CAMBIA'); for (const l of go) out.push(`    -> ${label(all, l.to)}: ${l.when}: ${l.what}  {${l.proof}}`);
  if (come.length) out.push('  LO QUE LE LLEGA'); for (const l of come) out.push(`    <- ${label(all, l.from)}: ${l.own ? l.what2 : l.when + ': ' + l.what}${l.proof ? `  {${l.proof}}` : ''}`);
  return out.join('\n');
}
function ripple(all, id) {
  const seen = new Set([id]), out = [label(all, id)];
  const walk = (a, d) => { for (const l of (all[a]?.links || []).filter(l => !l.own)) {
    const again = seen.has(l.to); seen.add(l.to);
    out.push(`${'  '.repeat(d)}-> ${label(all, l.to)}: ${l.when}: ${l.what}${again && all[l.to]?.links.length ? ' (ya visto)' : ''}`);
    if (!again && d < 3) walk(l.to, d + 1);
  } };
  walk(id, 1);
  return out.join('\n');
}

function page(all) {
  const data = JSON.stringify({ all, falta: pending() }).replace(/</g, '\\u003c');
  return read('tools/conexiones.html').replace('/*DATOS*/null', () => data);
}

const main = process.argv[1] && path.resolve(process.argv[1]) === fileURLToPath(import.meta.url);
if (main) {
  const [cmd, ...rest] = process.argv.slice(2), { all } = load();
  if (cmd === 'repaso') {
    const bad = check();
    console.log(bad.length ? bad.join('\n') + `\n\n${bad.length} cosa(s) por arreglar en docs/conexiones.` : `Bien: ${Object.keys(all).length} fichas, ${Object.values(all).reduce((n, i) => n + i.links.length, 0)} conexiones, ${pending().length} cosas antiguas por apuntar.`);
    if (!bad.length) fs.writeFileSync(path.join(DIR, 'buscador.html'), page(all));
    process.exit(bad.length ? 1 : 0);
  } else if (cmd === 'falta') console.log(pending().filter(i => !rest[0] || i.startsWith(rest[0] + ':')).join('\n'));
  else if (cmd === 'pagina') { fs.writeFileSync(path.join(DIR, 'buscador.html'), page(all)); console.log('docs/conexiones/buscador.html'); }
  else if (!cmd) console.log('Dime qué buscas, o «repaso», «falta», «pagina», «si <algo>».');
  else {
    const si = cmd === 'si', q = (si ? rest : [cmd, ...rest]).join(' '), ids = find(all, q);
    if (!ids.length) { const w = pending().filter(i => i.includes(plain(q))); console.log(w.length ? `Está en el juego, pero sin ficha todavía: ${w.join(', ')}. Mira en el código.` : `No hay nada apuntado con «${q}».`); }
    else console.log(ids.map(i => si ? ripple(all, i) : card(all, i)).join('\n\n'));
  }
}

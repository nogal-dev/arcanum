// Parity between the browser version (frozen at v0.48) and the Godot port: the same scenarios played in both, with
// randomness fixed, compared creature by creature. Godot plays first (tests/parity.gd); it picks the arena and
// writes the mastery and picks each scenario used, and the browser replays exactly those.
// Usage: node tools/godot/parity.mjs [filter]   (filter: only scenario ids containing it, e.g. "fire-" or "lance")
// Uses Playwright through tools/pw.cjs: the Chromium already installed, profiles kept in test/.pw-tmp, nothing downloaded.
import { spawnSync, execFileSync } from 'node:child_process';
import fs from 'node:fs';
import path from 'node:path';
import { createRequire } from 'node:module';
const require = createRequire(import.meta.url);

const filter = process.argv[2] || '';
// --trace N: also record creature N's position and damage every frame, and print where the two versions part
const ti = process.argv.indexOf('--trace'), TRACE = ti > 0 ? +process.argv[ti + 1] : -1;
const ELS = ['fire', 'earth', 'water', 'wind', 'steel', 'plant', 'frost', 'lightning', 'steam', 'sand'];
const FORMS = ['orb', 'lance', 'nova', 'shield', 'channel', 'chain', 'trap', 'wave', 'orbit', 'beam', 'aura'];
// three sets: early (mastery 5, no milestones), and mastery 30 with every first option, then every second option
const SETS = [{ tag: 'm5', mastery: 5, pick: -1, lvl: 5 }, { tag: 'a30', mastery: 30, pick: 0, lvl: 12 }, { tag: 'b30', mastery: 30, pick: 1, lvl: 12 }, { tag: 'inf', mastery: 30, pick: 0, lvl: 12, inf: true }];
const scenarios = [];
for (const s of SETS) for (const el of ELS) for (const form of FORMS) {
  const id = `${s.tag}-${el}-${form}`;
  if (!filter || id.includes(filter)) scenarios.push({ id, el, form, mastery: s.mastery, pick: s.pick, lvl: s.lvl, inf: !!s.inf, ...(TRACE >= 0 ? { trace: TRACE } : {}) });
}
// Fights: one creature of every kind (bosses as bosses) attacks you for 10 seconds while you stand still. Damage you
// take, your statuses, the mastery facing it teaches, and where it moves are compared.
{
  const src = fs.readFileSync('godot/data/world_data.gd', 'utf8'), i = src.indexOf('const ENEMIES := {');
  const kinds = [...src.slice(i, src.indexOf('\n}', i)).matchAll(/^\t"(\w+)": \{"id"/gm)].map(m => m[1]);
  const bosses = new Set([...src.matchAll(/"boss":\{"type":"(\w+)"/g), ...src.matchAll(/"boss":"(\w+)"/g)].map(m => m[1]));
  for (const k of kinds) for (const tier of bosses.has(k) ? ['boss'] : ['normal', 'elite']) {
    const id = `foe-${k}-${tier}`;
    if (!filter || id.includes(filter)) scenarios.push({ id, foe: k, tier, el: 'fire', form: 'orb', mastery: 5, pick: -1, lvl: 5, ...(TRACE >= 0 ? { trace: TRACE } : {}) });
  }
}
fs.mkdirSync('test', { recursive: true });
fs.writeFileSync('test/parity-in.json', JSON.stringify(scenarios));
console.log(`${scenarios.length} scenarios`);

// 1. Godot
const g = spawnSync('node', ['tools/godot/test.mjs', 'parity'], { encoding: 'utf8' });
const gout = g.stdout + g.stderr;
// (Godot may crash as it shuts down, with everything played: that is no failure)
if (g.status !== 0 && !/ 0 failed/.test(gout)) { console.log(gout); process.exit(1); }
const G = JSON.parse(fs.readFileSync('test/parity-godot.json', 'utf8'));
// The browser calls the orb a ball: what goes to it and what comes back is renamed on the way (v0.101.1).
const swap = (v, from, to) => JSON.parse(JSON.stringify(v).replace(new RegExp(`"${from}(?=[":])`, 'g'), `"${to}`));

// 2. the browser, on the test build
execFileSync('node', ['tools/test/build-test.mjs'], { stdio: 'inherit' });
const { launch } = require('../pw.cjs');  // profiles kept in the repo, no downloads, closed on any exit
const DIR = path.resolve('test');
const b = await launch(); const errs = [];
const p = await b.newPage({ viewport: { width: 1366, height: 820 } }); p.on('pageerror', e => errs.push(e.message));
await p.route('http://arcanum.test/**', r => { const f = path.join(DIR, new URL(r.request().url()).pathname); r.fulfill({ body: fs.readFileSync(f), contentType: f.endsWith('.html') ? 'text/html' : f.endsWith('.webp') ? 'image/webp' : 'application/octet-stream' }); });
await p.goto('http://arcanum.test/test.html');
const [gx, gy] = G.arena;
const save = { v: 2, started: true, name: 'Tess', race: 'human', first: 'fire', xp: {}, picks: {}, off: [], lvl: 5, cxp: 0, nodes: [],
  slots: [{ el: 'fire', form: 'ball' }, { el: null, form: null }, { el: null, form: null }, { el: null, form: null }], zone: 'crag', px: gx, py: gy,
  quests: {}, found: {}, lessons: [], kills: 0, seen: [], rested: 0, lastSeen: Date.now(), seals: [], played: 600, pinned: [], zoneVer: 5, robe: 'blue' };
await p.evaluate(s => { localStorage.clear(); localStorage.setItem('arcanum-slot1', s); }, JSON.stringify(save));
await p.reload(); await p.waitForTimeout(300); await p.click('[data-continue]'); await p.waitForTimeout(1500);
const B = await p.evaluate(({ scenarios, G }) => {
  const t = window.__t, W = t.W, S = t.S;
  // its own open arena: each version has a map of its own now (the Galecrag was made again in v0.142)
  const z = t.ZONES.crag, clear = (x, y) => {
    for (let u = -260; u <= 260; u += 26) for (let v = -260; v <= 260; v += 26)
      if (Math.hypot(u, v) <= 260 && (t.SOL.badStep(x + u, y + v, 14) || t.SOL.blocksMagic(x + u, y + v, 8) || t.SOL.onIce(x + u, y + v))) return false;
    return true;
  };
  let ax = 0, ay = 0;
  for (let y = 300; y < z.h - 300 && !ax; y += 60) for (let x = 300; x < z.w - 300; x += 60) if (clear(x, y)) { ax = x; ay = y; break; }
  if (!ax) throw new Error('no open arena in the browser');
  W.mode = 'test';  // the page's own loop stops updating: frames are stepped here
  Math.random = () => .5;
  const FOES = [[90, 0, 'normal'], [130, 30, 'normal'], [170, -30, 'elite'], [120, -80, 'normal']];
  const out = [];
  // The aim comes from the mouse over the camera, and the camera eases after the player. Let it settle on the arena
  // first, with the mouse where every scenario puts it: otherwise the first scenario (m5-fire-orb) sometimes missed
  // in the full run (2 runs in 3), starting from whatever the page had before.
  W.E = []; W.keys = {}; W.P.x = ax; W.P.y = ay; W.mouse.l = false; W.mouse.r = false;
  for (let i = 0; i < 240; i++) {
    W.mouse.x = (ax + 150 - W.cam.x) * .8; W.mouse.y = (ay - W.cam.y) * .8;
    t.update(1 / 60);
  }
  scenarios.forEach((sc, n) => {
    const gr = G.results[n];
    S.lvl = sc.lvl; S.cxp = 0; S.nodes = []; S.seals = []; S.found = {};
    S.xp = { ...gr.xp }; S.picks = { ...gr.picks }; S.seen = Object.keys(gr.xp);
    S.slots = [JSON.parse(JSON.stringify(gr.slot)), { el: null, form: null }, { el: null, form: null }, { el: null, form: null }];
    W.E = []; W.PR = []; W.TR = []; W.WV = []; W.ZN = []; W.SU = []; W.FX = []; W.TX = []; W.delayed = []; W.TE = []; W.EO = [];
    W.cds = [0, 0, 0, 0]; W.chan = [0, 1, 2, 3].map(() => ({ t: 0, held: 0, on: false, ang: 0, reach: 0 }));
    for (const k in W.counters) W.counters[k] = 0;
    W.orbs = []; W.aura = { r: 0, el: 'fire' }; W.orbitHit.clear(); W.beamHits.clear();
    t.resetModules(); W.shield = { ...W.shield, t: 0 }; W.retort = false; W.sanct = 0; W.converge = 0; W.pulseT = 0; W.time = 100;
    const P = W.P; P.x = ax; P.y = ay; P.kx = 0; P.ky = 0; W.slide = { x: 0, y: 0 }; P.iframes = 0;
    for (const k in P.st) { P.st[k] = 0; P.mag[k] = 1; }
    P.maxMana = t.ST.maxMana(); P.mana = P.maxMana; P.max = t.ST.maxHp(); P.hp = P.max;
    S.rested = 0;
    const foe = !!sc.foe, frames = foe ? 600 : 180;
    for (const [dx, dy, tier] of foe ? [[200, 0, sc.tier]] : FOES) {
      if (foe) { W.E.push(t.makeEnemy(sc.foe, ax + dx, ay + dy, 3, tier)); continue; }
      const e = t.makeEnemy('pebble', ax + dx, ay + dy, 3, tier);
      e.hp = e.max = 9999; e.sp = 0;
      // stands still and never attacks (the Godot creatures are still test dummies)
      e.def = { ...e.def, attacks: e.def.attacks.map(a => ({ ...a, range: -100 })) };
      W.E.push(e);
    }
    const held = ['channel', 'orbit', 'beam', 'aura'].includes(sc.form), trace = [];
    const xp0 = { ...S.xp }; let hurt = 0;
    for (let i = 0; i < frames; i++) {
      W.keys = foe ? {} : { '1': held ? i < 120 : i === 0 };
      W.mouse.l = false; W.mouse.r = false;
      W.mouse.x = (ax + 150 - W.cam.x) * .8; W.mouse.y = (ay - W.cam.y) * .8;
      t.update(1 / 60);
      // what you took this frame, then back to full, so you never fall and regeneration never hides a hit
      if (foe) { hurt += P.max - P.hp; P.hp = P.max; }
      const te = W.E[sc.trace]; if (te) trace.push([Math.round((te.x - ax) * 100) / 100, Math.round((te.y - ay) * 100) / 100, Math.round((te.max - te.hp) * 100) / 100]);
    }
    W.keys = {};
    const r2 = v => Math.round(v * 100) / 100;
    const pst = {}; for (const k in P.st) if (P.st[k] > 0) pst[k] = r2(P.st[k]);
    const learned = {}; for (const k in S.xp) if (Math.abs(S.xp[k] - (xp0[k] || 0)) > .001) learned[k] = r2(S.xp[k] - (xp0[k] || 0));
    out.push({ id: sc.id, trace, you: foe ? { hurt: r2(hurt), st: pst, learned } : null, unlocked: t.ST.unlocked(sc.el) && t.ST.unlocked(sc.form), mana: r2(P.mana), foes: W.E.map(e => {
      const st = {}; for (const k in e.st) if (e.st[k] > 0) st[k] = r2(e.st[k]);
      return { cd: r2(e.cd), atk: e.atkIdx, aggro: e.aggro, dmg: r2(e.max - e.hp), x: r2(e.x - ax), y: r2(e.y - ay), st, stun: r2(e.stun), frozen: r2(e.frozen), soak: e.soak, burn: e.burnStacks, held: r2(e.held) };
    }) });
  });
  return out;
}, { scenarios: swap(scenarios, 'orb', 'ball'), G: swap(G, 'orb', 'ball') }).then(r => swap(r, 'ball', 'orb'));
await b.close();
fs.writeFileSync('test/parity-browser.json', JSON.stringify(B));

// 3. compare
const TOL = { dmg: .5, x: 1, y: 1, stun: .02, frozen: .02, held: .02, st: .02 };
// Creatures thrown out of the open arena meet walls, where the browser's pushOut slides them along (and lets fast
// ones pass through thin walls) and Godot's physics stops them: those scenarios are listed apart, as expected.
const CLEAR = 255;
let bad = 0, walls = 0;
const diffs = [], wallDiffs = [];
scenarios.forEach((sc, n) => {
  const a = B[n], g = G.results[n], d = [];
  if (a.unlocked !== g.unlocked) d.push(`unlocked ${a.unlocked} vs ${g.unlocked}`);
  if (Math.abs(a.mana - g.mana) > .5) d.push(`mana ${a.mana} vs ${g.mana}`);
  if (a.foes.length !== g.foes.length) d.push(`${a.foes.length} vs ${g.foes.length} creatures`);
  if (a.you) {
    if (Math.abs(a.you.hurt - g.you.hurt) > .5) d.push(`you took ${a.you.hurt} vs ${g.you.hurt}`);
    for (const k of new Set([...Object.keys(a.you.st), ...Object.keys(g.you.st)])) if (Math.abs((a.you.st[k] || 0) - (g.you.st[k] || 0)) > TOL.st) d.push(`your ${k} ${a.you.st[k] || 0} vs ${g.you.st[k] || 0}`);
    for (const k of new Set([...Object.keys(a.you.learned), ...Object.keys(g.you.learned)])) if (Math.abs((a.you.learned[k] || 0) - (g.you.learned[k] || 0)) > .05) d.push(`${k} learned ${a.you.learned[k] || 0} vs ${g.you.learned[k] || 0}`);
  }
  a.foes.forEach((fa, i) => {
    const fg = g.foes[i]; if (!fg) return;
    for (const k of ['dmg', 'x', 'y', 'stun', 'frozen', 'held']) if (Math.abs(fa[k] - fg[k]) > TOL[k]) d.push(`#${i} ${k} ${fa[k]} vs ${fg[k]}`);
    for (const k of ['soak', 'burn', 'atk', 'aggro']) if (fa[k] !== fg[k]) d.push(`#${i} ${k} ${fa[k]} vs ${fg[k]}`);
    for (const k of new Set([...Object.keys(fa.st), ...Object.keys(fg.st)])) if (Math.abs((fa.st[k] || 0) - (fg.st[k] || 0)) > TOL.st) d.push(`#${i} ${k} ${fa.st[k] || 0} vs ${fg.st[k] || 0}`);
  });
  const out = [...a.foes, ...g.foes].some(f => Math.hypot(f.x, f.y) > CLEAR);
  const line = `${sc.id}: ${d.slice(0, 6).join('; ')}${d.length > 6 ? ` (+${d.length - 6})` : ''}`;
  if (d.length && out) { walls++; wallDiffs.push(line); }
  else if (d.length) { bad++; diffs.push(line); }
});
console.log(diffs.join('\n'));
if (TRACE >= 0) scenarios.forEach((sc, n) => {
  const a = B[n].trace, g = G.results[n].trace, i = a.findIndex((v, k) => !g[k] || v.some((x, j) => Math.abs(x - g[k][j]) > .05));
  if (i >= 0) console.log(`${sc.id} #${TRACE} parts at frame ${i}:`, JSON.stringify(a.slice(Math.max(0, i - 2), i + 3)), 'vs', JSON.stringify(g.slice(Math.max(0, i - 2), i + 3)));
});
if (wallDiffs.length) console.log(`\nCreatures thrown against walls outside the arena (expected to differ):\n${wallDiffs.join('\n')}`);
console.log(`\n${scenarios.length - bad - walls} of ${scenarios.length} scenarios match (browser vs Godot); ${walls} differ only after creatures hit walls; ${bad} differ.`);
if (errs.length) console.log('page errors:', errs.slice(0, 5));
process.exit(bad || errs.length ? 1 : 0);

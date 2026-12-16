import type { El, Form, Mods, Proj, Enemy, Ent, WaveE } from './types';
import { BALL_SIG, LANCE_SIG, type ZoneKind, ELEMENTS, FORM_BASE, HELD, TRAVEL, color } from './data/magic';
import { S, M, merged, modsFor, unlocked, gain, charStat, landmark, slotInfusion } from './state';
import { W, ring, line, after, enemiesNear, nearestEnemy, onSegment, shieldCovers } from './world';
import { ZONES } from './data/world';
import { hitEnemy, hitPlayer, dodged, blocked, applyStatus, stunE, freezeE, rootE, shove, control } from './combat';
import { blocksMagic } from './solids';

export const ZERO: Mods = { dmg: 0, area: 0, cdr: 0, range: 0, speed: 0, crit: 0, mana: 0, statusDur: 0, statusStr: 0, vsStatus: 0, combo: 0 };
let ballCount = 0, webId = 1;

/** Is element milestone n of x active for a spell of element el, either as its own element or carried by its infusion? */
export const carried = (el: El, mods: Mods, x: El, n: string): boolean => (el === x && M(x, n)) || (mods.inf === x && !!mods.carry?.includes(n) && M(x, n));

export function spellName(el: El, form: Form): string { return `${ELEMENTS[el].name} ${form[0].toUpperCase() + form.slice(1)}`; }

/** Cooldown in seconds for a slot's spell, after cooldown recovery. */
export function cooldownOf(el: El, form: Form): number {
  const m = modsFor(el, form);
  let cd = FORM_BASE[form].cd / (1 + m.cdr);
  if (form === 'ball' && M('ball', 'Rapid')) cd *= .75;
  if (form === 'shield' && M('shield', 'Quick')) cd *= .7;
  return cd;
}

/** Cast the spell in slot i toward (tx, ty) in world space. */
export function castSlot(i: number, tx: number, ty: number): void {
  const slot = S.slots[i], P = W.P;
  // No casting while your shield is up.
  if (!slot || !slot.el || !slot.form || W.cds[i] > 0 || P.stun > 0 || P.frozen > 0 || W.shield.t > 0) return;
  const el = slot.el, form = slot.form;
  if (!unlocked(el) || !unlocked(form) || HELD.includes(form)) return;
  W.gemEl = el;
  const mods = modsFor(el, form);
  const infusion = slotInfusion(i);
  if (infusion) { mods.inf = infusion.inf; mods.carry = infusion.carry; }
  // A cast-level milestone runs if it is the spell's own element, or one its infusion carries.
  const em = (x: El, n: string): boolean => (el === x && M(x, n)) || (mods.inf === x && !!mods.carry?.includes(n) && M(x, n));
  if (charStat('overflow') > 0 && P.mana >= P.maxMana * .9) mods.dmg += charStat('overflow');
  const surge = em('lightning', 'Surge') && (W.counters.lightningCasts + 1) % 5 === 0;
  const free = surge || (charStat('tempo') > 0 && (W.counters.tempoCasts + 1) % 4 === 0);
  const cost = FORM_BASE[form].mana * Math.max(.2, 1 + mods.mana) * (em('plant', 'Photosynthesis') ? .7 : 1);
  if (!free && P.mana < cost) return;
  W.counters.tempoCasts++;
  if (el === 'lightning' || mods.inf === 'lightning') W.counters.lightningCasts++;
  if (!free) P.mana -= cost;
  W.cds[i] = free ? 0 : cooldownOf(el, form);
  // Casting teaches, but not in the safe village (no free practice there; troubles still teach as usual).
  if (!ZONES[S.zone].safe) { gain(el, 1); gain(form, 1); }
  if (landmark('converge') && ++W.counters.convergeCasts % 6 === 0) W.converge = .6;

  if ((el === 'sand' || mods.inf === 'sand') && ++W.counters.sandCasts % 8 === 0) {
    if (em('sand', 'Dust devil')) W.SU.push({ kind: 'tornado', x: tx, y: ty, t: 4, el: 'sand', dmg: FORM_BASE[form].dmg * .35 * (1 + mods.dmg), cd: 0 });
    if (em('sand', 'Dune')) { const a = Math.atan2(ty - P.y, tx - P.x); W.WV.push({ team: 'player', x: P.x, y: P.y, dx: Math.cos(a), dy: Math.sin(a), dist: 0, max: 360, w: 70, el: 'sand', dmg: FORM_BASE.wave.dmg, hit: [], mods, grow: false, push: true, crash: false, near: 9e9 }); }
  }
  if (el === 'wind' || mods.inf === 'wind') {
    if (em('wind', 'Gale')) mods.speed += .25;
    if (em('wind', 'Tailwind')) P.speedBuff = 2;
    if (em('wind', 'Draft')) W.cds.forEach((c, j) => { if (j !== i) W.cds[j] = Math.max(0, c - .2); });
    const tenth = ++W.counters.windCasts % 10 === 0;
    if (tenth && em('wind', 'Cyclone')) W.SU.push({ kind: 'tornado', x: tx, y: ty, t: 4, el: 'wind', dmg: FORM_BASE[form].dmg * .35 * (1 + mods.dmg), cd: 0 });
    if (tenth && em('wind', 'Tempest')) {
      ring(P.x, P.y, 170, ELEMENTS.wind.c, .5);
      for (const e of enemiesNear(P.x, P.y, 170)) { hitEnemy(e, FORM_BASE[form].dmg * 2, 'wind', mods, { noProc: true }); const dx = e.x - P.x, dy = e.y - P.y, d = Math.hypot(dx, dy) || 1; shove(e, dx / d * 420, dy / d * 420); }
    }
  }
  if (W.retort && form !== 'shield') { mods.dmg += .3; W.retort = false; }
  const base = FORM_BASE[form].dmg;
  CAST[form]!(el, base, mods, tx, ty);
}

// ---------- zones left on the ground by element signatures ----------
const ZONE_SIZE: Record<ZoneKind, [number, number]> = { whirl: [95, 1.4], cloud: [85, 3], ice: [75, 4], seed: [75, 1.8], steam: [80, 3.5], dust: [58, 1.3], puff: [50, 1.5], flame: [0, 2], vines: [0, 3], steamwall: [0, 2] };
function spawnZone(p: Proj, x: number, y: number): void {
  const [r, life] = ZONE_SIZE[p.zone!], mods = p.mods || ZERO;
  W.ZN.push({ kind: p.zone!, x, y, r: r * (1 + mods.area) * (p.big ? 1.5 : 1), t: 0, life, cd: 0, el: p.el, dmg: p.dmg, mods });
}
function updateZones(dt: number): void {
  for (const z of W.ZN) {
    z.t += dt; z.cd -= dt;
    const inside = z.x2 === undefined ? enemiesNear(z.x, z.y, z.r) : [], tick = z.cd <= 0;
    if (tick) z.cd = z.kind === 'ice' ? .25 : z.kind === 'flame' ? .4 : .5;
    if (z.kind === 'whirl') {
      // drags everything toward the middle, and soaks it
      for (const e of inside) { if (e.trouble) continue; const d = Math.hypot(z.x - e.x, z.y - e.y) || 1, k = 520 * dt * 6; shove(e, (z.x - e.x) / d * k, (z.y - e.y) / d * k, dt); }
      if (tick) for (const e of inside) hitEnemy(e, z.dmg * .1, z.el, z.mods, { noProc: true });
    } else if (z.kind === 'cloud') {
      for (const e of inside) e.held = Math.max(e.held, .35 * control(e, 'root', dt));
      if (tick) for (const e of inside) hitEnemy(e, z.dmg * .06, z.el, z.mods, { noProc: true });
    } else if (z.kind === 'ice') {
      if (tick) for (const e of inside) {
        e.iceT += .25;
        if (e.iceT >= 1.5) { e.iceT = 0; freezeE(e, 1); ring(e.x, e.y, e.r + 8, '#dff4ff', .3); }
        if (e.iceT % .5 < .01) hitEnemy(e, z.dmg * .05, z.el, z.mods, { noProc: true });
      }
    } else if (z.kind === 'seed') {
      // a moment later, roots burst out and hold everything around
      if (!z.sprout && z.t >= .7) { z.sprout = true; ring(z.x, z.y, z.r, ELEMENTS.plant.c, .4); for (const e of inside) { hitEnemy(e, z.dmg * .3, z.el, z.mods, { noProc: true }); rootE(e, 1.8); } }
    } else if (z.kind === 'steam') {
      if (tick) for (const e of inside) hitEnemy(e, z.dmg * .22, z.el, z.mods, { noProc: true });
    } else if (z.kind === 'flame' || z.kind === 'steamwall' || z.kind === 'vines') {
      // a strip along a lance's line: who stands on it?
      const on = W.E.filter(e => e.hp > 0 && onSegment(e.x, e.y, z.x, z.y, z.x2!, z.y2!, z.w! + e.r) >= 0);
      if (z.kind === 'vines') { for (const e of on) if (!z.got!.includes(e)) { z.got!.push(e); if (!e.trouble) rootE(e, 1); hitEnemy(e, z.dmg * .15, z.el, z.mods, { noProc: true, noStatus: true }); } }
      else if (tick) for (const e of on) hitEnemy(e, z.dmg * .15, z.el, z.mods, { noProc: true });
    } else if (z.kind === 'dust') {
      // a light puff: the sand status slows them a little while they stand in it
      if (tick) for (const e of inside) hitEnemy(e, z.dmg * .04, z.el, z.mods, { noProc: true });
    } else if (z.kind === 'puff') {
      if (tick) for (const e of inside) hitEnemy(e, z.dmg * .12, z.el, z.mods, { noProc: true });
    }
  }
  W.ZN = W.ZN.filter(z => z.t < z.life);
}

type Caster = (el: El, base: number, mods: Mods, tx: number, ty: number) => void;
const CAST: Partial<Record<Form, Caster>> = {
  shield(el, base, mods, tx, ty) {
    // A short shield in front of you: blocks enemy magic from the front, then drops by itself.
    const P = W.P, dur = .6 * (M('shield', 'Lasting') ? 1.5 : 1);
    W.shield = { t: dur, total: dur, age: 0, ang: Math.atan2(ty - P.y, tx - P.x), half: .95 * (M('shield', 'Wide') ? 1.4 : 1) * (1 + mods.area),
      R: 44, el, mods, dmg: base * (1 + mods.dmg), touched: new Set() };
    W.chan.forEach((_, j) => release(j));
  },
  ball(el, base, mods, tx, ty) {
    const P = W.P, a0 = Math.atan2(ty - P.y, tx - P.x), sig = BALL_SIG[el];
    const speed = 430 * sig.speed * (1 + mods.speed) * (M('ball', 'Swift') ? 1.3 : 1);
    let n = 1, each = 1;
    if (merged('ball', 21)) n = 6; else if (M('ball', 'Barrage')) { n = 5; each = .8; } else if (M('ball', 'Volley')) n = 3;
    const bounce = M('ball', 'Bounce') || M('ball', 'Ricochet') ? (M('ball', 'Bounce') ? 3 : 1) : 0;
    const fall = M('ball', 'Bounce') && !merged('ball', 14) ? .75 : 1;
    ballCount++;
    const meteorEvery = merged('ball', 30) ? 4 : 6, meteor = M('ball', 'Meteor') && ballCount % meteorEvery === 0;
    for (let k = 0; k < n; k++) {
      const a = a0 + (k - (n - 1) / 2) * .14;
      W.PR.push({
        team: 'player', x: P.x, y: P.y, vx: Math.cos(a) * speed, vy: Math.sin(a) * speed, life: 520 * (1 + mods.range) / speed,
        el, form: 'ball', dmg: base * sig.dmg * each * (meteor ? 3 : 1), r: (meteor ? 2 : 1) * sig.r * (1 + mods.area), mods,
        pierce: (sig.pierce || 0) + (M('ball', 'Pierce') ? 1 : 0) + (carried(el, mods, 'wind', 'Razor') ? 1 : 0) + (carried(el, mods, 'steel', 'Piercing') ? 1 : 0),
        spct: sig.splashPct, knock: sig.knock, stun: sig.stun, chain: sig.chain, zone: sig.zone, big: meteor, cone: sig.cone, chill: sig.chill,
        hit: [], child: false, bounce, fall, homing: carried(el, mods, 'steel', 'Magnetic'), near: 9e9,
        scatter: M('ball', 'Scatter') ? .22 : -1, splitImpact: M('ball', 'Split'), sr: (meteor ? 2 : 1) * sig.splash * (1 + mods.area),
      });
    }
  },
  lance(el, base, mods, tx, ty) {
    const P = W.P, a0 = Math.atan2(ty - P.y, tx - P.x), sd = LANCE_SIG[el].dmg;
    const len = 260 * (1 + mods.range) * (M('lance', 'Reach') ? 1.3 : 1), hw = 14 * (1 + mods.area);
    // The lance grows from your gem toward your aim, hitting each enemy as its tip reaches them. Spell speed grows it faster.
    const speed = TRAVEL.lance * (1 + mods.speed);
    const fire = (a: number, off: number, k: number, L = len) => {
      const ca = Math.cos(a), sa = Math.sin(a), ox = -sa * off, oy = ca * off;
      const x = P.x + ox, y = P.y + oy, x2 = x + ca * L, y2 = y + sa * L;
      const lineHits = () => W.E.filter(e => e.hp > 0 && onSegment(e.x, e.y, x, y, x2, y2, hw + e.r) >= 0)
        .sort((p, q) => Math.hypot(p.x - x, p.y - y) - Math.hypot(q.x - x, q.y - y));
      // the enemies on the stretch of the line between d0 and d1 from its start, nearest first
      const segHits = (d0: number, d1: number) => W.E.filter(e => { if (e.hp <= 0) return false; const s = onSegment(e.x, e.y, x, y, x2, y2, hw + e.r); return s >= 0 && s >= d0 && (s < d1 || d1 >= L); })
        .sort((p, q) => Math.hypot(p.x - x, p.y - y) - Math.hypot(q.x - x, q.y - y));
      const got = new Set<Enemy>(); let j = 0;
      const strike = (e: Enemy) => {
        // steel: each blade further along the line hits harder than the one before
        const m = (j === 0 && M('lance', 'Thrust') ? 1.25 : 1) * (M('lance', 'Skewer') ? 1 + .15 * j : 1) * (el === 'steel' ? 1 + .2 * j : 1);
        hitEnemy(e, base * k * sd * m, el, mods, { form: 'lance' });
        if (j === 0 && M('lance', 'Impale')) stunE(e, .6);
        if (!e.trouble) {
          if (el === 'water') { const tip = Math.max(0, L - Math.hypot(e.x - x, e.y - y)), f = Math.min(520, tip * 3.2); shove(e, ca * f, sa * f); }
          else if (el === 'wind') { const d = Math.max(0, Math.hypot(e.x - P.x, e.y - P.y) - 70), f = Math.min(620, d * 3.2); shove(e, -ca * f, -sa * f); }
          else if (el === 'frost' && j === 0) { freezeE(e, .6); ring(e.x, e.y, e.r + 8, '#dff4ff', .3); }
          else if (el === 'sand' && e.st.sand > 0) e.mag.sand = Math.max(e.mag.sand, 2);
          else if (el === 'earth') stunE(e, .5);
        }
        j++;
      };
      // once the lance has reached its full length
      const finish = () => {
        if (el === 'lightning') {
          // forks at the tip, to up to two more enemies nearby
          const done: Ent[] = [...got];
          for (let f = 0; f < 2; f++) { const n = nearestEnemy(x2, y2, 170, done); if (!n) break; line(x2, y2, n.x, n.y, ELEMENTS.lightning.c, 3, .25); hitEnemy(n, base * k * sd * .6, el, mods, { noProc: true, form: 'lance' }); done.push(n); }
        }
        // lines left on the ground
        const lz = el === 'fire' ? 'flame' : el === 'plant' ? 'vines' : el === 'steam' ? 'steamwall' : null;
        if (lz) W.ZN.push({ kind: lz, x, y, x2, y2, w: hw + 6, r: L, t: 0, life: lz === 'vines' ? 3 : 2, cd: .2, el, dmg: base * k * sd, mods, got: [] });
        if (M('lance', 'Recall')) after(.15, () => {
          line(x2, y2, x, y, ELEMENTS[el].c, hw * .8, .25);
          // echoes keep the element's lance damage and steel's harder blades further along the line
          lineHits().forEach((e, jj) => hitEnemy(e, base * k * sd * .7 * (el === 'steel' ? 1 + .2 * jj : 1), el, mods, { form: 'lance', noProc: true }));
        });
        if (M('lance', 'Linger')) after(1, () => {
          line(x, y, x2, y2, ELEMENTS[el].c, hw * .7, .25);
          lineHits().forEach((e, jj) => hitEnemy(e, base * k * sd * .5 * (el === 'steel' ? 1 + .2 * jj : 1), el, mods, { form: 'lance', noProc: true }));
        });
      };
      if (el === 'steel') { ring(P.x, P.y, 34, '#e8e4ff', .35); ring(P.x, P.y, 24, ELEMENTS.steel.c, .35); }
      let d = 0;
      const step = () => {
        const d1 = Math.min(L, d + speed * STEP), d0 = d;
        const sx = x + ca * d0, sy = y + sa * d0, ex = x + ca * d1, ey = y + sa * d1;
        if (el === 'earth') {
          // cracks run along the ground, and the spikes burst up behind them a moment later, one after another
          line(sx, sy, ex, ey, '#7a5a3a', 4, .35);
          after(.3, () => { line(sx, sy, ex, ey, ELEMENTS.earth.c, hw * 1.3, .35); for (const e of segHits(d0, d1)) if (!got.has(e)) { got.add(e); strike(e); } });
        } else {
          line(sx, sy, ex, ey, ELEMENTS[el].c, hw, .3);
          for (const e of segHits(d0, d1)) if (!got.has(e)) { got.add(e); strike(e); }
        }
        d = d1;
        if (d < L) after(STEP, step); else after(el === 'earth' ? .31 : 0, finish);
      };
      step();
    };
    const angles = M('lance', 'Sweep') ? [-.32, 0, .32] : [0];
    // Parallel lances: Twin (two at 75%), Triple (three at 55%), both (three at 75%).
    const offs = M('lance', 'Triple') ? [-18, 0, 18] : M('lance', 'Twin') ? [-13, 13] : [0];
    const k = (M('lance', 'Sweep') ? .6 : 1) * (merged('lance', 14) ? .75 : M('lance', 'Triple') ? .55 : M('lance', 'Twin') ? .75 : 1);
    angles.forEach((da, j) => after(j * .07, () => { for (const o of offs) fire(a0 + da, o, k); }));
    if (M('lance', 'Seeker')) {
      const near = W.E.filter(e => e.hp > 0).sort((p, q) => Math.hypot(p.x - tx, p.y - ty) - Math.hypot(q.x - tx, q.y - ty)).slice(1, 3);
      near.forEach((e, j) => after(.1 + j * .08, () => fire(Math.atan2(e.y - P.y, e.x - P.x), 0, .6, Math.hypot(e.x - P.x, e.y - P.y) + 30)));
    }
  },
  nova(el, base, mods) {
    const supernova = M('nova', 'Supernova') && ++W.counters.novas % 4 === 0;
    nova(el, base, mods, supernova ? 2 : 1, supernova ? 2 : 1);
    if (M('nova', 'Echo')) after(.5, () => nova(el, base, mods, .5));
  },
  chain(el, base, mods, tx, ty) {
    const P = W.P;
    let cur: Enemy | null = nearestEnemy(tx, ty, 160) || nearestEnemy(P.x, P.y, 320);
    if (!cur) return;
    const jumps = 3 + (M('chain', 'Arc') ? 1 : 0) + (M('chain', 'Storm chain') ? 2 : 0), reach = 160 * (1 + mods.range) * (M('chain', 'Long arc') ? 1.4 : 1), step = M('chain', 'Overcharge') ? 1.15 : .85;
    const done: Ent[] = [], first = cur, id = webId++;
    const strike = (from: { x: number; y: number }, e: Enemy, k: number) => {
      line(from.x, from.y, e.x, e.y, ELEMENTS[el].c, 3); hitEnemy(e, base * k, el, mods, { form: 'chain' }); done.push(e);
      if (M('chain', 'Web')) { e.web = 3; e.webId = id; }
      if (M('chain', 'Static web')) stunE(e, .3);
      if (M('chain', 'Leech')) P.mana = Math.min(P.maxMana, P.mana + 1);
    };
    strike(P, cur, 1);
    if (M('chain', 'Double strike')) after(.12, () => { if (first.hp > 0) { line(P.x, P.y, first.x, first.y, ELEMENTS[el].c, 3); hitEnemy(first, base, el, mods, { form: 'chain', noProc: true }); } });
    // each jump takes a moment, shorter with spell speed
    const delay = TRAVEL.chainJump / (1 + mods.speed);
    let k = 1, prev: Enemy = cur, j = 1;
    const back = () => { if (M('chain', 'Return') && prev !== first && first.hp > 0) { line(prev.x, prev.y, first.x, first.y, ELEMENTS[el].c, 3); hitEnemy(first, base * k, el, mods, { form: 'chain', noProc: true }); } };
    const jump = () => {
      if (j >= jumps) return back();
      const next = nearestEnemy(prev.x, prev.y, reach, done);
      if (!next) return back();
      k *= step; strike(prev, next, k);
      if (j === 1 && M('chain', 'Fork')) { const f = nearestEnemy(prev.x, prev.y, reach, done); if (f) strike(prev, f, k); }
      prev = next; j++;
      after(delay, jump);
    };
    after(delay, jump);
  },
  trap(el, base, mods, tx, ty) {
    const P = W.P, dx = tx - P.x, dy = ty - P.y, d = Math.hypot(dx, dy) || 1, maxD = 380 * (1 + mods.range);
    const x = P.x + dx / d * Math.min(d, maxD), y = P.y + dy / d * Math.min(d, maxD);
    const trap = M('trap', 'Lie in wait') || M('trap', 'Minefield');
    const place = (px: number, py: number) => W.TR.push({
      team: 'player', x: px, y: py, t: trap ? 0 : TRAVEL.trapArm * (M('trap', 'Quick') ? .6 : 1) / (1 + mods.speed), trap,
      life: M('trap', 'Minefield') ? 60 : trap ? 8 : 0, el, dmg: base * k, r: 70 * (1 + mods.area) * (M('trap', 'Wide trap') ? 1.3 : 1),
      mods: M('trap', 'Imprinted') ? { ...mods, statusDur: mods.statusDur + 1 } : mods,
    });
    // Pair: two traps. Triad: three at 60%. Both: three at full damage.
    const n = M('trap', 'Triad') ? 3 : M('trap', 'Pair') ? 2 : 1, k = M('trap', 'Triad') && !merged('trap', 14) ? .6 : 1;
    if (n === 1) place(x, y);
    else for (let j = 0; j < n; j++) { const a = j * Math.PI * 2 / n; place(x + Math.cos(a) * 60, y + Math.sin(a) * 60); }
    if (M('trap', 'Trap storm') && ++W.counters.traps % 4 === 0) for (const e of W.E.filter(e => e.hp > 0).sort((p, q) => Math.hypot(p.x - P.x, p.y - P.y) - Math.hypot(q.x - P.x, q.y - P.y)).slice(0, 3)) place(e.x, e.y);
    if (M('trap', 'Minefield')) { const mine = W.TR.filter(r => r.team === 'player' && r.trap); while (mine.length > 5) W.TR.splice(W.TR.indexOf(mine.shift()!), 1); }
  },
  wave(el, base, mods, tx, ty) {
    const P = W.P, a = Math.atan2(ty - P.y, tx - P.x);
    const fan = M('wave', 'Fan'), k = fan && !merged('wave', 14) ? .6 : 1;
    const wm = { ...mods, speed: mods.speed + (M('wave', 'Swift wave') ? .4 : 0), statusDur: mods.statusDur + (M('wave', 'Erode') ? 1 : 0) };
    const send = () => { for (const da of fan ? [-.5, 0, .5] : [0]) W.WV.push({
      team: 'player', x: P.x, y: P.y, dx: Math.cos(a + da), dy: Math.sin(a + da), dist: 0, max: 300 * (1 + mods.range),
      w: 45 * (1 + mods.area) * (M('wave', 'Broad') ? 1.3 : 1), el, dmg: base * k, hit: [], mods: wm,
      grow: M('wave', 'Tsunami'), push: M('wave', 'Momentum'), crash: M('wave', 'Crash'), near: 9e9,
    }); };
    send();
    if (M('wave', 'Double')) after(.3, send);
  },
};

// ---------- held spells: Channel, Orbit, Beam, Aura ----------
/** Called every frame while the button of slot i is held. */
export function holdSlot(i: number, dt: number, tx: number, ty: number): void {
  const slot = S.slots[i], P = W.P, ch = W.chan[i];
  if (!slot?.el || !slot.form || !HELD.includes(slot.form) || P.stun > 0 || P.frozen > 0) { ch.on = false; return; }
  const el = slot.el, form = slot.form;
  if (!unlocked(el) || !unlocked(form)) { ch.on = false; return; }
  W.gemEl = el;
  const mods = modsFor(el, form);
  const infusion = slotInfusion(i);
  if (infusion) { mods.inf = infusion.inf; mods.carry = infusion.carry; }
  const drain = FORM_BASE[form].mana * Math.max(.2, 1 + mods.mana) * (M('channel', 'Efficient') ? .7 : 1) * dt;
  if (P.mana < drain) { release(i); return; }
  P.mana -= drain;
  if (!ch.on) { ch.on = true; ch.held = 0; ch.t = 0; ch.reach = 0; }
  ch.held += dt; ch.t -= dt;
  if (!ZONES[S.zone].safe) { gain(el, .8 * dt); gain(form, .8 * dt); }
  const base = FORM_BASE[form].dmg, c = ELEMENTS[el].c, a = Math.atan2(ty - P.y, tx - P.x), ca = Math.cos(a), sa = Math.sin(a);
  if (form === 'channel') {
    // the stream reaches out from your gem first, faster with spell speed; it only hits what it has reached
    const full = 220 * (1 + mods.range) * (M('channel', 'Steady') ? 1.2 : 1);
    const range = ch.reach = Math.min(full, ch.reach + TRAVEL.channel * (1 + mods.speed) * dt);
    const hits = W.E.filter(e => e.hp > 0 && onSegment(e.x, e.y, P.x, P.y, P.x + ca * range, P.y + sa * range, 14 + e.r) >= 0)
      .sort((p, q) => Math.hypot(p.x - P.x, p.y - P.y) - Math.hypot(q.x - P.x, q.y - P.y));
    const t = hits[0], ex = M('channel', 'Penetrate') && hits[1] ? hits[1].x : t ? t.x : P.x + ca * range, ey = M('channel', 'Penetrate') && hits[1] ? hits[1].y : t ? t.y : P.y + sa * range;
    line(P.x, P.y, ex, ey, c, 4 + Math.random() * 3, .06);
    if (t && ch.t <= 0) {
      ch.t = .15 / (1 + mods.cdr);
      const k = (1 + (M('channel', 'Intensify') ? Math.min(.5, ch.held * .1) : 0)) * (M('channel', 'Focus point') ? 1.2 : 1);
      hitEnemy(t, base * k, el, mods, { form: 'channel', noProc: Math.random() > .3 });
      if (M('channel', 'Penetrate') && hits[1]) hitEnemy(hits[1], base * k * .7, el, mods, { form: 'channel', noProc: true });
      if (M('channel', 'Siphon')) P.mana = Math.min(P.maxMana, P.mana + P.maxMana * .02);
      if (M('channel', 'Split stream')) { const o = nearestEnemy(t.x, t.y, 100, [t]); if (o) { line(t.x, t.y, o.x, o.y, c, 3, .08); hitEnemy(o, base * k * .5, el, mods, { form: 'channel', noProc: true }); } }
      if (M('channel', 'Torrent') && Math.floor(ch.held / 3) > Math.floor((ch.held - .15) / 3)) { ring(t.x, t.y, 40, c, .3); hitEnemy(t, base * 3, el, mods, { form: 'channel' }); }
    }
  } else if (form === 'beam') {
    // the ray reaches out from your gem first, faster with spell speed; Prism splits it once it is at full length
    const fullLen = 380 * (1 + mods.range) * (M('beam', 'Long beam') ? 1.3 : 1), len = ch.reach = Math.min(fullLen, ch.reach + TRAVEL.beam * (1 + mods.speed) * dt), hw = 10 * (1 + mods.area) * (M('beam', 'Sunbeam') ? 3 : 1) * (M('beam', 'Wide beam') ? 1.5 : 1);
    if (M('beam', 'Ignite')) mods.statusDur += 1;
    if (M('beam', 'Lens')) mods.crit += .25;
    // Twin rays: two parallel rays (60%, or full when merged with Prism); Prism splits each ray at its end.
    const offs = M('beam', 'Twin rays') ? [-14, 14] : [0], rayK = M('beam', 'Twin rays') && !merged('beam', 14) ? .6 : 1;
    const ends: [number, number, number, number, number][] = [];
    for (const o of offs) {
      const sx = P.x - sa * o, sy = P.y + ca * o, x2 = sx + ca * len, y2 = sy + sa * len;
      line(sx, sy, x2, y2, c, hw * 1.6, .06); ends.push([sx, sy, x2, y2, rayK]);
      if (M('beam', 'Prism') && len >= fullLen) for (const da of [-.45, .45]) { const ex = x2 + Math.cos(a + da) * 160, ey = y2 + Math.sin(a + da) * 160; line(x2, y2, ex, ey, c, hw, .06); ends.push([x2, y2, ex, ey, rayK * .5]); }
    }
    if (M('beam', 'Overheat') && Math.floor(ch.held / 2) > Math.floor((ch.held - dt) / 2)) {
      for (const [x, y, xx, yy] of ends) { line(x, y, xx, yy, '#ffffff', hw * 3, .3); for (const e of W.E) if (e.hp > 0 && onSegment(e.x, e.y, x, y, xx, yy, hw * 2 + e.r) >= 0) hitEnemy(e, base * 2, el, mods, { form: 'beam', noProc: true }); }
    }
    if (ch.t <= 0) {
      ch.t = .2 / (1 + mods.cdr);
      const hit = new Set<Ent>();
      ends.forEach(([x, y, xx, yy, rk]) => {
        for (const e of W.E) if (e.hp > 0 && !hit.has(e) && onSegment(e.x, e.y, x, y, xx, yy, hw + e.r) >= 0) {
          hit.add(e);
          const n = (W.beamHits.get(e) || 0) + 1; W.beamHits.set(e, n);
          const burn = M('beam', 'Burn-in') ? Math.min(2, 1 + n * .08) : 1;
          hitEnemy(e, base * (M('beam', 'Focus') ? 1.2 : 1) * burn * rk, el, mods, { form: 'beam', noProc: Math.random() > .3 });
        }
      });
      for (const e of [...W.beamHits.keys()]) if (!hit.has(e)) W.beamHits.delete(e);
    }
  } else if (form === 'orbit') {
    const n = 3 + (M('orbit', 'Satellite') ? 1 : 0), R = 62 * (M('orbit', 'Wide orbit') ? 1.3 : 1), big = M('orbit', 'Planetary') ? 2 : 1;
    ch.ang += dt * 3 * (M('orbit', 'Swift orbit') ? 1.4 : 1) * (1 + mods.speed);
    W.orbs = [];
    const rings: [number, number][] = [[R, 1]];
    if (M('orbit', 'Twin rings')) rings.push([R * .55, -1]);
    if (M('orbit', 'Gravity')) for (const e of enemiesNear(P.x, P.y, R + 80)) shove(e, (P.x - e.x) * 20 * dt, (P.y - e.y) * 20 * dt, dt);
    for (const [RR, dir] of rings) for (let k = 0; k < n; k++) {
      const oa = dir * ch.ang + k * Math.PI * 2 / n, ox = P.x + Math.cos(oa) * RR, oy = P.y + Math.sin(oa) * RR, r = 8 * big * (1 + mods.area * .5);
      if (M('orbit', 'Shield')) for (const q of W.PR) if (q.team === 'enemy' && Math.hypot(q.x - ox, q.y - oy) < r + q.r + 4) { q.life = 0; q.hit.push(P); ring(q.x, q.y, 14, c, .2); }
      W.orbs.push({ x: ox, y: oy, r, el });
      for (const e of W.E) {
        if (e.hp <= 0 || Math.hypot(e.x - ox, e.y - oy) > e.r + r) continue;
        const last = W.orbitHit.get(e) || -9;
        if (W.time - last < .4) continue;
        W.orbitHit.set(e, W.time);
        hitEnemy(e, base * big * (M('orbit', 'Heavy orbit') ? 1.3 : 1), el, mods, { form: 'orbit' });
      }
    }
  } else {
    const R = 100 * (1 + mods.area) * (M('aura', 'Wider aura') ? 1.25 : 1);
    W.aura = { r: R, el };
    if (ch.t <= 0) {
      ch.t = .5 * (M('aura', 'Fast pulse') ? .7 : 1) / (1 + mods.cdr);
      // Repel pushes out, Gravity well pulls in; with both, pulses alternate.
      const pulseN = ++W.counters.pulses, out = M('aura', 'Repel') && (!M('aura', 'Gravity well') || pulseN % 2 === 0), pull = M('aura', 'Gravity well') && !out;
      // each pulse spreads out from you, faster with spell speed
      spread(P.x, P.y, R, TRAVEL.aura * (1 + mods.speed), c, .3, e => {
        hitEnemy(e, base * (M('aura', 'Potent') ? 1.25 : 1), el, mods, { form: 'aura', noProc: Math.random() > .3 });
        const d = Math.hypot(e.x - W.P.x, e.y - W.P.y) || 1;
        if (out) shove(e, (e.x - W.P.x) / d * 180, (e.y - W.P.y) / d * 180);
        if (pull) shove(e, -(e.x - W.P.x) / d * 160, -(e.y - W.P.y) / d * 160);
        if (M('aura', 'Mana well')) W.P.mana = Math.min(W.P.maxMana, W.P.mana + 1);
      });
      if (M('aura', 'Sanctum')) P.hp = Math.min(P.max, P.hp + P.max * .01);
    }
  }
}
/** Letting go of a held spell. Orbit with Fling hurls its balls outward. */
export function release(i: number): void {
  const ch = W.chan[i], slot = S.slots[i];
  if (!ch.on) return;
  ch.on = false;
  if (slot?.form === 'orbit') {
    if (slot.el && M('orbit', 'Fling')) for (const o of W.orbs) {
      const a = Math.atan2(o.y - W.P.y, o.x - W.P.x);
      W.PR.push({ team: 'player', x: o.x, y: o.y, vx: Math.cos(a) * 480, vy: Math.sin(a) * 480, life: .8, el: o.el, form: 'orbit', dmg: FORM_BASE.orbit.dmg * 2, r: o.r, mods: modsFor(slot.el, 'orbit'),
        pierce: 1, hit: [], child: true, bounce: 0, homing: false, near: 9e9, fall: 1, scatter: -1, splitImpact: false, sr: 20 });
    }
    W.orbs = [];
  }
  if (slot?.form === 'orbit' && M('orbit', 'Collapse')) { ring(W.P.x, W.P.y, 220, '#b9a8ff', .3); for (const e of enemiesNear(W.P.x, W.P.y, 220)) shove(e, (W.P.x - e.x) * 4, (W.P.y - e.y) * 4); }
  if (slot?.form === 'aura' && slot.el && M('aura', 'Release') && W.aura.r > 0) {
    const R = W.aura.r * 1.3, el = slot.el, m = modsFor(el, 'aura');
    ring(W.P.x, W.P.y, R, ELEMENTS[el].c, .5); for (const e of enemiesNear(W.P.x, W.P.y, R)) hitEnemy(e, FORM_BASE.aura.dmg * 3, el, m, { form: 'aura' });
  }
  if (slot?.form === 'aura') W.aura = { r: 0, el: 'fire' };
  if (slot?.form === 'beam') W.beamHits.clear();
}

function nova(el: El, base: number, mods: Mods, k: number, size = 1): void {
  const P = W.P, R = 110 * size * (1 + mods.area) * (M('nova', 'Wide') ? 1.25 : 1) * (M('nova', 'Ripple') ? 1.4 : 1), cx = P.x, cy = P.y;
  if (M('nova', 'Implode')) for (const e of enemiesNear(P.x, P.y, R * 1.4)) shove(e, (P.x - e.x) * 3, (P.y - e.y) * 3);
  if (size > 1) ring(P.x, P.y, R * .7, '#ffffff', .5);
  const dense = M('nova', 'Dense') ? 1.25 : 1;
  // the ring spreads out from you, faster with spell speed, hitting each enemy as it reaches them
  spread(cx, cy, R, TRAVEL.nova * (1 + mods.speed), ELEMENTS[el].c, .45, e => {
    const d = Math.hypot(e.x - cx, e.y - cy), edge = M('nova', 'Edge') && d > R * .65 ? 1.5 : 1;
    hitEnemy(e, base * k * dense * edge, el, mods, { form: 'nova', noProc: k < 1 });
    if (M('nova', 'Recoil')) { const dd = d || 1; shove(e, (e.x - cx) / dd * 260, (e.y - cy) / dd * 260); }
    if (M('nova', 'Shockwave')) stunE(e, .4);
  });
}
/** Time between the steps of magic that travels (lances, rings). */
const STEP = 1 / 60;
/** A ring spreading out from (cx, cy) to radius R at the given speed, calling onHit once for each enemy it reaches. */
function spread(cx: number, cy: number, R: number, speed: number, c: string, life: number, onHit: (e: Enemy) => void): void {
  const got = new Set<Enemy>();
  let r = 0;
  const step = () => {
    r = Math.min(R, r + speed * STEP);
    ring(cx, cy, r, c, r >= R ? life : .1);
    for (const e of enemiesNear(cx, cy, r)) if (!got.has(e)) { got.add(e); onHit(e); }
    if (r < R) after(STEP, step);
  };
  step();
}

// ---------- per-frame updates for spell objects ----------
const PLAYER_HIT_R = 4;
function updateShield(dt: number): void {
  const s = W.shield, P = W.P;
  W.sanct = Math.max(0, W.sanct - dt);
  if (s.t <= 0) return;
  s.t -= dt; s.age += dt;
  // Enemies touching the shield get its element's status (and its damage with Thorns).
  for (const e of W.E) if (e.hp > 0 && !s.touched.has(e) && shieldCovers(e.x, e.y, e.r)) {
    s.touched.add(e);
    if (M('shield', 'Thorns')) hitEnemy(e, FORM_BASE.shield.dmg, s.el, s.mods!, { form: 'shield', noProc: true });
    else applyStatus(e, s.el, s.dmg, s.mods, true, P.x, P.y);
  }
  if (s.t > 0) return;
  // The shield drops.
  const cx = P.x + Math.cos(s.ang) * s.R, cy = P.y + Math.sin(s.ang) * s.R, c = ELEMENTS[s.el].c;
  if (M('shield', 'Shatter')) { ring(cx, cy, 80, c, .35); for (const e of enemiesNear(cx, cy, 80)) hitEnemy(e, FORM_BASE.shield.dmg * 1.5, s.el, s.mods!, { noProc: true }); }
  if (M('shield', 'Aegis')) W.WV.push({ team: 'player', x: P.x, y: P.y, dx: Math.cos(s.ang), dy: Math.sin(s.ang), dist: 0, max: 340, w: 60, el: s.el, dmg: FORM_BASE.wave.dmg, hit: [], mods: s.mods, grow: false, push: false, crash: false, near: 9e9 });
}

export function updateSpells(dt: number): void {
  const P = W.P;
  updateShield(dt);
  // Pulse: a weak nova on its own every 3 seconds, using the element of your nova slot.
  if (M('nova', 'Pulse')) {
    W.pulseT += dt;
    const slot = S.slots.find(s => s.form === 'nova' && s.el);
    if (W.pulseT >= 3 && slot?.el) { W.pulseT = 0; nova(slot.el, FORM_BASE.nova.dmg, modsFor(slot.el, 'nova'), .3); }
  }

  const spawned: Proj[] = [];
  for (const p of W.PR) {
    if (p.homing) {
      const t = nearestEnemy(p.x, p.y, 220, p.hit);
      if (t) { const sp = Math.hypot(p.vx, p.vy), a = Math.atan2(p.vy, p.vx), b = Math.atan2(t.y - p.y, t.x - p.x); let d = b - a; while (d > Math.PI) d -= 2 * Math.PI; while (d < -Math.PI) d += 2 * Math.PI; const na = a + Math.max(-4 * dt, Math.min(4 * dt, d)); p.vx = Math.cos(na) * sp; p.vy = Math.sin(na) * sp; }
    }
    p.x += p.vx * dt; p.y += p.vy * dt; p.life -= dt;
    // Trees, boulders and walls stop magic, yours and theirs: they are cover. (Low rocks, water and lava don't.)
    if (blocksMagic(p.x, p.y, p.r)) {
      p.life = 0; if (p.team === 'enemy') p.hit.push(P); ring(p.x, p.y, 14, ELEMENTS[p.el].c, .2);
      // magic thrown at a trouble's walls still reaches it (a burning house is a building)
      const tr = W.trouble?.ent;
      if (p.team === 'player' && tr && !p.hit.includes(tr) && Math.hypot(p.x - tr.x, p.y - tr.y) < tr.r + 60) hitEnemy(tr, p.dmg, p.el, p.mods || modsFor(p.el, p.form), { form: p.form });
      continue;
    }
    if (p.scatter > 0) {
      p.scatter -= dt;
      if (p.scatter <= 0) {
        p.life = 0;
        const a = Math.atan2(p.vy, p.vx), sp = Math.hypot(p.vx, p.vy);
        for (const da of [-.3, 0, .3]) spawned.push({ ...p, vx: Math.cos(a + da) * sp, vy: Math.sin(a + da) * sp, life: .8, dmg: p.dmg * .5, scatter: -1, child: !merged('ball', 8), hit: [...p.hit] });
        continue;
      }
    }
    if (p.team === 'enemy') {
      if (p.wall) {
        const z = ZONES[S.zone];
        if (p.x < p.r || p.x > z.w - p.r) { p.vx = -p.vx; p.wall--; p.x = Math.max(p.r, Math.min(z.w - p.r, p.x)); }
        if (p.y < p.r || p.y > z.h - p.r) { p.vy = -p.vy; p.wall--; p.y = Math.max(p.r, Math.min(z.h - p.r, p.y)); }
      }
      const d = Math.hypot(P.x - p.x, P.y - p.y);
      p.near = Math.min(p.near, d);
      if (W.shield.t > 0 && !p.hit.includes(P) && shieldCovers(p.x, p.y, p.r)) {
        // Blocked by your shield; with Reflect it flies back as yours.
        blocked(p.el, p.form); ring(p.x, p.y, 16, ELEMENTS[W.shield.el].c, .2);
        if (M('shield', 'Reflect')) { p.team = 'player'; p.vx = -p.vx; p.vy = -p.vy; p.hit = []; p.mods = W.shield.mods; p.life = 1.2; p.child = true; p.wall = 0; }
        else { p.life = 0; p.hit.push(P); }
        continue;
      }
      if (d < P.r + p.r + PLAYER_HIT_R && !p.hit.includes(P)) {
        // Mid-dash it passes through you: a perfect dodge (hitPlayer counts it), and it can't hit you afterwards.
        if (P.iframes > 0) { p.hit.push(P); hitPlayer(p.dmg, p.el, p.form, p); }
        else { p.life = 0; p.hit.push(P); hitPlayer(p.dmg, p.el, p.form, p); ring(p.x, p.y, 24, ELEMENTS[p.el].c, .2); }
      }
      continue;
    }
    // every enemy the ball touches: a ball made bigger by area can strike two close together, each with its own burst
    const ts = W.E.filter(e => e.hp > 0 && !p.hit.includes(e) && Math.hypot(e.x - p.x, e.y - p.y) < e.r + p.r);
    if (!ts.length) continue;
    for (const t of ts) {
    const mods = p.mods || ZERO;
    ring(t.x, t.y, Math.max(p.sr, 16), ELEMENTS[p.el].c, .22);
    hitEnemy(t, p.dmg, p.el, mods, { form: p.form, noProc: p.child && p.mods === null });
    const spct = p.spct ?? .35;
    // the splash hurts, but only the main target gets the element's status (milestones can widen that later)
    if (p.sr > 0 && spct > 0) for (const o of enemiesNear(t.x, t.y, p.sr)) if (!ts.includes(o)) hitEnemy(o, p.dmg * spct, p.el, mods, { noProc: true, noStatus: p.form === 'ball' && !!p.spct });
    // the element's signature on a direct hit: a shove, a stun, a jump to another enemy, something left on the ground
    if (p.knock && !t.trouble) { const a = Math.atan2(p.vy, p.vx); shove(t, Math.cos(a) * p.knock, Math.sin(a) * p.knock); }
    if (p.stun && !t.trouble) stunE(t, p.stun);
    if (p.cone) {
      // a splash that carries on behind the target, in a cone along the ball's path
      const a = Math.atan2(p.vy, p.vx), L = p.cone * (1 + mods.area) * (p.big ? 1.6 : 1);
      for (const da of [-.45, 0, .45]) line(t.x, t.y, t.x + Math.cos(a + da) * L, t.y + Math.sin(a + da) * L, ELEMENTS[p.el].c, 3, .2);
      for (const o of enemiesNear(t.x, t.y, L)) { if (ts.includes(o) || o.trouble) continue; let d = Math.atan2(o.y - t.y, o.x - t.x) - a; d = Math.atan2(Math.sin(d), Math.cos(d)); if (Math.abs(d) < .55) hitEnemy(o, p.dmg * (p.spct || .5), p.el, mods, { noProc: true, noStatus: true }); }
    }
    if (p.chill && !t.trouble && t.st.frost > 0) t.mag.frost = Math.max(t.mag.frost, p.chill);
    if (p.chain) { const n = nearestEnemy(t.x, t.y, 200, [...p.hit, ...ts]); if (n) { line(t.x, t.y, n.x, n.y, ELEMENTS[p.el].c, 3, .25); hitEnemy(n, p.dmg * p.chain, p.el, mods, { noProc: true }); } }
    p.hit.push(t);
    }
    if (p.zone && !p.zoned && !p.child) { p.zoned = true; spawnZone(p, p.x, p.y); }
    if (p.splitImpact && !p.child) {
      const a = Math.atan2(p.vy, p.vx), sp = Math.hypot(p.vx, p.vy);
      for (const da of [-.6, .6]) spawned.push({ ...p, vx: Math.cos(a + da) * sp, vy: Math.sin(a + da) * sp, life: .45, dmg: p.dmg * .4, child: true, splitImpact: false, scatter: -1, bounce: 0, hit: [...p.hit] });
    }
    if (p.pierce > 0) { p.pierce--; continue; }
    if (p.bounce > 0) {
      const n = nearestEnemy(p.x, p.y, 260, p.hit);
      if (n) { p.bounce--; p.dmg *= p.fall; const sp = Math.hypot(p.vx, p.vy), a = Math.atan2(n.y - p.y, n.x - p.x); p.vx = Math.cos(a) * sp; p.vy = Math.sin(a) * sp; p.life = .8; continue; }
    }
    p.life = 0;
  }
  // A ball that ends its flight without hitting anything still leaves its zone where it stopped (so you can place them).
  for (const p of W.PR) if (p.team === 'player' && p.life <= 0 && p.zone && !p.zoned && !p.child) { p.zoned = true; spawnZone(p, p.x, p.y); }
  updateZones(dt);
  // Enemy projectiles that passed close to you without hitting were dodged.
  for (const p of W.PR) if (p.team === 'enemy' && p.life <= 0 && !p.hit.includes(P) && p.near < P.r + 34) dodged(p.el, p.form);
  W.PR = W.PR.filter(p => p.life > 0).concat(spawned);

  for (const r of W.TR) {
    if (r.trap) {
      r.life -= dt;
      const victim = r.team === 'player' ? W.E.some(e => e.hp > 0 && Math.hypot(e.x - r.x, e.y - r.y) < r.r * .6 + e.r) : false;
      if (victim && r.t <= 0) { r.trap = false; r.t = .15; }
      else if (r.life <= 0) { r.trap = false; r.t = .01; }
      continue;
    }
    r.t -= dt;
    if (r.t <= 0) erupt(r);
  }
  W.TR = W.TR.filter(r => r.trap || r.t > 0);

  const returning: WaveE[] = [];
  for (const w of W.WV) {
    const sp = 320 * (1 + (w.mods?.speed || 0)) * dt;
    w.x += w.dx * sp; w.y += w.dy * sp; w.dist += sp;
    const width = w.w * (w.grow ? 1 + w.dist / 300 : 1), c = ELEMENTS[w.el].c;
    if (w.team === 'player') {
      for (const e of W.E) {
        if (e.hp <= 0 || w.hit.includes(e)) continue;
        const rx = e.x - w.x, ry = e.y - w.y, along = rx * w.dx + ry * w.dy, across = Math.abs(-rx * w.dy + ry * w.dx);
        if (Math.abs(along) < 14 + e.r && across < width + e.r) { w.hit.push(e); hitEnemy(e, w.dmg, w.el, w.mods || ZERO, { form: 'wave' }); }
        if (w.push && w.hit.includes(e) && Math.abs(along) < 30) shove(e, w.dx * 60, w.dy * 60, dt);
      }
    } else {
      const rx = P.x - w.x, ry = P.y - w.y, along = rx * w.dx + ry * w.dy, across = Math.abs(-rx * w.dy + ry * w.dx);
      if (Math.abs(along) < 40) w.near = Math.min(w.near, across - width);
      if (!w.hit.length && Math.abs(along) < 14 + P.r && across < width + P.r) { w.hit.push(P); hitPlayer(w.dmg, w.el, 'wave', w); }
    }
    if (w.dist >= w.max) {
      if (w.team === 'enemy' && !w.hit.length && w.near < 40) dodged(w.el, 'wave');
      if (w.crash && w.team === 'player') { ring(w.x, w.y, 60, c); for (const e of enemiesNear(w.x, w.y, 60)) hitEnemy(e, w.dmg * .5, w.el, w.mods || ZERO, { form: 'wave', noProc: true }); }
      if (w.team === 'player' && !w.back && M('wave', 'Maelstrom')) W.SU.push({ kind: 'tornado', x: w.x, y: w.y, t: 3, el: w.el, dmg: w.dmg * .3, cd: 0 });
      // Rebound: the wave rolls back once, hitting again for 60%.
      if (w.team === 'player' && !w.back && M('wave', 'Rebound')) returning.push({ ...w, dx: -w.dx, dy: -w.dy, dist: 0, dmg: w.dmg * .6, hit: [], crash: false, back: true });
    }
  }
  W.WV = W.WV.filter(w => w.dist < w.max).concat(returning);

  for (const s of W.SU) {
    s.t -= dt; s.cd -= dt;
    if (s.kind === 'tornado') {
      if (s.cd <= 0) { s.cd = .4; for (const e of enemiesNear(s.x, s.y, 55)) { hitEnemy(e, s.dmg, s.el, ZERO, { noProc: true }); shove(e, (s.x - e.x) * 2, (s.y - e.y) * 2, .4); } }
    } else if (s.cd <= 0) {
      const t = nearestEnemy(s.x, s.y, 230);
      if (t) { s.cd = 1; line(s.x, s.y, t.x, t.y, ELEMENTS.plant.c, 3); hitEnemy(t, s.dmg, 'plant', ZERO, { noProc: true }); }
    }
  }
  W.SU = W.SU.filter(s => s.t > 0);
}

function erupt(r: { team: string; x: number; y: number; r: number; el: El; dmg: number; mods: Mods | null; t: number }): void {
  ring(r.x, r.y, r.r, ELEMENTS[r.el].c, .4);
  if (r.team === 'player') {
    for (const e of enemiesNear(r.x, r.y, r.r)) hitEnemy(e, r.dmg, r.el, r.mods || ZERO, { form: 'trap' });
    if (M('trap', 'Afterburst') && r.dmg > 0) { const rr = { ...r, dmg: r.dmg * .5 }; after(.45, () => { ring(rr.x, rr.y, rr.r, ELEMENTS[rr.el].c, .3); for (const e of enemiesNear(rr.x, rr.y, rr.r)) hitEnemy(e, rr.dmg, rr.el, rr.mods || ZERO, { form: 'trap', noProc: true }); }); }
    if (M('trap', 'Chain reaction')) for (const o of W.TR) if (o !== r && o.team === 'player' && Math.hypot(o.x - r.x, o.y - r.y) < 140) { o.trap = false; o.t = Math.min(o.t > 0 ? o.t : .12, .12); }
  } else {
    const d = Math.hypot(W.P.x - r.x, W.P.y - r.y);
    if (d < r.r + W.P.r) hitPlayer(r.dmg, r.el, 'trap', r);
    else if (d < r.r + 50) dodged(r.el, 'trap');
  }
}

export { color };

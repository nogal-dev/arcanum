import type { ComboDef, El, Enemy, Shape } from './types';
import { ELEMENTS, ELS, SHAPES, SHAPE_IDS, comboFor } from './data';
import { S, save, owned, ownedShapes, elDmg, cdm, synergy, maxhp, shockMult, chillSlow } from './state';
import { world as w, W, H } from './world';

// ---------- effects ----------
export function ring(x: number, y: number, r: number, c: string, life: number): void {
  w.FX.push({ type: 'ring', x, y, x2: 0, y2: 0, r, c, w: 4, life, t: life });
}
export function line(x: number, y: number, x2: number, y2: number, c: string, width: number, life: number): void {
  w.FX.push({ type: 'line', x, y, x2, y2, r: 0, c, w: width, life, t: life });
}
function txt(x: number, y: number, s: string, c: string, big = false): void {
  w.TX.push({ x, y, s, c, t: big ? 1.2 : .8, big });
}

// ---------- run lifecycle ----------
export function resetRun(wave: number): void {
  S.wave = wave;
  w.P = { x: W / 2, y: H / 2, hp: maxhp(), r: 12 };
  w.E = []; w.PR = []; w.RU = []; w.FX = []; w.TX = [];
  w.spawnLeft = 5 + wave * 2; w.spawnT = 0; w.delay = 1.5;
  for (const s of SHAPE_IDS) w.cds[s] = 0;
  w.inRun = true;
}

function spawn(): void {
  const wave = S.wave, side = Math.floor(Math.random() * 4), r = Math.random();
  const x = side < 2 ? Math.random() * W : (side === 2 ? -15 : W + 15);
  const y = side >= 2 ? Math.random() * H : (side === 0 ? -15 : H + 15);
  let t = { r: 11, sp: 62, hp: 1, dmg: 10, c: '#c9577a' };
  if (wave >= 3 && r < .25) t = { r: 8, sp: 112, hp: .5, dmg: 7, c: '#e0a14a' };
  else if (wave >= 5 && r > .85) t = { r: 18, sp: 40, hp: 3.2, dmg: 18, c: '#8a64d8' };
  const hp = 30 * Math.pow(1.18, wave) * t.hp;
  w.E.push({ x, y, r: t.r, sp: t.sp, hp, max: hp, dmg: t.dmg * (1 + wave * .05), c: t.c,
    st: { fire: 0, frost: 0, bolt: 0, earth: 0 }, stun: 0, kx: 0, ky: 0 });
}

// ---------- damage, statuses, combos ----------
function deal(e: Enemy, d: number, c: string): void {
  const v = d * (e.st.bolt > 0 ? shockMult() : 1);
  e.hp -= v;
  txt(e.x + Math.random() * 12 - 6, e.y - e.r - 2, String(Math.round(v)), c);
}
function around(x: number, y: number, r: number): Enemy[] {
  return w.E.filter(o => o.hp > 0 && Math.hypot(o.x - x, o.y - y) < r + o.r);
}
function nearest(x: number, y: number, r: number, skip: Enemy[] = []): Enemy | null {
  let best: Enemy | null = null, bd = r;
  for (const e of w.E) {
    if (e.hp <= 0 || skip.includes(e)) continue;
    const d = Math.hypot(e.x - x, e.y - y);
    if (d < bd) { bd = d; best = e; }
  }
  return best;
}
function push(e: Enemy, fromX: number, fromY: number, force: number): void {
  const dx = e.x - fromX, dy = e.y - fromY, d = Math.hypot(dx, dy) || 1;
  e.kx += dx / d * force; e.ky += dy / d * force;
}

function applyStatus(e: Enemy, el: El): void {
  if (el === 'fire') e.st.fire = 4;
  else if (el === 'frost') e.st.frost = 4;
  else if (el === 'bolt') e.st.bolt = 3;
  else {
    e.st.earth = 2;
    push(e, w.P.x, w.P.y, 160);
    if (owned('earth_spec')) e.stun = Math.max(e.stun, .5);
  }
}

/** One element hitting one enemy. If the enemy carries another element's status, they react. */
export function hit(e: Enemy, base: number, el: El): void {
  deal(e, base * elDmg(el) * (el === 'earth' ? 1.4 : 1), ELEMENTS[el].c);
  for (const other of ELS) {
    if (other === el || e.st[other] <= 0) continue;
    const cb = comboFor(el, other);
    if (!cb) continue;
    e.st[other] = 0; // the reaction consumes the old status
    react(cb, e);
    return;
  }
  applyStatus(e, el);
}

function react(cb: ComboDef, e: Enemy): void {
  S.found[cb.id] = true;
  const m = synergy() * (elDmg(cb.a) + elDmg(cb.b)) / 2;
  txt(e.x, e.y - 30, cb.name + '!', cb.c, true);
  switch (cb.id) {
    case 'steam':
      ring(e.x, e.y, 80, cb.c, .45);
      for (const o of around(e.x, e.y, 80)) deal(o, 30 * m, cb.c);
      break;
    case 'overload':
      ring(e.x, e.y, 85, cb.c, .45);
      for (const o of around(e.x, e.y, 85)) { deal(o, 36 * m, cb.c); push(o, e.x, e.y, 300); }
      break;
    case 'eruption':
      ring(e.x, e.y, 70, cb.c, .45);
      for (const o of around(e.x, e.y, 70)) { deal(o, 28 * m, cb.c); o.st.fire = 4; }
      break;
    case 'shatter':
      ring(e.x, e.y, 38, cb.c, .4);
      deal(e, 80 * m, cb.c);
      break;
    case 'superconduct':
      ring(e.x, e.y, 110, cb.c, .45);
      for (const o of around(e.x, e.y, 110)) { deal(o, 16 * m, cb.c); o.st.bolt = 3; }
      break;
    case 'magnetize':
      ring(e.x, e.y, 150, cb.c, .5);
      for (const o of around(e.x, e.y, 150)) {
        deal(o, 20 * m, cb.c);
        if (o !== e) { o.kx += (e.x - o.x) * 5; o.ky += (e.y - o.y) * 5; }
      }
      break;
  }
}

// ---------- casting ----------
export function cast(s: Shape, tx: number, ty: number): void {
  const el = S.loadout[s];
  if (!el || !owned(s) || w.cds[s] > 0) return;
  const P = w.P, d = SHAPES[s], col = ELEMENTS[el].c;
  if (s === 'ball') {
    const a = Math.atan2(ty - P.y, tx - P.x);
    w.PR.push({ x: P.x, y: P.y, vx: Math.cos(a) * 460, vy: Math.sin(a) * 460, life: 1.6, el, dmg: d.dmg });
  } else if (s === 'nova') {
    ring(P.x, P.y, 115, col, .5);
    for (const e of around(P.x, P.y, 115)) hit(e, d.dmg, el);
  } else if (s === 'chain') {
    let cur = nearest(tx, ty, 9999), px = P.x, py = P.y;
    if (!cur) return;
    const done: Enemy[] = [];
    for (let i = 0; i < 3 && cur; i++) {
      line(px, py, cur.x, cur.y, col, 3, .25);
      done.push(cur); hit(cur, d.dmg, el);
      px = cur.x; py = cur.y; cur = nearest(px, py, 160, done);
    }
  } else if (s === 'lance') {
    const a = Math.atan2(ty - P.y, tx - P.x), ca = Math.cos(a), sa = Math.sin(a), L = 300;
    line(P.x, P.y, P.x + ca * L, P.y + sa * L, col, 14, .4);
    for (const e of w.E.slice()) {
      if (e.hp <= 0) continue;
      const dx = e.x - P.x, dy = e.y - P.y, t = dx * ca + dy * sa, p = Math.abs(-dx * sa + dy * ca);
      if (t > 0 && t < L && p < 18 + e.r) hit(e, d.dmg, el);
    }
  } else {
    w.RU.push({ x: tx, y: ty, t: .7, el, dmg: d.dmg });
  }
  w.cds[s] = d.cd * cdm();
}

// ---------- frame update ----------
export function update(dt: number): void {
  const P = w.P, k = w.keys;
  const mx = (k.d || k.arrowright ? 1 : 0) - (k.a || k.arrowleft ? 1 : 0);
  const my = (k.s || k.arrowdown ? 1 : 0) - (k.w || k.arrowup ? 1 : 0);
  const ml = Math.hypot(mx, my) || 1;
  P.x = Math.max(14, Math.min(W - 14, P.x + mx / ml * 175 * dt));
  P.y = Math.max(14, Math.min(H - 14, P.y + my / ml * 175 * dt));
  P.hp = Math.min(maxhp(), P.hp + 1.5 * dt);

  for (const s of SHAPE_IDS) w.cds[s] = Math.max(0, w.cds[s] - dt);
  const shapes = ownedShapes();
  if (owned('auto')) {
    const n = nearest(P.x, P.y, 420);
    if (n) for (const s of shapes) cast(s, n.x, n.y);
  }
  for (const s of shapes) if (k[SHAPES[s].key] || (s === 'ball' && w.mouseDown)) cast(s, w.mouse.x, w.mouse.y);

  for (const p of w.PR) {
    p.x += p.vx * dt; p.y += p.vy * dt; p.life -= dt;
    const t = w.E.find(e => e.hp > 0 && Math.hypot(e.x - p.x, e.y - p.y) < e.r + 6);
    if (t) {
      p.life = 0;
      ring(p.x, p.y, 35, ELEMENTS[p.el].c, .25);
      hit(t, p.dmg, p.el);
      for (const o of around(p.x, p.y, 35)) if (o !== t) hit(o, p.dmg * .35, p.el);
    }
  }
  w.PR = w.PR.filter(p => p.life > 0 && p.x > -20 && p.x < W + 20 && p.y > -20 && p.y < H + 20);

  for (const r of w.RU) {
    r.t -= dt;
    if (r.t <= 0) {
      ring(r.x, r.y, 70, ELEMENTS[r.el].c, .4);
      for (const o of around(r.x, r.y, 70)) hit(o, r.dmg, r.el);
    }
  }
  w.RU = w.RU.filter(r => r.t > 0);

  if (w.spawnLeft > 0) {
    w.spawnT -= dt;
    if (w.spawnT <= 0) { spawn(); w.spawnLeft--; w.spawnT = Math.max(.25, 1.1 - S.wave * .04); }
  }

  const decay = Math.exp(-6 * dt);
  for (const e of w.E) {
    if (e.st.fire > 0) e.hp -= 6 * elDmg('fire') * (e.st.bolt > 0 ? shockMult() : 1) * dt;
    for (const el of ELS) e.st[el] = Math.max(0, e.st[el] - dt);
    e.stun = Math.max(0, e.stun - dt);
    const dx = P.x - e.x, dy = P.y - e.y, d = Math.hypot(dx, dy) || 1;
    const sp = e.stun > 0 ? 0 : e.sp * (e.st.frost > 0 ? chillSlow() : 1);
    e.x += dx / d * sp * dt + e.kx * dt; e.y += dy / d * sp * dt + e.ky * dt;
    e.kx *= decay; e.ky *= decay;
    if (d < e.r + P.r) P.hp -= e.dmg * dt;
  }

  const alive: Enemy[] = [];
  for (const e of w.E) {
    if (e.hp > 0) { alive.push(e); continue; }
    S.gold += Math.ceil(1 + S.wave * .6); S.kills++;
    ring(e.x, e.y, e.r + 8, e.c, .25);
    if (owned('fire_spec') && e.st.fire > 0) {
      ring(e.x, e.y, 75, ELEMENTS.fire.c, .3);
      for (const o of around(e.x, e.y, 75)) o.st.fire = 4;
    }
  }
  w.E = alive;

  if (P.hp <= 0) {
    w.mode = 'dead'; w.deadT = 1.6; w.inRun = false; w.diedAt = S.wave;
    S.wave = Math.max(1, S.wave - 2);
    save();
    return;
  }

  if (!w.spawnLeft && !w.E.length) {
    w.delay -= dt;
    if (w.delay <= 0) {
      S.gold += S.wave * 3; S.wave++; S.best = Math.max(S.best, S.wave);
      P.hp = Math.min(maxhp(), P.hp + maxhp() * .3);
      w.spawnLeft = 5 + S.wave * 2; w.delay = 1.5;
      save();
    }
  } else w.delay = 1.5;

  for (const f of w.FX) f.t -= dt;
  w.FX = w.FX.filter(f => f.t > 0);
  for (const t of w.TX) { t.t -= dt; t.y -= 22 * dt; }
  w.TX = w.TX.filter(t => t.t > 0);
}

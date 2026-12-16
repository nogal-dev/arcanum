import type { Enemy, Attack } from './types';
import { ELEMENTS , EL_SPEED } from './data/magic';
import { ENEMIES, ZONES } from './data/world';
import { S, M, zoneLevels } from './state';
import { W, blankEnt, ring, onSegment, txt, shieldFaces } from './world';
import { hitPlayer, dodged, speedFactor, tickStatus, enemyDied, deal, blocked, lavaBurn } from './combat';
import { pushOut, badStep, inLava, onIce } from './solids';

export function makeEnemy(type: string, x: number, y: number, lvl: number, tier: Enemy['tier']): Enemy {
  const d = ENEMIES[type], hpMul = Math.pow(1.17, lvl) * (tier === 'elite' ? 3 : 1), dmgMul = Math.pow(1.1, lvl) * (tier === 'elite' ? 1.4 : 1);
  return {
    team: 'enemy', x, y, r: d.r * (tier === 'elite' ? 1.3 : 1), hp: d.hp * hpMul, max: d.hp * hpMul, sp: d.sp,
    ...blankEnt(), def: d, lvl, cd: 1 + Math.random() * 1.5, aggro: false, hx: x, hy: y, tier,
    name: tier === 'elite' ? `${d.name} (elite)` : d.name, dmg: d.dmg * dmgMul, atkIdx: 0,
  };
}

/** Fill the current zone with its packs and boss. */
export function populate(zoneId: string): void {
  const z = ZONES[zoneId], [lo, hi] = zoneLevels(zoneId);
  W.E = []; W.PR = []; W.TR = []; W.WV = []; W.TE = []; W.SU = []; W.ZN = []; W.FX = []; W.TX = []; W.delayed = []; W.EO = [];
  let seed = 1;
  const rnd = () => { seed = (seed * 9301 + 49297) % 233280; return seed / 233280; };
  z.spawns.forEach((sp, i) => {
    for (let k = 0; k < sp.n; k++) {
      const a = rnd() * Math.PI * 2, r = 20 + rnd() * 70;
      const lvl = lo + Math.floor((hi - lo) * (i / Math.max(1, z.spawns.length - 1)) + rnd() * 1.5);
      const elite = k === 0 && i % 3 === 2;
      W.E.push(makeEnemy(sp.types[k % sp.types.length], sp.x + Math.cos(a) * r, sp.y + Math.sin(a) * r, Math.min(hi, lvl), elite ? 'elite' : 'normal'));
    }
  });
  // A guardian you defeated stays down until you next load the game, so you can come back out of its dungeon in peace.
  if (z.boss && !(z.art && W.bossDown[z.boss.type])) W.E.push(makeEnemy(z.boss.type, z.boss.x, z.boss.y, hi + 1, 'boss'));
}

// ---------- enemy attacks: each warns before it lands, so it can be dodged ----------
function attack(e: Enemy, a: Attack): void {
  const P = W.P, dmg = e.dmg * (e.st.steam > 0 ? .75 : 1);
  if (e.st.steam > 0 && M('steam', 'Blind') && Math.random() < 1 / 3) { txt(e.x, e.y - e.r - 10, 'Fizzle', ELEMENTS.steam.c); return; }
  const ang = Math.atan2(P.y - e.y, P.x - e.x), ca = Math.cos(ang), sa = Math.sin(ang);
  switch (a.form) {
    case 'ball': {
      // Enemy magic follows the same element speeds as yours.
      const sp = (e.def.id === 'hawk' || e.def.id === 'wisp' ? 330 : 260) * (1 + EL_SPEED[a.el]);
      W.PR.push({ team: 'enemy', x: e.x, y: e.y, vx: ca * sp, vy: sa * sp, life: (a.range + 80) / sp, el: a.el, form: 'ball', dmg, r: 7,
        pierce: 0, hit: [], child: true, bounce: 0, homing: false, mods: null, near: 9e9, fall: 1, scatter: -1, splitImpact: false, sr: 0 });
      break;
    }
    case 'lance': {
      const len = a.range + 40;
      W.TE.push({ kind: 'line', x: e.x, y: e.y, x2: e.x + ca * len, y2: e.y + sa * len, r: 0, w: 16, t: .75, total: .75, el: a.el, form: 'lance', dmg: dmg * 1.4 });
      break;
    }
    case 'nova':
      W.TE.push({ kind: 'ring', x: e.x, y: e.y, x2: 0, y2: 0, r: a.range, w: 0, t: .8, total: .8, el: a.el, form: 'nova', dmg: dmg * 1.3 });
      break;
    case 'chain':
      if (e.tier === 'boss') {
        // The Gale Sovereign: a bolt that ricochets off the walls, while it lunges across the room itself.
        W.PR.push({ team: 'enemy', x: e.x, y: e.y, vx: ca * 380, vy: sa * 380, life: 4, el: a.el, form: 'chain', dmg: dmg * 1.2, r: 10,
          pierce: 0, hit: [], child: true, bounce: 0, homing: false, mods: null, near: 9e9, fall: 1, scatter: -1, splitImpact: false, sr: 0, wall: 4 });
        e.kx += ca * 700; e.ky += sa * 700;
      } else W.TE.push({ kind: 'chain', x: e.x, y: e.y, x2: P.x, y2: P.y, r: a.range + 30, w: 0, t: .6, total: .6, el: a.el, form: 'chain', dmg });
      break;
    case 'orbit':
      // The Forgemother: rings of fire circle her for a while.
      for (let k = 0; k < 6; k++) W.EO.push({ owner: e, ang: k * Math.PI / 3, R: 70 + (k % 2) * 60, t: 6, el: a.el, dmg: dmg * .8, x: e.x, y: e.y, hitAt: -9, near: 9e9 });
      break;
    case 'trap':
      W.TR.push({ team: 'enemy', x: P.x, y: P.y, t: 1.1, trap: false, life: 0, el: a.el, dmg: dmg * 1.6, r: 62, mods: null });
      break;
    case 'beam': {
      // A long ray that warns, then burns along its line.
      const len = a.range + 80;
      W.TE.push({ kind: 'line', x: e.x, y: e.y, x2: e.x + ca * len, y2: e.y + sa * len, r: 0, w: 12, t: .9, total: .9, el: a.el, form: 'beam', dmg: dmg * 1.6 });
      break;
    }
    case 'aura':
      W.TE.push({ kind: 'ring', x: e.x, y: e.y, x2: 0, y2: 0, r: a.range, w: 0, t: 1, total: 1, el: a.el, form: 'aura', dmg: dmg * 1.5 });
      break;
    case 'wave':
      W.WV.push({ team: 'enemy', x: e.x, y: e.y, dx: ca, dy: sa, dist: 0, max: a.range + 60, w: 50, el: a.el, dmg: dmg * 1.2, hit: [], mods: null, grow: false, push: false, crash: false, near: 9e9 });
      break;
  }
}

function resolveTele(): void {
  const P = W.P;
  for (const t of W.TE) {
    if (t.t > 0) continue;
    const c = ELEMENTS[t.el].c;
    if (t.kind === 'line') {
      const hit = onSegment(P.x, P.y, t.x, t.y, t.x2, t.y2, t.w + P.r) >= 0;
      W.FX.push({ type: 'line', x: t.x, y: t.y, x2: t.x2, y2: t.y2, r: 0, c, w: t.w, life: .25, t: .25 });
      // A line attack coming from in front of your raised shield is blocked.
      if (hit && shieldFaces(t.x, t.y)) blocked(t.el, t.form);
      else if (hit) hitPlayer(t.dmg, t.el, t.form, t);
      else if (onSegment(P.x, P.y, t.x, t.y, t.x2, t.y2, t.w + P.r + 45) >= 0) dodged(t.el, t.form);
    } else if (t.kind === 'ring') {
      ring(t.x, t.y, t.r, c, .4);
      const d = Math.hypot(P.x - t.x, P.y - t.y), form = t.hazard ? null : t.form;
      if (d < t.r + P.r) hitPlayer(t.dmg, t.el, form, t); else if (d < t.r + 50) dodged(t.el, form);
      // Falling rocks do not care whose side you are on.
      if (t.hazard) for (const e of W.E) if (Math.hypot(e.x - t.x, e.y - t.y) < t.r + e.r) deal(e, t.dmg * 1.5, c, true);
    } else {
      // A chain locks on where you were; step out of its reach to dodge.
      const d = Math.hypot(P.x - t.x, P.y - t.y);
      if (d < t.r && shieldFaces(t.x, t.y)) blocked(t.el, t.form);
      else if (d < t.r) { W.FX.push({ type: 'line', x: t.x, y: t.y, x2: P.x, y2: P.y, r: 0, c, w: 3, life: .25, t: .25 }); hitPlayer(t.dmg, t.el, t.form, t); }
      else dodged(t.el, t.form);
    }
  }
  W.TE = W.TE.filter(t => t.t > 0);
}

function updateOrbs(dt: number): void {
  const P = W.P;
  for (const o of W.EO) {
    o.t -= dt; o.ang += dt * (o.R > 100 ? -1.6 : 2.2);
    o.x = o.owner.x + Math.cos(o.ang) * o.R; o.y = o.owner.y + Math.sin(o.ang) * o.R;
    const d = Math.hypot(P.x - o.x, P.y - o.y);
    o.near = Math.min(o.near, d);
    if (d < P.r + 11 && W.time - o.hitAt > .8) { o.hitAt = W.time; hitPlayer(o.dmg, o.el, 'orbit', o); }
  }
  // An orb that came close and never hit you counts as a dodge when it fades.
  for (const o of W.EO) if ((o.t <= 0 || o.owner.hp <= 0) && o.hitAt < 0 && o.near < P.r + 40) dodged(o.el, 'orbit');
  W.EO = W.EO.filter(o => o.t > 0 && o.owner.hp > 0);
}

/**
 * Creatures walk around trees, rocks and lava: if the way ahead is blocked they try turning 35, 70 and 105 degrees,
 * keeping to the side that worked last time so they don't dither. In lava already (pushed in), they just head out.
 */
function steer(e: Enemy, mx: number, my: number): [number, number] {
  if (inLava(e.x, e.y)) return [mx, my];
  const L = e.r + 26, side = e.steer || 1;
  for (const a of [0, .6, -.6, 1.2, -1.2, 1.8, -1.8]) {
    const t = a * side, c = Math.cos(t), s = Math.sin(t), nx = mx * c - my * s, ny = mx * s + my * c;
    if (!badStep(e.x + nx * L, e.y + ny * L, e.r)) { if (a < 0) e.steer = -side; return [nx, ny]; }
  }
  return [0, 0];
}

export function updateEnemies(dt: number): void {
  const P = W.P, zone = ZONES[S.zone];
  updateOrbs(dt);
  for (const t of W.TE) t.t -= dt;
  resolveTele();
  const decay = Math.exp(-6 * dt);
  for (const e of W.E) {
    if (e.trouble) continue;
    tickStatus(e, dt, true);
    const dx = P.x - e.x, dy = P.y - e.y, d = Math.hypot(dx, dy) || 1;
    if (!e.aggro && d < (e.tier === 'boss' ? 460 : 360) && P.hp > 0) { e.aggro = true; for (const o of W.E) if (!o.trouble && Math.hypot(o.x - e.x, o.y - e.y) < 180) o.aggro = true; }
    if (e.aggro && d > 1300) e.aggro = false;
    const f = speedFactor(e, true);
    let mx = 0, my = 0;
    if (e.aggro && P.hp > 0) {
      const a = e.def.attacks[e.atkIdx % e.def.attacks.length];
      const want = Math.min(a.range * .6, 220);
      if (d > want) { mx = dx / d; my = dy / d; } else if (d < want * .5) { mx = -dx / d * .5; my = -dy / d * .5; }
      e.cd -= dt * (f > 0 ? 1 : 0) * (e.st.frost > 0 && M('frost', 'Numb') ? .75 : 1);
      if (e.cd <= 0 && d < a.range + 20 && e.stun <= 0 && e.frozen <= 0) {
        attack(e, a); e.cd = a.cd * (e.tier === 'boss' ? .8 : .9) * (.85 + Math.random() * .3); e.atkIdx++;
      }
    } else {
      // Drift back home when not fighting.
      const hx = e.hx - e.x, hy = e.hy - e.y, hd = Math.hypot(hx, hy);
      if (hd > 20) { mx = hx / hd * .5; my = hy / hd * .5; }
    }
    if (mx || my) [mx, my] = steer(e, mx, my);
    e.x += mx * e.sp * f * dt + e.kx * dt; e.y += my * e.sp * f * dt + e.ky * dt;
    // On ice, a push carries a creature far: blow them across the lake.
    const d2 = onIce(e.x, e.y) ? Math.exp(-1.3 * dt) : decay; e.kx *= d2; e.ky *= d2;
    pushOut(e);
    e.x = Math.max(e.r, Math.min(zone.w - e.r, e.x)); e.y = Math.max(e.r, Math.min(zone.h - e.r, e.y));
    lavaBurn(e, dt);
  }
  const alive: Enemy[] = [];
  for (const e of W.E) { if (e.hp > 0) alive.push(e); else enemyDied(e); }
  W.E = alive;
}

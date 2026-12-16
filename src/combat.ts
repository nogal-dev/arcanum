import { troubleHit } from './troubles';
import type { El, Ent, Enemy, Form, Mods, ComboDef } from './types';
import { ELEMENTS, BASE_ELS, comboFor, COMBO_REVEALS, def, CONTROL, CC_KINDS, type CC } from './data/magic';
import { S, M, gain, toast, charStat, gainCharXp, save, reveal, landmark, unlocked, levelOf, infTier, selfCombo, raceFx } from './state';
import { W, ring, line, txt, after, enemiesNear, nearestEnemy } from './world';
import { questKill } from './quests';
import { SEALS } from './data/world';
import { inLava } from './solids';

const BASE_STATUS: Record<El, number> = { fire: 3, earth: 1.5, wind: 1.5, water: 4, frost: 3, lightning: 3, steel: 4, plant: 1.5, steam: 3, sand: 3 };

/** Optional extra for a hit: skip procs to avoid chains of procs triggering each other. */
export interface HitOpts { noProc?: boolean; form?: Form; noStatus?: boolean }

// ---------- damage ----------
function takenMult(t: Ent, byPlayer: boolean): number {
  let m = 1;
  // Status strength (t.mag) scales each status's main number.
  if (t.st.lightning > 0) m *= 1 + (byPlayer && M('lightning', 'Conduit') ? .5 : .25) * t.mag.lightning;
  if (t.st.steel > 0) m *= 1 + (byPlayer && M('steel', 'Sunder') ? .3 : .1) * t.mag.steel;
  if (byPlayer && t.st.water > 0 && M('water', 'Conductive')) m *= 1.15;
  if (byPlayer && t.st.earth > 0 && M('earth', 'Mountain')) m *= 1.25;
  if (byPlayer && t.st.earth > 0 && S.seals.includes('stone')) m *= 1.15;
  if (t.st.sand > 0) m *= 1 + .1 * t.mag.sand + (byPlayer ? t.erode : 0);
  if (byPlayer && t.st.water > 0 && S.seals.includes('tides')) m *= 1.1;
  if (byPlayer && t.st.plant > 0 && M('plant', 'Bramble')) m *= 1.2;
  if (byPlayer && t.st.frost > 0 && M('frost', 'Shiver')) m *= 1.15;
  if (byPlayer && t.st.wind > 0 && S.seals.includes('gales')) m *= 1.15;
  return m;
}

/** Deal damage to any entity after its vulnerabilities. Returns the damage done. */
export function deal(t: Ent, amount: number, c: string, byPlayer: boolean, shareWeb = true): number {
  if (t.hp <= 0 || (t as Enemy).trouble) return 0;
  let v = amount * takenMult(t, byPlayer);
  if (t.team === 'player') {
    const P = W.P;
    if (P.iframes > 0) return 0;
    if (Math.random() < charStat('dodge')) { txt(P.x, P.y - 18, 'Evaded', '#cfe'); return 0; }
    v *= 1 - charStat('armor') - (S.seals.includes('stone') ? .1 : 0) - (W.aura.r > 0 && M('aura', 'Ward') ? .15 : 0) - (W.sanct > 0 ? .3 : 0);
    const ms = charStat('manaShield');
    if (ms > 0) { const fromMana = Math.min(P.mana, v * ms); P.mana -= fromMana; v -= fromMana; }
  }
  t.hp -= v;
  txt(t.x + Math.random() * 14 - 7, t.y - t.r - 4, String(Math.round(v)), t.team === 'player' ? '#ff8080' : c);
  if (t.team === 'player') W.shake = Math.max(W.shake, Math.min(.35, .08 + v / t.max));
  if (shareWeb && byPlayer && t.web > 0) {
    for (const o of W.E) if (o !== t && o.web > 0 && o.webId === t.webId) deal(o, v * .2, '#b9a8ff', true, false);
  }
  return v;
}

export function speedFactor(e: Ent, byPlayerMilestones: boolean): number {
  if (e.stun > 0 || e.frozen > 0 || e.st.plant > 0) return 0;
  let f = 1;
  if (e.held > 0) f *= .25;
  if (e.st.frost > 0) f *= 1 - Math.min(.8, (byPlayerMilestones && M('frost', 'Chill') ? .4 : .25) * e.mag.frost);
  if (e.st.water > 0 && byPlayerMilestones && M('water', 'Undertow')) f *= .75;
  if (e.st.earth > 0 && byPlayerMilestones && M('earth', 'Anchor')) f *= .6;
  if (e.st.sand > 0) f *= 1 - Math.min(.8, (byPlayerMilestones && M('sand', 'Quicksand') ? .4 : .15) * e.mag.sand);
  if (e.st.steam > 0 && byPlayerMilestones && M('steam', 'Choke')) f *= .75;
  return f;
}

function push(e: Ent, fx: number, fy: number, force: number): void {
  const dx = e.x - fx, dy = e.y - fy, d = Math.hypot(dx, dy) || 1, k = control(e, 'move');
  e.kx += dx / d * force * k; e.ky += dy / d * force * k;
}

// ---------- control on strong creatures (CONTROL in data/magic.ts) ----------
/**
 * How much of a control effect lands on t: all of it on the player and on normal creatures; less on elites and bosses,
 * and less each time that kind lands, until it fades. weight: how much this one counts toward the resistance
 * (1 for a stun or a shove; per-frame pulls pass their dt).
 */
export function control(t: Ent, kind: CC, weight = 1): number {
  if (t.team !== 'enemy') return 1;
  const e = t as Enemy;
  if (e.tier === 'normal' || e.trouble) return 1;
  const c = CONTROL[e.tier], res = e.ccRes ??= { stun: 0, freeze: 0, root: 0, move: 0 };
  const k = (kind === 'move' ? c.moveTake : c.take) * (1 - res[kind]);
  res[kind] = Math.min(c.cap, res[kind] + c.step * weight * (kind === 'move' ? .5 : 1));
  if (kind !== 'move' && weight >= 1 && k < .2 && W.time - (e.resistTxt ?? -9) > 1.5) { e.resistTxt = W.time; txt(e.x, e.y - e.r - 20, 'Resists', '#cfc9ef'); }
  return k;
}
/** Stun, freeze or root an enemy (or the player) for s seconds, after its resistance. */
export const stunE = (t: Ent, s: number): void => { t.stun = Math.max(t.stun, s * control(t, 'stun')); };
export const freezeE = (t: Ent, s: number): void => { t.frozen = Math.max(t.frozen, s * control(t, 'freeze')); };
export const rootE = (t: Ent, s: number): void => { t.st.plant = Math.max(t.st.plant, s * control(t, 'root')); };
/** Shove t by (fx, fy), after its resistance. */
export const shove = (t: Ent, fx: number, fy: number, weight = 1): void => { const k = control(t, 'move', weight); t.kx += fx * k; t.ky += fy * k; };

// ---------- statuses ----------
/** How many stacks of burning you can keep on an enemy: 3 to start, +1 at fire mastery 10, 20 and 30, +3 with Stoke. */
export const burnMax = (): number => 3 + [10, 20, 30].filter(L => levelOf('fire') >= L).length + (M('fire', 'Stoke') ? 3 : 0);
export function applyStatus(t: Ent, el: El, hitDmg: number, mods: Mods | null, byPlayer: boolean, fromX: number, fromY: number, infused = false): void {
  // A status applied through an infusion only gets the milestones the spell carries.
  const pm = (id: El, n: string) => byPlayer && M(id, n) && (!infused || !!mods?.carry?.includes(n));
  let dur = BASE_STATUS[el] * (1 + (mods?.statusDur || 0));
  const str = 1 + (mods?.statusStr || 0);
  t.mag[el] = t.st[el] > 0 ? Math.max(t.mag[el], str) : str;
  if (el === 'fire') {
    // Burning does not depend on how hard the hit was: each fire hit adds stacks, and each stack burns for a set amount
    // that grows with your fire mastery and damage bonuses. Slow heavy spells add no more than fast light ones.
    if (pm('fire', 'Kindling')) dur *= 1.5;
    const maxStacks = !byPlayer ? 3 : burnMax();
    const perStack = byPlayer
      ? 3 * (1 + (mods?.dmg || 0)) * (1 + .03 * levelOf('fire')) * (pm('fire', 'Inferno') ? 1.6 : 1) * (S.seals.includes('embers') ? 1.2 : 1)
      : Math.max(.5, t.max * .006);
    t.burnDps = Math.max(t.st.fire > 0 ? t.burnDps : 0, perStack * str);
    t.burnStacks = Math.min(maxStacks, (t.st.fire > 0 ? t.burnStacks : 0) + (pm('fire', 'Flashpoint') ? 2 : 1));
  } else if (el === 'earth') {
    // Earth staggers instead of pushing: a short stun, then a fixed 1.5 seconds before earth can stun the same target again.
    // Status duration only lengthens the Staggered status (combos, staggered milestones, open armour), never this cooldown.
    if (t.stunCd <= 0) {
      t.stunCd = 1.5;
      const stun = (t.team === 'player' ? .2 : .4) * str * (pm('earth', 'Heavy') ? 1.5 : 1);
      stunE(t, stun);
      if (pm('earth', 'Tremor')) for (const o of enemiesNear(t.x, t.y, 70)) if (o !== t) stunE(o, stun * .6);
    }
    if (pm('earth', 'Petrify')) {
      t.stagHits = t.stagHits.filter(h => W.time - h < 5); t.stagHits.push(W.time);
      if (t.stagHits.length >= 3) { stunE(t, 2); t.stagHits = []; txt(t.x, t.y - 30, 'Petrified', ELEMENTS.earth.c, true); }
    }
  } else if (el === 'wind') {
    push(t, fromX, fromY, 110 * str * (pm('wind', 'Gust') ? 1.6 : 1));
    if (pm('wind', 'Updraft')) stunE(t, .4);
  } else if (el === 'water') {
    // Each soak on an already soaked target adds a layer, up to 3.
    t.soak = t.st.water > 0 ? Math.min(3, t.soak + 1) : 1;
    if (pm('water', 'Drench')) dur *= 2;
    if (byPlayer && S.seals.includes('tides')) dur *= 1.5;
  } else if (el === 'frost') {
    if (pm('frost', 'Deep freeze')) {
      t.chillN++;
      if (t.chillN >= 3) { t.chillN = 0; freezeE(t, 1.5 * (pm('frost', 'Permafrost') ? 1.5 : 1)); txt(t.x, t.y - 30, 'Frozen', ELEMENTS.frost.c, true); }
    }
  } else if (el === 'lightning') {
    if (pm('lightning', 'Charged')) dur *= 1.5;
    if (pm('lightning', 'Jolt') && t.st.lightning > 0) stunE(t, .2);
  } else if (el === 'steam') {
    if (pm('steam', 'Haze')) dur *= 1.5;
    if (pm('steam', 'Humid')) t.st.water = Math.max(t.st.water, 3);
    t.steamDps = Math.max(t.st.steam > 0 ? t.steamDps : 0, hitDmg * .25 * str * (pm('steam', 'Blister') ? 1.4 : 1));
  } else if (el === 'sand') {
    if (pm('sand', 'Grit')) dur *= 1.5;
    if (pm('sand', 'Bury') && t.st.sand > 0) stunE(t, .3);
    t.sandDps = pm('sand', 'Abrasion') ? Math.max(t.st.sand > 0 ? t.sandDps : 0, hitDmg * .2 * str) : 0;
  } else if (el === 'steel') {
    if (pm('steel', 'Rend')) t.bleedDps = Math.max(t.st.steel > 0 ? t.bleedDps : 0, hitDmg * .25 * str);
  } else if (el === 'plant') {
    if (pm('plant', 'Overgrowth')) dur *= 1.5;
    // Roots have no number to scale, so status strength makes them hurt: 1 damage per second for every 10% strength.
    t.rootDps = (pm('plant', 'Thorns') ? hitDmg * .3 * str : 0) + 10 * (str - 1);
    // plant's status is a root: strong creatures resist it like any other control
    dur *= control(t, 'root');
  }
  t.st[el] = Math.max(t.st[el], dur);
}

// ---------- combos ----------
const COMBO_POWER: Record<string, number> = { steam: 1.6, forge: 1.3, overload: 1.8, entangle: .8, freeze: 1.2, sandstorm: .7 };
function react(cb: ComboDef, e: Enemy, hitDmg: number, mods: Mods): void {
  if (!S.found[cb.id]) { S.found[cb.id] = true; toast(`Combo discovered: ${cb.name}. ${cb.desc}`, cb.c); if (COMBO_REVEALS[cb.id]) reveal(COMBO_REVEALS[cb.id]); save(); }
  gain(cb.a, 1.5); gain(cb.b, 1.5);
  if (landmark('harmony')) W.P.mana = Math.min(W.P.maxMana, W.P.mana + 5);
  const d = hitDmg * COMBO_POWER[cb.id] * (1 + mods.combo);
  txt(e.x, e.y - 34, cb.name + '!', cb.c, true);
  switch (cb.id) {
    case 'steam': ring(e.x, e.y, 80, cb.c, .45); for (const o of enemiesNear(e.x, e.y, 80)) deal(o, d, cb.c, true); break;
    case 'forge': ring(e.x, e.y, 80, cb.c, .45); for (const o of enemiesNear(e.x, e.y, 80)) { deal(o, d, cb.c, true); o.st.steel = Math.max(o.st.steel, 4); } break;
    case 'overload': ring(e.x, e.y, 85, cb.c, .45); for (const o of enemiesNear(e.x, e.y, 85)) { deal(o, d, cb.c, true); push(o, e.x, e.y, 320); } break;
    case 'entangle': ring(e.x, e.y, 80, cb.c, .45); for (const o of enemiesNear(e.x, e.y, 80)) { deal(o, d, cb.c, true); rootE(o, 2); } break;
    case 'freeze': ring(e.x, e.y, 36, cb.c, .45); deal(e, d, cb.c, true); freezeE(e, 2); break;
    case 'sandstorm': ring(e.x, e.y, 110, cb.c, .5); for (const o of enemiesNear(e.x, e.y, 110)) { deal(o, d, cb.c, true); o.cd = Math.max(o.cd, 2.5); stunE(o, .4); } break;
  }
}

// ---------- the player's spells hitting enemies ----------
/** An armoured boss is open while staggered, stunned or frozen, and for 3 seconds out of every 12 when it cracks by itself. */
export const armourOpen = (e: Enemy): boolean => e.st.earth > 0 || e.stun > 0 || e.frozen > 0 || W.time % 12 < 3;
/** One player spell of element `el` hitting enemy `e` for `base` damage before modifiers. */
export function hitEnemy(e: Enemy, base: number, el: El, mods: Mods, opts: HitOpts = {}): void {
  if (e.hp <= 0) return;
  // not a creature: a trouble in the world, which reacts to the element instead
  if (e.trouble) { troubleHit(e, base * (1 + mods.dmg), el, opts.form || null); return; }
  // The infusion this hit carries: its element, and which of that element's milestones also run on this spell.
  const inf = mods.inf && mods.inf !== el ? mods.inf : null, carry = mods.carry || [];
  const hm = (x: El, n: string): boolean => (el === x && M(x, n)) || (inf === x && carry.includes(n) && M(x, n));
  // Hitting one creature alerts its whole pack.
  if (!e.aggro) for (const o of enemiesNear(e.x, e.y, 260)) o.aggro = true;
  e.aggro = true;
  let d = base * (1 + mods.dmg);
  if (el === 'earth') d *= 1.3;
  // "+X% damage to Burning enemies": only the status of this spell's own element
  if (e.st[el] > 0) d *= 1 + mods.vsStatus;
  if (e.st.fire > 0 && hm('fire', 'Searing')) d *= 1.2;
  if (e.hp >= e.max && hm('steel', 'Honed')) d *= 1.2;
  if (el === 'earth' && e.st.frost > 0 && M('frost', 'Brittle')) d *= 1.25;
  if ((e.stun > 0 || e.frozen > 0) && hm('earth', 'Crush')) d *= 1.4;
  if (hm('earth', 'Boulder') && !opts.noProc && ++W.counters.earthHits % 4 === 0) { d *= 3; txt(e.x, e.y - 30, 'Boulder', ELEMENTS.earth.c, true); }
  // Water's own payoff: a water hit on an enemy soaked 3 layers deep (2 with Pressure) crashes for 60% more and splashes.
  const crash = el === 'water' && e.st.water > 0 && e.soak >= (M('water', 'Pressure') ? 2 : 3);
  if (crash) { d *= 1 + .6 * (1 + mods.statusStr); e.soak = 0; }
  if (e.st.plant > 0 && hm('plant', 'Strangle')) d *= 1.4;
  if ((el === 'fire' || el === 'water') && e.st.steam > 0 && M('steam', 'Searing mist')) d *= 1.15;
  if (e.st.steam > 0 && hm('steam', 'Superheated')) d *= 1.3;
  let critChance = mods.crit;
  if (e.st.fire > 0 && hm('fire', 'Cauterize')) critChance += .25;
  if (hm('wind', 'Shear')) critChance += .2;
  if ((hm('steel', 'Keen edge')) || (hm('lightning', 'Static')) || (hm('sand', 'Sandblast'))) critChance += .15;
  const crit = Math.random() < critChance;
  if (e.def.armored && !armourOpen(e)) { d *= .25; if (Math.random() < .15) txt(e.x, e.y - e.r - 18, 'Armoured: stagger it', '#c99a66'); }
  if (crit) d *= 1.5;
  const wasStaggered = e.st.earth > 0, wasBurning = e.st.fire > 0;
  const done = deal(e, d, crit ? '#fff' : ELEMENTS[el].c, true);
  if (crash) {
    txt(e.x, e.y - 30, 'Crash', ELEMENTS.water.c, true); ring(e.x, e.y, 64, ELEMENTS.water.c, .4);
    for (const o of enemiesNear(e.x, e.y, 64)) if (o !== e) { deal(o, done * .4, ELEMENTS.water.c, true); o.st.water = Math.max(o.st.water, BASE_STATUS.water); o.soak = Math.max(o.soak, 1); }
  }
  gain(el, .25); if (opts.form) gain(opts.form, .25);

  // Convergence: this spell also carries a random other base element.
  if (W.converge > 0 && !opts.noProc && BASE_ELS.includes(el)) {
    const others = BASE_ELS.filter(b => b !== el), extra = others[Math.floor(Math.random() * others.length)];
    e.st[extra] = Math.max(e.st[extra], .1);
  }
  // Combo: two base elements' statuses meeting on one enemy. A hit that leaves no status (a ball's splash, a cone)
  // sets none off; milestones that spread statuses to the splash will (fire's burn on the splash, for example).
  let reacted = false;
  if (BASE_ELS.includes(el) && !opts.noStatus) for (const other of BASE_ELS) {
    if (other === el || e.st[other] <= 0) continue;
    if (other === inf && !selfCombo(el, inf)) continue;
    const cb = comboFor(el, other);
    if (!cb) continue;
    e.st[other] = 0; if (other === 'water') e.soak = 0; react(cb, e, done, mods); reacted = true; break;
  }
  if (!reacted && !opts.noStatus) applyStatus(e, el, done, mods, true, W.P.x, W.P.y);
  if (inf && e.hp > 0) {
    // The infused element leaves its status: a chance at tier 1, always at tier 2, at full strength at tier 3.
    const tier = infTier(inf);
    if (tier >= 2 || Math.random() < .3) applyStatus(e, inf, done * (tier >= 3 ? 1 : .5), mods, true, W.P.x, W.P.y, true);
  }
  if (opts.noProc) return;

  // Milestones that trigger on hit.
  if (wasStaggered && hm('earth', 'Quake')) { ring(e.x, e.y, 70, ELEMENTS.earth.c, .3); for (const o of enemiesNear(e.x, e.y, 70)) if (o !== e) deal(o, done * .3, ELEMENTS.earth.c, true); }
  if (wasBurning && hm('fire', 'Backdraft') && ++W.counters.backdraft % 5 === 0) explode(e);
  if (hm('water', 'Splash')) for (const o of enemiesNear(e.x, e.y, 60)) if (o !== e) o.st.water = Math.max(o.st.water, 3);
  if (hm('water', 'Current')) { const dx = W.P.x - e.x, dy = W.P.y - e.y, dd = Math.hypot(dx, dy) || 1; shove(e, dx / dd * 180, dy / dd * 180); }
  if (hm('water', 'Geyser') && ++W.counters.geyser % 7 === 0) { ring(e.x, e.y, 40, ELEMENTS.water.c, .4); line(e.x, e.y + 20, e.x, e.y - 60, ELEMENTS.water.c, 10, .35); deal(e, base * 1.5 * (1 + mods.dmg), ELEMENTS.water.c, true); }
  if (wasStaggered && hm('earth', 'Aftershock')) after(.5, () => { if (e.hp > 0) { ring(e.x, e.y, 26, ELEMENTS.earth.c); deal(e, done * .4, ELEMENTS.earth.c, true); } });
  if (hm('steel', 'Shrapnel')) { const o = nearestEnemy(e.x, e.y, 90, [e]); if (o) { line(e.x, e.y, o.x, o.y, ELEMENTS.steel.c, 2); hitEnemy(o, base * .3, 'steel', mods, { noProc: true }); } }
  if (hm('lightning', 'Spark')) { const o = nearestEnemy(e.x, e.y, 100, [e]); if (o) { line(e.x, e.y, o.x, o.y, ELEMENTS.lightning.c, 2); hitEnemy(o, base * .3, 'lightning', mods, { noProc: true }); } }
  if (hm('lightning', 'Thunderclap') && ++W.counters.lightningHits % 5 === 0) {
    line(e.x, e.y - 260, e.x, e.y, ELEMENTS.lightning.c, 5, .3); ring(e.x, e.y, 50, ELEMENTS.lightning.c);
    for (const o of enemiesNear(e.x, e.y, 50)) hitEnemy(o, base * .8, 'lightning', mods, { noProc: true });
  }
  if (hm('water', 'Tidal') && ++W.counters.waterHits % 5 === 0) {
    ring(e.x, e.y, 85, ELEMENTS.water.c, .45);
    for (const o of enemiesNear(e.x, e.y, 85)) hitEnemy(o, base * .5, 'water', mods, { noProc: true });
  }
  if (hm('wind', 'Vortex')) for (const o of enemiesNear(e.x, e.y, 100)) if (o !== e) shove(o, (e.x - o.x) * 4, (e.y - o.y) * 4);
  if (crit && hm('frost', 'Flash freeze')) freezeE(e, M('frost', 'Permafrost') ? 1.5 : 1);
  if (hm('frost', 'Absolute zero') && ++W.counters.frostHits % 10 === 0) { ring(e.x, e.y, 90, ELEMENTS.frost.c, .5); for (const o of enemiesNear(e.x, e.y, 90)) freezeE(o, 1.5); }
  if (hm('steel', 'Lodestone')) for (const o of enemiesNear(e.x, e.y, 110)) if (o !== e) shove(o, (e.x - o.x) * 3, (e.y - o.y) * 3);
  if (hm('steel', 'Guillotine') && e.tier !== 'boss' && e.hp > 0 && e.hp < e.max * .15) { e.hp = 0; txt(e.x, e.y - 30, 'Executed', ELEMENTS.steel.c, true); }
  if (hm('plant', 'Creep')) { const o = nearestEnemy(e.x, e.y, 110, [e]); if (o) { line(e.x, e.y, o.x, o.y, ELEMENTS.plant.c, 2); rootE(o, 1.2); } }
  if (e.st.water > 0 && hm('lightning', 'Arc flash')) for (const o of W.E) if (o !== e && o.hp > 0 && o.st.water > 0 && Math.hypot(o.x - e.x, o.y - e.y) < 160) { line(e.x, e.y, o.x, o.y, ELEMENTS.lightning.c, 2); deal(o, done * .3, ELEMENTS.lightning.c, true); }
  if (hm('sand', 'Dust')) for (const o of enemiesNear(e.x, e.y, 60)) if (o !== e) o.st.sand = Math.max(o.st.sand, 2);
  if (hm('steam', 'Whiteout')) for (const o of enemiesNear(e.x, e.y, 70)) if (o !== e) applyStatus(o, 'steam', done * .5, mods, true, W.P.x, W.P.y);
  if (hm('steam', 'Cloudburst') && ++W.counters.steamHits % 6 === 0) {
    ring(e.x, e.y, 90, ELEMENTS.steam.c, .5);
    for (const o of enemiesNear(e.x, e.y, 90)) { deal(o, base * .8 * (1 + mods.dmg), ELEMENTS.steam.c, true); o.st.steam = Math.max(o.st.steam, 3); o.steamDps = Math.max(o.steamDps, e.steamDps); }
  }
  if (e.st.sand > 0 && M('sand', 'Erosion')) e.erode = Math.min(.3, e.erode + .05);
  if (e.st.plant > 0 && M('plant', 'Sap')) W.P.hp = Math.min(W.P.max, W.P.hp + W.P.max * .01);
}

// ---------- enemy spells hitting the player ----------
/** Facing derived magic only teaches the basics: its real growth comes from practice once it is understood. */
const FACING_CAP = 2;
function learnByFacing(id: El | Form, amount: number): void {
  reveal(id);
  if (def(id).kind === 'derived' && !unlocked(id) && levelOf(id) >= FACING_CAP) return;
  gain(id, amount);
}
/** Enemy magic stopped by your shield. A block in the shield's first 0.2 seconds is a perfect block. */
export function blocked(el: El, form: Form | null): void {
  const s = W.shield, perfect = s.age <= .2;
  const k = 3 * (perfect ? 1.5 : 1) * (1 + charStat('dodgeLearn') + raceFx('dodgeLearn'));
  learnByFacing(el, k); if (form) learnByFacing(form, k);
  W.P.mana = Math.min(W.P.maxMana, W.P.mana + charStat('reflex') + (M('shield', 'Absorb') ? 3 : 0));
  if (M('shield', 'Retort')) W.retort = true;
  if (perfect && M('shield', 'Sanctuary')) W.sanct = 3;
  txt(W.P.x, W.P.y - 26, perfect ? 'Perfect block' : 'Blocked', perfect ? '#ffd76a' : '#cfe', perfect);
}
let dashDodgeAt = -1;
export function hitPlayer(dmg: number, el: El, form: Form | null, from: { x: number; y: number }): void {
  const P = W.P;
  if (P.hp <= 0) return;
  // Dashing through enemy magic counts as dodging it.
  // (At most once per 0.2 s, so an aura or beam ticking on you during a dash does not count many times.)
  if (P.iframes > 0) { if (W.time - dashDodgeAt > .2) { dashDodgeAt = W.time; dodged(el, form, true); } return; }
  // Elements work the same on you, but softer, since a dungeon of one element throws it at you from every side:
  // enemy earth hits 15% harder, and enemy water crashes at 3 layers of soak for 25% more.
  if (el === 'earth') dmg *= 1.15;
  const crash = el === 'water' && P.st.water > 0 && P.soak >= 3;
  if (crash) { dmg *= 1.25; P.soak = 0; txt(P.x, P.y - 30, 'Crash', ELEMENTS.water.c, true); ring(P.x, P.y, 40, ELEMENTS.water.c, .35); }
  const done = deal(P, dmg, ELEMENTS[el].c, false);
  if (done <= 0) return;
  applyStatus(P, el, done, null, false, from.x, from.y);
  // Facing magic teaches it, even magic you cannot cast yet.
  const k = 1.5 * (1 + raceFx('hitLearn'));
  learnByFacing(el, k); if (form) learnByFacing(form, k);
}
/** Called when an enemy spell narrowly misses: dodging teaches more than being hit. */
/** perfect: you dashed through magic that would have hit you, which teaches 50% more than an ordinary dodge. */
export function dodged(el: El, form: Form | null, perfect = false): void {
  const k = 3 * (perfect ? 1.5 : 1) * (1 + charStat('dodgeLearn') + raceFx('dodgeLearn'));
  W.P.mana = Math.min(W.P.maxMana, W.P.mana + charStat('reflex'));
  learnByFacing(el, k); if (form) learnByFacing(form, k);
  txt(W.P.x, W.P.y - 22, perfect ? 'Perfect dodge' : 'Dodged', perfect ? '#ffd76a' : '#cfe', perfect);
}

/**
 * Lava burns whoever stands in it, player or creature: 8% of their health every half second and a fire burn on top.
 * Fire creatures and bosses take a quarter of that. Dashing over it is safe. Pushing creatures in (wind, knockback) is fair play.
 */
export function lavaBurn(t: Ent, dt: number): void {
  if (t.hp <= 0 || !inLava(t.x, t.y) || (t.team === 'player' && W.P.iframes > 0)) { t.lavaT = Math.max(0, t.lavaT - dt); return; }
  t.lavaT -= dt;
  if (t.lavaT > 0) return;
  t.lavaT = .5;
  let k = .08;
  if (t.team !== 'player') { const e = t as Enemy; if (e.def.attacks.some(a => a.el === 'fire')) k *= .25; if (e.tier === 'boss') k *= .25; }
  const done = deal(t, t.max * k, ELEMENTS.fire.c, false);
  if (done > 0) { applyStatus(t, 'fire', done, null, false, t.x, t.y); ring(t.x, t.y, t.r + 10, '#ff7a2a', .25); }
  if (t.team === 'player' && done > 0 && W.time - lavaWarnAt > 6) { lavaWarnAt = W.time; txt(t.x, t.y - 34, 'Lava!', '#ff7a2a', true); }
}
let lavaWarnAt = -99;

// ---------- deaths ----------
export function enemyDied(e: Enemy): void {
  S.kills++;
  const diff = S.lvl - e.lvl, scale = diff > 3 ? .3 : diff > 1 ? .7 : 1;
  gainCharXp(Math.round(e.def.xp * (1 + e.lvl * .35) * scale * (e.tier === 'elite' ? 2.5 : 1)));
  ring(e.x, e.y, e.r + 8, e.def.c, .3);
  questKill(e);
  if (e.tier === 'boss') W.bossDown[e.def.id] = true;
  for (const [id, seal] of Object.entries(SEALS)) if (seal.boss === e.def.id) {
    if (!S.seals.includes(id)) {
      S.seals.push(id); gain(seal.el as El, 150);
      toast(`${seal.name} earned: ${seal.desc}`, '#ffd76a'); toast(`A surge of ${ELEMENTS[seal.el as El].name.toLowerCase()} understanding.`, ELEMENTS[seal.el as El].c);
    } else gain(seal.el as El, 35);
    save();
  }
  const near = (r: number) => enemiesNear(e.x, e.y, r).filter(o => o !== e);
  const ref = Math.max(10, e.max * .08);
  if (e.st.fire > 0 && M('fire', 'Combustion')) explode(e);
  if (e.st.fire > 0 && S.seals.includes('embers')) { const o = nearestEnemy(e.x, e.y, 160, [e]); if (o) { line(e.x, e.y, o.x, o.y, ELEMENTS.fire.c, 2); o.st.fire = Math.max(o.st.fire, 3); o.burnDps = Math.max(o.burnDps, e.burnDps); o.burnStacks = Math.max(1, o.burnStacks); } }
  if (e.st.earth > 0 && M('earth', 'Fault line')) {
    const o = nearestEnemy(e.x, e.y, 260, [e]);
    if (o) { line(e.x, e.y, o.x, o.y, ELEMENTS.earth.c, 8, .4); for (const t of W.E) if (t !== e && t.hp > 0 && pointNearLine(t, e, o)) deal(t, ref * 2, ELEMENTS.earth.c, true); }
  }
  if (e.st.plant > 0 && M('plant', 'Bloom')) W.P.hp = Math.min(W.P.max, W.P.hp + W.P.max * .04);
  if (e.st.steam > 0 && M('steam', 'Lingering cloud')) { ring(e.x, e.y, 80, ELEMENTS.steam.c); for (const o of near(80)) { o.st.steam = Math.max(o.st.steam, 3); o.steamDps = Math.max(o.steamDps, e.steamDps); } }
  if (e.st.sand > 0 && M('sand', 'Sandglass')) { ring(e.x, e.y, 100, ELEMENTS.sand.c); for (const o of near(100)) o.st.sand = Math.max(o.st.sand, 2); }
  if (e.st.lightning > 0 && M('lightning', 'Discharge')) { ring(e.x, e.y, 75, ELEMENTS.lightning.c, .4); for (const o of near(75)) deal(o, ref * 2, ELEMENTS.lightning.c, true); }
  if (e.st.water > 0 && M('water', 'Healing tide')) W.P.hp = Math.min(W.P.max, W.P.hp + W.P.max * .03);
  if (e.st.water > 0 && M('water', 'Riptide')) { ring(e.x, e.y, 90, ELEMENTS.water.c); for (const o of near(90)) o.st.water = Math.max(o.st.water, 4); }
  if (e.st.plant > 0 && M('plant', 'Spores')) { ring(e.x, e.y, 90, ELEMENTS.plant.c); for (const o of near(90)) rootE(o, 1.5); }
  if (e.st.plant > 0 && M('plant', 'Grove')) W.SU.push({ kind: 'sapling', x: e.x, y: e.y, t: 8, el: 'plant', dmg: ref, cd: 0 });
  if (e.frozen > 0 && M('frost', 'Glacial')) { ring(e.x, e.y, 75, ELEMENTS.frost.c); for (const o of near(75)) deal(o, ref * 2, ELEMENTS.frost.c, true); }
  if (e.st.steel > 0 && M('steel', 'Bladestorm')) for (let i = 0; i < 4; i++) {
    const a = i * Math.PI / 2 + Math.PI / 4;
    W.PR.push({ team: 'player', x: e.x, y: e.y, vx: Math.cos(a) * 420, vy: Math.sin(a) * 420, life: .7, el: 'steel', form: 'ball', dmg: ref * 1.5, r: 5, pierce: 1, hit: [e], child: true, bounce: 0, homing: false, mods: null, near: 9e9, fall: 1, scatter: -1, splitImpact: false, sr: 0 });
  }
}
/** A burning enemy bursts, burning damage around it. */
function explode(e: Enemy): void {
  const ref = Math.max(10, e.max * .08);
  ring(e.x, e.y, 70, ELEMENTS.fire.c, .4); txt(e.x, e.y - 30, 'Combustion', ELEMENTS.fire.c, true);
  for (const o of enemiesNear(e.x, e.y, 70)) if (o !== e) deal(o, e.burnDps * e.burnStacks * 2 + ref, ELEMENTS.fire.c, true);
}
function pointNearLine(t: Ent, a: Ent, b: Ent): boolean {
  const dx = b.x - a.x, dy = b.y - a.y, L = Math.hypot(dx, dy) || 1;
  const u = ((t.x - a.x) * dx + (t.y - a.y) * dy) / (L * L), d = Math.abs((t.x - a.x) * dy - (t.y - a.y) * dx) / L;
  return u >= 0 && u <= 1.1 && d < 22 + t.r;
}

// ---------- per-frame status upkeep ----------
let wildT = 0, stormT = 0;
export function tickStatus(t: Ent, dt: number, byPlayerMilestones: boolean): void {
  t.held = Math.max(0, t.held - dt);
  const burning = t.st.fire > 0;
  if (burning) t.hp -= t.burnDps * t.burnStacks * dt * (t.team === 'enemy' ? takenMult(t, true) : 1);
  if (t.st.plant > 0 && t.rootDps > 0) t.hp -= t.rootDps * dt;
  if (t.st.steam > 0) t.hp -= t.steamDps * dt;
  if (t.st.steel > 0) t.hp -= t.bleedDps * dt; else t.bleedDps = 0;
  if (t.st.sand > 0) t.hp -= t.sandDps * dt; else t.erode = 0;
  if (t.frozen > 0 && byPlayerMilestones && M('frost', 'Frostbite')) t.hp -= Math.max(4, t.max * .03) * dt;
  for (const k in t.st) { const el = k as El; t.st[el] = Math.max(0, t.st[el] - dt); }
  // When burning runs out, stacks fall off one per second instead of all at once.
  if (burning && t.st.fire <= 0 && t.burnStacks > 1) { t.burnStacks--; t.st.fire = 1; }
  if (burning && t.st.fire <= 0 && t.team === 'enemy' && t.hp > 0 && byPlayerMilestones && M('fire', 'Embers')) {
    // Burning that runs out jumps to two nearby enemies.
    W.E.filter(o => o !== t && o.hp > 0 && o.st.fire <= 0 && Math.hypot(o.x - t.x, o.y - t.y) < 120).slice(0, 2)
      .forEach(o => { line(t.x, t.y, o.x, o.y, ELEMENTS.fire.c, 2); o.st.fire = 3; o.burnDps = t.burnDps; o.burnStacks = 1; });
  }
  if (t.st.fire <= 0) t.burnStacks = 0;
  const cr = (t as Enemy).ccRes;
  if (cr) { const c = CONTROL[(t as Enemy).tier as 'elite' | 'boss']; for (const k of CC_KINDS) cr[k] = Math.max(0, cr[k] - c.decay * dt); }
  t.stunCd = Math.max(0, t.stunCd - dt); t.stun = Math.max(0, t.stun - dt); t.frozen = Math.max(0, t.frozen - dt); t.web = Math.max(0, t.web - dt);
}
export function tickWorldEffects(dt: number): void {
  wildT += dt; stormT += dt;
  if (wildT >= 2) {
    wildT = 0;
    if (M('fire', 'Wildfire')) for (const e of W.E.filter(e => e.hp > 0 && e.st.fire > 0)) {
      const o = W.E.find(o => o !== e && o.hp > 0 && o.st.fire <= 0 && Math.hypot(o.x - e.x, o.y - e.y) < 110);
      if (o) { line(e.x, e.y, o.x, o.y, ELEMENTS.fire.c, 2); o.st.fire = 3; o.burnDps = e.burnDps; o.burnStacks = 1; }
    }
  }
  if (stormT >= 1) {
    stormT = 0;
    if (M('lightning', 'Storm')) {
      const sh = W.E.filter(e => e.hp > 0 && e.st.lightning > 0);
      for (let i = 0; i < sh.length; i++) for (let j = i + 1; j < sh.length; j++) {
        const a = sh[i], b = sh[j];
        if (Math.hypot(a.x - b.x, a.y - b.y) < 110) { line(a.x, a.y, b.x, b.y, ELEMENTS.lightning.c, 2); deal(a, Math.max(4, a.max * .03), ELEMENTS.lightning.c, true); deal(b, Math.max(4, b.max * .03), ELEMENTS.lightning.c, true); }
      }
    }
  }
}

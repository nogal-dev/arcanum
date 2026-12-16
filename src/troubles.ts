// Troubles in the world, solved with magic (see data/troubles.ts). While one is active it has a stand-in creature in
// W.E, so every spell form reaches it the way it reaches enemies; hitEnemy hands those hits to troubleHit instead.
import type { El, Enemy, Form } from './types';
import { TROUBLES, KINDS, GOOD_FITS, REWARD, FIT_NAME, type TroubleDef } from './data/troubles';
import { ELEMENTS, ELS } from './data/magic';
import { ZONES } from './data/world';
import { S, save, toast, gain, gainCharXp, unlocked } from './state';
import { W, txt, ring, blankEnt } from './world';

export interface Trouble {
  def: TroubleDef; v: number; down: number; ent: Enemy;
  /** How much each element helped (positive) or hurt (negative), and which forms carried it. */
  did: Partial<Record<El, number>>; forms: Partial<Record<Form, number>>; touched: El[];
  /** Seconds since it was solved (for the last puffs of steam), or -1. */
  after: number;
}
const kindOf = (d: TroubleDef) => KINDS[d.kind];
/** Can you do something useful about it? A trouble waits until you know at least one element that helps. */
const canHelp = (d: TroubleDef) => ELS.some(e => unlocked(e) && GOOD_FITS.includes(kindOf(d).fit[e]));
function standIn(d: TroubleDef): Enemy {
  return {
    team: 'enemy', x: d.x, y: d.y, r: d.r, hp: 1e9, max: 1e9, sp: 0, ...blankEnt(),
    def: { id: 'trouble', name: d.name, c: '#000', r: d.r, sp: 0, hp: 1e9, dmg: 0, xp: 0, attacks: [] },
    lvl: 0, cd: 1e9, aggro: true, hx: d.x, hy: d.y, tier: 'normal', name: d.name, dmg: 0, atkIdx: 0, trouble: d.id,
  };
}
/** A lost one shows its ruins for a while, until it can happen again. */
export const ruined = (d: TroubleDef): boolean => { const st = S.troubles?.[d.id]; return !!st && st.state === 'lost' && (S.played || 0) - st.at < d.again; };

/** Every frame: start a trouble when you come near one that is waiting, and run the active one. */
export function updateTroubles(dt: number): void {
  const t = W.trouble;
  if (!t) {
    for (const d of TROUBLES) {
      if (d.zone !== S.zone) continue;
      const st = S.troubles?.[d.id];
      if (st?.state === 'done' || ruined(d) || !canHelp(d)) continue;
      if (Math.hypot(W.P.x - d.x, W.P.y - d.y) > 900) continue;
      const ent = standIn(d), k = kindOf(d);
      W.trouble = { def: d, v: k.start, down: 0, ent, did: {}, forms: {}, touched: [], after: -1 };
      W.E.push(ent);
      const who = ZONES[d.zone].npcs.find(n => n.id === d.who);
      toast(`${who?.name || 'Someone'}: ${d.cry}`, '#ff9a4a');
      break;
    }
    return;
  }
  if (t.after >= 0) { t.after += dt; if (t.after > 4) W.trouble = null; return; }
  const k = kindOf(t.def);
  t.v = Math.min(100, t.v + k.grow * dt);
  if (t.v >= 100) { t.down += dt; if (t.down >= k.grace) lose(t); }
  else t.down = Math.max(0, t.down - dt * 2);
}
/** A spell reached the trouble. */
export function troubleHit(e: Enemy, dmg: number, el: El, form: Form | null): void {
  const t = W.trouble;
  if (!t || t.ent !== e || t.after >= 0) return;
  const k = kindOf(t.def), dv = k.react[el] * dmg / 25;
  t.v = Math.max(0, Math.min(100, t.v + dv));
  t.did[el] = (t.did[el] || 0) - dv;
  if (form && dv < 0) t.forms[form] = (t.forms[form] || 0) - dv;
  const hx = t.def.x + (Math.random() - .5) * t.def.area[2] * .6, hy = t.def.y + (Math.random() - .5) * t.def.area[3] * .6;
  ring(hx, hy, 26, dv < 0 ? ELEMENTS[el].c : '#ff7a3d', .3);
  if (!t.touched.includes(el)) {
    // The first time each element touches it, say what it does: that is how the player learns the world.
    t.touched.push(el);
    txt(t.def.x, t.def.area[1] - 96, k.line[el], dv < 0 ? ELEMENTS[el].c : '#ff9a7a', true);
    const note = `${k.id}:${el}`;
    // Finding out what an element does to it teaches a little, even when it makes things worse.
    if (!(S.notes || []).includes(note)) { S.notes = [...(S.notes || []), note]; gain(el, 4, false); save(); }
  }
  if (t.v <= 0) solve(t);
}
function solve(t: Trouble): void {
  const k = kindOf(t.def);
  // The element that did most of the work decides the fit.
  const best = (Object.entries(t.did) as [El, number][]).filter(([, v]) => v > 0).sort((a, b) => b[1] - a[1])[0]?.[0] || 'water';
  const fit = GOOD_FITS.includes(k.fit[best]) ? k.fit[best] as 'perfect' | 'good' | 'works' : 'works';
  const first = !(S.solved || []).includes(`${k.id}:${best}`);
  const R = REWARD[fit], mul = first ? 1.5 : 1;
  gain(best, R.mastery * mul, false);
  const form = (Object.entries(t.forms) as [Form, number][]).sort((a, b) => b[1] - a[1])[0]?.[0];
  if (form) gain(form, R.mastery * .5 * mul, false);
  gainCharXp(Math.round(R.xp * mul));
  S.solved = [...new Set([...(S.solved || []), `${k.id}:${best}`])];
  S.troubles = { ...(S.troubles || {}), [t.def.id]: { state: 'done', at: S.played || 0, el: best, fit } };
  S.thanks = (S.thanks || 0) + 1;
  const who = ZONES[t.def.zone].npcs.find(n => n.id === t.def.who);
  toast(`${k.bar} out! ${ELEMENTS[best].name}: ${FIT_NAME[fit].toLowerCase()} fit${first ? ' · first time, more learned' : ''}.`, ELEMENTS[best].c);
  toast(`${who?.name || 'They'}: ${t.def.thanks}`, '#ffd76a');
  endTrouble(t); t.after = 0; save();
}
function lose(t: Trouble): void {
  // Groundwork for karma, later: a trouble you made worse on purpose (more harm than help) counts as razed, not just lost.
  const vals = Object.values(t.did) as number[], harm = -vals.filter(v => v < 0).reduce((a, b) => a + b, 0), help = vals.filter(v => v > 0).reduce((a, b) => a + b, 0);
  const razed = harm > 20 && harm > help;
  if (razed) S.razed = (S.razed || 0) + 1;
  S.troubles = { ...(S.troubles || {}), [t.def.id]: { state: 'lost', at: S.played || 0, razed } };
  const who = ZONES[t.def.zone].npcs.find(n => n.id === t.def.who);
  toast(`${t.def.name} is lost.`, '#c07060');
  toast(`${who?.name || 'They'}: ${t.def.lost}`, '#c9b8a8');
  endTrouble(t); W.trouble = null; save();
}
function endTrouble(t: Trouble): void { W.E = W.E.filter(e => e !== t.ent); }
/** Leaving the place: the trouble waits for you to come back (no one is punished for not noticing it). */
export function leaveTroubles(): void { W.trouble = null; }

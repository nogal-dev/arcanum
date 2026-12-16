// Troubles in the world, solved with magic (see data/troubles.ts). While one is active it has a stand-in creature in
// W.E, so every spell form reaches it the way it reaches enemies; hitEnemy hands those hits to troubleHit instead.
import type { El, Enemy, Form, Deed } from './types';
import { TROUBLES, KINDS, GOOD_FITS, BASE, FIT_BONUS, FOUND_OUT, MIN_ELEMENTS, FIT_NAME, AFTERMATH, type TroubleDef } from './data/troubles';
import { ELEMENTS, ELS, FORMS } from './data/magic';
import { ZONES } from './data/world';
import { S, save, toast, gain, gainCharXp, unlocked } from './state';
import { W, txt, ring, blankEnt } from './world';

export interface Trouble {
  def: TroubleDef; v: number; down: number; ent: Enemy;
  /** How much each element helped (positive) or hurt (negative), and which forms carried it. */
  did: Partial<Record<El, number>>; forms: Partial<Record<Form, number>>; touched: El[];
  /** What you found out this time (element and the mastery it taught). */
  found: { el: El; n: number }[];
  /** What your last hits did (decays), the element behind them, how often you made it worse, and when the person speaks next. */
  recent: number; lastEl: El | null; bad: number; sayT: number; mood: string;
  /** Seconds since it was solved (for the last puffs of steam), or -1. */
  after: number;
  /** Seconds since it began, and a picture of it taken while it burned (render.ts), for your book. */
  age: number; snap: string;
  /** The strongest it got, and how long it stayed at full strength: a close call leaves scorch marks. */
  peak: number; fullT: number;
}
/** A line of rewards on the card: what it was for, how much, and the colour of the number. */
export type CardRow = [string, string, string];
const kindOf = (d: TroubleDef) => KINDS[d.kind];
/** A trouble waits until you know a couple of elements, one of which can actually help. */
const canHelp = (d: TroubleDef) => ELS.filter(unlocked).length >= MIN_ELEMENTS && ELS.some(e => unlocked(e) && GOOD_FITS.includes(kindOf(d).fit[e]));
const whoOf = (d: TroubleDef) => ZONES[d.zone].npcs.find(n => n.id === d.who);
function standIn(d: TroubleDef): Enemy {
  return {
    team: 'enemy', x: d.x, y: d.y, r: d.r, hp: 1e9, max: 1e9, sp: 0, ...blankEnt(),
    def: { id: 'trouble', name: d.name, c: '#000', r: d.r, sp: 0, hp: 1e9, dmg: 0, xp: 0, attacks: [] },
    lvl: 0, cd: 1e9, aggro: true, hx: d.x, hy: d.y, tier: 'normal', name: d.name, dmg: 0, atkIdx: 0, trouble: d.id,
  };
}
/** A lost one shows its ruins for a while, until it can happen again. */
export const ruined = (d: TroubleDef): boolean => { const st = S.troubles?.[d.id]; return !!st && st.state === 'lost' && (S.played || 0) - st.at < d.again; };
const pick = (a: string[]) => a[Math.floor(Math.random() * a.length)];
/** Troubles whose person has already remarked on it during this visit. */
const said = new Set<string>();
/** The person in trouble says something (a speech bubble over them). */
function say(t: Trouble, text: string): void { W.bubble = { who: t.def.who, text, t: 3 }; t.sayT = 3.2; }

/** Every frame: start a trouble when you come near one that is waiting, and run the active one. */
export function updateTroubles(dt: number): void {
  if (W.bubble) { W.bubble.t -= dt; if (W.bubble.t <= 0) W.bubble = null; }
  if (W.card) { W.card.t += dt; if (W.card.t > W.card.life) W.card = null; }
  if (W.snapAfter) W.snapAfter.t -= dt;
  const t = W.trouble;
  if (!t) {
    // People remember: walk past them while the aftermath is still there (or if you burned their home) and they say so.
    for (const d of TROUBLES) {
      const st = S.troubles?.[d.id];
      if (d.zone !== S.zone || !st || said.has(d.id)) continue;
      const who = whoOf(d); if (!who || Math.hypot(W.P.x - who.x, W.P.y - who.y) > 260) continue;
      const recent = (S.played || 0) - st.at < AFTERMATH;
      if (st.razed) W.bubble = { who: d.who, text: pick(d.memory.razed), t: 4 };
      else if (recent) W.bubble = { who: d.who, text: st.state === 'done' ? d.memory.soon[st.el as El] || d.memory.later.saved : d.memory.soon.lost, t: 5 };
      else continue;
      said.add(d.id);
    }
    for (const d of TROUBLES) {
      if (d.zone !== S.zone) continue;
      const st = S.troubles?.[d.id];
      if (st?.state === 'done' || ruined(d) || !canHelp(d)) continue;
      if (Math.hypot(W.P.x - d.x, W.P.y - d.y) > 900) continue;
      const ent = standIn(d), k = kindOf(d);
      W.trouble = { def: d, v: k.start, down: 0, ent, did: {}, forms: {}, touched: [], found: [], recent: 0, lastEl: null, bad: 0, sayT: 0, mood: '', after: -1, age: 0, snap: '', peak: 0, fullT: 0 };
      W.E.push(ent);
      toast(`${whoOf(d)?.name || 'Someone'}: ${d.cry}`, '#ff9a4a');
      W.bubble = { who: d.who, text: d.cry, t: 4 };
      break;
    }
    return;
  }
  if (t.after >= 0) { t.after += dt; if (t.after > 4) W.trouble = null; return; }
  const k = kindOf(t.def);
  t.age += dt;
  t.v = Math.min(100, t.v + k.grow * dt);
  t.peak = Math.max(t.peak, t.v); if (t.v >= 100) t.fullT += dt;
  if (t.v >= 100) { t.down += dt; if (t.down >= k.grace) { lose(t); return; } }
  else t.down = Math.max(0, t.down - dt * 2);
  // The person reacts to what you are doing: cheering you on, urging you to hurry, or begging you to stop.
  t.recent *= Math.exp(-dt / 1.2); t.sayT -= dt;
  const mood = t.recent < -1.5 ? 'worse' : t.recent > 1.5 ? 'help' : t.v >= 100 ? 'danger' : '';
  // speak every few seconds, or at once when what you are doing changes from helping to hurting (or back)
  if (mood && (t.sayT <= 0 || (mood !== t.mood && t.sayT < 2.6))) {
    const fit = t.lastEl ? k.fit[t.lastEl] : null;
    if (mood === 'worse') { t.bad++; say(t, pick(t.bad >= 3 ? k.say.angry : k.say.worse)); }
    else if (mood === 'help') say(t, pick(fit === 'works' ? k.say.slow : k.say.help));
    else say(t, pick(k.say.danger));
    t.mood = mood;
  }
}
/** A spell reached the trouble. */
export function troubleHit(e: Enemy, dmg: number, el: El, form: Form | null): void {
  const t = W.trouble;
  if (!t || t.ent !== e || t.after >= 0) return;
  const k = kindOf(t.def), dv = k.react[el] * dmg / 25;
  t.v = Math.max(0, Math.min(100, t.v + dv));
  t.did[el] = (t.did[el] || 0) - dv;
  if (form && dv < 0) t.forms[form] = (t.forms[form] || 0) - dv;
  // switching from hurting to helping (or back) counts from the switch, so the reaction is immediate
  if ((dv < 0 && t.recent < 0) || (dv > 0 && t.recent > 0)) t.recent = 0;
  t.recent -= dv; t.lastEl = el;
  const hx = t.def.x + (Math.random() - .5) * t.def.area[2] * .6, hy = t.def.y + (Math.random() - .5) * t.def.area[3] * .6;
  ring(hx, hy, 26, dv < 0 ? ELEMENTS[el].c : '#ff7a3d', .3);
  if (!t.touched.includes(el)) {
    // The first time each element touches it, say what it does: that is how the player learns the world.
    t.touched.push(el);
    txt(t.def.x, t.def.area[1] - 96, k.line[el], dv < 0 ? ELEMENTS[el].c : '#ff9a7a', true);
    const note = `${k.id}:${el}`;
    // Finding out what an element does to it teaches a little, once, even when it makes things worse.
    if (!(S.notes || []).includes(note)) {
      const n = Math.round(BASE.mastery * FOUND_OUT);
      S.notes = [...(S.notes || []), note]; gain(el, n, false); t.found.push({ el, n }); save();
    }
  }
  if (t.v <= 0) solve(t);
}
const foundRows = (t: Trouble): CardRow[] => t.found.map(f => [`Found out: ${KINDS[t.def.kind].line[f.el]}`, `+${f.n} ${ELEMENTS[f.el].name}`, ELEMENTS[f.el].c]);
function solve(t: Trouble): void {
  const k = kindOf(t.def);
  // The element that did most of the work decides the fit.
  const best = (Object.entries(t.did) as [El, number][]).filter(([, v]) => v > 0).sort((a, b) => b[1] - a[1])[0]?.[0] || 'water';
  const fit = GOOD_FITS.includes(k.fit[best]) ? k.fit[best] as 'perfect' | 'good' | 'works' : 'works';
  const key = `${k.id}:${best}`, first = !(S.solved || []).includes(key), firstHere = !S.troubles?.[t.def.id] || S.troubles[t.def.id].state !== 'done';
  const base = BASE.mastery, bonus = Math.round(base * FIT_BONUS[fit]), firstB = first ? base : 0, formB = Math.round(base / 2);
  const xp = BASE.xp, xpB = Math.round(BASE.xp * FIT_BONUS[fit]);
  gain(best, base + bonus + firstB, false);
  const form = (Object.entries(t.forms) as [Form, number][]).sort((a, b) => b[1] - a[1])[0]?.[0];
  if (form) gain(form, formB, false);
  gainCharXp(xp + xpB);
  S.solved = [...new Set([...(S.solved || []), key])];
  // how close it came: a fire that reached full strength, or stayed there, leaves its marks on what you saved
  const scar = Math.max(0, Math.min(1, (t.peak - 80) / 20 * .6 + t.fullT / k.grace * .6));
  S.troubles = { ...(S.troubles || {}), [t.def.id]: { state: 'done', at: S.played || 0, el: best, fit, scar } };
  S.thanks = (S.thanks || 0) + 1;
  // The breakdown, one part per line, so the player sees what a better fit earned.
  const c = ELEMENTS[best].c, El = ELEMENTS[best].name;
  const rows: CardRow[] = [
    [`Saved ${t.def.name}`, `+${base} ${El} mastery`, c],
    [`${FIT_NAME[fit]} fit (${El})`, fit === 'works' ? '+0 · a better fit earns more' : `+${bonus}`, fit === 'works' ? '#a29dc8' : '#ffd76a'],
    ...(first ? [[`First time with ${El}`, `+${firstB}`, '#ffd76a'] as CardRow] : []),
    ...(form ? [[`Form: ${FORMS[form].name}`, `+${formB} ${FORMS[form].name} mastery`, '#b9a8ff'] as CardRow] : []),
    ...foundRows(t),
    ['Experience', `+${xp}${xpB ? `, ${FIT_NAME[fit].toLowerCase()} fit +${xpB}` : ''}`, '#dcd6ff'],
  ];
  // the sum, per element and form, so the book can close the ledger with a total
  const tot = new Map<string, number>([[El, base + bonus + firstB]]);
  if (form) tot.set(FORMS[form].name, (tot.get(FORMS[form].name) || 0) + formB);
  for (const f of t.found) tot.set(ELEMENTS[f.el].name, (tot.get(ELEMENTS[f.el].name) || 0) + f.n);
  const total: CardRow = ['Total', [...[...tot].map(([n, v]) => `+${v} ${n}`), `+${xp + xpB} experience`].join(' · '), '#ffd76a'];
  // The first time a scripted trouble ends, it is written into your book (which opens on it); later endings get a card.
  const kd = KINDS[t.def.kind], worst = worstOf(t);
  if (!deedOf(t.def.id)) record(t, 'saved', `You ${kd.did[best][0]}. ${fit === 'perfect' ? 'A perfect fit.' : fit === 'good' ? 'A good fit.' : 'It worked, though slowly.'}${worst ? ` Before that, you ${kd.did[worst][0]}.` : ''}`,
    `You ${t.def.helped} by ${kd.did[best][1]}.`, [...rows, total]);
  else W.card = { title: `${t.def.name} saved!`, sub: `${whoOf(t.def)?.name || 'They'}: ${t.def.thanks}`, rows, c, good: true, big: false, t: 0, life: 5 };
  for (const [r, l] of [[60, .5], [120, .8], [200, 1.1]] as [number, number][]) { ring(t.def.x, t.def.y, r, '#ffd76a', l); ring(t.def.x, t.def.y, r * .7, c, l * .8); }
  say(t, t.def.thanks);
  endTrouble(t); t.after = 0; save();
}
function lose(t: Trouble): void {
  // Groundwork for karma, later: a trouble you made worse on purpose (more harm than help) counts as razed, not just lost.
  const vals = Object.values(t.did) as number[], harm = -vals.filter(v => v < 0).reduce((a, b) => a + b, 0), help = vals.filter(v => v > 0).reduce((a, b) => a + b, 0);
  const razed = harm > 20 && harm > help;
  if (razed) S.razed = (S.razed || 0) + 1;
  const worst = worstOf(t), kd = KINDS[t.def.kind];
  S.troubles = { ...(S.troubles || {}), [t.def.id]: { state: 'lost', at: S.played || 0, razed, by: worst } };
  const rows: CardRow[] = [
    ['Saving it', 'nothing: it was lost', '#a29dc8'],
    ...(worst ? [[`Bad choice: ${ELEMENTS[worst].name}`, FIT_NAME[KINDS[t.def.kind].fit[worst]].toLowerCase(), '#ff9a7a'] as CardRow] : []),
    ...foundRows(t),
  ];
  if (!deedOf(t.def.id)) record(t, razed ? 'razed' : 'lost',
    razed ? `You ${kd.did[worst!][0]} until nothing was left.` : `The fire took it before you could put it out.${worst ? ` You ${kd.did[worst][0]}.` : ''}`,
    razed ? `You burned ${t.def.name} to the ground, ${kd.did[worst!][1]}.` : `${t.def.name} burned down while you were there.`, rows);
  else W.card = { title: razed ? `${t.def.name} burned to the ground` : `${t.def.name} burned down`, sub: `${whoOf(t.def)?.name || 'They'}: ${t.def.lost}`, rows, c: '#c07060', good: false, big: true, t: 0, life: 7 };
  W.bubble = { who: t.def.who, text: t.def.lost, t: 4 };
  endTrouble(t); W.trouble = null; save();
}
const worstOf = (t: Trouble): El | undefined => (Object.entries(t.did) as [El, number][]).filter(([, v]) => v < 0).sort((a, b) => a[1] - b[1])[0]?.[0];
export const deedOf = (id: string): Deed | undefined => (S.deeds || []).find(d => d.trouble === id);
/** Write the deed into your book, and open the book on it a moment later (after the celebration). */
function record(t: Trouble, outcome: Deed['outcome'], after: string, line: string, rows: CardRow[]): void {
  const d: Deed = { id: `${t.def.id}-${Math.round(S.played || 0)}`, trouble: t.def.id, name: t.def.name, outcome, line, before: t.def.before, after, rows, snap: t.snap, at: S.played || 0 };
  S.deeds = [...(S.deeds || []), d];
  // a second picture once the aftermath has settled (render.ts takes it), then the book opens on the deed
  W.snapAfter = { id: d.id, trouble: t.def.id, t: outcome === 'saved' ? 2.2 : .9, tries: 0 };
  W.openDeed = { id: d.id, t: outcome === 'saved' ? 2.9 : 1.7 };
}
function endTrouble(t: Trouble): void { W.E = W.E.filter(e => e !== t.ent); }
/** Leaving the place: the trouble waits for you to come back (no one is punished for not noticing it). */
export function leaveTroubles(): void { W.trouble = null; W.bubble = null; said.clear(); }

/** Talking to someone a trouble touched: they remember what you did (or refuse to talk to you). Null when nothing to say. */
export function troubleTalk(npc: string): { text: string; refuse: boolean } | null {
  for (const d of TROUBLES) {
    const st = S.troubles?.[d.id];
    if (d.who !== npc || !st) continue;
    if (st.razed) return { text: pick(d.memory.razed), refuse: true };
    const recent = (S.played || 0) - st.at < AFTERMATH;
    if (st.state === 'lost') return { text: recent ? d.memory.soon.lost : d.memory.later.lost, refuse: false };
    if (recent) return { text: d.memory.soon[st.el as El] || d.memory.later.saved, refuse: false };
    // long after: half the time they bring it up, with a memory of the element you used
    if (Math.random() < .5) return { text: `${d.memory.later.saved} ${d.memory.later.by[st.el as El] || ''}`.trim(), refuse: false };
  }
  return null;
}
/** How much of a trouble's aftermath is still there: 1 at first, fading over the last third, 0 once cleared. */
export function aftermathLeft(id: string): number {
  const st = S.troubles?.[id]; if (!st) return 0;
  const age = (S.played || 0) - st.at; if (age >= AFTERMATH) return 0;
  return Math.min(1, (AFTERMATH - age) / (AFTERMATH / 3));
}

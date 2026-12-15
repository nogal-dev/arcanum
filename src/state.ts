import type { El, Form, MId, Mods, Save, CharStat } from './types';
import { ELEMENTS, FORMS, ELS, FORM_IDS, isEl, def, baseMax, deepMax, DEEP, choiceLevels, options, NEIGH, SPILL, FORM_FIRST, DERIVED_NEED, mileOpts } from './data/magic';
import { CHAR_NODES } from './data/world';

// ---------- notifications (read by the UI) ----------
export interface Toast { text: string; c: string; t: number }
export const toasts: Toast[] = [];
export function toast(text: string, c = '#ecebf7'): void { toasts.push({ text, c, t: 4 }); if (toasts.length > 5) toasts.shift(); }

// ---------- save ----------
const KEY = 'arcanum-v02';
const ALL_IDS: MId[] = [...ELS, ...FORM_IDS];
function fresh(): Save {
  return {
    v: 2, started: false,
    xp: Object.fromEntries(ALL_IDS.map(id => [id, 0])) as Record<MId, number>,
    picks: {}, off: [], lvl: 1, cxp: 0, nodes: [],
    slots: [{ el: null, form: 'ball' }, { el: null, form: null }, { el: null, form: null }, { el: null, form: null }],
    zone: 'hub', px: 600, py: 420, quests: {}, found: {}, lessons: [], kills: 0, seen: [],
  };
}
function load(): Save {
  try {
    const s = JSON.parse(localStorage.getItem(KEY) || 'null') as Save | null;
    if (s && s.v === 2) { const f = fresh(); return { ...f, ...s, xp: { ...f.xp, ...s.xp } }; }
  } catch (e) { /* storage unavailable */ }
  return fresh();
}
export const S: Save = load();
export function save(): void { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) { /* ignore */ } }
export function wipe(): void { Object.assign(S, fresh()); save(); }

// ---------- mastery levels ----------
/** Mastery needed to go from level L to L+1. Forms train from every element, so their curve is flatter but longer. */
const curve = (growth: number): number[] => { const c = [0]; for (let L = 0; L < 60; L++) c.push(c[L] + 10 * Math.pow(growth, L)); return c; };
const EL_CUM = curve(1.22), FORM_CUM = curve(1.15);
const cumOf = (id: MId): number[] => isEl(id) ? EL_CUM : FORM_CUM;
export function levelOf(id: MId): number {
  const xp = S.xp[id], CUM = cumOf(id); let L = 0;
  while (L < deepMax(id) && CUM[L + 1] <= xp) L++;
  return L;
}
/** 0..1 progress toward the next level. */
export function progressOf(id: MId): number {
  const L = levelOf(id), CUM = cumOf(id);
  if (L >= deepMax(id)) return 1;
  return (S.xp[id] - CUM[L]) / (CUM[L + 1] - CUM[L]);
}
export const xpForLevel = (id: MId, L: number): number => cumOf(id)[L];

export function unlocked(id: MId): boolean {
  if (isEl(id)) {
    const e = ELEMENTS[id];
    if (e.kind === 'base') return levelOf(id) >= 1;
    return e.parents!.every(p => unlocked(p) && levelOf(p) >= DERIVED_NEED);
  }
  const f = FORMS[id as Form];
  if (f.kind === 'start') return true;
  if (f.kind === 'base') return levelOf(id) >= FORM_FIRST;
  return f.parents!.every(p => unlocked(p) && levelOf(p) >= DERIVED_NEED);
}
export const has = (id: MId, L: number): boolean => unlocked(id) && levelOf(id) >= L;

// ---------- what the spellbook shows ----------
/** Base elements and the starting forms are always shown; derived ones appear once seen or understood. */
export function visible(id: MId): boolean {
  return def(id).kind !== 'derived' || unlocked(id) || S.seen.includes(id);
}
export function reveal(id: MId): void {
  if (S.seen.includes(id)) return;
  S.seen.push(id);
  if (def(id).kind === 'derived' && !unlocked(id)) toast(`You glimpsed ${def(id).name}. It now appears in your spellbook.`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
}
/** Arcane insight: general understanding grows with breadth. Each rank lets you see one more level ahead. */
export const INSIGHT: { n: number; L: number }[] = [{ n: 3, L: 3 }, { n: 3, L: 6 }, { n: 6, L: 10 }, { n: 8, L: 15 }];
export const insightRank = (): number => INSIGHT.filter(r => ALL_IDS.filter(id => unlocked(id) && levelOf(id) >= r.L).length >= r.n).length;
/** How many levels beyond your current mastery you can see. */
export const sight = (): number => 1 + insightRank() + charStat('sight');
export const seenUpTo = (id: MId): number => levelOf(id) + sight();

// ---------- milestones and choices ----------
/** Where each milestone option lives: name -> [level, option index]. */
const mileAt: Record<string, [number, 0 | 1]> = {};
for (const id of ALL_IDS) for (const m of def(id).miles) mileOpts(m).forEach(([n], i) => { mileAt[`${id}.${n}`] = [m[0], i as 0 | 1]; });
export type OptState = 'locked' | 'avail' | 'pick' | 'deep' | 'later';
function stateOf(key: string, id: MId, L: number, i: 0 | 1, single: boolean): OptState {
  if (!has(id, L)) return 'locked';
  if (single) return 'pick';
  const p = S.picks[key];
  if (p === undefined) return 'avail';
  if (p === i) return 'pick';
  return levelOf(id) >= L + DEEP ? 'deep' : 'later';
}
/** State of option i of the small choice at level L. */
export const optState = (id: MId, L: number, i: 0 | 1): OptState => stateOf(`${id}:${L}`, id, L, i, false);
/** State of option i of the milestone at level L. */
export function mileState(id: MId, L: number, i: 0 | 1): OptState {
  const m = def(id).miles.find(x => x[0] === L)!;
  return stateOf(`${id}:m${L}`, id, L, i, m.length !== 6);
}
const isOn = (s: OptState): boolean => s === 'pick' || s === 'deep';
/** Is the named milestone option active? When both options of a pair are active they merge. */
export function M(id: MId, name: string): boolean {
  const at = mileAt[`${id}.${name}`];
  return !!at && isOn(mileState(id, at[0], at[1]));
}
/** Are both options of the milestone at level L active (the merged version)? */
export const merged = (id: MId, L: number): boolean => isOn(mileState(id, L, 0)) && isOn(mileState(id, L, 1));
export const optOn = (id: MId, L: number, i: 0 | 1): boolean => isOn(optState(id, L, i));
export const pending = (id: MId): number => !unlocked(id) ? 0
  : choiceLevels(id).filter(L => optState(id, L, 0) === 'avail').length
  + def(id).miles.filter(m => mileState(id, m[0], 0) === 'avail').length;
export const totalPending = (): number => ALL_IDS.reduce((a, id) => a + pending(id), 0);

// ---------- character ----------
export function charStat(k: CharStat): number {
  let v = 0;
  for (const n of CHAR_NODES) if (S.nodes.includes(n.id)) v += n.fx[k] || 0;
  return v;
}
export const charNeed = (L: number): number => Math.round(30 * Math.pow(1.35, L - 1));
export const pointsFree = (): number => (S.lvl - 1) - S.nodes.length;
export const maxHp = (): number => Math.round((100 + 12 * (S.lvl - 1) + charStat('hp')) * (1 + charStat('hpPct')));
export const maxMana = (): number => 60 + 4 * (S.lvl - 1) + charStat('mana');
export function gainCharXp(n: number): void {
  S.cxp += n;
  while (S.cxp >= charNeed(S.lvl)) {
    S.cxp -= charNeed(S.lvl); S.lvl++;
    toast(`Level ${S.lvl}. You have a point to spend in the character tree (C).`, '#ffd76a');
  }
}

// ---------- mastery gain ----------
/** Derived elements and forms already announced as open. */
const opened = new Set<MId>(ALL_IDS.filter(id => def(id).kind === 'derived' && unlocked(id)));
export function gain(id: MId, amount: number, spill = true): void {
  const before = levelOf(id), wasOpen = unlocked(id);
  S.xp[id] = Math.min(cumOf(id)[deepMax(id)], S.xp[id] + amount * (1 + charStat('learn')));
  if (spill) for (const n of NEIGH[id]) gain(n, amount * SPILL, false);
  const after = levelOf(id), d = def(id);
  if (after > before) {
    if (!wasOpen && unlocked(id)) toast(`You can now cast ${d.name}.`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
    else if (unlocked(id)) {
      const m = d.miles.find(x => x[0] === after);
      if (m) toast(m.length === 6 ? `${d.name} mastery ${after}: choose ${m[1]} or ${m[3]} in the spellbook (T).` : `${d.name} mastery ${after}: ${m[1]} unlocked.`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
      else if (after <= baseMax(id) && pending(id)) toast(`${d.name} mastery ${after}. Choose an upgrade in the spellbook (T).`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
    }
    // A derived element or form may have just opened because this one reached its threshold.
    for (const other of ALL_IDS) {
      if (def(other).kind !== 'derived' || opened.has(other) || !unlocked(other)) continue;
      opened.add(other);
      toast(`${def(other).name} opened up: you understand both of its parents.`, isEl(other) ? ELEMENTS[other].c : '#b9a8ff');
    }
  }
}

/** Every number that modifies a spell of this element and form. */
export function modsFor(el: El, form: Form): Mods {
  const m: Mods = { dmg: charStat('dmg') + .03 * (S.lvl - 1), area: 0, cdr: 0, range: 0, speed: 0, crit: .05, mana: 0, statusDur: 0, statusStr: 0, vsStatus: 0, combo: 0 };
  for (const id of [el, form] as MId[]) for (const L of choiceLevels(id)) {
    options(id, L).forEach((o, i) => { if (optOn(id, L, i as 0 | 1)) m[o.stat] += o.v; });
  }
  return m;
}

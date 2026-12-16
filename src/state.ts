import { mageName } from './data/names';
import { RACES, type Race } from './data/races';
import type { El, Form, MId, Mods, Save, CharStat } from './types';
import { EL_SPEED, ELEMENTS, FORMS, ELS, FORM_IDS, isEl, def, baseMax, deepMax, DEEP, choiceLevels, options, NEIGH, SPILL, FORM_FIRST, DERIVED_NEED, mileOpts } from './data/magic';
import { CHAR_NODES, ZONES } from './data/world';

// ---------- notifications (read by the UI) ----------
// Notifications sit above the experience bar, two at most: a third pushes the oldest out.
// A finished quest's notification doesn't vanish when it leaves: it flies to the top right, into the quest's
// pinned card (if pinned) or into the quests icon.
export interface Toast { text: string; c: string; t: number; n: number; quest?: string }
export const toasts: Toast[] = [];
export const MAX_TOASTS = 2;
/** Quest cards on their way from the bottom to the top right: age in seconds (FLIGHT long). */
export const flights: { quest: string; text: string; age: number }[] = [];
export const FLIGHT = .6;
/** Show a notification. The same message twice in a row is merged into one with a count. */
export function toast(text: string, c = '#ecebf7', quest?: string): void {
  const same = toasts.find(t => t.text === text);
  if (same) { same.n++; same.t = Math.max(same.t, 4); return; }
  toasts.push({ text, c, t: 4 + Math.min(3, text.length / 40), n: 1, quest });
  while (toasts.length > MAX_TOASTS) dropToast();
}
/** Remove the oldest notification; a quest's one takes off for the top right. */
export function dropToast(): void {
  const t = toasts.shift();
  if (t?.quest) flights.push({ quest: t.quest, text: t.text, age: 0 });
}

// ---------- save slots ----------
/** Three save slots. The save from before slots existed moves into slot 1. */
export const SLOTS = 3;
const LEGACY = 'arcanum-v02';
const slotKey = (n: number) => `arcanum-slot${n}`;
const metaKey = (n: number) => `arcanum-slot${n}-meta`;
const ALL_IDS: MId[] = [...ELS, ...FORM_IDS];
function fresh(): Save {
  return {
    v: 2, started: false,
    xp: Object.fromEntries(ALL_IDS.map(id => [id, 0])) as Record<MId, number>,
    picks: {}, off: [], lvl: 1, cxp: 0, nodes: [],
    slots: [{ el: null, form: 'ball' }, { el: null, form: null }, { el: null, form: null }, { el: null, form: null }],
    zone: 'hub', px: 600, py: 420, quests: {}, found: {}, lessons: [], kills: 0, seen: [], rested: 0, lastSeen: 0, seals: [], played: 0, pinned: [],
  };
}
const get = (k: string): string | null => { try { return localStorage.getItem(k); } catch (e) { return null; } };
const put = (k: string, v: string): void => { try { localStorage.setItem(k, v); } catch (e) { /* storage unavailable */ } };
const del = (k: string): void => { try { localStorage.removeItem(k); } catch (e) { /* storage unavailable */ } };
function read(n: number): Save | null {
  try { const s = JSON.parse(get(slotKey(n)) || 'null') as Save | null; return s && s.v === 2 ? s : null; } catch (e) { return null; }
}
export const S: Save = fresh();
/** The slot being played (1 to 3), or 0 before one is chosen. */
export let slot = 0;
/** Load slot n into S, or start it fresh if it is empty. */
export function loadSlot(n: number): void {
  const f = fresh(), s = read(n);
  for (const k of Object.keys(S)) delete (S as unknown as Record<string, unknown>)[k];
  Object.assign(S, f, s || {}, { xp: { ...f.xp, ...(s?.xp || {}) } });
  // Saves from before the seen-first rule: anything already partly learned counts as seen.
  for (const id of ['steel', 'plant', 'frost', 'lightning', 'chain', 'trap', 'wave'] as MId[]) if (S.xp[id] > 0 && !S.seen.includes(id)) S.seen.push(id);
  // Saves from before names: the mage gets one.
  if (S.started && !S.name) S.name = mageName();
  if (!S.race || !RACES[S.race]) S.race = 'human';
  slot = n;
  resetAnnounced();
}
export interface SlotMeta { el: El | null; lvl: number; zone: string; insight: number; played: number; lastSeen: number }
export function save(): void {
  if (!slot) return;
  S.lastSeen = Date.now();
  S.zoneVer = ZONES[S.zone]?.ver || 0;
  put(slotKey(slot), JSON.stringify(S));
  writeMeta();
}
function writeMeta(): void {
  const el = (['fire', 'earth', 'water', 'wind'] as El[]).filter(e => S.xp[e] > 0).sort((a, b) => S.xp[b] - S.xp[a])[0] || null;
  const meta: SlotMeta = { el, lvl: S.lvl, zone: S.zone, insight: insightLevel(), played: S.played, lastSeen: S.lastSeen };
  put(metaKey(slot), JSON.stringify(meta));
}
/** What a slot's card shows, or null if the slot is empty. */
export function slotMeta(n: number): SlotMeta | null {
  if (!read(n)?.started) return null;
  try { return JSON.parse(get(metaKey(n)) || 'null'); } catch (e) { return null; }
}
export function deleteSlot(n: number): void { del(slotKey(n)); del(metaKey(n)); if (slot === n) slot = 0; }
/** Move the old single save into slot 1, and make sure every used slot has a card. */
export function initSlots(): void {
  const legacy = get(LEGACY);
  if (legacy && !get(slotKey(1))) { put(slotKey(1), legacy); del(LEGACY); }
  for (let n = 1; n <= SLOTS; n++) if (read(n)?.started && !get(metaKey(n))) { loadSlot(n); writeMeta(); }
  slot = 0;
}
/** The most recently played slot that has a game in it. */
export function latestSlot(): number {
  let best = 0, t = -1;
  for (let n = 1; n <= SLOTS; n++) { const m = slotMeta(n); if (m && m.lastSeen > t) { t = m.lastSeen; best = n; } }
  return best;
}

// ---------- settings (shared by all slots) ----------
export interface Settings { dmgNumbers: boolean; shake: boolean; hud: 'small' | 'normal' | 'large'; health: 'orb' | 'bars' }
export const settings: Settings = { dmgNumbers: true, shake: true, hud: 'normal', health: 'orb' };
try { Object.assign(settings, JSON.parse(get('arcanum-settings') || '{}')); } catch (e) { /* keep defaults */ }
export const saveSettings = (): void => put('arcanum-settings', JSON.stringify(settings));
export const hudScale = (): number => ({ small: .85, normal: 1, large: 1.2 })[settings.hud] || 1;

// ---------- away bonus ----------
/** Every 6 minutes away gives 1 minute of doubled mastery and experience while you play, up to 30 minutes. */
export const RESTED_CAP = 30 * 60;
export function applyAway(): void {
  if (!S.lastSeen) return;
  const away = (Date.now() - S.lastSeen) / 1000;
  if (away < 10 * 60) return;
  const before = S.rested;
  S.rested = Math.min(RESTED_CAP, S.rested + away / 6);
  const got = Math.round((S.rested - before) / 60);
  if (got > 0) toast(`You return rested: double mastery and experience for ${Math.round(S.rested / 60)} minutes of adventuring.`, '#9fe6b8');
}
export const restedMult = (): number => S.rested > 0 ? 2 : 1;

// ---------- mastery levels ----------
/** Mastery needed to go from level L to L+1. Forms train from every element, so their curve is flatter but longer. */
// Every level costs at least 60, so the first levels take real time; later the growing curve takes over.
const curve = (growth: number): number[] => { const c = [0]; for (let L = 0; L < 60; L++) c.push(c[L] + Math.max(60, 25 * Math.pow(growth, L))); return c; };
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
    return S.seen.includes(id) && levelOf(id) >= DERIVED_OWN && e.parents!.every(p => unlocked(p) && levelOf(p) >= DERIVED_NEED);
  }
  const f = FORMS[id as Form];
  if (f.kind === 'start') return true;
  if (f.kind === 'base') return levelOf(id) >= FORM_FIRST;
  return S.seen.includes(id) && levelOf(id) >= DERIVED_OWN && f.parents!.every(p => unlocked(p) && levelOf(p) >= DERIVED_NEED);
}
/** A derived element or form also needs this much understanding of its own: more than a boss alone can teach. */
export const DERIVED_OWN = 3;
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
// ---------- Arcane insight: general understanding that grows with everything you master ----------
export const INSIGHT_STEP = 5;
export const totalMastery = (): number => ALL_IDS.filter(unlocked).reduce((a, id) => a + levelOf(id), 0);
export const insightLevel = (): number => Math.floor(totalMastery() / INSIGHT_STEP);
/** The small reward of each insight level, cycling: damage, mana regeneration, cooldown recovery, sight. */
export const INSIGHT_CYCLE = [
  { key: 'sight', v: 1, label: '+1 level of sight in every tree' },
  { key: 'dmg', v: .04, label: '+4% damage with all magic' },
  { key: 'manaRegen', v: .08, label: '+8% mana regeneration' },
  { key: 'cdr', v: .03, label: '+3% cooldown recovery' },
] as const;
export const insightReward = (n: number) => INSIGHT_CYCLE[n % 4];
export function insightBonus(key: string): number {
  let v = 0;
  for (let n = 1; n <= insightLevel(); n++) { const r = insightReward(n); if (r.key === key) v += r.v; }
  return v;
}
const baseAt = (L: number) => BASE_ELS_.every(e => unlocked(e) && levelOf(e) >= L);
const BASE_ELS_: MId[] = ['fire', 'earth', 'water', 'wind'];
/** One-time rewards for breadth of understanding. */
export const LANDMARKS: { id: string; name: string; desc: string; req: string; test: () => boolean }[] = [
  { id: 'sense', name: 'Elemental sense', desc: 'Statuses you apply last 25% longer.', req: 'All four base elements at mastery 1', test: () => baseAt(1) },
  { id: 'shape', name: 'Shapecraft', desc: 'Every spell recovers 10% faster.', req: 'Ball, nova and lance at mastery 10', test: () => (['ball', 'nova', 'lance'] as MId[]).every(f => unlocked(f) && levelOf(f) >= 10) },
  { id: 'synth', name: 'Synthesis', desc: 'Derived elements and forms are learned 25% faster.', req: 'Open your first derived element', test: () => ALL_IDS.some(id => def(id).kind === 'derived' && isEl(id) && unlocked(id)) },
  { id: 'harmony', name: 'Harmony', desc: 'Combos deal 30% more damage and give back 5 mana.', req: 'All four base elements at mastery 10', test: () => baseAt(10) },
  { id: 'converge', name: 'Convergence', desc: 'Every sixth spell also carries a random other base element, so a single spell can set off a combo.', req: 'All four base elements at mastery 20', test: () => baseAt(20) },
];
export const landmark = (id: string): boolean => LANDMARKS.find(l => l.id === id)!.test();
/** How many levels beyond your current mastery you can see. */
export const sight = (): number => 1 + insightBonus('sight') + charStat('sight');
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
/** Your race's numbers (see data/races.ts). */
export const raceFx = (k: keyof typeof RACES.human.fx): number => (RACES[(S.race || 'human') as Race] || RACES.human).fx[k] || 0;
export function charStat(k: CharStat): number {
  let v = 0;
  for (const n of CHAR_NODES) if (S.nodes.includes(n.id)) v += n.fx[k] || 0;
  return v;
}
export const charNeed = (L: number): number => Math.round(60 * Math.pow(1.4, L - 1));
export const pointsFree = (): number => (S.lvl - 1) - S.nodes.length;
export const maxHp = (): number => Math.round((100 + 12 * (S.lvl - 1) + charStat('hp')) * (1 + charStat('hpPct') + raceFx('hpPct')));
export const maxMana = (): number => 60 + 4 * (S.lvl - 1) + charStat('mana');
export function gainCharXp(n: number): void {
  S.cxp += Math.round(n * (1 + charStat('xp') + raceFx('charXp')) * restedMult());
  while (S.cxp >= charNeed(S.lvl)) {
    S.cxp -= charNeed(S.lvl); S.lvl++;
    toast(`Level ${S.lvl}. You have a point to spend in the character tree (C).`, '#ffd76a');
  }
}

// ---------- mastery gain ----------
/** Derived elements and forms already announced as open. */
const opened = new Set<MId>();
/** Landmarks already announced. */
const earned = new Set<string>();
function resetAnnounced(): void {
  opened.clear(); earned.clear();
  for (const id of ALL_IDS) if (def(id).kind === 'derived' && unlocked(id)) opened.add(id);
  for (const l of LANDMARKS) if (l.test()) earned.add(l.id);
}
export function gain(id: MId, amount: number, spill = true): void {
  const before = levelOf(id), wasOpen = unlocked(id);
  const synth = def(id).kind === 'derived' && landmark('synth') ? .25 : 0;
  const insightBefore = insightLevel();
  // race: elves open new magic faster; dwarves grow faster in deep mastery
  const kin = (!wasOpen ? raceFx('learnNew') : 0) + (before >= baseMax(id) ? raceFx('deep') : 0);
  S.xp[id] = Math.min(cumOf(id)[deepMax(id)], S.xp[id] + amount * (1 + charStat('learn') + synth + kin) * restedMult());
  // Practice only feeds a derived element or form once you have seen it and know what it is made of.
  if (spill) for (const n of NEIGH[id]) if (def(n).kind !== 'derived' || S.seen.includes(n)) gain(n, amount * SPILL, false);
  const after = levelOf(id), d = def(id);
  if (after > before) {
    if (!wasOpen && unlocked(id)) toast(`You can now cast ${d.name}.`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
    else if (unlocked(id)) {
      const m = d.miles.find(x => x[0] === after);
      if (m) toast(m.length === 6 ? `${d.name} mastery ${after}: choose ${m[1]} or ${m[3]} in the spellbook (T).` : `${d.name} mastery ${after}: ${m[1]} unlocked.`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
      else if (after <= baseMax(id) && pending(id)) toast(`${d.name} mastery ${after}. Choose an upgrade in the spellbook (T).`, isEl(id) ? ELEMENTS[id].c : '#b9a8ff');
    }
    // A derived element or form may have just opened because this one reached its threshold.
    const il = insightLevel();
    if (il > insightBefore) toast(`Arcane insight ${il}: ${insightReward(il).label}.`, '#ffd76a');
    for (const l of LANDMARKS) if (!earned.has(l.id) && l.test()) { earned.add(l.id); toast(`Landmark reached: ${l.name}. ${l.desc}`, '#ffd76a'); }
    for (const other of ALL_IDS) {
      if (def(other).kind !== 'derived' || opened.has(other) || !unlocked(other)) continue;
      opened.add(other);
      toast(`${def(other).name} opened up: you understand both of its parents.`, isEl(other) ? ELEMENTS[other].c : '#b9a8ff');
    }
  }
}

// ---------- infusion ----------
/** A spell can be infused once its own element reaches this mastery. */
export const INFUSE_AT = 10;
/** Strength tier of an infusion, from the infused element's mastery: 0 none, 1 a chance, 2 always, 3 full strength. */
export const infTier = (inf: El): number => { const L = unlocked(inf) ? levelOf(inf) : 0; return L >= 15 ? 3 : L >= 5 ? 2 : L >= 1 ? 1 : 0; };
/** How many of the infused element's milestones a spell can carry: one per 10 levels. */
export const carryMax = (inf: El): number => Math.floor(levelOf(inf) / 10);
/** An infused spell sets off its own combo only when both elements are at mastery 20. */
export const selfCombo = (el: El, inf: El): boolean => levelOf(el) >= 20 && levelOf(inf) >= 20;
/** The infusion of slot i, if it is valid right now. */
export function slotInfusion(i: number): { inf: El; carry: string[] } | null {
  const s = S.slots[i];
  if (!s?.el || !s.inf || s.inf === s.el || levelOf(s.el) < INFUSE_AT || infTier(s.inf) === 0) return null;
  const carry = (s.carry || []).filter(n => M(s.inf!, n)).slice(0, carryMax(s.inf));
  return { inf: s.inf, carry };
}

/** Every number that modifies a spell of this element and form. */
export function modsFor(el: El, form: Form): Mods {
  const m: Mods = { dmg: charStat('dmg') + .03 * (S.lvl - 1) + insightBonus('dmg'), area: 0, cdr: insightBonus('cdr') + (landmark('shape') ? .1 : 0), range: 0, speed: 0, crit: .05, mana: 0,
    statusDur: landmark('sense') ? .25 : 0, statusStr: 0, vsStatus: 0, combo: landmark('harmony') ? .3 : 0 };
  m.mana -= charStat('manaCost'); m.cdr += charStat('cdr');
  // Wind's own payoff: fast and sharp. Wind spells recover and fly 15% faster and crit 15% more often.
  m.speed += EL_SPEED[el];
  if (el === 'wind') { m.cdr += .15; m.crit += .15; }
  for (const id of [el, form] as MId[]) for (const L of choiceLevels(id)) {
    options(id, L).forEach((o, i) => { if (optOn(id, L, i as 0 | 1)) m[o.stat] += o.v; });
  }
  return m;
}

/**
 * The world grows with you: every seal (a dungeon conquered) raises the creatures of every area and every dungeon by
 * WORLD_STEP levels, conquered ones included, so each element keeps something worth fighting at every stage.
 */
export const WORLD_STEP = 3;
export function zoneLevels(id: string): [number, number] {
  const z = ZONES[id], b = z.safe ? 0 : WORLD_STEP * S.seals.length;
  return [z.lvl[0] + b, z.lvl[1] + b];
}

/** Robe colours you can choose for your mage (each has its own sprite: src/assets/person-mage-<name>.png). */
export const ROBES: Record<string, string> = { purple: '#7d5cc0', blue: '#4f80c4', red: '#c04a4a', green: '#4f9160', teal: '#3aa0a0', black: '#3d3548', white: '#e6e0d2', gold: '#c99c4a' };

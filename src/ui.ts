import type { El, Form, MId, Deed } from './types';
/** The game version, injected by build.mjs from package.json. */
declare const VERSION: string;
import { comboFor } from './data/magic';
import { BALL_SIG, LANCE_SIG, ELEMENTS, FORMS, ELS, FORM_IDS, BASE_ELS, COMBOS, isEl, def, color, baseMax, deepMax, choiceLevels, options, mileOpts, DEEP, NEIGH, FORM_FIRST, DERIVED_NEED, HELD, FORM_BASE } from './data/magic';
import { CHAR_NODES, BRANCHES, QUESTS, SEALS, ZONES } from './data/world';
import { mageName } from './data/names';
import { KINDS, TROUBLES, FIT_NAME } from './data/troubles';
import { RACES, RACE_IDS, type Race } from './data/races';
/** A name from your race's people (humans: any of the human peoples). */
const raceName = (): string => { const c = RACES[(S.race || 'human') as Race].names; return mageName(c[Math.floor(Math.random() * c.length)]); };
/** The new-game name is still the rolled one (so picking another race rolls a fitting name). */
let nameRolled = true;
import { M, ROBES, raceFx, modsFor, maxHp, maxMana, charStat, landmark, slotInfusion, INFUSE_AT, infTier, carryMax, selfCombo, SLOTS, slotMeta, loadSlot, deleteSlot, latestSlot, settings, saveSettings } from './state';
import { S, save, levelOf, progressOf, unlocked, optState, mileState, merged, pending, pointsFree, charNeed, xpForLevel, OptState, visible, seenUpTo, sight, insightLevel, insightBonus, insightReward, totalMastery, INSIGHT_STEP, LANDMARKS } from './state';
import { W, ZOOM, VW, VH } from './world';
import { ICON_PATHS, ICON_CREDIT } from './data/icons';
import { talk, questProgress, giverName } from './quests';
import { spellName, cooldownOf } from './spells';
import { PERSON_SRC, preloadAround, mageSprite } from './render';

const ov = document.getElementById('ov') as HTMLElement;
let onResume: () => void = () => {};
let onPlay: () => void = () => {};
/** resume: back to the world from a menu. play: S holds a loaded slot; start or continue it. */
export function setHandlers(resume: () => void, play: () => void): void { onResume = resume; onPlay = play; }

type View = 'title' | 'slots' | 'options' | 'pause' | 'start' | 'talk' | 'grim' | '';
let view: View = '';
let tree: 'el' | 'fo' | 'in' = 'el';
let sel: MId = 'fire';
/** Slots screen: choosing a slot for a new game, or loading one. */
let slotsMode: 'new' | 'load' = 'load';
/** A slot waiting for a second click to confirm overwrite or delete. */
let confirm: { n: number; act: 'over' | 'del' } | null = null;
/** Where Options goes back to. */
let optionsFrom: 'title' | 'pause' = 'title';
/** The open icon picker in the spellbook, if any. */
let picker: { slot: number; kind: 'el' | 'fo' } | null = null;
/** Spell slots whose infusion section is expanded. */
const infOpen = new Set<number>();
export const menuOpen = (): boolean => view !== '';
export const inTitle = (): boolean => view === 'title' || view === 'slots' || view === 'start' || (view === 'options' && optionsFrom === 'title');

/**
 * Levels with a choice waiting glow one after another, top to bottom, like a wave, instead of all at once.
 * Each level gets its own slot of a loop (0.45 s); its two options glow together.
 */
const WAVE = .45, waves = new Set<number>();
function staggerGlow(root: HTMLElement): void {
  const steps = [...root.querySelectorAll('.step')].filter(s => s.querySelector('.opt.avail'));
  const n = steps.length;
  if (n < 2) return;
  if (!waves.has(n)) {
    waves.add(n);
    const peak = 50 / n, end = 100 / n, off = 'box-shadow:inset 0 0 0 1px #ffd76a33', on = 'box-shadow:inset 0 0 0 1px #ffd76a66,0 0 14px #ffd76a;border-color:#ffe9a8';
    const st = document.createElement('style');
    st.textContent = `@keyframes wave${n}{0%{${off}}${peak.toFixed(2)}%{${on}}${end.toFixed(2)}%,100%{${off}}}`;
    document.head.appendChild(st);
  }
  steps.forEach((s, i) => s.querySelectorAll<HTMLElement>('.opt.avail').forEach(o => {
    o.style.animation = `wave${n} ${(n * WAVE).toFixed(2)}s ease-in-out ${(i * WAVE).toFixed(2)}s infinite`;
  }));
}

export function closeMenu(): void { view = ''; W.quiet = false; picker = null; ov.hidden = true; ov.innerHTML = ''; ov.className = ''; onResume(); }
function open(v: View): void { view = v; ov.hidden = false; for (const k in W.keys) W.keys[k] = false; W.mouse.l = W.mouse.r = false; if (W.mode === 'play') W.mode = 'menu'; render(); }
let picked = false;
export const openBook = (tab?: string) => { if (!picked || !unlocked(sel)) sel = tree === 'fo' ? (S.slots[0].form || 'ball') : (S.slots[0].el || 'fire'); openGrim('spells', tab); };
/** C or the character button: the Self pages, at the tree when points are waiting. */
export const openChar = () => openGrim('self', pointsFree() > 0 ? 'tree' : undefined);
export const openJournal = () => { deedFull = ''; openGrim('journal'); };
/** Where the mage is on screen, so the book grows out of (and later shrinks back into) the mage. */
function aimAtMage(): void {
  const cv = document.getElementById('c') as HTMLCanvasElement, r = cv.getBoundingClientRect();
  const px = r.left + (W.P.x - W.cam.x) * ZOOM / VW * r.width, py = r.top + (W.P.y - W.cam.y) * ZOOM / VH * r.height;
  ov.style.setProperty('--fx', `${Math.round(px - innerWidth / 2)}px`); ov.style.setProperty('--fy', `${Math.round(py - innerHeight / 2)}px`);
}
export function openPause(): void { if (view !== 'grim') { aimAtMage(); bookGrow = true; } open('pause'); }
export function openTitle(): void {
  view = 'title'; confirm = null; ov.hidden = false; W.mode = 'start'; render();
  // While the menu is up, load the place Continue leads to (and its neighbours), so the game opens at once.
  const n = latestSlot(), z = n ? slotMeta(n)?.zone : 'hub';
  preloadAround(z && ZONES[z] ? z : 'hub');
}
let talkTo = '';
export function openTalk(npc: string): void { talkTo = npc; open('talk'); }
/** Esc: step back one screen. */
export function back(): void {
  if (view === 'slots' || view === 'start') { view = 'title'; confirm = null; render(); }
  else if (view === 'options') { view = optionsFrom; render(); }
  else if (view === 'title') return;
  else if (picker) { picker = null; render(); }
  else if (view === 'pause' || view === 'grim') closeBook();
  else closeMenu();
}

/** Re-render whatever menu is open (called after any change). */
export function render(): void {
  if (!view) return;
  // With the book out, the world behind it is drawn without text or interface.
  W.quiet = view === 'pause' || view === 'grim' || (view === 'options' && optionsFrom === 'pause');
  const body = view === 'title' ? titleView() : view === 'slots' ? slotsView() : view === 'options' ? optionsView() : view === 'pause' ? pauseView()
    : view === 'start' ? startView() : view === 'grim' ? grimView() : talkView();
  ov.className = view === 'talk' || view === 'pause' || view === 'grim' || (view === 'options' && optionsFrom === 'pause') ? 'see' : inTitle() ? 'titlebg' : '';
  ov.innerHTML = body;
  staggerGlow(ov);
  ov.style.background = ''; ov.style.setProperty('--el', '#b9a8ff');
}

// ---------- main menu ----------
/** Rune images (Kenney), written out in full so the build can inline them. */
const RUNES = ['asset:rune0.png', 'asset:rune1.png', 'asset:rune2.png', 'asset:rune3.png', 'asset:rune4.png', 'asset:rune5.png', 'asset:rune6.png', 'asset:rune7.png', 'asset:rune8.png', 'asset:rune9.png', 'asset:rune10.png', 'asset:rune11.png'];
/** Drifting motes of the four elements behind the title. Fixed positions so re-renders do not jump. */
const MOTES = Array.from({ length: 34 }, (_, i) => {
  const r = (k: number) => { const h = Math.sin(i * 12.9898 + k * 78.233) * 43758.5453; return h - Math.floor(h); };
  return `<i style="left:${(r(1) * 100).toFixed(1)}%;--c:${ELEMENTS[BASE_ELS[i % 4]].c};--s:${(4 + r(2) * 9).toFixed(1)}px;animation-duration:${(9 + r(3) * 12).toFixed(1)}s;animation-delay:-${(r(4) * 20).toFixed(1)}s"></i>`;
}).join('') + Array.from({ length: 12 }, (_, i) => {
  // Faint runes floating around the edges (rune images by Kenney).
  const a = i / 12 * Math.PI * 2, x = 50 + Math.cos(a) * 44, y = 50 + Math.sin(a) * 40;
  return `<b style="left:${x.toFixed(1)}%;top:${y.toFixed(1)}%;--c:${ELEMENTS[BASE_ELS[i % 4]].c};--m:url(${RUNES[i]});animation-delay:-${i * .7}s"></b>`;
}).join('');
function ago(t: number): string {
  const m = Math.round((Date.now() - t) / 60000);
  return m < 1 ? 'just now' : m < 60 ? `${m} min ago` : m < 60 * 24 ? `${Math.round(m / 60)} h ago` : `${Math.round(m / 1440)} days ago`;
}
const hm = (sec: number) => `${Math.floor(sec / 3600)}h ${String(Math.floor(sec / 60) % 60).padStart(2, '0')}m`;
function titleView(): string {
  const last = latestSlot(), m = last ? slotMeta(last) : null;
  return `<div class="motes" aria-hidden="true">${MOTES}</div><div class="title">
    <h1>Arcanum</h1><p class="tag">A wandering mage, and every element there is to learn.</p>
    <div class="tmenu">
      <button class="tb" data-continue ${m ? '' : 'disabled'}><i class="mi" style="--m:url(asset:ui-forward.png)"></i>Continue${m ? `<small>Slot ${last} · level ${m.lvl} · ${ZONES[m.zone]?.name || ''}</small>` : '<small>No saved game yet</small>'}</button>
      <button class="tb" data-slots="new"><i class="mi" style="--m:url(asset:ui-plus.png)"></i>New game</button>
      <button class="tb" data-slots="load"><i class="mi" style="--m:url(asset:ui-open.png)"></i>Load game</button>
      <button class="tb" data-options><i class="mi" style="--m:url(asset:ui-gear.png)"></i>Options</button>
    </div><p class="ver">v${VERSION}</p></div>`;
}
function slotCard(n: number): string {
  const m = slotMeta(n), c = m?.el ? ELEMENTS[m.el].c : '#5b5689';
  const ask = confirm && confirm.n === n ? confirm.act : null;
  const info = m ? `<div class="sc-ic" style="--c:${c}">${m.el ? `<svg viewBox="0 0 512 512">${ICON[m.el]}</svg>` : ''}</div>
      <div class="sc-t"><b>Slot ${n} · ${m.el ? ELEMENTS[m.el].name + ' mage' : 'Mage'}</b>
      <span>Level ${m.lvl} · ${ZONES[m.zone]?.name || m.zone} · Arcane insight ${m.insight}</span>
      <small>${hm(m.played || 0)} played · last played ${ago(m.lastSeen)}</small></div>`
    : `<div class="sc-ic empty"></div><div class="sc-t"><b>Slot ${n}</b><span class="mut">Empty</span></div>`;
  let acts = '';
  if (ask === 'over') acts = `<div class="sc-ask"><span>Overwrite this game? It cannot be undone.</span><button class="btn danger" data-over="${n}">Overwrite</button><button class="btn" data-cancel>Cancel</button></div>`;
  else if (ask === 'del') acts = `<div class="sc-ask"><span>Delete this game? It cannot be undone.</span><button class="btn danger" data-del="${n}">Delete</button><button class="btn" data-cancel>Cancel</button></div>`;
  else if (slotsMode === 'new') acts = `<button class="btn" data-pick="${n}">${m ? 'Start over here' : 'Start here'}</button>`;
  else acts = m ? `<button class="btn primary" data-load="${n}">Load</button><button class="btn" data-askdel="${n}" title="Delete"><i class="mi" style="--m:url(asset:ui-trashcan.png)"></i>Delete</button>` : '';
  return `<div class="scard${m ? '' : ' none'}${ask ? ' asking' : ''}" style="--c:${c}">${info}<div class="sc-a">${acts}</div></div>`;
}
function slotsView(): string {
  return `<div class="motes" aria-hidden="true">${MOTES}</div><div class="panel narrow"><h2>${slotsMode === 'new' ? 'New game' : 'Load game'}</h2>
    <p class="mut">${slotsMode === 'new' ? 'Choose a slot for your new mage.' : 'Choose a game to continue.'}</p>
    <div class="scards">${Array.from({ length: SLOTS }, (_, i) => slotCard(i + 1)).join('')}</div>
    <button class="btn" data-back>Back <kbd>Esc</kbd></button></div>`;
}
const CONTROLS: [string, string][] = [['W A S D', 'Move'], ['Mouse', 'Aim'], ['Left click or 1', 'Cast slot 1'], ['Right click or 2', 'Cast slot 2'], ['3, 4', 'Cast slots 3 and 4'],
  ['Hold', 'Channel, orbit, beam and aura are held'], ['Shift', 'Run (no casting while running)'], ['Space', 'Dash, briefly untouchable'], ['E', 'Talk'], ['T or Tab', 'Spellbook'], ['C', 'Character'], ['J', 'Journal'], ['Esc', 'Pause, or close a menu']];
function optionsView(): string {
  const tog = (k: 'dmgNumbers' | 'shake', label: string, sub: string) => `<button class="tog" data-tog="${k}" aria-pressed="${settings[k]}"><span><b>${label}</b><small>${sub}</small></span><i></i></button>`;
  return `${optionsFrom === 'title' ? `<div class="motes" aria-hidden="true">${MOTES}</div>` : ''}<div class="panel narrow"><h2>Options</h2>
    ${tog('dmgNumbers', 'Damage numbers', 'Show the numbers that pop up when something is hit.')}
    ${tog('shake', 'Screen shake', 'Shake the view a little when you are hit hard.')}
    <div class="seg"><span><b>Health and mana</b><small>An orb with a mana arc, or two bars.</small></span>
      <div>${(['orb', 'bars'] as const).map(h => `<button data-health="${h}" aria-pressed="${settings.health === h}">${h === 'orb' ? 'Orb' : 'Bars'}</button>`).join('')}</div></div>
    <div class="seg"><span><b>Interface size</b><small>Size of the health, spells and quest panels.</small></span>
      <div>${(['small', 'normal', 'large'] as const).map(h => `<button data-hud="${h}" aria-pressed="${settings.hud === h}">${h[0].toUpperCase() + h.slice(1)}</button>`).join('')}</div></div>
    <h3>Controls</h3><dl class="keys">${CONTROLS.map(([k, d]) => `<dt>${k}</dt><dd>${d}</dd>`).join('')}</dl>
    <button class="btn" data-back>Back <kbd>Esc</kbd></button><p class="credit">${ICON_CREDIT}</p></div>`;
}
// ---------- the grimoire, closed: the pause menu ----------
// The cover carries a magic circle of the elements, different for every player: the element you started with sits at
// the heart, the other three base elements on a triangle around it, and each element made from two others sits
// exactly between its parents: the three made from two outer elements on the ring between them, the three made with
// your first element halfway along its spokes. Each line is drawn in the colour of the base element it comes from
// (the path from fire to steel is fire, from earth to steel is earth). A rune is dark until you learn its element,
// flares the first time you see it lit, and glows a little brighter as its mastery grows; past base mastery it pulses.
// The leather takes your robe colour.
const CX = 200, CY = 200, RR = 140;
/** The base elements clockwise from the east, as the roads out of Hollowmere. */
const COMPASS: El[] = ['fire', 'water', 'wind', 'earth'];
/** The element you started with (older saves: your strongest base element). */
export function firstElement(): El {
  if (S.first) return S.first as El;
  return [...BASE_ELS].sort((a, b) => S.xp[b] - S.xp[a])[0] as El;
}
/** Forms make the same shape: the ball at the heart, lance, nova and channel around it, every blend between its parents. */
const FORM_RING: MId[] = ['lance', 'nova', 'channel'];
const blendIn = (ids: MId[], a: MId, b: MId): MId => ids.find(id => { const p = (def(id) as { parents?: MId[] }).parents; return !!p && p.includes(a) && p.includes(b); })!;
/**
 * The circle of runes. kind 'el' is the elements (your first element at the heart), 'fo' the forms (the ball at the heart).
 * pick: the circle inside the book, where runes are buttons with their mastery and a dot when a choice waits.
 */
function runeCircle(kind: 'el' | 'fo' = 'el', pick = false): string {
  const ids = (kind === 'el' ? ELS : FORM_IDS.filter(f => f !== 'shield')) as MId[];
  let F: MId, outer: MId[];
  if (kind === 'el') { const f = firstElement(), i0 = COMPASS.indexOf(f); F = f; outer = [3, 1, 2].map(k => COMPASS[(i0 + k) % 4]); }
  else { F = 'ball'; outer = FORM_RING; }
  const pt = (deg: number, r = RR): [number, number] => [CX + Math.cos(deg * Math.PI / 180) * r, CY + Math.sin(deg * Math.PI / 180) * r];
  const pos = new Map<MId, [number, number]>([[F, [CX, CY]]]);
  const angs = [-90, 30, 150];
  outer.forEach((e, k) => pos.set(e, pt(angs[k])));
  const ringBlends = outer.map((e, k) => { const n = outer[(k + 1) % 3], d = blendIn(ids, e, n); pos.set(d, pt(angs[k] + 60)); return { a: e, b: n, d }; });
  const spokes = outer.map((e, k) => { const d = blendIn(ids, F, e), [x, y] = pt(angs[k], RR / 2); pos.set(d, [x, y]); return { e, d }; });
  const lit = (e: MId) => unlocked(e);
  const fresh = kind === 'el' && !pick ? [...pos.keys()].filter(e => lit(e) && !(S.cover || []).includes(e)) : [];
  // a line from a parent to a blend, in the parent's colour: faint until the parent is known, full once both are
  const seg = (from: MId, to: MId, d: string) => `<path d="${d}" class="rl${lit(from) ? ' on' : ''}${lit(from) && lit(to) ? ' both' : ''}" style="--c:${color(from)}"/>`;
  const P = (e: MId) => pos.get(e)!.map(v => v.toFixed(1)).join(' ');
  const arc = (e: MId, sweep: 0 | 1) => { const [x, y] = pos.get(e)!; return `A${RR} ${RR} 0 0 ${sweep} ${x.toFixed(1)} ${y.toFixed(1)}`; };
  let lines = '';
  for (const r of ringBlends) lines += seg(r.a, r.d, `M${P(r.a)} ${arc(r.d, 1)}`) + seg(r.b, r.d, `M${P(r.b)} ${arc(r.d, 0)}`);
  for (const sp of spokes) lines += seg(F, sp.d, `M${P(F)} L${P(sp.d)}`) + seg(sp.e, sp.d, `M${P(sp.e)} L${P(sp.d)}`);
  const runes = [...pos.keys()].map(e => {
    const [x, y] = pos.get(e)!, s = e === F ? 46 : outer.includes(e) ? 41 : 34;
    return `<g transform="translate(${x.toFixed(1)} ${y.toFixed(1)})">${runeMark(e, s, pick, fresh.includes(e), e === F)}</g>`;
  }).join('');
  if (fresh.length) { S.cover = [...(S.cover || []), ...fresh]; save(); }
  const what = kind === 'el' ? 'elements' : 'forms';
  return `<svg class="runes${pick ? " inbook" : ""}" viewBox="0 0 400 400" aria-label="Runes of the ${what} you have learned">
    <circle cx="200" cy="200" r="188" class="ring o"/><circle cx="200" cy="200" r="178" class="ring"/>
    ${Array.from({ length: 48 }, (_, i) => { const a = i / 48 * Math.PI * 2, r1 = i % 4 ? 182 : 178; return `<line x1="${200 + Math.cos(a) * r1}" y1="${200 + Math.sin(a) * r1}" x2="${200 + Math.cos(a) * 188}" y2="${200 + Math.sin(a) * 188}" class="tick"/>`; }).join('')}
    <circle cx="200" cy="200" r="${RR}" class="ring"/>
    ${lines}${runes}</svg>`;
}
/** One rune, centred on (0, 0). In the book it is a button: unknown magic shows a "?", known magic its mastery. */
/**
 * Mastery shown as points orbiting the rune, no numbers (steps measured against the rune's own base mastery, so forms,
 * whose base mastery ends at 30, step later than elements):
 * 1 no points; 2-5 one point; 6-9 two; 10-14 three; 15-19 four; 20 (base mastered) five.
 * Deep mastery lights them up in gold one by one: 21-22 one, 23-24 two, 25-26 three, 27-28 four, 29 all five;
 * at 30 (complete) the ring they sit on lights up too.
 */
export function runeOrbit(e: MId): { n: number; lit: number; full: boolean } {
  if (!unlocked(e)) return { n: 0, lit: 0, full: false };
  const L = levelOf(e), b = baseMax(e), d = deepMax(e) - b;
  if (L >= deepMax(e)) return { n: 5, lit: 5, full: true };
  if (L > b) { const k = (L - b) * 10 / d; return { n: 5, lit: k >= 9 ? 5 : k >= 7 ? 4 : k >= 5 ? 3 : k >= 3 ? 2 : 1, full: false }; }
  const f = L / b;
  return { n: f >= 1 ? 5 : f >= .75 ? 4 : f >= .5 ? 3 : f >= .3 ? 2 : f >= .1 ? 1 : 0, lit: 0, full: false };
}
const GOLD = '#ffd76a';
/** Where the points sit for each count: one up; up and down; a triangle; a square; five around. */
const ORBIT_AT: Record<number, number[]> = { 1: [-90], 2: [-90, 90], 3: [-90, 30, 150], 4: [-90, 0, 90, 180], 5: [-90, -18, 54, 126, 198] };
/** The orbit for a rune of radius 30 (scaled to fit). */
function runeOrbitSvg(o: { n: number; lit: number; full: boolean }, c: string): string {
  if (!o.n) return '';
  const ro = 41;
  let h = `<circle r="${ro}" class="ro${o.full ? ' full' : ''}" style="--oc:${o.full ? GOLD : c}"/>`;
  if (o.full) h += `<circle r="${ro + 7}" class="ro full" style="--oc:${GOLD}"/>`;
  ORBIT_AT[o.n].forEach((deg, i) => {
    const a = deg * Math.PI / 180, x = (Math.cos(a) * ro).toFixed(1), y = (Math.sin(a) * ro).toFixed(1), lit = i < o.lit;
    h += `<circle cx="${x}" cy="${y}" r="${lit ? 6.2 : 5.6}" class="op${lit ? ' lit' : ''}" style="--oc:${lit ? GOLD : c}"/>${lit ? `<circle cx="${x}" cy="${y}" r="2.2" class="os"/>` : ''}`;
  });
  return h;
}
function runeMark(e: MId, s: number, pick: boolean, flare: boolean, heart: boolean): string {
  const on = unlocked(e), L = levelOf(e), g = Math.min(1, L / deepMax(e)), c = color(e), known = on || visible(e) || S.xp[e] > 0;
  const glow = on ? `filter:drop-shadow(0 0 ${(1 + 6 * g).toFixed(1)}px ${c}) drop-shadow(0 0 ${(.5 + 1.5 * g).toFixed(1)}px ${c})` : '';
  const cls = `rune${on ? ' on' : ''}${on && L > baseMax(e) ? ' deep' : ''}${flare ? ' flare' : ''}${heart ? ' heart' : ''}${pick && sel === e ? ' sel' : ''}${pick && known ? ' btn' : ''}${pick && pending(e) ? ' pend' : ''}`;
  const name = pick && !known ? 'Unknown' : def(e).name, r = s / 2 + 5;
  // digits and "?" are as tall as capitals, so a baseline 0.35em below the centre puts their ink in the middle
  const icon = pick && !known ? `<text class="rq" dy=".35em" font-size="${s * .6}">?</text>` : `<g transform="translate(${-s / 2} ${-s / 2}) scale(${s / 512})" class="rg">${ICON[e]}</g>`;
  return `<g class="${cls}" style="--c:${c};--g:${(.5 + .5 * g).toFixed(2)};${glow}"${pick && known ? ` data-rid="${e}" tabindex="0" role="button" aria-label="${name}"` : ''}>
    ${runeOrbit(e).n ? `<g transform="scale(${(r / 30 * .86).toFixed(3)})">${runeOrbitSvg(runeOrbit(e), c)}</g>` : ''}<circle r="${r}" class="rd"/><title>${name}${on ? ` · mastery ${L}` : known ? ' · not learned yet' : ' · not seen yet'}${heart && !pick ? ' · your first element' : ''}${pending(e) ? ` · ${pending(e)} to choose` : ''}</title>
    ${icon}</g>`;
}
/** Set when the pause book is opened, so it grows out of the mage once (not on every redraw). */
let bookGrow = false;
function pauseView(): string {
  const grow = bookGrow; bookGrow = false;
  const learned = (Object.keys(ELEMENTS) as El[]).filter(e => unlocked(e)).length;
  const leather = leatherOf();
  return `<div class="grim${grow ? ' grow' : ''}" style="--leather:${leather}">
    ${marks('')}
    <div class="cover">
      <i class="cfit tl"></i><i class="cfit tr"></i><i class="cfit bl"></i><i class="cfit br"></i>
      <h2>Grimoire</h2><p class="sub">of ${S.name || "a wandering mage"} · level ${S.lvl} · ${learned} of 10 runes</p>
      ${runeCircle()}
      <div class="cbtns"><button data-close>Resume <kbd>Esc</kbd></button><button data-options>Options</button><button data-quit>Save and return to the title</button></div>
      <p class="saved">Your game also saves on its own every few seconds.</p>
    </div>
  </div>`;
}
/** Close the pause book: it shrinks back into the mage, then the game resumes. */
function closeBook(): void {
  const g = ov.querySelector('.grim, .gopen');
  if (!g || matchMedia('(prefers-reduced-motion: reduce)').matches) { closeMenu(); return; }
  g.classList.remove('grow'); g.classList.add('shrink');
  setTimeout(() => { if (view === 'pause' || view === 'grim') closeMenu(); }, 260);
}
function startView(): string {
  if (!S.race) S.race = 'human';
  if (!S.name) { S.name = raceName(); nameRolled = true; }
  return `<div class="motes" aria-hidden="true">${MOTES}</div><div class="start panel"><h2>A new mage</h2>
    <p class="lead">You are a wandering mage with almost nothing: one element and the simplest form of magic, the ball. Everything else you learn by using magic and by facing it.</p>
    <div class="nmrow"><span>Your name</span><label class="nm"><input data-name value="${S.name.replace(/"/g, '&quot;')}" maxlength="24" aria-label="Your name" spellcheck="false"><button class="dice" data-dice title="Another name" aria-label="Pick a random name">${DIE}</button></label></div>
    <h3 class="fe">Choose your race</h3>
    <div class="races">${RACE_IDS.map(r => `<button class="rpick${S.race === r ? ' on' : ''}" data-race="${r}" aria-pressed="${S.race === r}">
      <img src="${PERSON_SRC['mage-' + (r === 'human' ? '' : r + '-') + 'purple']}" alt=""><b>${RACES[r].name}</b><em>${RACES[r].trait}</em></button>`).join('')}</div>
    <p class="rdesc"><b>${RACES[S.race as Race].trait}.</b> ${RACES[S.race as Race].desc} Your race is for good: you cannot change it later.</p>
    <h3 class="fe">Choose your first element</h3>
    <div class="els">${BASE_ELS.map(e => `<button class="elpick" data-start="${e}" style="--c:${ELEMENTS[e].c}">
      <svg viewBox="0 0 512 512" aria-hidden="true">${ICON[e]}</svg><b>${ELEMENTS[e].name}</b><em>${ELEMENTS[e].tag}</em><span>${ELEMENTS[e].desc}</span></button>`).join('')}</div>
    <p class="help">WASD to move, mouse to aim. Left click casts your first spell. T opens the spellbook, C the character, J the journal, E talks, Esc pauses.</p>
    <button class="btn" data-back>Back <kbd>Esc</kbd></button></div>`;
}

// ---------- spellbook ----------
const KEYS = ['Left click · 1', 'Right click · 2', 'Key 3', 'Key 4'];
function icon(id: MId, c: string, filled: boolean): string {
  return `<svg viewBox="0 0 512 512" aria-hidden="true" class="ic${filled ? ' f' : ''}" style="--c:${c}">${ICON[id]}</svg>`;
}
const TIER_TEXT = ['', 'sometimes (30%) applies its status, with half its damage over time', 'always applies its status, with half its damage over time', 'always applies its status, at full strength'];
function infusionEditor(i: number): string {
  const s = S.slots[i];
  if (!s.el) return '';
  const L = levelOf(s.el);
  if (L < INFUSE_AT) return `<p class="infl mut">Infusion opens at ${ELEMENTS[s.el].name} mastery ${INFUSE_AT} (now ${L}).</p>`;
  const opts = ELS.filter(e => e !== s.el && unlocked(e));
  const inf = s.inf && opts.includes(s.inf) ? s.inf : null;
  let carryHtml = '';
  if (inf) {
    const max = carryMax(inf), active = ELEMENTS[inf].miles.flatMap(m => mileOpts(m).map(([n, d]) => ({ n, d, L: m[0] }))).filter(o => M(inf, o.n));
    const chosen = (s.carry || []).filter(n => active.some(o => o.n === n));
    carryHtml = `<p class="mut">${ELEMENTS[inf].name} ${TIER_TEXT[infTier(inf)]}. Carries ${chosen.length} of ${max} milestone${max === 1 ? '' : 's'} (one per 10 ${ELEMENTS[inf].name.toLowerCase()} mastery).</p>
      ${active.length ? `<div class="chips">${active.map(o => { const on = chosen.includes(o.n); return `<button class="chip" style="--c:${ELEMENTS[inf].c}" data-slot="${i}" data-carry="${o.n}" aria-pressed="${on}" title="${o.d}" ${!on && chosen.length >= max ? 'disabled' : ''}>${o.n}</button>`; }).join('')}</div>`
        : `<p class="mut">No ${ELEMENTS[inf].name.toLowerCase()} milestones unlocked to carry yet.</p>`}
      ${selfCombo(s.el, inf) && comboFor(s.el, inf) ? `<p class="mut gold">Both at 20: this spell sets off ${comboFor(s.el, inf)!.name} on its own.</p>` : ''}`;
  }
  return `<details class="inf" data-infd="${i}" open><summary>Infusion <span style="color:${inf ? ELEMENTS[inf].c : 'var(--mut)'}">${inf ? ELEMENTS[inf].name : 'none'}</span></summary>
    <div class="chips"><button class="chip" data-slot="${i}" data-inf="" aria-pressed="${!inf}">None</button>
    ${opts.map(e => `<button class="chip" style="--c:${ELEMENTS[e].c}" data-slot="${i}" data-inf="${e}" aria-pressed="${inf === e}">${ELEMENTS[e].name}</button>`).join('')}</div>${carryHtml}</details>`;
}

/** Icon markup for an element or form (paths from game-icons.net, see data/icons.ts). */
const ICON = Object.fromEntries(Object.entries(ICON_PATHS).map(([k, d]) => [k, `<path fill="currentColor" d="${d}"/>`])) as Record<MId, string>;

const has = (id: MId, L: number) => unlocked(id) && levelOf(id) >= L;

function optBtn(kind: 'o' | 'm', id: MId, L: number, i: number, label: string, s: OptState, sub = ''): string {
  const tip = s === 'later' ? `Also opens at level ${L + DEEP}` : s === 'deep' ? 'Opened by deep mastery' : s === 'avail' ? 'Choose' : s === 'locked' ? `Opens at level ${L}` : sub;
  return `<button class="opt ${s}" data-${kind}="${id}:${L}:${i}" ${s === 'locked' || s === 'deep' ? 'disabled' : ''}>${label}<small>${tip}</small></button>`;
}
function lockReason(id: MId): string {
  const d = def(id);
  if (d.kind === 'derived') return `Opens when ${(d as { parents: MId[] }).parents.map(p => `${def(p).name} reaches ${DERIVED_NEED} (now ${levelOf(p)})`).join(' and ')}, and your own understanding of it reaches 3 (now ${levelOf(id)}). Facing it teaches only the first 2 levels; after that it grows a little whenever you use its parents.`;
  if (isEl(id)) return 'Not learned yet. Be hit by it or dodge it to begin understanding it, or ask a teacher.';
  return `Opens at understanding ${FORM_FIRST} (now ${levelOf(id)}). Use the forms next to it, face it in battle, or ask Old Maren.`;
}
function detail(): string {
  const id = sel, d = def(id), c = color(id), open = unlocked(id), L = levelOf(id);
  const type = isEl(id) ? (d.kind === 'derived' ? `Derived element: ${(d as { parents: MId[] }).parents.map(p => def(p).name).join(' + ')}` : 'Base element')
    : d.kind === 'start' ? 'Starting form' : d.kind === 'derived' ? `Derived form: ${(d as { parents: MId[] }).parents.map(p => def(p).name).join(' + ')}` : 'Base form';
  let rows = '';
  const far = Math.min(baseMax(id), seenUpTo(id));
  for (let lv = 1; lv <= far; lv++) {
    const m = d.miles.find(x => x[0] === lv);
    if (m) {
      const opts = mileOpts(m);
      if (opts.length === 1) rows += `<div class="step mile"><span class="lvn" style="background:${c}">${lv}</span>${optBtn('m', id, lv, 0, `<b>${m[1]}</b> ${m[2]}`, mileState(id, lv, 0), 'Unlocked')}</div>`;
      else {
        rows += `<div class="step mile two"><span class="lvn" style="background:${c}">${lv}</span>${opts.map(([n, t], i) => optBtn('m', id, lv, i, `<b>${n}</b> ${t}`, mileState(id, lv, i as 0 | 1), 'Chosen')).join('')}</div>`;
        if (merged(id, lv) && m.length === 6) rows += `<div class="merged" style="--c:${c}">Merged: ${m[5]}</div>`;
      }
      continue;
    }
    rows += `<div class="step"><span class="lvn">${lv}</span>${options(id, lv).map((o, i) => optBtn('o', id, lv, i, o.label, optState(id, lv, i as 0 | 1))).join('')}</div>`;
  }
  if (far < baseMax(id)) rows += `<p class="mut hidden">Levels beyond ${far} are hidden until you understand ${d.name} better. You see ${sight()} level${sight() > 1 ? 's' : ''} ahead.</p>`;
  const teaches = NEIGH[id].length ? `Using it also teaches ${NEIGH[id].map(n => def(n).name).join(', ')}.` : '';
  const pct = Math.round(progressOf(id) * 100);
  return `<div class="detail"><p class="k">${type}</p><h3 style="color:${c}">${d.name}</h3>
    ${isEl(id) && ELEMENTS[id as El].tag ? `<p class="etag">${ELEMENTS[id as El].tag}</p>` : ''}<p>${d.desc}${isEl(id) ? ` Leaves ${ELEMENTS[id as El].status}.` : ''}</p>
    <p class="big">${open ? `Mastery ${L}` : 'Locked'} <span class="mut">· ${pct}% to ${Math.min(L + 1, deepMax(id))}</span>${pending(id) ? ` · <span class="gold">${pending(id)} to choose</span>` : ''}</p>
    <div class="bar"><i style="width:${Math.min(100, S.xp[id] / xpForLevel(id, deepMax(id)) * 100)}%;background:${c}"></i><em style="left:${xpForLevel(id, baseMax(id)) / xpForLevel(id, deepMax(id)) * 100}%"></em></div>
    <p class="mut">${open ? `Base mastery ends at ${baseMax(id)}; levels ${baseMax(id) + 1} to ${deepMax(id)} are deep mastery and open what you skipped.` : lockReason(id)} ${teaches}</p>
    ${open ? '<p class="mut free">You can switch between the two options of any level you have reached at any time, for free. Click the other one to swap.</p>' : ''}
    <div class="ladder">${rows}</div></div>`;
}
// ---------- character ----------
/** One branch of the character tree, as a column of nodes. */
function charCol(b: number): string {
  const pts = pointsFree();
  return CHAR_NODES.filter(n => n.branch === b).sort((x, y) => x.tier - y.tier).map(n => {
    const have = S.nodes.includes(n.id), prev = CHAR_NODES.find(x => x.branch === b && x.tier === n.tier - 1);
    const can = !have && pts > 0 && (!prev || S.nodes.includes(prev.id));
    const st = have ? 'have' : can ? 'can' : 'no';
    return `<div class="cnw ${st}${n.keystone ? ' key' : ''}"><button class="cn${have ? ' have' : ''}${n.keystone ? ' key' : ''}" data-node="${n.id}" ${have || can ? '' : 'disabled'}>
      ${n.keystone ? '<em>Keystone</em>' : ''}<b>${n.name}</b><span>${n.desc}</span><small>${have ? 'Taken · click to give back' : can ? 'Take' : prev && !S.nodes.includes(prev.id) ? `Needs ${prev.name}` : 'No points left'}</small></button></div>`;
  }).join('');
}
// ---------- the grimoire, open: two pages, tabs on top, bookmarks on the right ----------
// The Journal and the mirror (Self) live in the open book; Spells and the character tree join it next.
type Sec = 'spells' | 'journal' | 'self';
const SECS: Record<Sec, { name: string; tabs: [string, string][] }> = {
  spells: { name: 'Spells', tabs: [['make', 'Spells'], ['el', 'Elements'], ['fo', 'Forms'], ['in', 'Insight']] },
  journal: { name: 'Journal', tabs: [['quests', 'Quests'], ['deeds', 'Deeds'], ['notes', 'Field notes'], ['combos', 'Combos'], ['seals', 'Seals'], ['know', 'Knowledge']] },
  self: { name: 'Self', tabs: [['profile', 'Profile'], ['tree', 'Character tree'], ['mirror', 'Mirror']] },
};
let gsec: Sec = 'journal', gtab = 'quests', gsel = '', gturn = '';
/** The deed open in full on the Deeds tab, if any. */
let deedFull = '';
const selTab: Record<Sec, string> = { spells: 'make', journal: 'quests', self: 'profile' };
/** The spell slot open on the right page of the Spells tab. */
let slotSel = 0;
/** Open the book at a section (from the game it grows out of the mage; from the cover it just opens). */
function openGrim(sec: Sec, tab?: string): void {
  const from = view === 'pause' || view === 'grim' ? view : '';
  if (gsec !== sec || tab) gturn = 'turn';
  gsec = sec; gtab = tab || selTab[sec]; selTab[sec] = gtab; gsel = '';
  if (sec === 'spells') syncTree();
  if (!from) { aimAtMage(); bookGrow = true; } else if (from === 'pause') gturn = 'opencover';
  open('grim');
}
const leatherOf = () => ROBES[S.leather && S.leather !== 'robe' ? S.leather : S.robe || 'purple'];
const scrollSvg = '<svg viewBox="0 0 24 24"><rect x="6" y="4" width="12" height="16" rx="1.5" fill="#efe2bf"/><rect x="4" y="2.5" width="16" height="4" rx="2" fill="#d8c48a"/><rect x="4" y="17.5" width="16" height="4" rx="2" fill="#d8c48a"/><path d="M9 10h6M9 13h6" stroke="#8a6a3a" stroke-width="1.4"/></svg>';
function marks(active: string): string {
  const mark = (v: string, c: string, iconH: string, name: string, key: string) =>
    `<button data-gv="${v}" class="${active === v ? 'on' : ''}" style="--c:${c}"><span class="mi2">${iconH}</span><b>${name}</b><kbd>${key}</kbd></button>`;
  return `<div class="ribbons">${mark('spells', '#b8452c', `<svg viewBox="0 0 512 512">${ICON.ball}</svg>`, 'Spells', 'T')}${mark('self', '#3f6fb0', `<img src="${PERSON_SRC[mageSprite()]}" alt="">`, 'Self', 'C')}${mark('journal', '#3f7f50', scrollSvg, 'Journal', 'J')}</div>`;
}
/** Pages written on dark vellum: the ones that hold the game's own cards. */
const NIGHT = ['make', 'el', 'fo', 'in', 'tree'];
function grimView(): string {
  const grow = bookGrow; bookGrow = false; const turn = gturn; gturn = '';
  const tabs = SECS[gsec].tabs.map(([id, label]) => `<button data-gt="${id}" class="${gtab === id ? 'on' : ''}">${label}${id === 'tree' && pointsFree() > 0 ? `<i class="tdot">${pointsFree()}</i>` : ''}</button>`).join('');
  const [left, right] = gsec === 'journal' ? journalPages() : gsec === 'spells' ? spellPages() : gtab === 'tree' ? treePages() : gtab === 'profile' ? profilePages() : mirrorPages();
  const night = gsec !== 'journal' && NIGHT.includes(gtab) ? ' night' : '';
  const tint = gsec === 'spells' && (gtab === 'el' || gtab === 'fo') ? ` style="--el:${color(sel)}"` : '';
  return `<div class="gopen${grow ? ' grow' : ''}${turn ? ' ' + turn : ''}" style="--leather:${leatherOf()}">
    <div class="gtabs"><kbd>Q</kbd>${tabs}<kbd>E</kbd></div>
    ${marks(gsec)}
    <div class="gspread">
      <section class="gpage l${night} t-${gtab}">${left}</section><section class="gpage r${night} t-${gtab}"${tint}>${right}<button class="gx" data-close title="Close the book (Esc)">×</button></section>
    </div></div>`;
}
function journalPages(): [string, string] {
  if (gtab === 'quests') {
    const order = { ready: 0, active: 1, done: 2 } as const, live = (id: string) => ['active', 'ready'].includes(S.quests[id]?.state);
    const qs = QUESTS.filter(q => S.quests[q.id]).sort((x, y) => order[S.quests[x.id].state] - order[S.quests[y.id].state]);
    if (!gsel || !qs.some(q => q.id === gsel)) gsel = qs[0]?.id || '';
    const list = qs.map(q => { const st = S.quests[q.id].state; return `<button class="li ${st}${gsel === q.id ? ' sel' : ''}" data-gs="${q.id}"><b>${q.name}</b><i>${st === 'active' ? questProgress(q.id) : st === 'ready' ? 'completed' : 'rewarded'}</i>${S.pinned.includes(q.id) && st !== 'done' ? '<em>pinned</em>' : ''}</button>`; }).join('');
    const left = `<h2>Quests</h2><p class="hint">Pin up to 3 to follow them on screen (${S.pinned.filter(live).length}/3 pinned).</p><div class="list">${list || '<p class="hint">No quests yet. Talk to Warden Tobin in Hollowmere.</p>'}</div>`;
    const q = QUESTS.find(x => x.id === gsel);
    if (!q) return [left, '<p class="hint big">Quests you take will be written here.</p>'];
    const st = S.quests[q.id], pin = S.pinned.includes(q.id), full = S.pinned.filter(live).length >= 3;
    const goal = q.goal.kind === 'kills' ? q.goal.n : q.goal.n || 1, f = Math.min(1, st.n / goal);
    const right = `<h2>${q.name}</h2><p class="meta">From ${giverName(q.giver)} · ${q.xp} experience${q.reward ? ' · ' + q.reward : ''}</p>
      ${st.state === 'ready' ? `<p class="done">Quest completed! Go to ${giverName(q.giver)} to get your reward.</p>` : ''}
      <p>${q.desc}</p>
      ${st.state === 'active' ? `<div class="pbar"><i style="width:${f * 100}%"></i></div><p class="hint">Progress: ${questProgress(q.id)}</p>` : st.state === 'done' ? '<p class="hint">Rewarded.</p>' : ''}
      ${st.state !== 'done' ? `<button class="gbtn" data-pin="${q.id}" ${!pin && full ? 'disabled title="3 quests are already pinned"' : ''}>${pin ? 'Unpin from the screen' : 'Pin to the screen'}</button>` : ''}`;
    return [left, right];
  }
  if (gtab === 'deeds') {
    const ds = S.deeds || [];
    // a deed opened in full: the situation on the left, what you did and what it earned on the right
    const d = ds.find(x => x.id === deedFull);
    if (d) return deedPages(d);
    if (!gsel || !ds.some(x => x.id === gsel)) gsel = ds[ds.length - 1]?.id || '';
    const list = [...ds].reverse().map(x => `<button class="li deedli ${x.outcome}${gsel === x.id ? ' sel' : ''}" data-gs="${x.id}">${(x.snap2 || x.snap).length > 10 ? `<img src="${x.snap2 || x.snap}" alt="">` : ''}<span>${x.line}</span></button>`).join('');
    const left = `<h2>Deeds</h2><p class="hint">What you have done in the world, as it happened: the people you helped, and the ones you failed or wronged. Every mage's record is different.</p>
      <div class="list deeds">${list || '<p class="hint">Nothing written yet.</p>'}</div>`;
    const x = ds.find(y => y.id === gsel);
    return [left, x ? `${deedPicture(x, !!x.snap2)}<h2>${x.name}</h2><p>${x.line}</p><button class="gbtn" data-deed="${x.id}">Read the full page</button>` : '<p class="hint big">Your deeds will be written here.</p>'];
  }
  if (gtab === 'notes') {
    // What you have found out about the world's troubles: what each element does to each kind, and how each place ended.
    const kinds = Object.values(KINDS).filter(k => (S.notes || []).some(n => n.startsWith(k.id + ':')) || TROUBLES.some(d => d.kind === k.id && S.troubles?.[d.id]));
    if (!gsel || !kinds.some(k => k.id === gsel)) gsel = kinds[0]?.id || '';
    const list = kinds.map(k => `<button class="li${gsel === k.id ? ' sel' : ''}" data-gs="${k.id}" style="--c:#ff8a3a"><b>${k.name}</b><i>${ELS.filter(e => (S.notes || []).includes(k.id + ':' + e)).length} of ${ELS.length} elements tried</i></button>`).join('');
    const left = `<h2>Field notes</h2><p class="hint">Magic is not only for fighting. Troubles in the world can be solved with it, and each element does something different. Better fits teach more, and the first time you solve one with a new element teaches more still.</p>
      <p class="hint">People you have helped: ${S.thanks || 0}.</p><div class="list">${list || '<p class="hint">Nothing yet. Keep your eyes open: someone will need your magic.</p>'}</div>`;
    const k = KINDS[gsel];
    if (!k) return [left, '<p class="hint big">What you learn about the world will be written here.</p>'];
    const rows = ELS.map(e => { const tried = (S.notes || []).includes(k.id + ':' + e), f = k.fit[e];
      return `<li class="${tried ? 'f-' + f : 'unk'}" style="--c:${ELEMENTS[e].c}">${icon(e, ELEMENTS[e].c, tried)}<b>${ELEMENTS[e].name}</b><span>${tried ? k.line[e] : 'Not tried yet.'}</span><em>${tried ? FIT_NAME[f] : '?'}</em></li>`; }).join('');
    const places = TROUBLES.filter(d => d.kind === k.id).map(d => { const st = S.troubles?.[d.id];
      return `<li><span>${d.name}</span><b>${!st ? 'Not seen yet' : st.state === 'done' ? `Saved with ${ELEMENTS[st.el as El]?.name || 'magic'}` : st.razed ? 'Burned to the ground' : 'Lost'}</b></li>`; }).join('');
    return [left, `<h2>${k.name}</h2><ul class="fn">${rows}</ul><h3>Places</h3><ul class="stats">${places}</ul>`];
  }
  if (gtab === 'combos') {
    if (!gsel || !COMBOS.some(c => c.id === gsel)) gsel = COMBOS[0].id;
    const list = COMBOS.map(c => `<button class="li${S.found[c.id] ? '' : ' unk'}${gsel === c.id ? ' sel' : ''}" data-gs="${c.id}" style="--c:${c.c}"><b>${S.found[c.id] ? c.name : 'Undiscovered'}</b><i>${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}</i></button>`).join('');
    const c = COMBOS.find(x => x.id === gsel)!;
    return [`<h2>Combos</h2><p class="hint">Hit an enemy carrying one element's status with a different element.</p><div class="list">${list}</div>`,
      S.found[c.id] ? `<h2 style="color:${c.c}">${c.name}</h2><p class="meta">${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}</p><p>${c.desc}</p>`
        : `<h2>Undiscovered</h2><p class="meta">${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}</p><p class="hint big">Hit an enemy carrying ${ELEMENTS[c.a].name.toLowerCase()} with ${ELEMENTS[c.b].name.toLowerCase()} (or the other way round) to find out.</p>`];
  }
  if (gtab === 'seals') {
    const ids = Object.keys(SEALS);
    if (!gsel || !ids.includes(gsel)) gsel = ids[0];
    const list = ids.map(id => `<button class="li${S.seals.includes(id) ? '' : ' unk'}${gsel === id ? ' sel' : ''}" data-gs="${id}" style="--c:${ELEMENTS[SEALS[id].el as El].c}"><b>${S.seals.includes(id) ? SEALS[id].name : 'Unknown seal'}</b><i>${ELEMENTS[SEALS[id].el as El].name}</i></button>`).join('');
    const x = SEALS[gsel], have = S.seals.includes(gsel);
    return [`<h2>Seals</h2><p class="hint">The first clear of each dungeon leaves a seal: a lasting reward. ${S.seals.length} of ${ids.length}.</p><div class="list">${list}</div>`,
      have ? `<h2 style="color:${ELEMENTS[x.el as El].c}">${x.name}</h2><p>${x.desc}</p>` : `<h2>Unknown seal</h2><p class="hint big">Clear the ${ELEMENTS[x.el as El].name.toLowerCase()} dungeon to earn it.</p>`];
  }
  // knowledge: everything you have touched, and a few numbers about you
  const known = ([...ELS, ...FORM_IDS] as MId[]).filter(id => S.xp[id] > 0);
  if (!gsel || !known.includes(gsel as MId)) gsel = known[0] || '';
  const list = known.map(id => `<button class="li kn${gsel === id ? ' sel' : ''}" data-gs="${id}" style="--c:${color(id)}">${icon(id, color(id), unlocked(id))}<b>${def(id).name}</b><i>${unlocked(id) ? `mastery ${levelOf(id)}` : `learning (${levelOf(id)})`}</i></button>`).join('');
  const id = gsel as MId, d = gsel ? def(id) : null;
  return [`<h2>Knowledge</h2><p class="hint">${S.kills} creatures defeated · ${hm(S.played || 0)} played · arcane insight ${insightLevel()}.</p><div class="list two">${list}</div>`,
    d ? `<div class="kbig" style="--c:${color(id)}">${icon(id, color(id), unlocked(id))}</div><h2 style="color:${color(id)}">${d.name}</h2>
      <p class="meta">${unlocked(id) ? `Mastery ${levelOf(id)} of ${deepMax(id)}` : `Learning: ${levelOf(id)}`}</p><div class="pbar" style="--c:${color(id)}"><i style="width:${Math.min(1, levelOf(id) / deepMax(id)) * 100}%"></i></div>
      <p>${(d as { desc?: string }).desc || ''}</p><button class="gbtn" data-gbook="${id}">Open in the spellbook (T)</button>` : '<p class="hint big">Magic you learn will be written here.</p>'];
}
/** The picture of a deed, framed like an illustration pasted into the book. */
const deedPicture = (d: Deed, after = false) => { const src = after ? d.snap2 || '' : d.snap; return src.length > 10 ? `<figure class="dpic ${d.outcome}${after ? ' after' : ''}"><img src="${src}" alt="${d.name}${after ? ', afterwards' : ''}"></figure>` : ''; };
/** A deed in full: the situation on the left; what you did, and what it earned, on the right. */
function deedPages(d: Deed): [string, string] {
  const head = d.outcome === 'saved' ? 'Saved' : d.outcome === 'razed' ? 'Razed' : 'Lost';
  const bad = d.outcome !== 'saved' ? ' bad' : '';
  const left = `<div class="deedp${bad}"><p class="k dk">A deed · ${head}</p><h2>${d.name}</h2>${deedPicture(d)}<p class="dtext">${d.before}</p></div>`;
  const right = `${bad ? '<i class="scorch"></i>' : ''}<div class="deedp${bad}">${deedPicture(d, true)}<h3>What you did</h3><p class="dtext">${d.after}</p>
    <h3>${d.outcome === 'saved' ? 'What it earned you' : 'What you took from it'}</h3>
    <ul class="ledger">${d.rows.map(([a, b]) => `<li class="${a === 'Total' ? 'tot' : ''}"><span>${a}</span><b>${b}</b></li>`).join('')}</ul>
    <p class="hint dfoot">Written in your book. You can read it again in the journal, under Deeds.</p>
    <button class="gbtn sm" data-deedlist>All deeds</button></div>`;
  return [left, right];
}
/** Open the book on a deed (just written, or picked from the list). */
export function openDeed(id: string): void { deedFull = id; openGrim('journal', 'deeds'); }
function mirrorPages(): [string, string] {
  const robe = S.robe || 'purple', lea = S.leather || 'robe';
  const sw = (attr: string, k: string, c: string, on: boolean) => `<button class="sw${on ? ' on' : ''}" data-${attr}="${k}" style="--c:${c}" title="${k[0].toUpperCase() + k.slice(1)}" aria-pressed="${on}"></button>`;
  const left = `<h2>Mirror</h2><p class="hint">How you look out in the world.</p>
    <div class="mirror"><img src="${PERSON_SRC[mageSprite()]}" alt="Your mage"></div>
    <h3>Robe</h3><div class="sws">${Object.entries(ROBES).map(([k, c]) => sw('robe', k, c, robe === k)).join('')}</div>
    <p class="hint">Your staff's gem shines with the element you last cast.</p>`;
  const right = `<h2>Your grimoire</h2><p class="hint">The leather of this book.</p>
    <div class="sws"><button class="sw match${lea === 'robe' ? ' on' : ''}" data-leather="robe" style="--c:${ROBES[robe]}" title="Match my robe" aria-pressed="${lea === 'robe'}">≡</button>${Object.entries(ROBES).map(([k, c]) => sw('leather', k, c, lea === k)).join('')}</div>
    <p class="hint">${lea === 'robe' ? 'Matching your robe.' : 'Its own colour.'}</p>
    <div class="minicov" style="--leather:${leatherOf()}">${runeCircle()}</div>`;
  return [left, right];
}
/** The spellbook's tree follows its tab: elements, forms or arcane insight. */
function syncTree(): void {
  if (gtab !== 'el' && gtab !== 'fo' && gtab !== 'in') return;
  tree = gtab;
  if (tree !== 'in' && (!picked || !unlocked(sel) || isEl(sel) !== (tree === 'el'))) sel = tree === 'el' ? (S.slots[0].el || 'fire') : (S.slots[0].form || 'ball');
}
const DIE = '<svg viewBox="0 0 24 24" aria-hidden="true"><rect x="3" y="3" width="18" height="18" rx="4" fill="none" stroke="currentColor" stroke-width="2"/><circle cx="8.5" cy="8.5" r="1.6" fill="currentColor"/><circle cx="15.5" cy="15.5" r="1.6" fill="currentColor"/><circle cx="12" cy="12" r="1.6" fill="currentColor"/><circle cx="15.5" cy="8.5" r="1.6" fill="currentColor"/><circle cx="8.5" cy="15.5" r="1.6" fill="currentColor"/></svg>';
/** Seconds between the hits of a held form on one enemy, as spells.ts times them (FORM_BASE.dmg is per hit). */
function heldTick(form: Form, cdr: number): number {
  if (form === 'orbit') return .4;
  if (form === 'aura') return .5 * (M('aura', 'Fast pulse') ? .7 : 1) / (1 + cdr);
  return (form === 'beam' ? .2 : .15) / (1 + cdr);
}
const pctTxt = (v: number) => `${v >= 0 ? '+' : ''}${Math.round(v * 100)}%`;
/** Spells: making your four spells; the circles of elements and forms; arcane insight. */
function spellPages(): [string, string] {
  if (gtab === 'make') {
    const cards = S.slots.map((s, i) => {
      const c = s.el ? ELEMENTS[s.el].c : '#5b5689', name = s.el && s.form ? spellName(s.el, s.form) : 'Empty';
      // the same cost the spell's own page shows, with mana reductions
      const mana = s.form ? FORM_BASE[s.form].mana * (s.el ? Math.max(.2, 1 + modsFor(s.el, s.form).mana) : 1) : 0;
      const cost = s.form ? (HELD.includes(s.form) ? `${mana.toFixed(1)} mana/s` : `${Math.round(mana)} mana`) : 'Choose an element and a form';
      const inf = slotInfusion(i);
      return `<button class="scard${slotSel === i ? ' sel' : ''}" data-ss="${i}" style="--c:${c}"><kbd>${KEYS[i]}</kbd>
        <span class="sic">${s.el ? icon(s.el, c, true) : '<span class="ph">?</span>'}<i>×</i>${s.form ? icon(s.form, c, false) : '<span class="ph">?</span>'}</span>
        <b>${name}</b><small>${cost}${inf ? ` · infused with ${ELEMENTS[inf.inf].name}` : ''}</small></button>`;
    }).join('');
    const left = `<h2>Spells</h2><p class="hint">You carry four spells. Each is an element shaped by a form. Pick one to change it.</p><div class="scards">${cards}</div>`;
    return [left, slotPage(slotSel)];
  }
  if (gtab === 'in') return insightPages();
  const kind = gtab as 'el' | 'fo';
  const left = kind === 'el'
    ? `<h2>Elements</h2><p class="hint">Your first element sits at the heart. Every element made from two others sits between its parents. A pulsing gold edge means a choice is waiting.</p>${runeCircle('el', true)}`
    : `<h2>Forms</h2><p class="hint">The ball sits at the heart. Every form made from two others sits between its parents. A pulsing gold edge means a choice is waiting.</p>${runeCircle('fo', true)}
      <div class="solo"><svg viewBox="-34 -34 68 68">${runeMark('shield', 34, true, false, false)}</svg><span>The shield is a form of its own: nothing blends from it yet.</span></div>`;
  let right = `<aside>${detail()}</aside>`;
  if (kind === 'el') {
    const cs = COMBOS.filter(c => c.a === sel || c.b === sel);
    if (cs.length) right += `<h3 class="ch">Combos with ${def(sel).name}</h3><div class="combos">${cs.map(c => S.found[c.id]
      ? `<p style="--c:${c.c}"><b>${c.name}</b> · ${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}<br><span>${c.desc}</span></p>`
      : `<p class="unk"><b>Undiscovered</b> · ${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}</p>`).join('')}</div>`;
  }
  return [left, right];
}
/** The right page of the Spells tab: one spell, opened up. Room for infusions now and runes later. */
function slotPage(i: number): string {
  const s = S.slots[i], c = s.el ? ELEMENTS[s.el].c : '#b9a8ff';
  const pickRow = (ids: MId[], attr: 'sel' | 'sfo', cur: MId | null) => `<div class="picks">${ids.map(id => `<button data-slot="${i}" data-${attr}="${id}" aria-pressed="${cur === id}" title="${def(id).name}" style="--c:${color(id)}">${icon(id, color(id), cur === id)}<span>${def(id).name}</span></button>`).join('')}</div>`;
  let stats = '';
  if (s.el && s.form) {
    const m = modsFor(s.el, s.form), held = HELD.includes(s.form), b = FORM_BASE[s.form];
    const row = (k: string, v: string) => `<li><span>${k}</span><b>${v}</b></li>`;
    const sig = s.form === 'ball' ? BALL_SIG[s.el] : s.form === 'lance' ? LANCE_SIG[s.el] : null;
    stats = `<h3>What it does</h3><p>${FORMS[s.form].desc} Hits leave ${ELEMENTS[s.el].status}: ${ELEMENTS[s.el].desc[0].toLowerCase() + ELEMENTS[s.el].desc.slice(1)}</p>${sig ? `<p class="sigp" style="--c:${ELEMENTS[s.el].c}"><b>${ELEMENTS[s.el].name} ${FORMS[s.form].name.toLowerCase()}:</b> ${sig.desc}</p>` : ''}<ul class="stats">
      ${row(held ? 'Damage per second' : 'Damage per hit', String(Math.round(b.dmg * (sig ? sig.dmg : 1) * (1 + m.dmg) * (s.el === 'earth' ? 1.3 : 1) / (held ? heldTick(s.form, m.cdr) : 1))))}
      ${row('Mana', held ? `${(b.mana * Math.max(.2, 1 + m.mana)).toFixed(1)} per second` : String(Math.round(b.mana * Math.max(.2, 1 + m.mana))))}
      ${held ? '' : row('Cooldown', `${cooldownOf(s.el, s.form).toFixed(2)} s`)}
      ${row('Critical chance', `${Math.round(m.crit * 100)}%`)}</ul>`;
  }
  return `<p class="k">${KEYS[i]}</p><h2 style="color:${c}">${s.el && s.form ? spellName(s.el, s.form) : 'Empty spell'}</h2>
    <h3>Element</h3>${pickRow(ELS.filter(unlocked), 'sel', s.el)}
    <h3>Form</h3>${pickRow(FORM_IDS.filter(unlocked), 'sfo', s.form)}
    ${s.el ? `<h3>Infusion</h3>${infusionEditor(i)}` : ''}
    ${stats}
    ${s.el || s.form ? `<button class="gbtn sm" data-slot="${i}" data-clear>Clear this spell</button>` : ''}`;
}
/** Arcane insight across both pages: what it gives now on the left, what comes next on the right. */
function insightPages(): [string, string] {
  const L = insightLevel(), total = totalMastery(), into = total % INSIGHT_STEP;
  const pct = (k: string) => Math.round(insightBonus(k) * 100);
  const left = `<h2>Arcane insight ${L}</h2>
    <p class="hint">Your understanding of magic in general grows with everything you master. Every ${INSIGHT_STEP} levels of mastery, across all your elements and forms, is one level of insight.</p>
    <div class="pbar" style="--c:var(--gold)"><i style="width:${into / INSIGHT_STEP * 100}%"></i></div>
    <p class="hint">Total mastery ${total} · ${INSIGHT_STEP - into} more for insight ${L + 1}</p>
    <h3>What insight gives you now</h3><ul class="stats">
      <li><span>Damage with all magic</span><b>+${pct('dmg')}%</b></li><li><span>Mana regeneration</span><b>+${pct('manaRegen')}%</b></li>
      <li><span>Cooldown recovery</span><b>+${pct('cdr')}%</b></li><li><span>Levels you see ahead in every tree</span><b>${sight()}</b></li></ul>
    <h3>Coming next</h3><ul class="stats">${[1, 2, 3, 4].map(i => L + i).map(n => `<li><span>Insight ${n}</span><b>${insightReward(n).label}</b></li>`).join('')}</ul>`;
  const right = `<h2>Landmarks</h2><p class="hint">Rewards for breadth: reach them by learning widely, not deeply.</p>
    <ul class="lm">${LANDMARKS.map(l => `<li class="${l.test() ? 'got' : ''}"><b>${l.name}</b>${l.test() ? ' · reached' : ''}<br><span>${l.desc}</span><br><small>${l.req}</small></li>`).join('')}</ul>`;
  return [left, right];
}
/** Self, first page: who you are, what you have learned, and your numbers at a glance. */
function profilePages(): [string, string] {
  const robe = S.robe || 'purple';
  const gl = (id: MId) => `<span class="gly${unlocked(id) ? ' on' : ''}" style="--c:${color(id)}" title="${unlocked(id) ? def(id).name : S.xp[id] > 0 || visible(id) ? `${def(id).name} · not learned yet` : 'Unknown'}">${unlocked(id) || S.xp[id] > 0 || visible(id) ? icon(id, color(id), unlocked(id)) : '<i>?</i>'}</span>`;
  const left = `<div class="prof"><div class="portrait" style="--c:${ROBES[robe]}"><img src="${PERSON_SRC[mageSprite()]}" alt="Your mage"></div>
      <div class="pid"><label class="nm"><input data-name value="${(S.name || '').replace(/"/g, '&quot;')}" maxlength="24" aria-label="Your name" spellcheck="false"><button class="dice" data-dice title="Another name" aria-label="Pick a random name">${DIE}</button></label>
      <p class="meta">Level ${S.lvl} ${RACES[(S.race || 'human') as Race].name.toLowerCase()} mage · first element ${ELEMENTS[firstElement()].name}</p>
      <p class="trait"><b>${RACES[(S.race || 'human') as Race].trait}.</b> ${RACES[(S.race || 'human') as Race].desc}</p></div></div>
    <h3>Elements</h3><div class="glys">${ELS.map(gl).join('')}</div>
    <h3>Forms</h3><div class="glys">${FORM_IDS.map(gl).join('')}</div>
    <h3>Journey</h3><ul class="stats">
      <li><span>Seals</span><b>${S.seals.length} of ${Object.keys(SEALS).length}</b></li><li><span>Arcane insight</span><b>${insightLevel()}</b></li>
      <li><span>Creatures defeated</span><b>${S.kills}</b></li><li><span>Time played</span><b>${hm(S.played || 0)}</b></li></ul>`;
  const mx = maxMana(), cdr = insightBonus('cdr') + (landmark('shape') ? .1 : 0) + charStat('cdr');
  const rows: [string, string, boolean][] = [
    ['Health', String(maxHp()), true], ['Health regeneration', `${(.6 + charStat('hpRegen')).toFixed(1)} per second`, true],
    ['Mana', String(mx), true], ['Mana regeneration', `${((3 + mx * .04) * (1 + charStat('manaRegen') + insightBonus('manaRegen'))).toFixed(1)} per second`, true],
    ['Damage', pctTxt(charStat('dmg') + .03 * (S.lvl - 1) + insightBonus('dmg')), true], ['Critical chance', '5% (wind spells 20%)', true],
    ['Cooldown recovery', pctTxt(cdr), true], ['Mana cost', pctTxt(-charStat('manaCost')), charStat('manaCost') !== 0],
    ['Movement speed', pctTxt(charStat('move') + (S.seals.includes('gales') ? .1 : 0)), true],
    ['Dash cooldown', `${(1.2 * (1 - charStat('dashCd')) * (1 + raceFx('dashCd'))).toFixed(2)} s`, true],
    ['Chance to avoid a hit', `${Math.round(charStat('dodge') * 100)}%`, charStat('dodge') > 0],
    ['Damage taken', pctTxt(-(charStat('armor') + (S.seals.includes('stone') ? .1 : 0))), true],
    ['Damage paid from mana', `${Math.round(charStat('manaShield') * 100)}%`, charStat('manaShield') > 0],
    ['Mastery gained', pctTxt(charStat('learn')), charStat('learn') > 0], ['Experience gained', pctTxt(charStat('xp') + raceFx('charXp')), charStat('xp') + raceFx('charXp') !== 0],
    ['Learning magic not yet opened', pctTxt(raceFx('learnNew')), raceFx('learnNew') !== 0], ['Mastery past base mastery', pctTxt(raceFx('deep')), raceFx('deep') !== 0],
    ['Learned from dodging', pctTxt(charStat('dodgeLearn') + raceFx('dodgeLearn')), charStat('dodgeLearn') + raceFx('dodgeLearn') !== 0],
    ['Learned from being hit', pctTxt(raceFx('hitLearn')), raceFx('hitLearn') !== 0],
  ];
  const right = `<h2>At a glance</h2><p class="hint">Everything here comes from your level, your race, your character tree, arcane insight and seals.</p>
    <ul class="stats big">${rows.filter(r => r[2]).map(([k, v]) => `<li><span>${k}</span><b>${v}</b></li>`).join('')}</ul>`;
  return [left, right];
}
/** Self: the character tree across both pages, three branches on the left and two on the right, without scrolling. */
function treePages(): [string, string] {
  const pts = pointsFree(), f = Math.min(1, S.cxp / charNeed(S.lvl));
  const cols = (bs: number[]) => `<div class="cols t${bs.length}">${bs.map(i => `<div class="colb"><h3>${BRANCHES[i]}</h3>${charCol(i)}</div>`).join('')}</div>`;
  const left = `<div class="thead"><h2>Level ${S.lvl}</h2><div class="pbar"><i style="width:${f * 100}%"></i></div>
    <p class="hint">${S.cxp} / ${charNeed(S.lvl)} experience, from defeating enemies and from quests.</p></div>${cols([0, 1, 2])}`;
  const right = `<div class="thead"><div class="tph"><h2><b class="ptsn">${pts}</b> point${pts === 1 ? '' : 's'} to spend</h2>
    <button class="gbtn sm" data-respec ${S.nodes.length ? '' : 'disabled'}>Take all points back</button></div>
    <p class="hint">This tree is about you, not your spells: health, mana, movement and defence. Changing your mind is always free.</p></div>${cols([3, 4])}`;
  return [left, right];
}
/** Keys inside the open book: Q and E turn the tabs; T, C and J switch section, or close the book if it is already there. */
export function grimKey(k: string): boolean {
  if (view !== 'grim') return false;
  const tabs = SECS[gsec].tabs, i = tabs.findIndex(([id]) => id === gtab);
  if (k === 'q' || k === 'e') {
    const n = tabs[(i + (k === 'e' ? 1 : tabs.length - 1)) % tabs.length][0];
    if (n !== gtab) { gtab = n; selTab[gsec] = n; gsel = ''; deedFull = ''; gturn = k === 'e' ? 'turn' : 'turnback'; syncTree(); render(); }
    return true;
  }
  const sec: Sec | null = k === 't' ? 'spells' : k === 'j' ? 'journal' : k === 'c' ? 'self' : null;
  if (!sec) return false;
  if (sec === gsec) closeBook(); else openGrim(sec);
  return true;
}

// ---------- dialogue ----------
const meas = document.createElement('canvas').getContext('2d')!;
/** How far to move a letter so its visible ink, not its character box, sits in the middle of its frame. */
function inkOffset(t: string, font: string): [number, number] {
  meas.font = font;
  const m = meas.measureText(t);
  // A centred line box puts the middle of the box halfway between ascent and descent of the font;
  // the ink's middle is halfway between its own top and bottom. The difference is the shift.
  const boxMid = (m.fontBoundingBoxAscent - m.fontBoundingBoxDescent) / 2, inkMid = (m.actualBoundingBoxAscent - m.actualBoundingBoxDescent) / 2;
  const dx = (m.actualBoundingBoxLeft - m.actualBoundingBoxRight) / 2 + m.width / 2;
  return [Math.round(dx * 10) / 10, Math.round((inkMid - boxMid) * 10) / 10];
}
let dialogFns: (() => void)[] = [];
function talkView(): string {
  const dlg = talk(talkTo, closeMenu, render);
  const npc = ZONES[S.zone]?.npcs.find(n => n.id === talkTo);
  dialogFns = dlg.options.map(o => o.fn);
  return `<div class="talk"><div class="por" style="--c:${npc?.c || '#b9a8ff'}"><span style="display:inline-block;transform:translate(${inkOffset(dlg.name[0], '700 40px Cinzel').join('px,')}px)">${dlg.name[0]}</span></div>
    <div class="tbox"><div class="plate"><b>${dlg.name}</b>${npc && !dlg.name.toLowerCase().includes(npc.role.toLowerCase()) ? `<small>${npc.role}</small>` : ''}</div>
    <p>${dlg.text}</p><div class="opts">${dlg.options.map((o, i) => `<button class="btn" data-dlg="${i}"><kbd>${i + 1}</kbd> ${o.label}</button>`).join('')}</div></div></div>`;
}
/** Number keys pick dialogue options. */
export function dialogKey(k: string): boolean {
  if (view !== 'talk') return false;
  const i = +k - 1;
  if (i >= 0 && i < dialogFns.length) { dialogFns[i](); return true; }
  return false;
}

// ---------- input ----------
// your name, typed in the new-game screen or on the Profile page
ov.addEventListener('input', ev => {
  const i = ev.target as HTMLInputElement;
  if (i.dataset?.name !== undefined) { S.name = i.value.slice(0, 24); nameRolled = false; if (view !== 'start') save(); }
});
ov.addEventListener('change', ev => {
  const i = ev.target as HTMLInputElement;
  if (i.dataset?.name !== undefined && view !== 'start' && !i.value.trim()) { S.name = raceName(); save(); render(); }
});
ov.addEventListener('toggle', ev => {
  const d = ev.target as HTMLDetailsElement;
  if (d.dataset?.infd !== undefined) { if (d.open) infOpen.add(+d.dataset.infd); else infOpen.delete(+d.dataset.infd); }
}, true);
ov.addEventListener('click', ev => {
  // a rune of the circles in the book
  const rn = (ev.target as Element).closest('[data-rid]') as SVGElement | null;
  if (rn) { sel = rn.dataset.rid as MId; picked = true; render(); return; }
  const t = (ev.target as Element).closest('button') as HTMLElement | null;
  if (!t) { if (picker && !(ev.target as Element).closest('.pick')) { picker = null; render(); } return; }
  const ds = t.dataset;
  if (ds.v) { if (ds.v === 'journal') openGrim('journal'); else { view = ds.v as View; picker = null; render(); } return; }
  // the grimoire: bookmarks, tabs, a line on the left page, jumping to the spellbook
  if (ds.gv) { if (ds.gv === 'spells') openBook(); else openGrim(ds.gv as Sec); return; }
  if (ds.gt) { const old = SECS[gsec].tabs.findIndex(([id]) => id === gtab), nw = SECS[gsec].tabs.findIndex(([id]) => id === ds.gt); gturn = nw < old ? 'turnback' : nw > old ? 'turn' : ''; gtab = ds.gt; selTab[gsec] = gtab; gsel = ''; deedFull = ''; syncTree(); render(); return; }
  if (ds.gs) { gsel = ds.gs; render(); return; }
  if (ds.deed) { deedFull = ds.deed; gturn = 'turn'; render(); return; }
  if ('deedlist' in ds) { gsel = deedFull; deedFull = ''; gturn = 'turnback'; render(); return; }
  if (ds.gbook) { sel = ds.gbook as MId; tree = isEl(sel) ? 'el' : 'fo'; picked = true; openBook(tree); return; }
  if (ds.ss) { slotSel = +ds.ss; picker = null; render(); return; }
  if ('dice' in ds) { S.name = raceName(); if (view === 'start') nameRolled = true; else save(); render(); return; }
  if (ds.race) { S.race = ds.race as Race; if (nameRolled) S.name = raceName(); render(); return; }
  if (ds.leather) { S.leather = ds.leather; save(); render(); return; }
  if ('close' in ds) { if (view === 'pause' || view === 'grim') closeBook(); else closeMenu(); return; }
  if ('back' in ds) { back(); return; }
  // main menu
  if ('continue' in ds) { const n = latestSlot(); if (n) { loadSlot(n); view = ''; ov.hidden = true; ov.innerHTML = ''; ov.className = ''; onPlay(); } return; }
  if (ds.slots) { slotsMode = ds.slots as 'new' | 'load'; confirm = null; view = 'slots'; render(); return; }
  if ('options' in ds) { optionsFrom = view === 'pause' ? 'pause' : 'title'; view = 'options'; render(); return; }
  if ('cancel' in ds) { confirm = null; render(); return; }
  if (ds.pick) { const n = +ds.pick; if (slotMeta(n)) { confirm = { n, act: 'over' }; render(); } else { loadSlot(n); view = 'start'; render(); } return; }
  if (ds.over) { const n = +ds.over; deleteSlot(n); loadSlot(n); confirm = null; view = 'start'; render(); return; }
  if (ds.load) { loadSlot(+ds.load); view = ''; ov.hidden = true; ov.innerHTML = ''; ov.className = ''; onPlay(); return; }
  if (ds.askdel) { confirm = { n: +ds.askdel, act: 'del' }; render(); return; }
  if (ds.del) { deleteSlot(+ds.del); confirm = null; render(); return; }
  if (ds.tog) { const k = ds.tog as 'dmgNumbers' | 'shake'; settings[k] = !settings[k]; saveSettings(); render(); return; }
  if (ds.hud) { settings.hud = ds.hud as typeof settings.hud; saveSettings(); render(); return; }
  if (ds.health) { settings.health = ds.health as typeof settings.health; saveSettings(); render(); return; }
  if (ds.robe) { S.robe = ds.robe; save(); render(); return; }
  if (ds.pin) {
    const id = ds.pin, live = S.pinned.filter(x => ['active', 'ready'].includes(S.quests[x]?.state));
    S.pinned = live.includes(id) ? live.filter(x => x !== id) : live.length < 3 ? [...live, id] : live; save(); render(); return;
  }
  if ('quit' in ds) { save(); openTitle(); return; }
  if (ds.start) { S.xp[ds.start as El] = xpForLevel(ds.start as El, 1) + .01; S.xp.ball = xpForLevel('ball', 1) + .01; S.slots[0] = { el: ds.start as El, form: 'ball' }; S.first = ds.start; S.name = (S.name || '').trim() || raceName(); S.race = S.race || 'human'; S.started = true; [S.px, S.py] = ZONES.hub.spawn!; save(); view = ''; ov.hidden = true; ov.innerHTML = ''; ov.className = ''; onPlay(); return; }
  // spellbook
  if (ds.id) { sel = ds.id as MId; picked = true; render(); return; }
  if (ds.pk) { const [i, k] = ds.pk.split(':'); picker = picker && picker.slot === +i && picker.kind === k ? null : { slot: +i, kind: k as 'el' | 'fo' }; render(); return; }
  if (ds.slot !== undefined) {
    const s = S.slots[+ds.slot];
    if (ds.sel) { s.el = ds.sel as El; picker = null; }
    if (ds.sfo) { s.form = ds.sfo as Form; picker = null; }
    if ('clear' in ds) { s.el = null; s.form = null; s.inf = null; s.carry = []; }
    if (ds.inf !== undefined) { s.inf = (ds.inf || null) as El | null; s.carry = []; }
    if (ds.carry) { const c = s.carry || []; s.carry = c.includes(ds.carry) ? c.filter(n => n !== ds.carry) : [...c, ds.carry]; }
    save(); render(); return;
  }
  if (ds.o || ds.m) {
    const [id, L, i] = (ds.o || ds.m)!.split(':');
    S.picks[ds.o ? `${id}:${L}` : `${id}:m${L}`] = +i as 0 | 1;
    save(); render(); return;
  }
  if (ds.node) {
    const i = S.nodes.indexOf(ds.node);
    if (i >= 0) {
      // Giving back a node also gives back the nodes after it in that branch.
      const n = CHAR_NODES.find(x => x.id === ds.node)!;
      S.nodes = S.nodes.filter(id => { const o = CHAR_NODES.find(x => x.id === id)!; return !(o.branch === n.branch && o.tier >= n.tier); });
    } else if (pointsFree() > 0) S.nodes.push(ds.node);
    save(); render(); return;
  }
  if ('respec' in ds) { S.nodes = []; save(); render(); return; }
  if (ds.dlg !== undefined) { dialogFns[+ds.dlg](); return; }
});

import type { El, Form, MId } from './types';
import { comboFor } from './data/magic';
import { ELEMENTS, FORMS, ELS, FORM_IDS, BASE_ELS, COMBOS, isEl, def, color, baseMax, deepMax, choiceLevels, options, mileOpts, DEEP, NEIGH, FORM_FIRST, DERIVED_NEED, HELD, FORM_BASE } from './data/magic';
import { CHAR_NODES, BRANCHES, QUESTS, SEALS, ZONES } from './data/world';
import { M, ROBES, INFUSE_AT, infTier, carryMax, selfCombo, SLOTS, slotMeta, loadSlot, deleteSlot, latestSlot, settings, saveSettings } from './state';
import { S, save, levelOf, progressOf, unlocked, optState, mileState, merged, pending, pointsFree, charNeed, xpForLevel, OptState, visible, seenUpTo, sight, insightLevel, insightBonus, insightReward, totalMastery, INSIGHT_STEP, LANDMARKS } from './state';
import { W, ZOOM, VW, VH } from './world';
import { ICON_PATHS, ICON_CREDIT } from './data/icons';
import { talk, questProgress, giverName } from './quests';
import { spellName } from './spells';
import { PERSON_SRC } from './render';

const ov = document.getElementById('ov') as HTMLElement;
let onResume: () => void = () => {};
let onPlay: () => void = () => {};
/** resume: back to the world from a menu. play: S holds a loaded slot; start or continue it. */
export function setHandlers(resume: () => void, play: () => void): void { onResume = resume; onPlay = play; }

type View = 'title' | 'slots' | 'options' | 'pause' | 'start' | 'book' | 'char' | 'journal' | 'talk' | 'grim' | '';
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

export function closeMenu(): void { view = ''; picker = null; ov.hidden = true; ov.innerHTML = ''; ov.className = ''; onResume(); }
function open(v: View): void { view = v; ov.hidden = false; for (const k in W.keys) W.keys[k] = false; W.mouse.l = W.mouse.r = false; if (W.mode === 'play') W.mode = 'menu'; render(); }
let picked = false;
export const openBook = () => { if (!picked || !unlocked(sel)) sel = tree === 'fo' ? (S.slots[0].form || 'ball') : (S.slots[0].el || 'fire'); openGrim('spells', tree); };
export const openChar = () => openGrim('self', 'tree');
export const openJournal = () => openGrim('journal');
/** Where the mage is on screen, so the book grows out of (and later shrinks back into) the mage. */
function aimAtMage(): void {
  const cv = document.getElementById('c') as HTMLCanvasElement, r = cv.getBoundingClientRect();
  const px = r.left + (W.P.x - W.cam.x) * ZOOM / VW * r.width, py = r.top + (W.P.y - W.cam.y) * ZOOM / VH * r.height;
  ov.style.setProperty('--fx', `${Math.round(px - innerWidth / 2)}px`); ov.style.setProperty('--fy', `${Math.round(py - innerHeight / 2)}px`);
}
export function openPause(): void { if (view !== 'grim') { aimAtMage(); bookGrow = true; } open('pause'); }
export function openTitle(): void { view = 'title'; confirm = null; ov.hidden = false; W.mode = 'start'; render(); }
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
  const inGame = view === 'book' || view === 'char' || view === 'journal';
  const tabs = !inGame ? '' : `<nav class="mtabs">
    <button data-v="book" aria-pressed="${view === 'book'}">Spellbook <kbd>T</kbd></button>
    <button data-v="char" aria-pressed="${view === 'char'}">Character <kbd>C</kbd>${pointsFree() > 0 ? `<i class="dot">${pointsFree()}</i>` : ''}</button>
    <button data-v="journal" aria-pressed="${view === 'journal'}">Journal <kbd>J</kbd></button>
    <button data-close class="x">Back to the world <kbd>Esc</kbd></button></nav>`;
  const body = view === 'title' ? titleView() : view === 'slots' ? slotsView() : view === 'options' ? optionsView() : view === 'pause' ? pauseView()
    : view === 'start' ? startView() : view === 'book' ? bookView() : view === 'char' ? charView() : view === 'grim' ? grimView() : talkView();
  ov.className = view === 'talk' || view === 'pause' || view === 'grim' || (view === 'options' && optionsFrom === 'pause') ? 'see' : inTitle() ? 'titlebg' : '';
  ov.innerHTML = tabs + body;
  staggerGlow(ov);
  // The spellbook takes on the colour of whatever you are looking at.
  const tint = view === 'book' ? (tree === 'in' ? '#ffd76a' : color(sel)) : '';
  ov.style.background = tint ? `radial-gradient(ellipse at 75% -10%, ${tint}30, transparent 60%), radial-gradient(ellipse at 10% 110%, ${tint}1c, transparent 55%), #0b0a16` : '';
  ov.style.setProperty('--el', tint || '#b9a8ff');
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
    </div><p class="ver">v0.40</p></div>`;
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
const blendOf = (a: El, b: El): El => (Object.keys(ELEMENTS) as El[]).find(e => { const p = (ELEMENTS[e] as { parents?: El[] }).parents; return !!p && p.includes(a) && p.includes(b); })!;
function runeCircle(): string {
  const F = firstElement(), i0 = COMPASS.indexOf(F);
  // the other three clockwise, starting at the top with the one before your first element
  const outer = [3, 1, 2].map(k => COMPASS[(i0 + k) % 4]) as El[];
  const pt = (deg: number, r = RR): [number, number] => [CX + Math.cos(deg * Math.PI / 180) * r, CY + Math.sin(deg * Math.PI / 180) * r];
  const pos = new Map<El, [number, number]>([[F, [CX, CY]]]);
  const angs = [-90, 30, 150];
  outer.forEach((e, k) => pos.set(e, pt(angs[k])));
  const ringBlends = outer.map((e, k) => { const n = outer[(k + 1) % 3], d = blendOf(e, n); pos.set(d, pt(angs[k] + 60)); return { a: e, b: n, d, ang: angs[k] }; });
  const spokes = outer.map((e, k) => { const d = blendOf(F, e), [x, y] = pt(angs[k], RR / 2); pos.set(d, [x, y]); return { e, d }; });
  const lit = (e: El) => unlocked(e);
  const fresh = [...pos.keys()].filter(e => lit(e) && !(S.cover || []).includes(e));
  // a line from a base element to a blend, in the base element's colour: faint until the base is known, full once both are
  const seg = (from: El, to: El, d: string) => `<path d="${d}" class="rl${lit(from) ? ' on' : ''}${lit(from) && lit(to) ? ' both' : ''}" style="--c:${ELEMENTS[from].c}"/>`;
  const P = (e: El) => pos.get(e)!.map(v => v.toFixed(1)).join(' ');
  const arcTo = (e: El) => { const [x, y] = pos.get(e)!; return `A${RR} ${RR} 0 0 1 ${x.toFixed(1)} ${y.toFixed(1)}`; };
  const arcBack = (e: El) => { const [x, y] = pos.get(e)!; return `A${RR} ${RR} 0 0 0 ${x.toFixed(1)} ${y.toFixed(1)}`; };
  let lines = '';
  for (const r of ringBlends) { lines += seg(r.a, r.d, `M${P(r.a)} ${arcTo(r.d)}`) + seg(r.b, r.d, `M${P(r.b)} ${arcBack(r.d)}`); }
  for (const sp of spokes) { lines += seg(F, sp.d, `M${P(F)} L${P(sp.d)}`) + seg(sp.e, sp.d, `M${P(sp.e)} L${P(sp.d)}`); }
  const runes = [...pos.keys()].map(e => {
    const [x, y] = pos.get(e)!, s = e === F ? 52 : BASE_ELS.includes(e) ? 46 : 38, on = lit(e), L = levelOf(e), g = Math.min(1, L / deepMax(e)), c = ELEMENTS[e].c;
    const glow = on ? `filter:drop-shadow(0 0 ${(1 + 6 * g).toFixed(1)}px ${c}) drop-shadow(0 0 ${(.5 + 1.5 * g).toFixed(1)}px ${c})` : '';
    const cls = `rune${on ? ' on' : ''}${on && L > baseMax(e) ? ' deep' : ''}${fresh.includes(e) ? ' flare' : ''}${e === F ? ' heart' : ''}`;
    return `<g class="${cls}" style="--c:${c};--g:${(.5 + .5 * g).toFixed(2)};${glow}" transform="translate(${x.toFixed(1)} ${y.toFixed(1)})">
      <circle r="${s / 2 + 5}" class="rd"/><title>${ELEMENTS[e].name}${on ? ` · mastery ${L}` : ' · not learned'}${e === F ? ' · your first element' : ''}</title>
      <g transform="translate(${-s / 2} ${-s / 2}) scale(${s / 512})" class="rg">${ICON[e]}</g></g>`;
  }).join('');
  // Lit runes have now been seen on the cover: the flare plays once.
  if (fresh.length) { S.cover = [...(S.cover || []), ...fresh]; save(); }
  return `<svg class="runes" viewBox="0 0 400 400" aria-label="Runes of the elements you have learned">
    <circle cx="200" cy="200" r="188" class="ring o"/><circle cx="200" cy="200" r="178" class="ring"/>
    ${Array.from({ length: 48 }, (_, i) => { const a = i / 48 * Math.PI * 2, r1 = i % 4 ? 182 : 178; return `<line x1="${200 + Math.cos(a) * r1}" y1="${200 + Math.sin(a) * r1}" x2="${200 + Math.cos(a) * 188}" y2="${200 + Math.sin(a) * 188}" class="tick"/>`; }).join('')}
    <circle cx="200" cy="200" r="${RR}" class="ring"/>
    ${lines}${runes}</svg>`;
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
      <h2>Grimoire</h2><p class="sub">of a wandering mage · level ${S.lvl} · ${learned} of 10 runes</p>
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
  return `<div class="motes" aria-hidden="true">${MOTES}</div><div class="start panel"><h2>Choose your first element</h2>
    <p class="lead">You are a wandering mage with almost nothing: one element and the simplest form of magic, the ball. Everything else you learn by using magic and by facing it.</p>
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
function slotEditor(): string {
  return `<div class="slots">${S.slots.map((s, i) => {
    const c = s.el ? ELEMENTS[s.el].c : '#5b5689', name = s.el && s.form ? spellName(s.el, s.form) : 'Empty';
    const cost = s.form ? (HELD.includes(s.form) ? `hold · ${FORM_BASE[s.form].mana} mana/s` : `${Math.round(FORM_BASE[s.form].mana)} mana`) : '';
    const pk = picker && picker.slot === i ? picker.kind : null;
    const ids: MId[] = pk === 'el' ? ELS.filter(unlocked) : pk === 'fo' ? FORM_IDS.filter(unlocked) : [];
    const pop = pk ? `<div class="pick" role="listbox">${ids.map(id => { const on = pk === 'el' ? s.el === id : s.form === id;
      return `<button data-slot="${i}" data-${pk === 'el' ? 'sel' : 'sfo'}="${id}" aria-pressed="${on}" title="${def(id).name}" style="--c:${color(id)}">${icon(id, color(id), on)}<span>${def(id).name}</span></button>`; }).join('')}</div>` : '';
    return `<div class="slot" style="--c:${c}"><div class="sh"><kbd>${KEYS[i]}</kbd>${s.el || s.form ? `<button class="lnk" data-slot="${i}" data-clear>Clear</button>` : ''}</div>
      <div class="sbody"><button class="pk${pk === 'el' ? ' on' : ''}" data-pk="${i}:el" title="Choose element">${s.el ? icon(s.el, ELEMENTS[s.el].c, true) : '<span class="ph">?</span>'}<small>${s.el ? ELEMENTS[s.el].name : 'Element'}</small></button>
        <span class="x">×</span>
        <button class="pk${pk === 'fo' ? ' on' : ''}" data-pk="${i}:fo" title="Choose form">${s.form ? icon(s.form, c, false) : '<span class="ph">?</span>'}<small>${s.form ? FORMS[s.form].name : 'Form'}</small></button>
        <div class="sn"><b>${name}</b><small>${cost}</small></div></div>${pop}${infusionEditor(i)}</div>`;
  }).join('')}</div>`;
}

const TIER_TEXT = ['', 'sometimes applies its status, at half strength', 'always applies its status, at half strength', 'always applies its status, at full strength'];
/** Choose the element a slot's spell is infused with, and which of that element's milestones it carries. */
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
  return `<details class="inf" data-infd="${i}" ${infOpen.has(i) ? 'open' : ''}><summary>Infusion <span style="color:${inf ? ELEMENTS[inf].c : 'var(--mut)'}">${inf ? ELEMENTS[inf].name : 'none'}</span></summary>
    <div class="chips"><button class="chip" data-slot="${i}" data-inf="" aria-pressed="${!inf}">None</button>
    ${opts.map(e => `<button class="chip" style="--c:${ELEMENTS[e].c}" data-slot="${i}" data-inf="${e}" aria-pressed="${inf === e}">${ELEMENTS[e].name}</button>`).join('')}</div>${carryHtml}</details>`;
}

/** Icon markup for an element or form (paths from game-icons.net, see data/icons.ts). */
const ICON = Object.fromEntries(Object.entries(ICON_PATHS).map(([k, d]) => [k, `<path fill="currentColor" d="${d}"/>`])) as Record<MId, string>;

/** The two grids: base elements (or forms) on the diagonal, the fusion of each pair above it.
 * Below the diagonal: for elements, the combo between the pair; for forms, room for imprints later. */
const GRID_BASES: Record<'el' | 'fo', MId[]> = { el: ['fire', 'earth', 'water', 'wind'], fo: ['ball', 'lance', 'nova', 'channel', 'shield'] };
function fusionOf(a: MId, b: MId): MId | undefined {
  return ([...ELS, ...FORM_IDS] as MId[]).find(id => { const d = def(id) as { parents?: MId[] }; return !!d.parents && d.parents.includes(a) && d.parents.includes(b); });
}
function cell(id: MId): string {
  const c = color(id), open = unlocked(id), seen = visible(id), L = levelOf(id), pend = pending(id), learned = S.xp[id] > 0;
  if (!seen) return `<div class="gc hidden"><span class="q">?</span><b>Unknown</b><small>Not yet seen</small></div>`;
  const state = open ? `Mastery ${L}` : learned ? `Learning · ${L}` : 'Unknown';
  return `<button class="gc${open ? ' open' : ''}${sel === id ? ' sel' : ''}" data-id="${id}" style="--c:${c}">
    ${pend ? `<span class="pend">${pend}</span>` : ''}
    <svg viewBox="0 0 512 512" aria-hidden="true" style="color:${open ? '#17132e' : c}" class="${open ? 'filled' : ''}">${ICON[id]}</svg>
    <b>${def(id).name}</b><small>${state}</small>
    <span class="pb"><i style="width:${Math.round(progressOf(id) * 100)}%"></i></span></button>`;
}
function grid(): string {
  const bases = GRID_BASES[tree === 'fo' ? 'fo' : 'el'];
  let h = '<div class="gh"></div>' + bases.map(b => `<div class="gh" style="color:${color(b)}">${def(b).name}</div>`).join('');
  bases.forEach((r, i) => {
    h += `<div class="gh row" style="color:${color(r)}">${def(r).name}</div>`;
    bases.forEach((c, j) => {
      if (i === j) { h += cell(r); return; }
      if (i < j) { const f = fusionOf(r, c); h += f ? cell(f) : '<div class="gc hidden"><span class="q">?</span></div>'; return; }
      if (tree === 'el') {
        const cb = COMBOS.find(x => (x.a === r && x.b === c) || (x.a === c && x.b === r));
        h += cb && S.found[cb.id] ? `<div class="gc combo" style="--c:${cb.c}"><b>${cb.name}</b><small>Combo</small><span class="cd">${cb.desc}</span></div>` : '<div class="gc combo dim"><b>Combo</b><small>Undiscovered</small></div>';
      } else h += '<div class="gc combo dim"><b>Imprint</b><small>Later</small></div>';
    });
  });
  const note = tree === 'el'
    ? 'Base elements sit on the diagonal. Above it: the element made from each pair. Below it: the combo between them.'
    : 'Base forms sit on the diagonal. Above it: the form made from each pair. Below it: room for form imprints, coming later.';
  return `<p class="mut gnote">${note} Fusions stay hidden until you have seen them, and open once both parents reach ${DERIVED_NEED} and you understand the fusion itself.</p><div class="grid4" style="--n:${bases.length}">${h}</div>`;
}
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
function insightView(): string {
  const L = insightLevel(), total = totalMastery(), into = total % INSIGHT_STEP;
  const pct = (k: string) => Math.round(insightBonus(k) * 100);
  const upcoming = [1, 2, 3, 4].map(i => L + i).map(n => `<li><b>Insight ${n}</b> · ${insightReward(n).label}</li>`).join('');
  return `<div class="insight"><h2>Arcane insight ${L}</h2>
    <p class="mut">Your understanding of magic in general grows with everything you master. Every ${INSIGHT_STEP} levels of mastery, across all your elements and forms, is one level of insight.</p>
    <div class="bar"><i style="width:${into / INSIGHT_STEP * 100}%;background:var(--gold)"></i></div>
    <p class="mut">Total mastery ${total} · ${INSIGHT_STEP - into} more for insight ${L + 1}</p>
    <div class="ins"><section><h3>What insight gives you now</h3><ul>
      <li>+${pct('dmg')}% damage with all magic</li><li>+${pct('manaRegen')}% mana regeneration</li>
      <li>+${pct('cdr')}% cooldown recovery</li><li>You see ${sight()} level${sight() > 1 ? 's' : ''} ahead in every tree</li></ul>
      <h3>Coming next</h3><ul>${upcoming}</ul></section>
    <section><h3>Landmarks</h3><ul class="lm">${LANDMARKS.map(l => `<li class="${l.test() ? 'got' : ''}"><b>${l.name}</b> ${l.test() ? '· reached' : ''}<br><span>${l.desc}</span><br><small>${l.req}</small></li>`).join('')}</ul></section></div></div>`;
}
function bookView(): string {
  return `<div class="book"><div class="bl">${slotEditor()}
    <div class="ttabs"><button data-tree="el" aria-pressed="${tree === 'el'}">Elements</button><button data-tree="fo" aria-pressed="${tree === 'fo'}">Forms</button>
      <button data-tree="in" aria-pressed="${tree === 'in'}">Arcane insight ${insightLevel()}</button></div>
    ${tree === 'in' ? insightView() : grid()}</div><aside>${detail()}</aside></div>`;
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
function charView(): string {
  const pts = pointsFree();
  const col = (b: number) => CHAR_NODES.filter(n => n.branch === b).sort((x, y) => x.tier - y.tier).map(n => {
    const have = S.nodes.includes(n.id), prev = CHAR_NODES.find(x => x.branch === b && x.tier === n.tier - 1);
    const can = !have && pts > 0 && (!prev || S.nodes.includes(prev.id));
    const st = have ? 'have' : can ? 'can' : 'no';
    return `<div class="cnw ${st}${n.keystone ? ' key' : ''}"><button class="cn${have ? ' have' : ''}${n.keystone ? ' key' : ''}" data-node="${n.id}" ${have || can ? '' : 'disabled'}>
      ${n.keystone ? '<em>Keystone</em>' : ''}<b>${n.name}</b><span>${n.desc}</span><small>${have ? 'Taken · click to give back' : can ? 'Take' : prev && !S.nodes.includes(prev.id) ? `Needs ${prev.name}` : 'No points left'}</small></button></div>`;
  }).join('');
  const f = Math.min(1, S.cxp / charNeed(S.lvl));
  return `<div class="char panel"><div class="chead"><div><h2>Level ${S.lvl}</h2>
      <div class="bar xp"><i style="width:${f * 100}%"></i></div><p class="mut">${S.cxp} / ${charNeed(S.lvl)} experience. Levels come from defeating enemies (more from tougher ones) and from quests.</p></div>
    <div class="pts"><b>${pts}</b> point${pts === 1 ? '' : 's'} to spend <button class="btn" data-respec>Take all points back</button></div></div>
    <div class="robe"><b>Robe</b>${Object.entries(ROBES).map(([k, c]) => `<button class="sw${(S.robe || 'purple') === k ? ' on' : ''}" data-robe="${k}" style="--c:${c}" title="${k[0].toUpperCase() + k.slice(1)}" aria-label="${k} robe" aria-pressed="${(S.robe || 'purple') === k}"></button>`).join('')}<span class="mut">Your staff's gem shines with the element you last cast.</span></div>
    <p class="mut">This tree is about you, not your spells: health, mana, movement and defence. Changing your mind is always free.</p>
    <div class="cols">${BRANCHES.map((b, i) => `<div class="colb"><h3>${b}</h3>${col(i)}</div>`).join('')}</div></div>`;
}

// ---------- the grimoire, open: two pages, tabs on top, bookmarks on the right ----------
// The Journal and the mirror (Self) live in the open book; Spells and the character tree join it next.
type Sec = 'spells' | 'journal' | 'self';
const SECS: Record<Sec, { name: string; tabs: [string, string][] }> = {
  spells: { name: 'Spells', tabs: [['el', 'Elements'], ['fo', 'Forms'], ['in', 'Arcane insight']] },
  journal: { name: 'Journal', tabs: [['quests', 'Quests'], ['combos', 'Combos'], ['seals', 'Seals'], ['know', 'Knowledge']] },
  self: { name: 'Self', tabs: [['tree', 'Character tree'], ['mirror', 'Mirror']] },
};
let gsec: Sec = 'journal', gtab = 'quests', gsel = '', gturn = '';
const selTab: Record<Sec, string> = { spells: 'el', journal: 'quests', self: 'tree' };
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
  return `<div class="ribbons">${mark('spells', '#b8452c', `<svg viewBox="0 0 512 512">${ICON.ball}</svg>`, 'Spells', 'T')}${mark('self', '#3f6fb0', `<img src="${PERSON_SRC['mage-' + (S.robe || 'purple')]}" alt="">`, 'Self', 'C')}${mark('journal', '#3f7f50', scrollSvg, 'Journal', 'J')}</div>`;
}
function grimView(): string {
  const grow = bookGrow; bookGrow = false; const turn = gturn; gturn = '';
  const tabs = SECS[gsec].tabs.map(([id, label]) => `<button data-gt="${id}" class="${gtab === id ? 'on' : ''}">${label}</button>`).join('');
  const [left, right] = gsec === 'journal' ? journalPages() : gsec === 'spells' ? spellPages() : gtab === 'tree' ? treePages() : mirrorPages();
  const night = gsec === 'spells' || gtab === 'tree';
  return `<div class="gopen${grow ? ' grow' : ''}${turn ? ' ' + turn : ''}" style="--leather:${leatherOf()}">
    <div class="gtabs"><kbd>Q</kbd>${tabs}<kbd>E</kbd></div>
    ${marks(gsec)}
    <div class="gspread">
      <section class="gpage l${night ? ' night' : ''}">${left}</section><section class="gpage r${night ? ' night' : ''}"${gsec === 'spells' && tree !== 'in' ? ` style="--el:${color(sel)}"` : ''}>${right}<button class="gx" data-close title="Close the book (Esc)">×</button></section>
    </div></div>`;
}
const pill = (t: string, cls = '') => `<span class="pill ${cls}">${t}</span>`;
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
function mirrorPages(): [string, string] {
  const robe = S.robe || 'purple', lea = S.leather || 'robe';
  const sw = (attr: string, k: string, c: string, on: boolean) => `<button class="sw${on ? ' on' : ''}" data-${attr}="${k}" style="--c:${c}" title="${k[0].toUpperCase() + k.slice(1)}" aria-pressed="${on}"></button>`;
  const left = `<h2>Mirror</h2><p class="hint">How you look out in the world.</p>
    <div class="mirror"><img src="${PERSON_SRC['mage-' + robe]}" alt="Your mage"></div>
    <h3>Robe</h3><div class="sws">${Object.entries(ROBES).map(([k, c]) => sw('robe', k, c, robe === k)).join('')}</div>
    <p class="hint">Your staff's gem shines with the element you last cast.</p>`;
  const right = `<h2>Your grimoire</h2><p class="hint">The leather of this book.</p>
    <div class="sws"><button class="sw match${lea === 'robe' ? ' on' : ''}" data-leather="robe" style="--c:${ROBES[robe]}" title="Match my robe" aria-pressed="${lea === 'robe'}">≡</button>${Object.entries(ROBES).map(([k, c]) => sw('leather', k, c, lea === k)).join('')}</div>
    <p class="hint">${lea === 'robe' ? 'Matching your robe.' : 'Its own colour.'}</p>
    <div class="minicov" style="--leather:${leatherOf()}">${runeCircle()}</div>`;
  return [left, right];
}
/** The spellbook's tab is its tree: elements, forms or arcane insight. */
function syncTree(): void {
  tree = gtab as typeof tree;
  if (tree !== 'in' && (!picked || !unlocked(sel) || isEl(sel) !== (tree === 'el'))) sel = tree === 'el' ? (S.slots[0].el || 'fire') : (S.slots[0].form || 'ball');
}
/** Spells: your spell slots and the grid on the left page, the chosen element or form (or arcane insight) on the right. */
function spellPages(): [string, string] {
  const left = `<h2>Spells</h2>${slotEditor()}${tree === 'in' ? '' : grid()}`;
  const right = tree === 'in' ? `<div class="insight-page">${insightView()}</div>` : `<aside>${detail()}</aside>`;
  return [left, right];
}
/** Self: the character tree across both pages, three branches on the left and two on the right. */
function treePages(): [string, string] {
  const pts = pointsFree(), f = Math.min(1, S.cxp / charNeed(S.lvl));
  const head = `<h2>Level ${S.lvl}</h2><div class="pbar"><i style="width:${f * 100}%"></i></div>
    <p class="hint">${S.cxp} / ${charNeed(S.lvl)} experience. Levels come from defeating enemies and from quests.</p>
    <p class="pts"><b>${pts}</b> point${pts === 1 ? '' : 's'} to spend <button class="gbtn sm" data-respec>Take all points back</button></p>`;
  const cols = (bs: number[]) => `<div class="cols t${bs.length}">${bs.map(i => `<div class="colb"><h3>${BRANCHES[i]}</h3>${charCol(i)}</div>`).join('')}</div>`;
  return [head + cols([0, 1, 2]), `<p class="hint">This tree is about you, not your spells: health, mana, movement and defence. Changing your mind is always free.</p>${cols([3, 4])}`];
}
/** Keys inside the open book: Q and E turn the tabs; T, C and J switch section, or close the book if it is already there. */
export function grimKey(k: string): boolean {
  if (view !== 'grim') return false;
  const tabs = SECS[gsec].tabs, i = tabs.findIndex(([id]) => id === gtab);
  if (k === 'q' || k === 'e') {
    const n = tabs[(i + (k === 'e' ? 1 : tabs.length - 1)) % tabs.length][0];
    if (n !== gtab) { gtab = n; selTab[gsec] = n; gsel = ''; gturn = k === 'e' ? 'turn' : 'turnback'; if (gsec === 'spells') syncTree(); render(); }
    return true;
  }
  const sec: Sec | null = k === 't' ? 'spells' : k === 'j' ? 'journal' : k === 'c' ? 'self' : null;
  if (!sec) return false;
  if (sec === gsec && (sec !== 'self' || gtab === 'tree')) closeBook(); else openGrim(sec, sec === 'self' ? 'tree' : undefined);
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
ov.addEventListener('toggle', ev => {
  const d = ev.target as HTMLDetailsElement;
  if (d.dataset?.infd !== undefined) { if (d.open) infOpen.add(+d.dataset.infd); else infOpen.delete(+d.dataset.infd); }
}, true);
ov.addEventListener('click', ev => {
  const t = (ev.target as Element).closest('button') as HTMLElement | null;
  if (!t) { if (picker && !(ev.target as Element).closest('.pick')) { picker = null; render(); } return; }
  const ds = t.dataset;
  if (ds.v) { if (ds.v === 'journal') openGrim('journal'); else { view = ds.v as View; picker = null; render(); } return; }
  // the grimoire: bookmarks, tabs, a line on the left page, jumping to the spellbook
  if (ds.gv) { if (ds.gv === 'spells') openBook(); else openGrim(ds.gv as Sec); return; }
  if (ds.gt) { const old = SECS[gsec].tabs.findIndex(([id]) => id === gtab), nw = SECS[gsec].tabs.findIndex(([id]) => id === ds.gt); gturn = nw < old ? 'turnback' : nw > old ? 'turn' : ''; gtab = ds.gt; selTab[gsec] = gtab; gsel = ''; if (gsec === 'spells') syncTree(); render(); return; }
  if (ds.gs) { gsel = ds.gs; render(); return; }
  if (ds.gbook) { sel = ds.gbook as MId; tree = isEl(sel) ? 'el' : 'fo'; picked = true; openBook(); return; }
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
  if (ds.start) { S.xp[ds.start as El] = xpForLevel(ds.start as El, 1) + .01; S.xp.ball = xpForLevel('ball', 1) + .01; S.slots[0] = { el: ds.start as El, form: 'ball' }; S.first = ds.start; S.started = true; [S.px, S.py] = ZONES.hub.spawn!; save(); view = ''; ov.hidden = true; ov.innerHTML = ''; ov.className = ''; onPlay(); return; }
  // spellbook
  if (ds.tree) { tree = ds.tree as typeof tree; if (tree !== 'in') sel = tree === 'el' ? (S.slots[0].el || 'fire') : 'ball'; if (view === 'grim') { gtab = tree; selTab.spells = tree; } render(); return; }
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

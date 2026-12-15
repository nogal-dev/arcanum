import type { El, Form, MId } from './types';
import { ELEMENTS, FORMS, ELS, FORM_IDS, BASE_ELS, COMBOS, isEl, def, color, baseMax, deepMax, choiceLevels, options, mileOpts, DEEP, NEIGH, FORM_FIRST, DERIVED_NEED } from './data/magic';
import { CHAR_NODES, BRANCHES, QUESTS, SEALS } from './data/world';
import { S, save, wipe, levelOf, progressOf, unlocked, optState, mileState, merged, pending, pointsFree, charNeed, xpForLevel, OptState, visible, seenUpTo, sight, insightLevel, insightBonus, insightReward, totalMastery, INSIGHT_STEP, LANDMARKS } from './state';
import { W } from './world';
import { talk, questProgress } from './quests';
import { spellName } from './spells';

const ov = document.getElementById('ov') as HTMLElement;
let onResume: () => void = () => {};
let onStart: () => void = () => {};
export function setHandlers(resume: () => void, start: () => void): void { onResume = resume; onStart = start; }

let view: 'start' | 'book' | 'char' | 'journal' | 'talk' | '' = '';
let tree: 'el' | 'fo' | 'in' = 'el';
let sel: MId = 'fire';
export const menuOpen = (): boolean => view !== '';

export function closeMenu(): void { view = ''; ov.hidden = true; ov.innerHTML = ''; onResume(); }
function open(v: typeof view): void { view = v; ov.hidden = false; for (const k in W.keys) W.keys[k] = false; W.mouse.l = W.mouse.r = false; W.mode = 'menu'; render(); }
let picked = false;
export const openBook = () => { if (!picked || !unlocked(sel)) sel = tree === 'fo' ? (S.slots[0].form || 'ball') : (S.slots[0].el || 'fire'); open('book'); };
export const openChar = () => open('char');
export const openJournal = () => open('journal');
export function openStart(): void { view = 'start'; ov.hidden = false; render(); }
let talkTo = '';
export function openTalk(npc: string): void { talkTo = npc; open('talk'); }

/** Re-render whatever menu is open (called after any change). */
export function render(): void {
  if (!view) return;
  const tabs = view === 'start' || view === 'talk' ? '' : `<nav class="mtabs">
    <button data-v="book" aria-pressed="${view === 'book'}">Spellbook <kbd>T</kbd></button>
    <button data-v="char" aria-pressed="${view === 'char'}">Character <kbd>C</kbd></button>
    <button data-v="journal" aria-pressed="${view === 'journal'}">Journal <kbd>J</kbd></button>
    <button data-close class="x">Back to the world <kbd>Esc</kbd></button></nav>`;
  const body = view === 'start' ? startView() : view === 'book' ? bookView() : view === 'char' ? charView() : view === 'journal' ? journalView() : talkView();
  ov.innerHTML = tabs + body;
  // The spellbook takes on the colour of whatever you are looking at.
  const tint = view === 'book' ? (tree === 'in' ? '#ffd76a' : color(sel)) : '';
  ov.style.background = tint ? `radial-gradient(ellipse at 75% -10%, ${tint}30, transparent 60%), radial-gradient(ellipse at 10% 110%, ${tint}1c, transparent 55%), #0b0a16` : '';
  ov.style.setProperty('--el', tint || '#b9a8ff');
}

// ---------- start ----------
function startView(): string {
  return `<div class="start"><h1>Arcanum</h1>
    <p class="lead">You are a wandering mage with almost nothing: one element and the simplest form of magic, the ball. Everything else you learn by using magic and by facing it.</p>
    <h2>Choose your first element</h2>
    <div class="els">${BASE_ELS.map(e => `<button class="elpick" data-start="${e}" style="--c:${ELEMENTS[e].c}">
      <b>${ELEMENTS[e].name}</b><span>${ELEMENTS[e].desc}</span><small>Leaves ${ELEMENTS[e].status}</small></button>`).join('')}</div>
    <p class="help">WASD to move, mouse to aim. Left click casts your first spell. T opens the spellbook, C the character, J the journal, E talks.</p></div>`;
}

// ---------- spellbook ----------
function slotEditor(): string {
  const els = ELS.filter(unlocked), forms = FORM_IDS.filter(unlocked);
  return `<div class="slots">${S.slots.map((s, i) => `<div class="slot"><div class="sh"><b>${['Left click / 1', 'Right click / 2', 'Key 3', 'Key 4'][i]}</b>
      <span>${s.el && s.form ? spellName(s.el, s.form) : 'Empty'}</span></div>
      <div class="chips">${els.map(e => `<button class="chip" style="--c:${ELEMENTS[e].c}" data-slot="${i}" data-sel="${e}" aria-pressed="${s.el === e}">${ELEMENTS[e].name}</button>`).join('')}</div>
      <div class="chips">${forms.map(f => `<button class="chip" style="--c:#b9a8ff" data-slot="${i}" data-sfo="${f}" aria-pressed="${s.form === f}">${FORMS[f].name}</button>`).join('')}
      ${s.el || s.form ? `<button class="chip clear" data-slot="${i}" data-clear>Clear</button>` : ''}</div></div>`).join('')}</div>`;
}

const ICON: Record<MId, string> = {
  fire: '<path d="M1,-11 C7,-4 9,2 7,6 A7,7 0 0 1 -7,6 C-9,1 -5,-2 -3,-6 C-2,-2 0,-1 1,-11Z" fill="currentColor"/>',
  earth: '<polygon points="-10,7 -3,-5 1,1 4,-8 10,7" fill="currentColor"/>',
  wind: '<g fill="none" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"><path d="M-10,-4 H4 A3.5,3.5 0 1 0 0,-8"/><path d="M-10,1 H8 A3.5,3.5 0 1 1 4,5"/><path d="M-10,6 H-1"/></g>',
  water: '<path d="M0,-11 C5,-3 8,1 8,4 A8,8 0 0 1 -8,4 C-8,1 -5,-3 0,-11Z" fill="currentColor"/>',
  frost: '<g stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line y1="-10" y2="10"/><line x1="-8.7" y1="-5" x2="8.7" y2="5"/><line x1="-8.7" y1="5" x2="8.7" y2="-5"/></g>',
  steel: '<path d="M9,-11 L11,-9 L-2,4 L-4,2 Z" fill="currentColor"/><path d="M-7,-1 L1,7 M-8,8 L-4,4" stroke="currentColor" stroke-width="2.4" stroke-linecap="round"/>',
  plant: '<path d="M-8,9 C-9,-5 3,-10 10,-10 C10,-1 4,9 -8,9Z" fill="currentColor"/>',
  lightning: '<polygon points="2,-11 -6,1 -1,1 -3,11 6,-2 1,-2" fill="currentColor"/>',
  ball: '<circle r="7" fill="currentColor"/>',
  nova: '<circle r="9" fill="none" stroke="currentColor" stroke-width="2.5"/><circle r="2.5" fill="currentColor"/>',
  chain: '<polyline points="-10,6 -4,-6 2,6 8,-6" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linejoin="round"/>',
  lance: '<line x1="-9" y1="9" x2="7" y2="-7" stroke="currentColor" stroke-width="3" stroke-linecap="round"/><polygon points="11,-11 2,-8 8,-2" fill="currentColor"/>',
  rune: '<polygon points="0,-10 8,0 0,10 -8,0" fill="none" stroke="currentColor" stroke-width="2.5"/><circle r="2.2" fill="currentColor"/>',
  wave: '<g fill="none" stroke="currentColor" stroke-width="2.6" stroke-linecap="round"><path d="M-10,6 Q0,-12 10,6"/><path d="M-6,9 Q0,-2 6,9"/></g>',
};

function radial(): string {
  const ids: MId[] = (tree === 'el' ? ELS : FORM_IDS).filter(visible);
  const [HUB, R0, STEP] = tree === 'el' ? [140, 215, 52] : [115, 185, 52];
  let reach = HUB + 60;
  const pt = (ang: number, r: number) => [Math.cos(ang * Math.PI / 180) * r, Math.sin(ang * Math.PI / 180) * r];
  const pos: Record<string, number[]> = {};
  for (const id of ids) pos[id] = pt(def(id).ang, HUB);
  let lines = '', dots = '', nodes = '';
  for (const id of ids) {
    const d = def(id), c = color(id), open = unlocked(id), L = levelOf(id), miles = d.miles.map(m => m[0]);
    const rOf = (lv: number) => {
      const pts = [[0, HUB], ...miles.map((m, i) => [m, R0 + STEP * i])];
      for (let i = 1; i < pts.length; i++) { const [a, ra] = pts[i - 1], [b, rb] = pts[i]; if (lv <= b) return ra + (rb - ra) * (lv - a) / (b - a); }
      return R0 + STEP * 4;
    };
    const parents = d.kind === 'derived' ? (d as { parents: MId[] }).parents : tree === 'fo' && d.kind === 'base' ? ['ball'] : [null];
    for (const p of parents) { const [px, py] = p ? pos[p] : [0, 0]; lines += `<line x1="${px}" y1="${py}" x2="${pos[id][0]}" y2="${pos[id][1]}" stroke="${open ? c : '#2a2750'}" stroke-opacity="${open ? .55 : 1}" stroke-width="${open ? 3 : 2}"/>`; }
    // The spoke only reaches as far as you can see.
    const far = seenUpTo(id), [ex, ey] = pt(d.ang, rOf(Math.min(far, baseMax(id))));
    reach = Math.max(reach, rOf(Math.min(far, baseMax(id))) + 40);
    lines += `<line x1="${pos[id][0]}" y1="${pos[id][1]}" x2="${ex}" y2="${ey}" stroke="#26224a" stroke-width="3"/>`;
    if (far < baseMax(id)) { const [qx, qy] = pt(d.ang, rOf(far) + 22); lines += `<text x="${qx}" y="${qy + 4}" text-anchor="middle" class="mn" style="fill:#4a4578">?</text>`; }
    if (open && L > 0) { const [fx, fy] = pt(d.ang, rOf(Math.min(L, baseMax(id)))); lines += `<line x1="${pos[id][0]}" y1="${pos[id][1]}" x2="${fx}" y2="${fy}" stroke="${c}" stroke-width="3.5"/>`; }
    const a = d.ang * Math.PI / 180, px = -Math.sin(a), py = Math.cos(a);
    for (const lv of choiceLevels(id)) {
      if (lv > far) continue;
      const [cx, cy] = pt(d.ang, rOf(lv));
      ([0, 1] as const).forEach(i => {
        const s = optState(id, lv, i), on = s === 'pick' || s === 'deep';
        dots += `<circle cx="${cx + px * (i ? 6 : -6)}" cy="${cy + py * (i ? 6 : -6)}" r="3.5" fill="${on ? c : s === 'avail' ? '#ffd76a' : '#15132a'}" stroke="${s === 'locked' ? '#3a3666' : s === 'avail' ? '#ffd76a' : c}" stroke-width="1.3"/>`;
      });
    }
    const cos = Math.cos(a), horiz = Math.abs(cos) > .9;
    d.miles.forEach((m, i) => {
      if (m[0] > far) return;
      const [nx, ny] = pt(d.ang, R0 + STEP * i), on0 = mileState(id, m[0], 0), pair = m.length === 6;
      const s1 = pair ? mileState(id, m[0], 1) : 'locked';
      const active = ['pick', 'deep'].includes(on0) || ['pick', 'deep'].includes(s1), avail = on0 === 'avail';
      const label = pair ? (merged(id, m[0]) ? `${m[1]} + ${m[3]}` : s1 === 'pick' ? m[3] : on0 === 'pick' ? m[1] : `${m[1]} / ${m[3]}`) : m[1];
      const [lx, ly, anchor] = horiz ? [nx, i % 2 ? ny + 32 : ny - 22, 'middle'] : [nx + (cos >= -.01 ? 20 : -20), ny + 4, cos >= -.01 ? 'start' : 'end'];
      nodes += `<g class="n" data-id="${id}"><circle cx="${nx}" cy="${ny}" r="13" fill="${active ? c : '#15132a'}" stroke="${avail ? '#ffd76a' : has(id, m[0]) ? c : '#3a3666'}" stroke-width="2"/>
        <text x="${nx}" y="${ny + 4}" text-anchor="middle" class="mn" style="fill:${active ? '#17132e' : '#8f8cae'}">${m[0]}</text>
        <text class="lbl${has(id, m[0]) ? ' on' : ''}" x="${lx}" y="${ly}" text-anchor="${anchor}">${label}</text></g>`;
    });
  }
  for (const id of ids) {
    const [hx, hy] = pos[id], open = unlocked(id), learned = S.xp[id] > 0, c = color(id), pend = pending(id);
    nodes += `<g class="n hub" data-id="${id}" tabindex="0" role="button" aria-label="${def(id).name}">
      ${sel === id ? `<circle cx="${hx}" cy="${hy}" r="34" fill="none" stroke="#fff" stroke-width="1.5" stroke-dasharray="4 4"/>` : ''}
      <circle cx="${hx}" cy="${hy}" r="26" fill="${open ? c : '#15132a'}" stroke="${open || learned ? c : '#3a3666'}" stroke-width="2.5" ${!open && learned ? 'stroke-dasharray="5 4"' : ''}/>
      <g transform="translate(${hx},${hy}) scale(1.15)" style="color:${open ? '#17132e' : learned ? c : '#5b5689'}">${ICON[id]}</g>
      ${pend ? `<circle cx="${hx + 20}" cy="${hy - 20}" r="10" fill="#ffd76a"/><text x="${hx + 20}" y="${hy - 16}" text-anchor="middle" class="mn" style="fill:#17132e;font-weight:700">${pend}</text>` : ''}</g>
      <text class="hl${open ? '' : ' off'}" x="${hx}" y="${hy - 36}">${def(id).name}</text>
      <text class="lvt" x="${hx}" y="${hy + 43}">${open ? `Mastery ${levelOf(id)}` : learned ? 'Learning' : 'Unknown'}</text>`;
  }
  // The view grows with what you can see, so an early tree is not lost in empty space.
  const vb = Math.max(260, reach + 120);
  return `<svg class="tree" viewBox="${-vb} ${-vb} ${vb * 2} ${vb * 2}">${lines}<circle r="44" fill="#1d1940" stroke="#3a3666" stroke-width="2"/><text class="ctr" y="5">${tree === 'el' ? 'Elements' : 'Forms'}</text>${dots}${nodes}</svg>`;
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
    <p>${d.desc}${isEl(id) ? ` Leaves ${ELEMENTS[id as El].status}.` : ''}</p>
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
    ${tree === 'in' ? insightView() : radial()}</div><aside>${detail()}</aside></div>`;
}

// ---------- character ----------
function charView(): string {
  const pts = pointsFree();
  const col = (b: number) => CHAR_NODES.filter(n => n.branch === b).map(n => {
    const have = S.nodes.includes(n.id), prev = CHAR_NODES.find(x => x.branch === b && x.tier === n.tier - 1);
    const can = !have && pts > 0 && (!prev || S.nodes.includes(prev.id));
    return `<button class="cn${have ? ' have' : ''}${n.keystone ? ' key' : ''}" data-node="${n.id}" ${have || can ? '' : 'disabled'}><b>${n.name}</b><span>${n.desc}</span><small>${have ? 'Taken. Click to give back.' : can ? 'Take' : prev && !S.nodes.includes(prev.id) ? `Needs ${prev.name}` : 'No points left'}</small></button>`;
  }).join('');
  return `<div class="char"><div class="chead"><div><h2>Level ${S.lvl}</h2><p class="mut">${S.cxp} / ${charNeed(S.lvl)} experience. Levels come from defeating enemies (more from tougher ones) and from quests.</p></div>
    <div class="pts"><b>${pts}</b> point${pts === 1 ? '' : 's'} to spend <button class="btn" data-respec>Take all points back</button></div></div>
    <p class="mut">This tree is about you, not your spells: health, mana, movement and defence. Changing your mind is always free.</p>
    <div class="cols">${BRANCHES.map((b, i) => `<div class="colb"><h3>${b}</h3>${col(i)}</div>`).join('')}</div></div>`;
}

// ---------- journal ----------
function journalView(): string {
  const qs = QUESTS.filter(q => S.quests[q.id]).map(q => `<li class="${S.quests[q.id].state}"><b>${q.name}</b> ${S.quests[q.id].state === 'done' ? '· complete' : `· ${questProgress(q.id)}`}<br><span>${q.desc}</span></li>`).join('') || '<li>No quests yet. Talk to Warden Tobin in Hollowmere.</li>';
  const combos = COMBOS.map(c => S.found[c.id]
    ? `<li><b style="color:${c.c}">${c.name}</b> · ${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}<br><span>${c.desc}</span></li>`
    : `<li class="mut"><b>Undiscovered</b> · ${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}</li>`).join('');
  const mastery = ([...ELS, ...FORM_IDS] as MId[]).filter(id => S.xp[id] > 0).map(id => `<li><b style="color:${color(id)}">${def(id).name}</b> ${unlocked(id) ? `mastery ${levelOf(id)}` : `learning (${levelOf(id)})`}</li>`).join('');
  return `<div class="journal"><section><h2>Quests</h2><ul>${qs}</ul></section>
    <section><h2>Combos</h2><p class="mut">Hit an enemy carrying one element's status with a different element.</p><ul>${combos}</ul></section>
    <section><h2>Seals</h2><ul>${Object.entries(SEALS).map(([id, x]) => S.seals.includes(id) ? `<li><b class="gold">${x.name}</b><br><span>${x.desc}</span></li>` : `<li class="mut"><b>Unknown seal</b> · clear a dungeon to earn it</li>`).join('')}</ul>
    <h2>What you know</h2><ul>${mastery}</ul><p class="mut">${S.kills} creatures defeated.</p><button class="btn" data-wipe>Erase all progress</button></section></div>`;
}

// ---------- dialogue ----------
let dialogFns: (() => void)[] = [];
function talkView(): string {
  const dlg = talk(talkTo, closeMenu, render);
  dialogFns = dlg.options.map(o => o.fn);
  return `<div class="talk"><h2>${dlg.name}</h2><p>${dlg.text}</p><div class="opts">${dlg.options.map((o, i) => `<button class="btn" data-dlg="${i}">${o.label}</button>`).join('')}</div></div>`;
}

// ---------- input ----------
let wipeArmed = 0;
ov.addEventListener('click', ev => {
  const t = (ev.target as Element).closest('button, .n') as HTMLElement | null;
  if (!t) return;
  const ds = t.dataset;
  if (ds.v) { view = ds.v as typeof view; render(); return; }
  if ('close' in ds) { closeMenu(); return; }
  if (ds.start) { S.xp[ds.start as El] = xpForLevel(ds.start as El, 1) + .01; S.xp.ball = xpForLevel('ball', 1) + .01; S.slots[0] = { el: ds.start as El, form: 'ball' }; S.started = true; save(); view = ''; ov.hidden = true; ov.innerHTML = ''; onStart(); return; }
  if (ds.tree) { tree = ds.tree as typeof tree; if (tree !== 'in') sel = tree === 'el' ? (S.slots[0].el || 'fire') : 'ball'; render(); return; }
  if (ds.id) { sel = ds.id as MId; picked = true; render(); return; }
  if (ds.slot !== undefined) {
    const s = S.slots[+ds.slot];
    if (ds.sel) s.el = ds.sel as El;
    if (ds.sfo) s.form = ds.sfo as Form;
    if ('clear' in ds) { s.el = null; s.form = null; }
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
  if ('wipe' in ds) {
    if (Date.now() - wipeArmed < 3000) { wipe(); location.reload(); }
    else { wipeArmed = Date.now(); t.textContent = 'Click again to erase everything'; }
  }
});

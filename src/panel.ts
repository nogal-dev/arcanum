import type { El, Shape } from './types';
import { COMBOS, ELEMENTS, SHAPES } from './data';
import { S, save, ownedEls, ownedShapes } from './state';

const $ = (id: string) => document.getElementById(id) as HTMLElement;
const stats = $('stats'), book = $('book'), combos = $('combos');
let lastSig = '';

/** Side panel: stats every tick, spellbook and combos only when they change. */
export function updatePanel(force = false): void {
  stats.innerHTML = `<span>Gold <b>${S.gold}</b></span><span>Best wave <b>${S.best}</b></span><span>Kills <b>${S.kills}</b></span>`;
  const els = ownedEls(), shapes = ownedShapes();
  const sig = JSON.stringify([S.loadout, els, shapes, S.found]);
  if (!force && sig === lastSig) return;
  lastSig = sig;

  book.innerHTML = !els.length
    ? '<p class="sub">Choose an element in the skill tree to begin.</p>'
    : shapes.map(s => `<div class="spell"><span class="key">${SHAPES[s].key}</span><span class="nm">${SHAPES[s].name}</span>
        <span class="chips">${els.map(e => `<button class="chip" style="--c:${ELEMENTS[e].c}" data-shape="${s}" data-el="${e}" aria-pressed="${S.loadout[s] === e}">${ELEMENTS[e].name}</button>`).join('')}</span></div>`).join('');

  combos.innerHTML = COMBOS.map(c => {
    const pair = `${ELEMENTS[c.a].name} + ${ELEMENTS[c.b].name}`;
    return S.found[c.id]
      ? `<li class="on"><strong style="color:${c.c}">${c.name}</strong> <span class="pair">${pair}</span><br>${c.desc}</li>`
      : `<li><strong>Undiscovered</strong> <span class="pair">${pair}</span></li>`;
  }).join('');
}

book.addEventListener('click', e => {
  const b = (e.target as Element).closest('[data-shape]');
  if (!b) return;
  S.loadout[b.getAttribute('data-shape') as Shape] = b.getAttribute('data-el') as El;
  save(); updatePanel(true);
});

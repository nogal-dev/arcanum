import type { TreeNode } from './types';
import { ELEMENTS, TREE, NODE } from './data';
import { S, rank, owned, ownedEls, nodeCost, available, maxed, canBuy, buy, wipe } from './state';
import { world as w } from './world';

const $ = (id: string) => document.getElementById(id) as HTMLElement;
const box = $('tree'), svg = $('tree-svg'), info = $('tree-info');
const goBtn = $('tree-go') as HTMLButtonElement, resetBtn = $('tree-reset') as HTMLButtonElement;

let sel: string | null = null;
let message = '';
let onGo: () => void = () => {};
let onChange: () => void = () => {};
export function setTreeHandlers(go: () => void, change: () => void): void { onGo = go; onChange = change; }

export function openTree(msg = ''): void {
  w.mode = 'tree';
  for (const k in w.keys) w.keys[k] = false;
  w.mouseDown = false;
  message = msg;
  box.hidden = false;
  renderTree();
}
export function closeTree(): void { box.hidden = true; }

const ARCANE = '#b9a8ff';
const color = (n: TreeNode): string => n.el ? ELEMENTS[n.el].c : ARCANE;
const radius = (n: TreeNode): number => n.kind === 'core' ? 30 : n.kind === 'element' ? 27 : n.kind === 'shape' ? 24 : 21;

const ICONS: Record<string, string> = {
  ball: '<circle r="7" fill="currentColor"/>',
  nova: '<circle r="9" fill="none" stroke="currentColor" stroke-width="2.5"/><circle r="2.5" fill="currentColor"/>',
  chain: '<polyline points="-10,6 -4,-6 2,6 8,-6" fill="none" stroke="currentColor" stroke-width="2.5" stroke-linejoin="round"/>',
  lance: '<line x1="-9" y1="9" x2="7" y2="-7" stroke="currentColor" stroke-width="3" stroke-linecap="round"/><polygon points="11,-11 2,-8 8,-2" fill="currentColor"/>',
  rune: '<polygon points="0,-10 8,0 0,10 -8,0" fill="none" stroke="currentColor" stroke-width="2.5"/><circle r="2.2" fill="currentColor"/>',
  fire: '<path d="M1,-11 C7,-4 9,2 7,6 A7,7 0 0 1 -7,6 C-9,1 -5,-2 -3,-6 C-2,-2 0,-1 1,-11Z" fill="currentColor"/>',
  frost: '<g stroke="currentColor" stroke-width="2.5" stroke-linecap="round"><line y1="-10" y2="10"/><line x1="-8.7" y1="-5" x2="8.7" y2="5"/><line x1="-8.7" y1="5" x2="8.7" y2="-5"/></g>',
  bolt: '<polygon points="2,-11 -6,1 -1,1 -3,11 6,-2 1,-2" fill="currentColor"/>',
  earth: '<polygon points="-10,7 -3,-5 1,1 4,-8 10,7" fill="currentColor"/>',
  plus: '<path d="M0,-8V8M-8,0H8" stroke="currentColor" stroke-width="3" stroke-linecap="round"/>',
  star: '<polygon points="0,-10 2.9,-3.1 9.5,-3.1 4.2,1.2 6,8 0,4 -6,8 -4.2,1.2 -9.5,-3.1 -2.9,-3.1" fill="currentColor"/>',
  haste: '<path d="M-6,-9H6L-6,9H6Z" fill="none" stroke="currentColor" stroke-width="2.3" stroke-linejoin="round"/>',
  syn: '<circle cx="-4" r="6" fill="none" stroke="currentColor" stroke-width="2.3"/><circle cx="4" r="6" fill="none" stroke="currentColor" stroke-width="2.3"/>',
  vit: '<path d="M0,8 C-10,1 -9,-7 -4,-7 C-2,-7 -1,-5 0,-4 C1,-5 2,-7 4,-7 C9,-7 10,1 0,8Z" fill="currentColor"/>',
  auto: '<path d="M-10,0 Q0,-9 10,0 Q0,9 -10,0Z" fill="none" stroke="currentColor" stroke-width="2.3"/><circle r="3" fill="currentColor"/>',
};

function nodeSvg(n: TreeNode): string {
  const r = radius(n), c = color(n), have = owned(n.id), av = available(n) && !maxed(n);
  const fill = have ? c : av ? '#1f1b3b' : '#15132a';
  const stroke = have ? c : av ? c : '#363260';
  const ink = have ? '#16122c' : av ? c : '#4a4578';
  const afford = av && canBuy(n);
  const rk = n.max > 1 ? `<text y="${r + 31}" class="rk">${rank(n.id)}/${n.max}</text>` : '';
  const state = have ? (maxed(n) ? 'owned' : `rank ${rank(n.id)} of ${n.max}`) : av ? `${nodeCost(n)} gold` : 'locked';
  return `<g class="node${afford ? ' afford' : ''}" data-id="${n.id}" transform="translate(${n.x},${n.y})" tabindex="0" role="button" aria-label="${n.name}, ${state}">
    ${afford ? `<circle r="${r + 5}" fill="none" stroke="${c}" stroke-opacity=".45" stroke-width="2"/>` : ''}
    ${sel === n.id ? `<circle r="${r + 10}" fill="none" stroke="#fff" stroke-width="2" stroke-dasharray="4 4"/>` : ''}
    <circle r="${r}" fill="${fill}" stroke="${stroke}" stroke-width="2.5"/>
    <g style="color:${ink}">${ICONS[n.icon] || ''}</g>
    <text y="${r + 17}" class="${have || av ? 'nm' : 'nm off'}">${n.name}</text>${rk}
  </g>`;
}

export function renderTree(): void {
  const first = ownedEls().length === 0;
  $('tree-title').textContent = first ? 'Choose your first element' : 'Skill tree';
  $('tree-sub').textContent = first
    ? 'Pick one of the four elements around the core. It\'s free, and your first spell is a ball of that element. More shapes and elements cost gold.'
    : message || 'Buy nodes next to ones you own. Shapes decide how a spell travels; elements decide what it does.';
  $('tree-gold').innerHTML = `Gold <b>${S.gold}</b>`;

  let edges = '';
  for (const n of TREE) for (const id of n.req) {
    const m = NODE[id], both = owned(n.id) && owned(m.id), open = owned(m.id);
    edges += `<line x1="${m.x}" y1="${m.y}" x2="${n.x}" y2="${n.y}" stroke="${both ? '#8f7fe0' : open ? '#4d4785' : '#28254a'}" stroke-width="${both ? 3 : 2}"/>`;
  }
  const hadFocus = svg.contains(document.activeElement);
  svg.innerHTML = edges + TREE.map(nodeSvg).join('');
  if (hadFocus && sel) (svg.querySelector(`[data-id="${sel}"]`) as SVGGElement | null)?.focus();

  renderInfo(first);
  goBtn.disabled = first;
  goBtn.textContent = first ? 'Choose an element to begin' : w.inRun ? 'Resume run' : `Start run at wave ${S.wave}`;
}

function kindLabel(n: TreeNode): string {
  switch (n.kind) {
    case 'core': return 'Starting shape';
    case 'element': return 'Element';
    case 'shape': return 'Shape';
    case 'spec': return 'Element mastery';
    default: return n.max > 1 ? `Ranked upgrade, rank ${rank(n.id)} of ${n.max}` : 'Keystone';
  }
}

function renderInfo(first: boolean): void {
  if (!sel) {
    info.innerHTML = first
      ? `<h3>Every spell is an element and a shape</h3>
         <p>The element decides what a hit does: fire burns, frost chills, lightning shocks, earth staggers.</p>
         <p>The shape decides how it travels. You start with the ball; nova, chain, lance and rune open up from the elements next to them.</p>
         <p>Hit an enemy that carries one element's status with a different element to set off a combo.</p>
         <p class="mut">Select an element in the tree to read about it.</p>`
      : `<h3>Your build</h3><p>Select a node to see what it does and what it costs.</p>
         <p class="mut">Bright outlines can be bought now. Dim nodes need a neighbour first. Press T or Esc to go back to the fight.</p>`;
    return;
  }
  const n = NODE[sel], have = owned(n.id), done = maxed(n), cost = nodeCost(n);
  let extra = '';
  if (n.kind === 'element' && n.el) extra = `<p class="mut">Status: ${ELEMENTS[n.el].status}.</p>`;
  if ((n.kind === 'shape' || n.kind === 'core') && n.shape && have) {
    const el = S.loadout[n.shape];
    extra = `<p class="mut">${el ? `Casting ${ELEMENTS[el].name}.` : 'No element yet.'} Change it in the spellbook beside the arena.</p>`;
  }
  let status: string, label = '';
  if (done) status = have && n.max > 1 ? 'Fully upgraded.' : 'Unlocked.';
  else if (!available(n)) status = `Locked. Unlock ${n.req.map(id => NODE[id].name).join(' or ')} first.`;
  else {
    status = cost === 0 ? 'Free.' : `Costs ${cost} gold${S.gold < cost ? `. You have ${S.gold}.` : '.'}`;
    label = first && n.kind === 'element' ? `Choose ${n.name}`
      : n.max > 1 && have ? `Upgrade to rank ${rank(n.id) + 1}` : `Unlock ${n.name}`;
  }
  info.innerHTML = `<h3 style="color:${color(n)}">${n.name}</h3><p class="kind">${kindLabel(n)}</p>
    <p>${n.desc}</p>${extra}<p class="cost">${status}</p>
    ${label ? `<button class="btn primary wide" id="tree-buy" ${canBuy(n) ? '' : 'disabled'}>${label}</button>` : ''}`;
  const b = document.getElementById('tree-buy');
  if (b) b.onclick = () => {
    if (buy(n)) { onChange(); renderTree(); (document.getElementById('tree-buy') || goBtn).focus(); }
  };
}

function pick(t: EventTarget | null): void {
  const g = (t as Element | null)?.closest('[data-id]');
  if (!g) return;
  sel = g.getAttribute('data-id');
  renderTree();
}
svg.addEventListener('click', e => pick(e.target));
svg.addEventListener('keydown', e => { if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); pick(e.target); } });
goBtn.addEventListener('click', () => onGo());

let resetArmed = 0;
resetBtn.addEventListener('click', () => {
  if (Date.now() - resetArmed < 3000) {
    wipe(); w.inRun = false; sel = null; resetArmed = 0;
    resetBtn.textContent = 'Reset progress';
    onChange(); renderTree();
  } else {
    resetArmed = Date.now();
    resetBtn.textContent = 'Click again to erase everything';
    setTimeout(() => { resetBtn.textContent = 'Reset progress'; }, 3000);
  }
});

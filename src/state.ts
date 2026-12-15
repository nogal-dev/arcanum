import type { El, Shape, SaveData, TreeNode } from './types';
import { ELS, SHAPE_IDS, ELEMENT_COSTS } from './data';

const KEY = 'arcanum2';

function fresh(): SaveData {
  return { gold: 0, wave: 1, best: 1, kills: 0, nodes: { ball: 1 }, loadout: {}, found: {} };
}
function load(): SaveData {
  try {
    const s = JSON.parse(localStorage.getItem(KEY) || 'null') as Partial<SaveData> | null;
    if (s && s.nodes) return { ...fresh(), ...s };
  } catch (e) { /* storage unavailable */ }
  return fresh();
}

/** Persistent progress: gold, tree ranks, spellbook. */
export const S: SaveData = load();
export function save(): void { try { localStorage.setItem(KEY, JSON.stringify(S)); } catch (e) { /* ignore */ } }
export function wipe(): void { Object.assign(S, fresh()); save(); }

export const rank = (id: string): number => S.nodes[id] || 0;
export const owned = (id: string): boolean => rank(id) > 0;
export const ownedEls = (): El[] => ELS.filter(owned);
export const ownedShapes = (): Shape[] => SHAPE_IDS.filter(owned);

// Derived stats
export const elDmg = (e: El): number => 1 + .25 * rank(e + '_pow');
export const cdm = (): number => Math.pow(.92, rank('haste'));
export const synergy = (): number => 1 + .3 * rank('syn');
export const maxhp = (): number => 100 + 25 * rank('vit');
export const shockMult = (): number => owned('bolt_spec') ? 1.5 : 1.25;
export const chillSlow = (): number => owned('frost_spec') ? .25 : .5;

// Tree rules
export function nodeCost(n: TreeNode): number {
  if (n.kind === 'element') return ELEMENT_COSTS[ownedEls().length] ?? 300;
  return Math.ceil(n.base * Math.pow(1.6, rank(n.id)));
}
export const available = (n: TreeNode): boolean => n.req.length === 0 || n.req.some(owned);
export const maxed = (n: TreeNode): boolean => rank(n.id) >= n.max;
export const canBuy = (n: TreeNode): boolean => available(n) && !maxed(n) && S.gold >= nodeCost(n);

export function buy(n: TreeNode): boolean {
  if (!canBuy(n)) return false;
  S.gold -= nodeCost(n);
  S.nodes[n.id] = rank(n.id) + 1;
  if (n.kind === 'element' && n.el) {
    for (const s of ownedShapes()) if (!S.loadout[s]) S.loadout[s] = n.el;
  }
  if (n.kind === 'shape' && n.shape) {
    // A new shape starts with the element that opened it.
    S.loadout[n.shape] = (n.req.find(owned) as El | undefined) ?? ownedEls()[0];
  }
  save();
  return true;
}

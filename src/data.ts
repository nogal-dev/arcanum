import type { El, Shape, ElementDef, ShapeDef, ComboDef, TreeNode } from './types';

export const ELEMENTS: Record<El, ElementDef> = {
  fire: { name: 'Fire', c: '#ff7a3d', status: 'Burning', desc: 'Sets enemies burning for damage over time.' },
  frost: { name: 'Frost', c: '#7fd4ff', status: 'Chilled', desc: 'Chills enemies, halving their speed.' },
  bolt: { name: 'Lightning', c: '#ffe45c', status: 'Shocked', desc: 'Shocks enemies so they take 25% more damage from everything.' },
  earth: { name: 'Earth', c: '#c99a66', status: 'Staggered', desc: 'Hits 40% harder and knocks enemies back.' },
};
export const ELS = Object.keys(ELEMENTS) as El[];

export const SHAPES: Record<Shape, ShapeDef> = {
  ball: { name: 'Ball', key: '1', cd: .55, dmg: 16, desc: 'Hurls a ball at your cursor that bursts on impact.' },
  nova: { name: 'Nova', key: '2', cd: 4, dmg: 12, desc: 'A ring that hits every enemy around you.' },
  chain: { name: 'Chain', key: '3', cd: 1.6, dmg: 12, desc: 'Strikes the enemy nearest your cursor, then jumps to two more.' },
  lance: { name: 'Lance', key: '4', cd: 2.8, dmg: 24, desc: 'A line toward your cursor that pierces every enemy in its path.' },
  rune: { name: 'Rune', key: '5', cd: 5, dmg: 34, desc: 'Marks the ground at your cursor; it erupts after a short delay.' },
};
export const SHAPE_IDS = Object.keys(SHAPES) as Shape[];

export const COMBOS: ComboDef[] = [
  { id: 'steam', name: 'Steam', a: 'fire', b: 'frost', c: '#e4f3fb', desc: 'Bursts in a scalding cloud around the target.' },
  { id: 'overload', name: 'Overload', a: 'fire', b: 'bolt', c: '#ffd23c', desc: 'Explodes and hurls nearby enemies away.' },
  { id: 'eruption', name: 'Eruption', a: 'fire', b: 'earth', c: '#ff5a2a', desc: 'A molten blast that sets everything nearby burning.' },
  { id: 'shatter', name: 'Shatter', a: 'frost', b: 'earth', c: '#9ff', desc: 'Breaks the frozen target for massive damage.' },
  { id: 'superconduct', name: 'Superconduct', a: 'frost', b: 'bolt', c: '#b6a0ff', desc: 'Damages and shocks every enemy nearby.' },
  { id: 'magnetize', name: 'Magnetize', a: 'bolt', b: 'earth', c: '#e8c87a', desc: 'Pulls nearby enemies into a tight cluster.' },
];
export function comboFor(a: El, b: El): ComboDef | undefined {
  return COMBOS.find(c => (c.a === a && c.b === b) || (c.a === b && c.b === a));
}

/** Cost of the 1st, 2nd, 3rd and 4th element you unlock. */
export const ELEMENT_COSTS = [0, 40, 120, 300];

// Tree layout lives in a 1000 x 720 box with the core at the centre.
const SPEC: Record<El, [string, string]> = {
  fire: ['Wildfire', 'When a burning enemy dies, its flames spread to enemies nearby.'],
  frost: ['Permafrost', 'Chilled enemies are slowed by 75% instead of 50%.'],
  bolt: ['Static field', 'Shocked enemies take 50% more damage instead of 25%.'],
  earth: ['Tremor', 'Earth hits also stun enemies for half a second.'],
};
const DIR: Record<El, [number, number]> = { fire: [0, -1], bolt: [1, 0], earth: [0, 1], frost: [-1, 0] };
const CX = 500, CY = 360;

function elementBranch(e: El): TreeNode[] {
  const [dx, dy] = DIR[e], n = ELEMENTS[e];
  return [
    { id: e, name: n.name, desc: n.desc + ' Once unlocked, any shape can cast it.', x: CX + dx * 110, y: CY + dy * 110, req: ['ball'], kind: 'element', max: 1, base: 0, icon: e, el: e },
    { id: e + '_pow', name: n.name + ' power', desc: `+25% ${n.name.toLowerCase()} damage per rank, combos included.`, x: CX + dx * 215, y: CY + dy * 215, req: [e], kind: 'power', max: 10, base: 12, icon: 'plus', el: e },
    { id: e + '_spec', name: SPEC[e][0], desc: SPEC[e][1], x: CX + dx * 320, y: CY + dy * 320, req: [e + '_pow'], kind: 'spec', max: 1, base: 150, icon: 'star', el: e },
  ];
}
function shapeNode(s: Shape, x: number, y: number, req: El[], base: number): TreeNode {
  const d = SHAPES[s];
  return { id: s, name: d.name, desc: `${d.desc} Press ${d.key}. ${d.cd}s cooldown.`, x, y, req, kind: 'shape', max: 1, base, icon: s, shape: s };
}

export const TREE: TreeNode[] = [
  { id: 'ball', name: 'Ball', desc: 'Your first shape. Click or press 1 to hurl a ball of your element that bursts on impact.', x: CX, y: CY, req: [], kind: 'core', max: 1, base: 0, icon: 'ball', shape: 'ball' },
  ...elementBranch('fire'), ...elementBranch('bolt'), ...elementBranch('earth'), ...elementBranch('frost'),
  shapeNode('nova', CX - 105, CY - 105, ['fire', 'frost'], 30),
  shapeNode('chain', CX + 105, CY - 105, ['fire', 'bolt'], 30),
  shapeNode('lance', CX + 105, CY + 105, ['bolt', 'earth'], 30),
  shapeNode('rune', CX - 105, CY + 105, ['earth', 'frost'], 45),
  { id: 'haste', name: 'Quickened mind', desc: 'Spell cooldowns 8% shorter per rank.', x: CX - 185, y: CY - 185, req: ['nova'], kind: 'passive', max: 8, base: 25, icon: 'haste' },
  { id: 'syn', name: 'Arcane synergy', desc: 'Combos hit 30% harder per rank.', x: CX + 185, y: CY - 185, req: ['chain'], kind: 'passive', max: 8, base: 35, icon: 'syn' },
  { id: 'vit', name: 'Vitality', desc: '+25 max health per rank.', x: CX + 185, y: CY + 185, req: ['lance'], kind: 'passive', max: 10, base: 15, icon: 'vit' },
  { id: 'auto', name: 'Autocast sigil', desc: 'Every shape in your spellbook casts itself at the nearest enemy.', x: CX - 185, y: CY + 185, req: ['rune'], kind: 'passive', max: 1, base: 200, icon: 'auto' },
];
export const NODE: Record<string, TreeNode> = Object.fromEntries(TREE.map(n => [n.id, n]));

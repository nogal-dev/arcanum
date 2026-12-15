import type { El, Form, MId, ElementDef, FormDef, ComboDef, Stat, Mile } from '../types';

// Element tree: base elements on the compass points, derived ones between their parents.
export const ELEMENTS: Record<El, ElementDef> = {
  fire: { id: 'fire', name: 'Fire', c: '#ff7a3d', kind: 'base', ang: -90, status: 'Burning', desc: 'Sets enemies burning for damage over time.', miles: [
    [3, 'Kindling', 'Burning lasts 50% longer.'], [6, 'Stoke', 'Burning stacks up to three times.'], [10, 'Combustion', 'Burning enemies explode when they die.'],
    [15, 'Wildfire', 'Burning spreads to a nearby enemy every 2 seconds.'], [20, 'Searing', 'Burning enemies take 20% more fire damage.']] },
  steel: { id: 'steel', name: 'Steel', c: '#a9bccf', kind: 'derived', parents: ['fire', 'earth'], ang: -45, status: 'Sundered', desc: 'Earth forged in fire. Sundered enemies take 10% more damage from every hit.', miles: [
    [3, 'Honed', 'Steel hits deal 20% more damage to enemies at full health.'], [6, 'Shrapnel', 'Steel hits also strike a nearby enemy for 30%.'], [10, 'Sunder', 'Sundered enemies take 30% more damage instead of 10%.'],
    [15, 'Magnetic', 'Steel projectiles curve toward enemies.'], [20, 'Bladestorm', 'A sundered enemy that dies bursts into four blades.']] },
  earth: { id: 'earth', name: 'Earth', c: '#c99a66', kind: 'base', ang: 0, status: 'Staggered', desc: 'Hits 30% harder and knocks enemies back.', miles: [
    [3, 'Heavy', 'Knockback is 50% stronger.'], [6, 'Aftershock', 'Hitting a staggered enemy hits it again half a second later for 40%.'], [10, 'Tremor', 'Earth hits stun for half a second.'],
    [15, 'Fault line', 'A staggered enemy that dies cracks the ground toward the next one.'], [20, 'Petrify', 'Enemies staggered three times in five seconds turn to stone for 2 seconds.']] },
  plant: { id: 'plant', name: 'Plant', c: '#6cc96a', kind: 'derived', parents: ['earth', 'water'], ang: 45, status: 'Rooted', desc: 'Roots enemies in place.', miles: [
    [3, 'Thorns', 'Rooted enemies take damage over time.'], [6, 'Overgrowth', 'Roots last 50% longer.'], [10, 'Sap', 'Hitting a rooted enemy heals you a little.'],
    [15, 'Spores', 'A rooted enemy that dies roots everyone nearby.'], [20, 'Grove', 'A rooted enemy that dies leaves a sapling that fights for you.']] },
  water: { id: 'water', name: 'Water', c: '#3f8cff', kind: 'base', ang: 90, status: 'Soaked', desc: 'Soaks enemies, which other magic builds on.', miles: [
    [3, 'Drench', 'Soaked lasts twice as long.'], [6, 'Undertow', 'Soaked enemies move 25% slower.'], [10, 'Conductive', 'Soaked enemies take 15% more damage from every element.'],
    [15, 'Tidal', 'Every fifth water hit releases a wave around the target.'], [20, 'Riptide', 'A soaked enemy that dies soaks everyone nearby.']] },
  frost: { id: 'frost', name: 'Frost', c: '#8fdcff', kind: 'derived', parents: ['water', 'wind'], ang: 135, status: 'Chilled', desc: 'Chills enemies, slowing them by 25%.', miles: [
    [3, 'Chill', 'Chilled enemies are slowed by 40% instead.'], [6, 'Brittle', 'Chilled enemies take 25% more earth damage.'], [10, 'Deep freeze', 'Chilling an enemy three times freezes it solid.'],
    [15, 'Frostbite', 'Frozen enemies take damage over time.'], [20, 'Glacial', 'A frozen enemy that dies shatters into icy shards.']] },
  wind: { id: 'wind', name: 'Wind', c: '#dfe9ee', kind: 'base', ang: 180, status: 'Swept', desc: 'Pushes enemies away from you.', miles: [
    [3, 'Gust', 'Wind pushes 60% harder.'], [6, 'Tailwind', 'Casting wind gives you 20% movement speed for 2 seconds.'], [10, 'Vortex', 'Wind hits pull nearby enemies toward the impact.'],
    [15, 'Razor', 'Wind projectiles pierce one more enemy.'], [20, 'Cyclone', 'Every tenth wind cast leaves a tornado.']] },
  lightning: { id: 'lightning', name: 'Lightning', c: '#ffe45c', kind: 'derived', parents: ['wind', 'fire'], ang: -135, status: 'Shocked', desc: 'Shocked enemies take 25% more damage.', miles: [
    [3, 'Spark', 'Lightning hits jump to a nearby enemy for 30%.'], [6, 'Charged', 'Shock lasts 50% longer.'], [10, 'Conduit', 'Shocked enemies take 50% more damage instead of 25%.'],
    [15, 'Thunderclap', 'Every fifth lightning hit calls a bolt down from the sky.'], [20, 'Storm', 'Shocked enemies near each other zap one another.']] },
};
export const ELS = Object.keys(ELEMENTS) as El[];
export const BASE_ELS: El[] = ['fire', 'earth', 'water', 'wind'];

// Form tree: the ball starts everything; derived forms sit between their parents.
export const FORMS: Record<Form, FormDef> = {
  ball: { id: 'ball', name: 'Ball', kind: 'start', ang: -90, desc: 'A projectile that bursts on impact.', miles: [
    [3, 'Swift', 'Balls fly 30% faster.', 'Pierce', 'Balls pass through one enemy.', 'Fast balls that pass through one enemy.'],
    [8, 'Split', 'Balls split in two on impact.', 'Scatter', 'Balls split into three in midair.', 'Balls split into three in midair, and each piece splits again on impact.'],
    [14, 'Ricochet', 'Balls bounce to another enemy once at full damage.', 'Bounce', 'Balls bounce three times, losing 25% each time.', 'Balls bounce three times at full damage.'],
    [21, 'Volley', 'Cast three balls in a fan.', 'Barrage', 'Cast five balls in a fan at 80% damage.', 'Cast six balls in a fan at full damage.'],
    [30, 'Meteor', 'Every sixth ball is huge and hits three times as hard.', 'Rapid', 'Ball cooldown is 25% shorter.', 'Every fourth ball is a meteor, and the cooldown is 25% shorter.']] },
  chain: { id: 'chain', name: 'Chain', kind: 'derived', parents: ['ball', 'lance'], ang: -30, desc: 'Strikes the enemy nearest your aim, then jumps to two more.', miles: [
    [3, 'Arc', 'Jumps to one more enemy.'], [8, 'Fork', 'The first jump splits in two.'], [14, 'Return', 'The chain comes back to its first target.'],
    [21, 'Overcharge', 'Each jump hits harder instead of weaker.'], [30, 'Web', 'Chained enemies share 20% of the damage any of them takes.']] },
  lance: { id: 'lance', name: 'Lance', kind: 'base', ang: 30, desc: 'A line toward your aim that pierces everything in its path.', miles: [
    [3, 'Reach', 'Lances are 30% longer.'], [8, 'Impale', 'The first enemy hit is pinned for a moment.'], [14, 'Twin', 'Fires two parallel lances.'],
    [21, 'Linger', 'The line hits again after a second.'], [30, 'Sweep', 'Three lances sweep across an arc.']] },
  wave: { id: 'wave', name: 'Wave', kind: 'derived', parents: ['lance', 'nova'], ang: 90, desc: 'A wide arc that rolls forward from you.', miles: [
    [3, 'Broad', 'Waves are 30% wider.'], [8, 'Momentum', 'Waves carry enemies along with them.'], [14, 'Double', 'A second wave follows the first.'],
    [21, 'Crash', 'Waves burst when they reach the end of their path.'], [30, 'Tsunami', 'Waves grow larger the farther they travel.']] },
  nova: { id: 'nova', name: 'Nova', kind: 'base', ang: 150, desc: 'A ring that hits everything around you.', miles: [
    [3, 'Wide', 'Radius is 25% larger.'], [8, 'Echo', 'A second, weaker nova follows half a second later.'], [14, 'Implode', 'Pulls enemies inward before it hits.'],
    [21, 'Ripple', 'Radius is 40% larger again.'], [30, 'Pulse', 'A weak nova pulses around you every 3 seconds on its own.']] },
  rune: { id: 'rune', name: 'Rune', kind: 'derived', parents: ['ball', 'nova'], ang: 210, desc: 'Marks the ground at your aim; it erupts after a short delay.', miles: [
    [3, 'Quick', 'Runes erupt 40% sooner.'], [8, 'Trap', 'Runes wait until an enemy steps on them.'], [14, 'Pair', 'Place two runes per cast.'],
    [21, 'Chain reaction', 'An eruption sets off nearby runes.'], [30, 'Sigil', 'Up to five runes wait as traps for as long as needed.']] },
};
export const FORM_IDS = Object.keys(FORMS) as Form[];

export const isEl = (id: MId): id is El => id in ELEMENTS;
export const def = (id: MId): ElementDef | FormDef => isEl(id) ? ELEMENTS[id] : FORMS[id as Form];
export const color = (id: MId): string => isEl(id) ? ELEMENTS[id].c : '#b9a8ff';

/** Base mastery cap; the skipped choice of level L unlocks at L + DEEP, up to the deep cap. */
export const DEEP = 10;
export const baseMax = (id: MId): number => isEl(id) ? 20 : 30;
export const deepMax = (id: MId): number => baseMax(id) + DEEP;
export const milestoneLevels = (id: MId): number[] => def(id).miles.map(m => m[0]);
/** The options of a milestone: one or two [name, description] pairs. */
export const mileOpts = (m: Mile): [string, string][] => m.length === 6 ? [[m[1], m[2]], [m[3], m[4]]] : [[m[1], m[2]]];
export function choiceLevels(id: MId): number[] {
  const ms = milestoneLevels(id), out: number[] = [];
  for (let L = 1; L < baseMax(id); L++) if (!ms.includes(L)) out.push(L);
  return out;
}

/** Using an element or form also teaches these, at SPILL of the rate. */
export const SPILL = .25;
export const NEIGH: Record<MId, MId[]> = {
  ball: ['lance', 'nova', 'chain', 'rune'], lance: ['ball', 'nova', 'chain', 'wave'], nova: ['ball', 'lance', 'rune', 'wave'],
  chain: ['ball', 'lance'], rune: ['ball', 'nova'], wave: ['lance', 'nova'],
  fire: ['steel', 'lightning'], earth: ['steel', 'plant'], water: ['plant', 'frost'], wind: ['frost', 'lightning'],
  steel: [], plant: [], frost: [], lightning: [],
};
/** Understanding needed before a base form can be cast; derived ones need both parents at this level. */
export const FORM_FIRST = 3, DERIVED_NEED = 5;

// Small upgrades offered two at a time at every non-milestone level. Cycled along the track.
type Opt = [number, Stat, string];
export const EL_POOL: [Opt, Opt][] = [
  [[.10, 'dmg', '{n} damage'], [.15, 'statusDur', '{s} duration']],
  [[.10, 'statusStr', '{s} strength'], [.08, 'cdr', 'cooldown recovery with {n}']],
  [[.08, 'area', '{n} area'], [.10, 'dmg', '{n} damage']],
  [[-.06, 'mana', '{n} mana cost'], [.10, 'crit', '{n} critical chance']],
  [[.15, 'vsStatus', 'damage to {s} enemies'], [.10, 'combo', 'combo damage with {n}']],
];
export const FORM_POOL: [Opt, Opt][] = [
  [[.10, 'dmg', '{n} damage'], [.10, 'area', '{n} area']],
  [[.08, 'cdr', '{n} cooldown recovery'], [.10, 'range', '{n} range']],
  [[.10, 'speed', '{n} speed'], [.10, 'dmg', '{n} damage']],
  [[-.06, 'mana', '{n} mana cost'], [.10, 'crit', '{n} critical chance']],
  [[.06, 'cdr', '{n} cooldown recovery'], [.08, 'area', '{n} area']],
];
export function options(id: MId, L: number): { v: number; stat: Stat; label: string }[] {
  const i = choiceLevels(id).indexOf(L), pool = isEl(id) ? EL_POOL : FORM_POOL;
  const d = def(id), s = isEl(id) ? ELEMENTS[id].status.toLowerCase() : '';
  return pool[i % pool.length].map(([v, stat, t]) => ({ v, stat, label: `${v > 0 ? '+' : ''}${Math.round(v * 100)}% ${t.replace('{n}', d.name).replace('{s}', s)}` }));
}

// Combos between base elements. Where a pair has a derived element, the combo hints at it.
export const COMBOS: ComboDef[] = [
  { id: 'steam', name: 'Steam', a: 'fire', b: 'water', c: '#e4f3fb', desc: 'A scalding burst around the target.' },
  { id: 'forge', name: 'Forge', a: 'fire', b: 'earth', c: '#a9bccf', desc: 'Superheated shrapnel bursts out and sunders nearby enemies.' },
  { id: 'overload', name: 'Overload', a: 'fire', b: 'wind', c: '#ffe45c', desc: 'A crackling explosion that hurls enemies away.' },
  { id: 'entangle', name: 'Entangle', a: 'water', b: 'earth', c: '#6cc96a', desc: 'Roots the target and enemies near it.' },
  { id: 'freeze', name: 'Freeze', a: 'water', b: 'wind', c: '#8fdcff', desc: 'Freezes the target solid for a moment.' },
  { id: 'sandstorm', name: 'Sandstorm', a: 'earth', b: 'wind', c: '#e0c48a', desc: 'Blinds nearby enemies so they stumble and stop attacking.' },
];
/** Discovering a combo reveals the derived element it hints at. */
export const COMBO_REVEALS: Record<string, El> = { forge: 'steel', overload: 'lightning', entangle: 'plant', freeze: 'frost' };
export const comboFor = (a: El, b: El): ComboDef | undefined =>
  COMBOS.find(c => (c.a === a && c.b === b) || (c.a === b && c.b === a));

/** Base numbers per form. */
export const FORM_BASE: Record<Form, { dmg: number; cd: number; mana: number }> = {
  ball: { dmg: 14, cd: .5, mana: 4 }, lance: { dmg: 26, cd: 1.6, mana: 8 }, nova: { dmg: 16, cd: 3.5, mana: 10 },
  chain: { dmg: 13, cd: 1.2, mana: 6 }, rune: { dmg: 34, cd: 4, mana: 12 }, wave: { dmg: 18, cd: 2.2, mana: 8 },
};

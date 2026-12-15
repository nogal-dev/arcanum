import type { EnemyDef, QuestDef, CharNode } from '../types';

export const ENEMIES: Record<string, EnemyDef> = {
  imp: { id: 'imp', name: 'Ember imp', c: '#d9603a', r: 11, sp: 70, hp: 30, dmg: 8, xp: 4, attacks: [{ el: 'fire', form: 'ball', cd: 2.2, range: 330 }] },
  brute: { id: 'brute', name: 'Stone brute', c: '#8a6a4a', r: 16, sp: 48, hp: 70, dmg: 14, xp: 7, attacks: [{ el: 'earth', form: 'nova', cd: 3.2, range: 110 }] },
  devil: { id: 'devil', name: 'Dust devil', c: '#b9b2a0', r: 10, sp: 95, hp: 26, dmg: 9, xp: 5, attacks: [{ el: 'wind', form: 'wave', cd: 2.8, range: 300 }] },
  warden: { id: 'warden', name: 'Cinder Warden', c: '#b3452a', r: 26, sp: 50, hp: 520, dmg: 16, xp: 80, attacks: [
    { el: 'fire', form: 'lance', cd: 2.4, range: 340 }, { el: 'earth', form: 'nova', cd: 4, range: 140 }, { el: 'fire', form: 'rune', cd: 3.5, range: 380 }] },

  tide: { id: 'tide', name: 'Tide caller', c: '#3b6fb8', r: 12, sp: 60, hp: 40, dmg: 10, xp: 6, attacks: [{ el: 'water', form: 'chain', cd: 2.6, range: 260 }] },
  wisp: { id: 'wisp', name: 'Mist wisp', c: '#a7c3cf', r: 10, sp: 90, hp: 30, dmg: 9, xp: 6, attacks: [{ el: 'wind', form: 'ball', cd: 1.8, range: 320 }] },
  lurker: { id: 'lurker', name: 'Bog lurker', c: '#4d7a46', r: 15, sp: 40, hp: 75, dmg: 13, xp: 8, attacks: [{ el: 'plant', form: 'rune', cd: 3.4, range: 340 }] },
  archer: { id: 'archer', name: 'Frost archer', c: '#6fb3d6', r: 11, sp: 62, hp: 40, dmg: 13, xp: 8, attacks: [{ el: 'frost', form: 'lance', cd: 2.6, range: 360 }] },
  witch: { id: 'witch', name: 'Rime Witch', c: '#7fc8e8', r: 24, sp: 55, hp: 900, dmg: 18, xp: 160, attacks: [
    { el: 'frost', form: 'lance', cd: 2.2, range: 380 }, { el: 'water', form: 'wave', cd: 3.2, range: 320 }, { el: 'frost', form: 'rune', cd: 3, range: 400 }, { el: 'wind', form: 'nova', cd: 4.5, range: 150 }] },

  shaman: { id: 'shaman', name: 'Storm shaman', c: '#c9b13a', r: 12, sp: 62, hp: 50, dmg: 14, xp: 9, attacks: [{ el: 'lightning', form: 'chain', cd: 2.4, range: 280 }] },
  hawk: { id: 'hawk', name: 'Gale hawk', c: '#cfd8dc', r: 10, sp: 120, hp: 40, dmg: 11, xp: 8, attacks: [{ el: 'wind', form: 'lance', cd: 2, range: 300 }] },
  sentinel: { id: 'sentinel', name: 'Iron sentinel', c: '#7d8a99', r: 17, sp: 45, hp: 110, dmg: 18, xp: 11, attacks: [{ el: 'steel', form: 'wave', cd: 3, range: 300 }] },
  tempest: { id: 'tempest', name: 'Tempest Lord', c: '#e6d25a', r: 28, sp: 60, hp: 1500, dmg: 22, xp: 320, attacks: [
    { el: 'lightning', form: 'chain', cd: 2, range: 320 }, { el: 'wind', form: 'wave', cd: 3, range: 340 }, { el: 'fire', form: 'ball', cd: 1.4, range: 380 },
    { el: 'lightning', form: 'nova', cd: 4.5, range: 160 }, { el: 'steel', form: 'lance', cd: 3.5, range: 380 }] },
};

export interface SpawnDef { x: number; y: number; n: number; types: string[] }
export interface ExitDef { x: number; y: number; w: number; h: number; to: string; tx: number; ty: number; label: string }
export interface NpcDef { id: string; name: string; x: number; y: number; c: string; role: string }
export interface ZoneDef {
  id: string; name: string; w: number; h: number; ground: string; speck: string; lvl: [number, number]; safe?: boolean;
  spawns: SpawnDef[]; boss?: { x: number; y: number; type: string };
  exits: ExitDef[]; npcs: NpcDef[]; rocks: [number, number, number][];
}

/** Deterministic scatter of rocks and trees so each zone looks the same every visit. */
function scatter(seed: number, n: number, w: number, h: number, rmin: number, rmax: number, keep: (x: number, y: number) => boolean): [number, number, number][] {
  let s = seed;
  const rnd = () => (s = (s * 16807) % 2147483647) / 2147483647;
  const out: [number, number, number][] = [];
  for (let i = 0; i < n * 3 && out.length < n; i++) {
    const x = 60 + rnd() * (w - 120), y = 60 + rnd() * (h - 120), r = rmin + rnd() * (rmax - rmin);
    if (keep(x, y)) out.push([x, y, r]);
  }
  return out;
}
const clearOf = (pts: [number, number, number][]) => (x: number, y: number) => pts.every(([px, py, pr]) => Math.hypot(x - px, y - py) > pr);

export const ZONES: Record<string, ZoneDef> = {
  hub: {
    id: 'hub', name: 'Hollowmere', w: 1200, h: 800, ground: '#1d2a22', speck: '#2a3a2e', lvl: [0, 0], safe: true,
    spawns: [], exits: [{ x: 1160, y: 330, w: 40, h: 140, to: 'cinder', tx: 90, ty: 600, label: 'Cinder Road' }],
    npcs: [
      { id: 'tobin', name: 'Warden Tobin', x: 520, y: 330, c: '#d8b36a', role: 'Quests' },
      { id: 'maren', name: 'Old Maren', x: 760, y: 470, c: '#b9a8ff', role: 'Teacher' },
    ],
    rocks: scatter(7, 14, 1200, 800, 14, 28, clearOf([[600, 400, 330], [1150, 400, 120]])),
  },
  cinder: {
    id: 'cinder', name: 'Cinder Road', w: 2600, h: 1200, ground: '#2a1d19', speck: '#3a2620', lvl: [1, 4],
    spawns: [
      { x: 520, y: 380, n: 3, types: ['imp'] }, { x: 700, y: 860, n: 3, types: ['imp', 'brute'] },
      { x: 1100, y: 520, n: 4, types: ['imp', 'devil'] }, { x: 1450, y: 900, n: 3, types: ['brute', 'devil'] },
      { x: 1700, y: 340, n: 4, types: ['imp', 'devil', 'brute'] }, { x: 2050, y: 760, n: 4, types: ['imp', 'brute'] },
    ],
    boss: { x: 2300, y: 520, type: 'warden' },
    exits: [
      { x: 0, y: 530, w: 40, h: 140, to: 'hub', tx: 1100, ty: 400, label: 'Hollowmere' },
      { x: 2560, y: 980, w: 40, h: 140, to: 'marsh', tx: 90, ty: 400, label: 'Saltmarsh' },
    ],
    npcs: [],
    rocks: scatter(11, 40, 2600, 1200, 16, 40, clearOf([[90, 600, 180], [2480, 1050, 180], [2300, 520, 220]])),
  },
  marsh: {
    id: 'marsh', name: 'Saltmarsh', w: 2600, h: 1400, ground: '#16242a', speck: '#1f3238', lvl: [4, 8],
    spawns: [
      { x: 480, y: 700, n: 3, types: ['tide', 'wisp'] }, { x: 900, y: 300, n: 4, types: ['wisp', 'lurker'] },
      { x: 1150, y: 1000, n: 4, types: ['tide', 'archer'] }, { x: 1600, y: 600, n: 4, types: ['lurker', 'archer', 'wisp'] },
      { x: 1950, y: 1150, n: 4, types: ['tide', 'lurker'] }, { x: 2100, y: 350, n: 4, types: ['archer', 'wisp'] },
    ],
    boss: { x: 2350, y: 750, type: 'witch' },
    exits: [
      { x: 0, y: 330, w: 40, h: 140, to: 'cinder', tx: 2480, ty: 1050, label: 'Cinder Road' },
      { x: 2560, y: 1200, w: 40, h: 140, to: 'crag', tx: 90, ty: 600, label: 'Stormcrag' },
    ],
    npcs: [],
    rocks: scatter(23, 44, 2600, 1400, 14, 36, clearOf([[90, 400, 180], [2480, 1270, 180], [2350, 750, 240]])),
  },
  crag: {
    id: 'crag', name: 'Stormcrag', w: 2800, h: 1400, ground: '#1e1d2c', speck: '#2a2840', lvl: [8, 12],
    spawns: [
      { x: 520, y: 900, n: 4, types: ['shaman', 'hawk'] }, { x: 900, y: 380, n: 4, types: ['hawk', 'sentinel'] },
      { x: 1300, y: 1000, n: 5, types: ['shaman', 'sentinel', 'hawk'] }, { x: 1700, y: 500, n: 5, types: ['shaman', 'hawk'] },
      { x: 2100, y: 1100, n: 5, types: ['sentinel', 'shaman'] },
    ],
    boss: { x: 2500, y: 600, type: 'tempest' },
    exits: [{ x: 0, y: 530, w: 40, h: 140, to: 'marsh', tx: 2480, ty: 1270, label: 'Saltmarsh' }],
    npcs: [],
    rocks: scatter(37, 46, 2800, 1400, 16, 44, clearOf([[90, 600, 180], [2500, 600, 260]])),
  },
};

export const QUESTS: QuestDef[] = [
  { id: 'q1', name: 'Embers on the road', giver: 'tobin', desc: 'Defeat 12 creatures on the Cinder Road.', goal: { kind: 'kills', zone: 'cinder', n: 12 }, xp: 60 },
  { id: 'q2', name: 'The Cinder Warden', giver: 'tobin', desc: 'Defeat the Cinder Warden at the end of the road.', goal: { kind: 'boss', enemy: 'warden' }, xp: 160, requires: 'q1',
    reward: 'Old Maren will teach you a second element.' },
  { id: 'q3', name: 'Cold in the marsh', giver: 'tobin', desc: 'Something is freezing the Saltmarsh. Defeat the Rime Witch.', goal: { kind: 'boss', enemy: 'witch' }, xp: 360, requires: 'q2' },
  { id: 'q4', name: 'The storm above', giver: 'tobin', desc: 'Climb Stormcrag and defeat the Tempest Lord.', goal: { kind: 'boss', enemy: 'tempest' }, xp: 700, requires: 'q3' },
];

// Character tree: five branches of three tiers. Each node is a chunk you notice; the last tier is a keystone.
export const BRANCHES = ['Vitality', 'Arcana', 'Swiftness', 'Warding', 'Insight'];
export const CHAR_NODES: CharNode[] = [
  { id: 'hardy', name: 'Hardy', desc: '+30 maximum health.', branch: 0, tier: 0, fx: { hp: 30 } },
  { id: 'regen', name: 'Regeneration', desc: 'Regenerate 2 health per second.', branch: 0, tier: 1, fx: { hpRegen: 2 } },
  { id: 'bulwark', name: 'Bulwark', desc: '+60% maximum health, but you move 10% slower.', branch: 0, tier: 2, keystone: true, fx: { hpPct: .6, move: -.1 } },
  { id: 'focus', name: 'Focus', desc: '+30 maximum mana.', branch: 1, tier: 0, fx: { mana: 30 } },
  { id: 'flow', name: 'Flow', desc: 'Mana regenerates 40% faster.', branch: 1, tier: 1, fx: { manaRegen: .4 } },
  { id: 'glass', name: 'Glass cannon', desc: '+40% damage, but 35% less maximum health.', branch: 1, tier: 2, keystone: true, fx: { dmg: .4, hpPct: -.35 } },
  { id: 'fleet', name: 'Fleet', desc: '+12% movement speed.', branch: 2, tier: 0, fx: { move: .12 } },
  { id: 'blink', name: 'Blink', desc: 'Press Space to dash a short distance, untouchable while you move.', branch: 2, tier: 1, fx: { dash: 1 } },
  { id: 'tempo', name: 'Tempo', desc: 'Every fourth spell costs no mana and starts no cooldown.', branch: 2, tier: 2, keystone: true, fx: { tempo: 1 } },
  { id: 'evade', name: 'Evasion', desc: '12% chance to avoid a hit entirely.', branch: 3, tier: 0, fx: { dodge: .12 } },
  { id: 'resolve', name: 'Resolve', desc: '+20 maximum health and +20 maximum mana.', branch: 3, tier: 1, fx: { hp: 20, mana: 20 } },
  { id: 'shield', name: 'Mana shield', desc: '35% of damage you take is paid from mana instead.', branch: 3, tier: 2, keystone: true, fx: { manaShield: .35 } },
  { id: 'study', name: 'Quick study', desc: '+20% mastery from everything.', branch: 4, tier: 0, fx: { learn: .2 } },
  { id: 'watch', name: 'Watchful', desc: 'Dodging an enemy spell teaches 50% more.', branch: 4, tier: 1, fx: { dodgeLearn: .5 } },
  { id: 'foresight', name: 'Foresight', desc: 'See two more levels ahead in every spell tree.', branch: 4, tier: 2, keystone: true, fx: { sight: 2 } },
];

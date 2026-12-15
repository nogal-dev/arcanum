import type { El, EnemyDef, QuestDef, CharNode } from '../types';

export const ENEMIES: Record<string, EnemyDef> = {
  imp: { id: 'imp', name: 'Ember imp', c: '#d9603a', r: 11, sp: 70, hp: 30, dmg: 8, xp: 4, attacks: [{ el: 'fire', form: 'ball', cd: 2.2, range: 330 }] },
  brute: { id: 'brute', name: 'Stone brute', c: '#8a6a4a', r: 16, sp: 48, hp: 70, dmg: 14, xp: 7, attacks: [{ el: 'earth', form: 'nova', cd: 3.2, range: 110 }] },
  devil: { id: 'devil', name: 'Dust devil', c: '#b9b2a0', r: 10, sp: 95, hp: 26, dmg: 9, xp: 5, attacks: [{ el: 'wind', form: 'wave', cd: 2.8, range: 300 }] },
  warden: { id: 'warden', name: 'Cinder Warden', c: '#b3452a', r: 26, sp: 50, hp: 520, dmg: 16, xp: 80, attacks: [
    { el: 'fire', form: 'lance', cd: 2.4, range: 340 }, { el: 'earth', form: 'nova', cd: 4, range: 140 }, { el: 'fire', form: 'trap', cd: 3.5, range: 380 }] },

  tide: { id: 'tide', name: 'Tide caller', c: '#3b6fb8', r: 12, sp: 60, hp: 40, dmg: 10, xp: 6, attacks: [{ el: 'water', form: 'chain', cd: 2.6, range: 260 }] },
  wisp: { id: 'wisp', name: 'Mist wisp', c: '#a7c3cf', r: 10, sp: 90, hp: 30, dmg: 9, xp: 6, attacks: [{ el: 'wind', form: 'ball', cd: 1.8, range: 320 }] },
  lurker: { id: 'lurker', name: 'Bog lurker', c: '#4d7a46', r: 15, sp: 40, hp: 75, dmg: 13, xp: 8, attacks: [{ el: 'plant', form: 'trap', cd: 3.4, range: 340 }] },
  archer: { id: 'archer', name: 'Frost archer', c: '#6fb3d6', r: 11, sp: 62, hp: 40, dmg: 13, xp: 8, attacks: [{ el: 'frost', form: 'lance', cd: 2.6, range: 360 }] },
  witch: { id: 'witch', name: 'Rime Witch', c: '#7fc8e8', r: 24, sp: 55, hp: 900, dmg: 18, xp: 160, attacks: [
    { el: 'frost', form: 'lance', cd: 2.2, range: 380 }, { el: 'water', form: 'wave', cd: 3.2, range: 320 }, { el: 'frost', form: 'trap', cd: 3, range: 400 }, { el: 'frost', form: 'aura', cd: 6, range: 170 }, { el: 'wind', form: 'nova', cd: 4.5, range: 150 }] },

  shaman: { id: 'shaman', name: 'Storm shaman', c: '#c9b13a', r: 12, sp: 62, hp: 50, dmg: 14, xp: 9, attacks: [{ el: 'lightning', form: 'chain', cd: 2.4, range: 280 }] },
  hawk: { id: 'hawk', name: 'Gale hawk', c: '#cfd8dc', r: 10, sp: 120, hp: 40, dmg: 11, xp: 8, attacks: [{ el: 'wind', form: 'lance', cd: 2, range: 300 }] },
  sentinel: { id: 'sentinel', name: 'Iron sentinel', c: '#7d8a99', r: 17, sp: 45, hp: 110, dmg: 18, xp: 11, attacks: [{ el: 'steel', form: 'wave', cd: 3, range: 300 }] },
  // Stoneheart Deep: earth only. Floor 1 throws balls, floor 2 adds lances, floor 3 adds novas.
  pebble: { id: 'pebble', name: 'Pebble sprite', c: '#9a8060', r: 10, sp: 75, hp: 30, dmg: 8, xp: 5, attacks: [{ el: 'earth', form: 'ball', cd: 2, range: 320 }] },
  spiker: { id: 'spiker', name: 'Spire spiker', c: '#7d6a55', r: 12, sp: 55, hp: 45, dmg: 12, xp: 7, attacks: [{ el: 'earth', form: 'lance', cd: 2.6, range: 340 }] },
  quaker: { id: 'quaker', name: 'Quaking mound', c: '#6b5a48', r: 16, sp: 42, hp: 80, dmg: 14, xp: 9, attacks: [{ el: 'earth', form: 'nova', cd: 3.2, range: 120 }] },
  golem: { id: 'golem', name: 'Deep golem', c: '#5e5048', r: 19, sp: 40, hp: 140, dmg: 15, xp: 14, attacks: [{ el: 'earth', form: 'ball', cd: 2.2, range: 330 }, { el: 'earth', form: 'lance', cd: 3, range: 340 }] },
  stoneheart: { id: 'stoneheart', name: 'The Stoneheart', c: '#8a7660', r: 32, sp: 38, hp: 1300, dmg: 18, xp: 260, armored: true, attacks: [
    { el: 'earth', form: 'ball', cd: 1.6, range: 360 }, { el: 'earth', form: 'trap', cd: 3, range: 420 }, { el: 'earth', form: 'lance', cd: 2.6, range: 380 },
    { el: 'earth', form: 'trap', cd: 3, range: 420 }, { el: 'earth', form: 'nova', cd: 3.6, range: 150 }] },
  // The Ember Forge: fire. Floor 2 adds nova, floor 3 adds lance.
  cinderling: { id: 'cinderling', name: 'Cinderling', c: '#e0703a', r: 10, sp: 80, hp: 34, dmg: 10, xp: 6, attacks: [{ el: 'fire', form: 'ball', cd: 1.9, range: 330 }] },
  flarecaller: { id: 'flarecaller', name: 'Flarecaller', c: '#c4502a', r: 14, sp: 50, hp: 70, dmg: 14, xp: 9, attacks: [{ el: 'fire', form: 'nova', cd: 3, range: 130 }] },
  emberlancer: { id: 'emberlancer', name: 'Ember lancer', c: '#d8643a', r: 12, sp: 58, hp: 55, dmg: 15, xp: 9, attacks: [{ el: 'fire', form: 'lance', cd: 2.5, range: 350 }] },
  forgegolem: { id: 'forgegolem', name: 'Forge golem', c: '#7a3a24', r: 19, sp: 40, hp: 150, dmg: 16, xp: 15, attacks: [{ el: 'fire', form: 'ball', cd: 2, range: 330 }, { el: 'fire', form: 'nova', cd: 3.5, range: 140 }] },
  forgemother: { id: 'forgemother', name: 'The Forgemother', c: '#ff6a3a', r: 30, sp: 45, hp: 1500, dmg: 19, xp: 320, attacks: [
    { el: 'fire', form: 'ball', cd: 1.4, range: 360 }, { el: 'fire', form: 'orbit', cd: 7, range: 500 }, { el: 'fire', form: 'nova', cd: 3.2, range: 150 },
    { el: 'fire', form: 'lance', cd: 2.4, range: 380 }, { el: 'fire', form: 'ball', cd: 1.4, range: 360 }] },
  // The Drowned Archive: water. Floor 2 adds lance, floor 3 adds nova.
  droplet: { id: 'droplet', name: 'Droplet', c: '#4a86c8', r: 10, sp: 80, hp: 40, dmg: 11, xp: 7, attacks: [{ el: 'water', form: 'ball', cd: 1.9, range: 330 }] },
  eelstrike: { id: 'eelstrike', name: 'Eel', c: '#2f6a8a', r: 12, sp: 85, hp: 60, dmg: 16, xp: 10, attacks: [{ el: 'water', form: 'lance', cd: 2.3, range: 360 }] },
  jelly: { id: 'jelly', name: 'Archive jelly', c: '#7aa8d8', r: 14, sp: 40, hp: 90, dmg: 15, xp: 11, attacks: [{ el: 'water', form: 'nova', cd: 2.8, range: 130 }] },
  warden2: { id: 'warden2', name: 'Drowned keeper', c: '#30506a', r: 19, sp: 42, hp: 180, dmg: 18, xp: 17, attacks: [{ el: 'water', form: 'ball', cd: 2, range: 330 }, { el: 'water', form: 'lance', cd: 3, range: 360 }] },
  archivist: { id: 'archivist', name: 'The Abyssal Archivist', c: '#3a7ab8', r: 28, sp: 50, hp: 1900, dmg: 21, xp: 420, attacks: [
    { el: 'water', form: 'ball', cd: 1.4, range: 360 }, { el: 'water', form: 'wave', cd: 3.2, range: 420 }, { el: 'water', form: 'lance', cd: 2.4, range: 380 },
    { el: 'water', form: 'nova', cd: 3.2, range: 150 }, { el: 'water', form: 'wave', cd: 3.2, range: 420 }] },
  // The Sky Spire: wind. Floor 2 adds nova, floor 3 adds lance.
  zephyr: { id: 'zephyr', name: 'Zephyr', c: '#c8d8e0', r: 10, sp: 110, hp: 44, dmg: 12, xp: 8, attacks: [{ el: 'wind', form: 'ball', cd: 1.7, range: 340 }] },
  galecaller: { id: 'galecaller', name: 'Galecaller', c: '#9ab0c0', r: 14, sp: 55, hp: 95, dmg: 16, xp: 12, attacks: [{ el: 'wind', form: 'nova', cd: 2.8, range: 140 }] },
  skylancer: { id: 'skylancer', name: 'Sky lancer', c: '#b0c8d8', r: 12, sp: 75, hp: 70, dmg: 18, xp: 12, attacks: [{ el: 'wind', form: 'lance', cd: 2.2, range: 380 }] },
  stormsentry: { id: 'stormsentry', name: 'Storm sentry', c: '#7a8aa0', r: 19, sp: 45, hp: 200, dmg: 19, xp: 19, attacks: [{ el: 'wind', form: 'ball', cd: 1.8, range: 340 }, { el: 'wind', form: 'nova', cd: 3.2, range: 150 }] },
  sovereign: { id: 'sovereign', name: 'The Gale Sovereign', c: '#e8f0f4', r: 26, sp: 70, hp: 2300, dmg: 23, xp: 520, attacks: [
    { el: 'wind', form: 'chain', cd: 3.4, range: 500 }, { el: 'wind', form: 'ball', cd: 1.3, range: 360 }, { el: 'wind', form: 'nova', cd: 3, range: 150 },
    { el: 'wind', form: 'chain', cd: 3.4, range: 500 }, { el: 'wind', form: 'lance', cd: 2.2, range: 380 }] },
  tempest: { id: 'tempest', name: 'Tempest Lord', c: '#e6d25a', r: 28, sp: 60, hp: 1500, dmg: 22, xp: 320, attacks: [
    { el: 'lightning', form: 'chain', cd: 2, range: 320 }, { el: 'wind', form: 'wave', cd: 3, range: 340 }, { el: 'fire', form: 'ball', cd: 1.4, range: 380 },
    { el: 'lightning', form: 'nova', cd: 4.5, range: 160 }, { el: 'lightning', form: 'beam', cd: 5, range: 420 }, { el: 'steel', form: 'lance', cd: 3.5, range: 380 }] },
};

export interface SpawnDef { x: number; y: number; n: number; types: string[] }
export interface ExitDef { x: number; y: number; w: number; h: number; to: string; tx: number; ty: number; label: string;
  /** Opens only once every creature in the zone is defeated. */
  sealed?: boolean }
export interface NpcDef { id: string; name: string; x: number; y: number; c: string; role: string }
/** A building: x, y, width, height, roof colour, sign (optional). Buildings block movement. */
export type House = [number, number, number, number, string, string?];
export interface ZoneDef {
  id: string; name: string; w: number; h: number; ground: string; speck: string; lvl: [number, number]; safe?: boolean;
  spawns: SpawnDef[]; boss?: { x: number; y: number; type: string };
  exits: ExitDef[]; npcs: NpcDef[]; rocks: [number, number, number][];
  houses?: House[]; paths?: [number, number][][]; fences?: [number, number, number, number][]; fountain?: [number, number];
  /** Where you arrive when you wake up or start. */
  spawn?: [number, number];
  /** Dungeon hazard: the place itself attacks you. */
  hazard?: 'rockfall' | 'eruption' | 'tide' | 'gust';
  /** Raised ground that stays dry at high tide. */
  platforms?: [number, number, number, number][];
  /** Holes you can be blown into: x, y, radius. */
  pits?: [number, number, number][];
  /** Darker, lit only around you. */
  dark?: boolean;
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
  hub: (() => {
    const houses: House[] = [
      [560, 290, 170, 120, '#7a4a3a', 'Watch house'], [1000, 290, 150, 110, '#5b4a8a', "Maren's cottage"],
      [460, 700, 210, 130, '#8a5a2a', 'The Quiet Hearth'], [230, 330, 130, 100, '#6a4a3a'], [220, 560, 120, 100, '#704838'],
      [1190, 760, 140, 100, '#6a4a3a'], [1250, 270, 130, 100, '#7a4a3a'], [830, 830, 140, 100, '#704838'],
    ];
    const blocked = (x: number, y: number) => houses.some(([hx, hy, hw, hh]) => x > hx - 50 && x < hx + hw + 50 && y > hy - 50 && y < hy + hh + 60)
      || Math.hypot(x - 800, y - 560) < 260 || (y > 500 && y < 620 && x > 800) || (x > 200 && x < 470 && y > 830 && y < 1010) || (x > 720 && x < 880 && y < 560);
    return {
      id: 'hub', name: 'Hollowmere', w: 1600, h: 1100, ground: '#1d2a22', speck: '#2a3a2e', lvl: [0, 0] as [number, number], safe: true,
      spawns: [], spawn: [800, 650] as [number, number], fountain: [800, 560] as [number, number],
      exits: [{ x: 1560, y: 490, w: 40, h: 140, to: 'cinder', tx: 90, ty: 600, label: 'Cinder Road' },
        { x: 740, y: 0, w: 120, h: 40, to: 'deep1', tx: 700, ty: 860, label: 'Stoneheart Deep (level 2–6)' }],
      houses,
      paths: [[[800, 560], [800, 0]], [[800, 560], [1600, 560]], [[800, 560], [645, 430]], [[800, 560], [1075, 420]], [[800, 560], [565, 850]], [[800, 560], [900, 950]], [[645, 430], [295, 450]], [[800, 560], [280, 680]], [[1075, 420], [1315, 390]], [[900, 950], [1260, 880]]],
      fences: [[200, 850, 270, 160]],
      npcs: [
        { id: 'tobin', name: 'Warden Tobin', x: 645, y: 450, c: '#d8b36a', role: 'Quests' },
        { id: 'maren', name: 'Old Maren', x: 1075, y: 440, c: '#b9a8ff', role: 'Teacher' },
        { id: 'ysolde', name: 'Ysolde', x: 565, y: 870, c: '#e0a080', role: 'Innkeeper' },
        { id: 'pell', name: 'Pell', x: 495, y: 930, c: '#a8c070', role: 'Farmer' },
        { id: 'harl', name: 'Harl', x: 1480, y: 470, c: '#9aa8b8', role: 'Gate guard' },
        { id: 'bram', name: 'Bram', x: 880, y: 660, c: '#f0c060', role: 'Village child' },
      ],
      rocks: scatter(7, 70, 1600, 1100, 16, 30, (x, y) => !blocked(x, y)),
    };
  })(),
  cinder: {
    id: 'cinder', name: 'Cinder Road', w: 2600, h: 1200, ground: '#2a1d19', speck: '#3a2620', lvl: [1, 4],
    spawns: [
      { x: 520, y: 380, n: 3, types: ['imp'] }, { x: 700, y: 860, n: 3, types: ['imp', 'brute'] },
      { x: 1100, y: 520, n: 4, types: ['imp', 'devil'] }, { x: 1450, y: 900, n: 3, types: ['brute', 'devil'] },
      { x: 1700, y: 340, n: 4, types: ['imp', 'devil', 'brute'] }, { x: 2050, y: 760, n: 4, types: ['imp', 'brute'] },
    ],
    boss: { x: 2300, y: 520, type: 'warden' },
    exits: [
      { x: 0, y: 530, w: 40, h: 140, to: 'hub', tx: 1500, ty: 560, label: 'Hollowmere' },
      { x: 2560, y: 980, w: 40, h: 140, to: 'marsh', tx: 90, ty: 400, label: 'Saltmarsh' },
      { x: 1300, y: 0, w: 120, h: 40, to: 'forge1', tx: 700, ty: 860, label: 'The Ember Forge (level 4–7)' },
    ],
    npcs: [],
    rocks: scatter(11, 40, 2600, 1200, 16, 40, clearOf([[90, 600, 180], [2480, 1050, 180], [2300, 520, 220], [1360, 60, 150]])),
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
      { x: 1300, y: 1360, w: 120, h: 40, to: 'archive1', tx: 700, ty: 860, label: 'The Drowned Archive (level 7–10)' },
    ],
    npcs: [],
    rocks: scatter(23, 44, 2600, 1400, 14, 36, clearOf([[90, 400, 180], [2480, 1270, 180], [2350, 750, 240], [1360, 1340, 150]])),
  },
  crag: {
    id: 'crag', name: 'Stormcrag', w: 2800, h: 1400, ground: '#1e1d2c', speck: '#2a2840', lvl: [8, 12],
    spawns: [
      { x: 520, y: 900, n: 4, types: ['shaman', 'hawk'] }, { x: 900, y: 380, n: 4, types: ['hawk', 'sentinel'] },
      { x: 1300, y: 1000, n: 5, types: ['shaman', 'sentinel', 'hawk'] }, { x: 1700, y: 500, n: 5, types: ['shaman', 'hawk'] },
      { x: 2100, y: 1100, n: 5, types: ['sentinel', 'shaman'] },
    ],
    boss: { x: 2500, y: 600, type: 'tempest' },
    exits: [{ x: 0, y: 530, w: 40, h: 140, to: 'marsh', tx: 2480, ty: 1270, label: 'Saltmarsh' },
      { x: 1400, y: 0, w: 120, h: 40, to: 'spire1', tx: 700, ty: 860, label: 'The Sky Spire (level 11–14)' }],
    npcs: [],
    rocks: scatter(37, 46, 2800, 1400, 16, 44, clearOf([[90, 600, 180], [2500, 600, 260], [1460, 60, 150]])),
  },
};

// ---------- Dungeons ----------
// Each base element has a dungeon. Floor 1 creatures only throw balls; floors 2 and 3 add lance and nova
// (in a different order per dungeon); the boss combines them and shows one form you have not learned yet.
export interface DungeonDef {
  key: string; name: string; el: El; ground: string; speck: string; hazard: ZoneDef['hazard'];
  /** Where the dungeon is left to, and the label of that exit. */
  out: { zone: string; x: number; y: number; label: string };
  lvls: [number, number][]; floors: string[][][]; bossRoom: string; boss: string; guards: string;
  platforms?: [number, number, number, number][]; pits?: [number, number, number][];
}
function dungeonZones(d: DungeonDef): Record<string, ZoneDef> {
  const out: Record<string, ZoneDef> = {};
  const spots: [number, number][] = [[400, 720], [1000, 720], [700, 480], [380, 300], [1020, 300]];
  for (let n = 1; n <= 4; n++) {
    const id = n < 4 ? `${d.key}${n}` : `${d.key}boss`;
    const exits: ExitDef[] = [{ x: 640, y: 960, w: 120, h: 40, to: d.out.zone, tx: d.out.x, ty: d.out.y, label: d.out.label }];
    if (n < 4) exits.push({ x: 640, y: 0, w: 120, h: 40, to: n < 3 ? `${d.key}${n + 1}` : `${d.key}boss`, tx: 700, ty: 860, label: n < 3 ? 'Onward' : d.bossRoom, sealed: true });
    const keep = clearOf([[700, 940, 160], [700, 60, 160], ...spots.map(([x, y]) => [x, y, 90] as [number, number, number]), [700, 400, n === 4 ? 300 : 0],
      ...(d.platforms || []).map(([x, y, w, h]) => [x + w / 2, y + h / 2, Math.max(w, h) / 2 + 40] as [number, number, number]),
      ...(d.pits || []).map(([x, y, r]) => [x, y, r + 40] as [number, number, number])]);
    out[id] = {
      id, name: n < 4 ? `${d.name}, floor ${n}` : d.bossRoom, w: 1400, h: 1000, ground: d.ground, speck: d.speck, lvl: d.lvls[n - 1], hazard: d.hazard, dark: true,
      spawns: n < 4 ? spots.slice(0, n === 3 ? 5 : 4).map(([x, y], i) => ({ x, y, n: 3, types: d.floors[n - 1][i % d.floors[n - 1].length] }))
        : [{ x: 520, y: 520, n: 1, types: [d.guards] }, { x: 880, y: 520, n: 1, types: [d.guards] }],
      boss: n === 4 ? { x: 700, y: 380, type: d.boss } : undefined,
      exits, npcs: [], platforms: d.platforms, pits: n === 4 ? undefined : d.pits,
      rocks: scatter(100 + n + d.key.length * 7, n === 4 ? 8 : 22, 1400, 1000, 18, 44, keep),
    };
  }
  return out;
}
export const DUNGEONS: DungeonDef[] = [
  { key: 'deep', name: 'Stoneheart Deep', el: 'earth', ground: '#1a1612', speck: '#2b2219', hazard: 'rockfall', out: { zone: 'hub', x: 800, y: 90, label: 'Leave the mine' },
    lvls: [[2, 3], [3, 4], [4, 5], [5, 5]], bossRoom: 'The heart of the mine', boss: 'stoneheart', guards: 'pebble',
    floors: [[['pebble']], [['pebble'], ['spiker'], ['pebble', 'spiker']], [['pebble', 'spiker'], ['quaker', 'pebble'], ['spiker', 'quaker'], ['golem', 'pebble']]] },
  { key: 'forge', name: 'The Ember Forge', el: 'fire', ground: '#22140f', speck: '#3a1d14', hazard: 'eruption', out: { zone: 'cinder', x: 1360, y: 90, label: 'Leave the forge' },
    lvls: [[4, 5], [5, 6], [6, 7], [7, 7]], bossRoom: 'The Forgemother\'s anvil', boss: 'forgemother', guards: 'cinderling',
    floors: [[['cinderling']], [['cinderling'], ['flarecaller'], ['cinderling', 'flarecaller']], [['cinderling', 'emberlancer'], ['flarecaller', 'emberlancer'], ['forgegolem', 'cinderling']]] },
  { key: 'archive', name: 'The Drowned Archive', el: 'water', ground: '#0f1a22', speck: '#16283a', hazard: 'tide', out: { zone: 'marsh', x: 1360, y: 1300, label: 'Leave the archive' },
    lvls: [[7, 8], [8, 9], [9, 10], [10, 10]], bossRoom: 'The flooded reading room', boss: 'archivist', guards: 'droplet',
    platforms: [[220, 180, 200, 120], [980, 180, 200, 120], [600, 560, 200, 120], [200, 700, 160, 110], [1040, 700, 160, 110]],
    floors: [[['droplet']], [['droplet'], ['eelstrike'], ['droplet', 'eelstrike']], [['droplet', 'jelly'], ['eelstrike', 'jelly'], ['warden2', 'droplet']]] },
  { key: 'spire', name: 'The Sky Spire', el: 'wind', ground: '#1a1d2a', speck: '#262b40', hazard: 'gust', out: { zone: 'crag', x: 1460, y: 90, label: 'Climb down' },
    lvls: [[11, 12], [12, 13], [13, 14], [14, 14]], bossRoom: 'The open summit', boss: 'sovereign', guards: 'zephyr',
    pits: [[250, 520, 60], [1150, 520, 60], [700, 250, 50], [520, 820, 45], [880, 820, 45]],
    floors: [[['zephyr']], [['zephyr'], ['galecaller'], ['zephyr', 'galecaller']], [['zephyr', 'skylancer'], ['galecaller', 'skylancer'], ['stormsentry', 'zephyr']]] },
];
for (const d of DUNGEONS) Object.assign(ZONES, dungeonZones(d));

/** Permanent rewards for clearing a dungeon the first time. */
export const SEALS: Record<string, { name: string; desc: string; boss: string; el: string }> = {
  stone: { name: 'Seal of Stone', desc: 'Staggered enemies take 15% more damage from everything, and you take 10% less damage.', boss: 'stoneheart', el: 'earth' },
  embers: { name: 'Seal of Embers', desc: 'Your burning is 20% stronger, and a burning enemy that dies sets the nearest enemy burning.', boss: 'forgemother', el: 'fire' },
  tides: { name: 'Seal of Tides', desc: 'Soaked enemies take 10% more damage from everything, and soaking lasts 50% longer.', boss: 'archivist', el: 'water' },
  gales: { name: 'Seal of Gales', desc: 'You move 10% faster, and swept enemies take 15% more damage.', boss: 'sovereign', el: 'wind' },
};

/** Things the villagers say; one is picked each time you talk. */
export const VILLAGER_LINES: Record<string, string[]> = {
  ysolde: ['Welcome to the Quiet Hearth. We have no rooms free, but the fire is warm.', 'Travellers say the marsh has been colder every night. Strange, this time of year.', 'Maren was a battle mage once, you know. She will not talk about it.'],
  pell: ['The imps keep burning my fences. Every season the same.', 'You want to learn earth magic? Dig a field for a summer. That teaches patience, at least.', 'Rain has been strange lately. It falls sideways when the wind comes off the crag.'],
  harl: ['There is an old mine north of the plaza. Miners came back saying the walls breathe. Nobody goes down any more.', 'Cinder Road is east. Keep your eyes on the imps; they throw fire from further than you think.', 'Something big lives at the end of the road. Tobin calls it the Warden.', 'I do not do magic. I do standing here. It is harder than it looks.'],
  bram: ['Can you do the fire trick again? The big one?', 'Maren says if I practise I can make a ball of water. I made a puddle.', 'I saw a bird made of lightning over the crag! Nobody believes me.'],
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
  { id: 'stout', name: 'Stout', desc: '+15% maximum health.', branch: 0, tier: 2, fx: { hpPct: .15 } },
  { id: 'secondwind', name: 'Second wind', desc: 'Falling below 30% health heals you for 25%. Once a minute.', branch: 0, tier: 3, fx: { secondWind: 1 } },
  { id: 'bulwark', name: 'Bulwark', desc: '+60% maximum health, but you move 10% slower.', branch: 0, tier: 4, keystone: true, fx: { hpPct: .6, move: -.1 } },

  { id: 'focus', name: 'Focus', desc: '+30 maximum mana.', branch: 1, tier: 0, fx: { mana: 30 } },
  { id: 'flow', name: 'Flow', desc: 'Mana regenerates 40% faster.', branch: 1, tier: 1, fx: { manaRegen: .4 } },
  { id: 'efficient', name: 'Efficiency', desc: 'Spells cost 15% less mana.', branch: 1, tier: 2, fx: { manaCost: .15 } },
  { id: 'overflow', name: 'Overflow', desc: 'Spells cast while your mana is nearly full deal 25% more damage.', branch: 1, tier: 3, fx: { overflow: .25 } },
  { id: 'glass', name: 'Glass cannon', desc: '+40% damage, but 35% less maximum health.', branch: 1, tier: 4, keystone: true, fx: { dmg: .4, hpPct: -.35 } },

  { id: 'fleet', name: 'Fleet', desc: '+12% movement speed.', branch: 2, tier: 0, fx: { move: .12 } },
  { id: 'blink', name: 'Blink', desc: 'Press Space to dash a short distance, untouchable while you move.', branch: 2, tier: 1, fx: { dash: 1 } },
  { id: 'quick', name: 'Quick hands', desc: '+8% cooldown recovery on every spell.', branch: 2, tier: 2, fx: { cdr: .08 } },
  { id: 'slip', name: 'Slipstream', desc: 'Blink recovers 40% faster.', branch: 2, tier: 3, fx: { dashCd: .4 } },
  { id: 'tempo', name: 'Tempo', desc: 'Every fourth spell costs no mana and starts no cooldown.', branch: 2, tier: 4, keystone: true, fx: { tempo: 1 } },

  { id: 'evade', name: 'Evasion', desc: '12% chance to avoid a hit entirely.', branch: 3, tier: 0, fx: { dodge: .12 } },
  { id: 'resolve', name: 'Resolve', desc: '+20 maximum health and +20 maximum mana.', branch: 3, tier: 1, fx: { hp: 20, mana: 20 } },
  { id: 'skin', name: 'Thick skin', desc: 'Take 10% less damage.', branch: 3, tier: 2, fx: { armor: .1 } },
  { id: 'reflex', name: 'Reflex', desc: 'Dodging an enemy spell gives back 8 mana.', branch: 3, tier: 3, fx: { reflex: 8 } },
  { id: 'shield', name: 'Mana shield', desc: '35% of damage you take is paid from mana instead.', branch: 3, tier: 4, keystone: true, fx: { manaShield: .35 } },

  { id: 'study', name: 'Quick study', desc: '+20% mastery from everything.', branch: 4, tier: 0, fx: { learn: .2 } },
  { id: 'watch', name: 'Watchful', desc: 'Dodging an enemy spell teaches 50% more.', branch: 4, tier: 1, fx: { dodgeLearn: .5 } },
  { id: 'keen', name: 'Keen mind', desc: '+15% experience from everything.', branch: 4, tier: 2, fx: { xp: .15 } },
  { id: 'scholar', name: 'Scholar', desc: 'See one more level ahead in every spell tree.', branch: 4, tier: 3, fx: { sight: 1 } },
  { id: 'foresight', name: 'Foresight', desc: 'See two more levels ahead in every spell tree.', branch: 4, tier: 4, keystone: true, fx: { sight: 2 } },
];

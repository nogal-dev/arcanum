import { MAP as HOLLOWMERE } from './maps/hollowmere';
import { MAP as CINDER } from './maps/cinder';
import { MAP as MARSH } from './maps/marsh';
import { MAP as CRAG } from './maps/crag';
import { MAP as QUARRY } from './maps/quarry';
import { MAP as RIME } from './maps/rime';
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
  witch: { id: 'witch', name: 'Rime Witch', c: '#7fc8e8', r: 24, sp: 55, hp: 560, dmg: 16, xp: 80, attacks: [
    { el: 'frost', form: 'lance', cd: 2.2, range: 380 }, { el: 'water', form: 'wave', cd: 3.2, range: 320 }, { el: 'frost', form: 'trap', cd: 3, range: 400 }, { el: 'frost', form: 'aura', cd: 6, range: 170 }, { el: 'wind', form: 'nova', cd: 4.5, range: 150 }] },

  shaman: { id: 'shaman', name: 'Storm shaman', c: '#c9b13a', r: 12, sp: 62, hp: 50, dmg: 14, xp: 9, attacks: [{ el: 'lightning', form: 'chain', cd: 2.4, range: 280 }] },
  hawk: { id: 'hawk', name: 'Gale hawk', c: '#cfd8dc', r: 10, sp: 120, hp: 40, dmg: 11, xp: 8, attacks: [{ el: 'wind', form: 'lance', cd: 2, range: 300 }] },
  sentinel: { id: 'sentinel', name: 'Iron sentinel', c: '#7d8a99', r: 17, sp: 45, hp: 110, dmg: 18, xp: 11, attacks: [{ el: 'steel', form: 'wave', cd: 3, range: 300 }] },
  // Rimewater (frost, the first area of the second ring).
  rimeling: { id: 'rimeling', name: 'Rimeling', c: '#9fdcf5', r: 10, sp: 80, hp: 40, dmg: 11, xp: 7, attacks: [{ el: 'frost', form: 'ball', cd: 1.9, range: 330 }] },
  glacier: { id: 'glacier', name: 'Glacial hulk', c: '#6aa8c8', r: 17, sp: 40, hp: 95, dmg: 15, xp: 11, attacks: [{ el: 'frost', form: 'nova', cd: 3, range: 130 }] },
  rimeheart: { id: 'rimeheart', name: 'The Rimeheart', c: '#bfeaff', r: 27, sp: 52, hp: 650, dmg: 16, xp: 110, attacks: [
    { el: 'frost', form: 'lance', cd: 2.2, range: 380 }, { el: 'frost', form: 'trap', cd: 3.4, range: 400 }, { el: 'water', form: 'wave', cd: 3.4, range: 340 }, { el: 'frost', form: 'nova', cd: 3.8, range: 140 }] },
  // Greystone Quarry's guardian, in front of Stoneheart Deep.
  colossus: { id: 'colossus', name: 'Quarry Colossus', c: '#9a8468', r: 27, sp: 46, hp: 600, dmg: 16, xp: 80, attacks: [
    { el: 'earth', form: 'ball', cd: 1.8, range: 340 }, { el: 'earth', form: 'nova', cd: 3.6, range: 140 }, { el: 'earth', form: 'lance', cd: 2.8, range: 360 }, { el: 'earth', form: 'trap', cd: 3.8, range: 380 }] },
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
  archivist: { id: 'archivist', name: 'The Abyssal Archivist', c: '#3a7ab8', r: 28, sp: 50, hp: 1500, dmg: 19, xp: 320, attacks: [
    { el: 'water', form: 'ball', cd: 1.4, range: 360 }, { el: 'water', form: 'wave', cd: 3.2, range: 420 }, { el: 'water', form: 'lance', cd: 2.4, range: 380 },
    { el: 'water', form: 'nova', cd: 3.2, range: 150 }, { el: 'water', form: 'wave', cd: 3.2, range: 420 }] },
  // The Sky Spire: wind. Floor 2 adds nova, floor 3 adds lance.
  zephyr: { id: 'zephyr', name: 'Zephyr', c: '#c8d8e0', r: 10, sp: 110, hp: 44, dmg: 12, xp: 8, attacks: [{ el: 'wind', form: 'ball', cd: 1.7, range: 340 }] },
  galecaller: { id: 'galecaller', name: 'Galecaller', c: '#9ab0c0', r: 14, sp: 55, hp: 95, dmg: 16, xp: 12, attacks: [{ el: 'wind', form: 'nova', cd: 2.8, range: 140 }] },
  skylancer: { id: 'skylancer', name: 'Sky lancer', c: '#b0c8d8', r: 12, sp: 75, hp: 70, dmg: 18, xp: 12, attacks: [{ el: 'wind', form: 'lance', cd: 2.2, range: 380 }] },
  stormsentry: { id: 'stormsentry', name: 'Storm sentry', c: '#7a8aa0', r: 19, sp: 45, hp: 200, dmg: 19, xp: 19, attacks: [{ el: 'wind', form: 'ball', cd: 1.8, range: 340 }, { el: 'wind', form: 'nova', cd: 3.2, range: 150 }] },
  sovereign: { id: 'sovereign', name: 'The Gale Sovereign', c: '#e8f0f4', r: 26, sp: 70, hp: 1500, dmg: 19, xp: 320, attacks: [
    { el: 'wind', form: 'chain', cd: 3.4, range: 500 }, { el: 'wind', form: 'ball', cd: 1.3, range: 360 }, { el: 'wind', form: 'nova', cd: 3, range: 150 },
    { el: 'wind', form: 'chain', cd: 3.4, range: 500 }, { el: 'wind', form: 'lance', cd: 2.2, range: 380 }] },
  tempest: { id: 'tempest', name: 'Tempest Lord', c: '#e6d25a', r: 28, sp: 60, hp: 600, dmg: 16, xp: 80, attacks: [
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
  /** Solids of a Cartographer map with their kind (0 tall, 1 low, 2 lava; see src/solids.ts). Used instead of houses and rocks. */
  solids?: { rects: [number, number, number, number, number?][]; circles: [number, number, number, number?][] };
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
  /** A picture drawn as the whole ground (from the Dungeon Cartographer); its houses and rocks are then invisible solids. */
  art?: string;
  /** Bumped when the zone's map is replaced, so saved positions from the old map are not used. */
  ver?: number;
  /** Names drawn over buildings on art maps: x, y, text. */
  signs?: [number, number, string][];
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

type ArtMap = typeof HOLLOWMERE;
/** Is (x, y) inside anything solid on the map, with a margin? */
const solidAt = (m: ArtMap, x: number, y: number, pad: number) => m.rects.some(([rx, ry, rw, rh]) => x > rx - pad && x < rx + rw + pad && y > ry - pad && y < ry + rh + pad)
  || m.circles.some(([cx, cy, cr]) => Math.hypot(x - cx, y - cy) < cr + pad);  // lava counts too: nobody should start in it
/** The nearest free spot to (x, y), searching outwards in rings. */
function freeSpot(m: ArtMap, x: number, y: number, pad = 60): [number, number] {
  for (let r = 0; r < 600; r += 24) for (let a = 0; a < 16; a++) {
    const px = x + Math.cos(a / 16 * Math.PI * 2) * r, py = y + Math.sin(a / 16 * Math.PI * 2) * r;
    if (px > pad && py > pad && px < m.w - pad && py < m.h - pad && !solidAt(m, px, py, pad)) return [Math.round(px), Math.round(py)];
    if (r === 0) break;
  }
  return [x, y];
}
/** A named exit of a composed map: a strip along its edge, and the free spot just inside it where you arrive. */
function edge(m: ArtMap, id: string): { rect: { x: number; y: number; w: number; h: number }; at: [number, number] } {
  const [x, y, w, h] = m.layout!.exits[id], cx = x + w / 2, cy = y + h / 2;
  if (x <= 0) return { rect: { x: 0, y: cy - 72, w: 40, h: 144 }, at: freeSpot(m, 90, cy, 20) };
  if (x + w >= m.w) return { rect: { x: m.w - 40, y: cy - 72, w: 40, h: 144 }, at: freeSpot(m, m.w - 90, cy, 20) };
  if (y <= 0) return { rect: { x: cx - 72, y: 0, w: 144, h: 40 }, at: freeSpot(m, cx, 90, 20) };
  return { rect: { x: cx - 72, y: m.h - 40, w: 144, h: 40 }, at: freeSpot(m, cx, m.h - 90, 20) };
}
const arrive = (m: ArtMap, id: string) => edge(m, id).at;
interface Way { id: string; to: string; at: [number, number]; label: string }
/**
 * A zone composed with tools/carto/compose.py: creature groups stand in the map's open clearings (bigger groups and
 * harder mixes further from the village), the boss in its arena in front of the dungeon, and you arrive at the 'hub' exit.
 */
function composedZone(id: string, name: string, m: ArtMap, ground: string, lvl: [number, number], packs: string[][], boss: string, ways: Way[], entry = 'hub'): ZoneDef {
  const L = m.layout!, from = L.exits[entry];
  const cl = [...L.clearings].sort((a, b) => Math.hypot(a[0] - from[0], a[1] - from[1]) - Math.hypot(b[0] - from[0], b[1] - from[1]));
  return {
    id, name, w: m.w, h: m.h, ground, speck: ground, lvl, art: m.img, ver: 5,
    spawns: cl.map(([x, y], i) => {
      const t = i / Math.max(1, cl.length - 1), [sx, sy] = freeSpot(m, x, y, 70);
      return { x: sx, y: sy, n: 3 + Math.round(t * 2), types: packs[Math.min(packs.length - 1, Math.floor(t * packs.length))] };
    }),
    boss: { type: boss, ...((([x, y]) => ({ x, y }))(freeSpot(m, L.boss![0], L.boss![1], 90))) },
    exits: ways.map(w => ({ ...edge(m, w.id).rect, to: w.to, tx: w.at[0], ty: w.at[1], label: w.label })),
    npcs: [], spawn: arrive(m, entry),
    houses: [], rocks: [], solids: { rects: m.rects, circles: m.circles },
  };
}

export const ZONES: Record<string, ZoneDef> = {
  // Hollowmere is drawn from a Dungeon Cartographer map (maps/hollowmere.carto.json): one map square is 48 units.
  // Its buildings, trees, well and carts are the solids; we add our own names, people and exits.
  hub: {
    id: 'hub', name: 'Hollowmere', w: HOLLOWMERE.w, h: HOLLOWMERE.h, ground: '#2f5a26', speck: '#3a6a30', lvl: [0, 0] as [number, number], safe: true,
    art: HOLLOWMERE.img, ver: 2,
    spawns: [], spawn: [1500, 1268] as [number, number],
    // Four roads, one per base element; every area starts at the same level, so any can come first.
    exits: [
      { x: 2888, y: 1106, w: 40, h: 140, to: 'cinder', tx: arrive(CINDER, 'hub')[0], ty: arrive(CINDER, 'hub')[1], label: 'Cinder Road (fire)' },
      { x: 1080, y: 2264, w: 144, h: 40, to: 'marsh', tx: arrive(MARSH, 'hub')[0], ty: arrive(MARSH, 'hub')[1], label: 'Saltmarsh (water)' },
      { x: 0, y: 1056, w: 40, h: 144, to: 'crag', tx: arrive(CRAG, 'hub')[0], ty: arrive(CRAG, 'hub')[1], label: 'Stormcrag (wind)' },
      { x: 1380, y: 0, w: 120, h: 40, to: 'quarry', tx: arrive(QUARRY, 'hub')[0], ty: arrive(QUARRY, 'hub')[1], label: 'Greystone Quarry (earth)' }],
    houses: [], rocks: [], solids: { rects: HOLLOWMERE.rects, circles: HOLLOWMERE.circles },
    signs: [[1536, 1380, 'The Quiet Hearth'], [1968, 470, 'Hall of the Seven'], [1056, 518, 'Smithy'], [888, 1382, 'General store'], [312, 1478, 'Farm']],
    npcs: [
      { id: 'tobin', name: 'Warden Tobin', x: 1310, y: 1090, c: '#d8b36a', role: 'Quests' },
      { id: 'maren', name: 'Old Maren', x: 1968, y: 1100, c: '#b9a8ff', role: 'Teacher' },
      { id: 'ysolde', name: 'Ysolde', x: 1650, y: 1350, c: '#e0a080', role: 'Innkeeper' },
      { id: 'pell', name: 'Pell', x: 360, y: 1830, c: '#a8c070', role: 'Farmer' },
      { id: 'harl', name: 'Harl', x: 2800, y: 1080, c: '#9aa8b8', role: 'Gate guard' },
      { id: 'bram', name: 'Bram', x: 1560, y: 1250, c: '#f0c060', role: 'Village child' },
    ],
  },
  // Four areas, one per base element, composed by tools/carto/compose.py (maps/<name>.carto.json, drawn by the Dungeon
  // Cartographer): 100 by 60 squares each. All start at creature level 1 near the village and reach 5 in front of their
  // dungeon, where the element's dangers are (lava, deep water, cliffs and a chasm, quarry pits). Every seal you earn
  // raises all of them (and the dungeons) by WORLD_STEP levels: see zoneLevels in state.ts.
  cinder: composedZone('cinder', 'Cinder Road', CINDER, '#3a3434', [1, 5],
    [['imp'], ['imp', 'devil'], ['imp', 'brute'], ['imp', 'devil', 'brute']], 'warden', [
      { id: 'hub', to: 'hub', at: [2830, 1176], label: 'Hollowmere' },
      { id: 'forge', to: 'forge1', at: [700, 860], label: 'The Ember Forge' },
    ]),
  marsh: composedZone('marsh', 'Saltmarsh', MARSH, '#2a3426', [1, 5],
    [['tide'], ['tide', 'wisp'], ['wisp', 'lurker'], ['tide', 'lurker', 'archer']], 'witch', [
      { id: 'hub', to: 'hub', at: [1152, 2214], label: 'Hollowmere' },
      { id: 'archive', to: 'archive1', at: [700, 860], label: 'The Drowned Archive' },
      { id: 'rime', to: 'rime', at: arrive(RIME, 'marsh'), label: 'Rimewater (frost)' },
    ]),
  crag: composedZone('crag', 'Stormcrag', CRAG, '#3a3026', [1, 5],
    [['hawk'], ['hawk', 'devil'], ['hawk', 'shaman'], ['shaman', 'sentinel', 'hawk']], 'tempest', [
      { id: 'hub', to: 'hub', at: [90, 1128], label: 'Hollowmere' },
      { id: 'spire', to: 'spire1', at: [700, 860], label: 'The Sky Spire' },
      { id: 'rime', to: 'rime', at: arrive(RIME, 'crag'), label: 'Rimewater (frost)' },
    ]),
  quarry: composedZone('quarry', 'Greystone Quarry', QUARRY, '#5a5530', [1, 5],
    [['pebble'], ['pebble', 'brute'], ['spiker', 'pebble'], ['brute', 'spiker', 'quaker']], 'colossus', [
      { id: 'hub', to: 'hub', at: [1440, 90], label: 'Hollowmere' },
      { id: 'deep', to: 'deep1', at: [700, 860], label: 'Stoneheart Deep' },
    ]),
  // The second ring: areas for the derived elements, between the two roads of their parents (see the design doc).
  // Rimewater (frost = water + wind) lies between Stormcrag and the Saltmarsh: a frozen lake you slide on, the
  // Rimeheart waiting out on the ice. Creature level 6 to 10, plus the world level.
  rime: composedZone('rime', 'Rimewater', RIME, '#dfe8ee', [6, 10],
    [['rimeling'], ['rimeling', 'wisp'], ['rimeling', 'archer'], ['glacier', 'rimeling', 'archer']], 'rimeheart', [
      { id: 'crag', to: 'crag', at: arrive(CRAG, 'rime'), label: 'Stormcrag' },
      { id: 'marsh', to: 'marsh', at: arrive(MARSH, 'rime'), label: 'Saltmarsh' },
    ], 'crag'),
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
  { key: 'deep', name: 'Stoneheart Deep', el: 'earth', ground: '#1a1612', speck: '#2b2219', hazard: 'rockfall', out: { zone: 'quarry', x: arrive(QUARRY, 'deep')[0], y: arrive(QUARRY, 'deep')[1], label: 'Leave the mine' },
    lvls: [[4, 5], [5, 6], [6, 7], [7, 7]], bossRoom: 'The heart of the mine', boss: 'stoneheart', guards: 'pebble',
    floors: [[['pebble']], [['pebble'], ['spiker'], ['pebble', 'spiker']], [['pebble', 'spiker'], ['quaker', 'pebble'], ['spiker', 'quaker'], ['golem', 'pebble']]] },
  { key: 'forge', name: 'The Ember Forge', el: 'fire', ground: '#22140f', speck: '#3a1d14', hazard: 'eruption', out: { zone: 'cinder', x: arrive(CINDER, 'forge')[0], y: arrive(CINDER, 'forge')[1], label: 'Leave the forge' },
    lvls: [[4, 5], [5, 6], [6, 7], [7, 7]], bossRoom: 'The Forgemother\'s anvil', boss: 'forgemother', guards: 'cinderling',
    floors: [[['cinderling']], [['cinderling'], ['flarecaller'], ['cinderling', 'flarecaller']], [['cinderling', 'emberlancer'], ['flarecaller', 'emberlancer'], ['forgegolem', 'cinderling']]] },
  { key: 'archive', name: 'The Drowned Archive', el: 'water', ground: '#0f1a22', speck: '#16283a', hazard: 'tide', out: { zone: 'marsh', x: arrive(MARSH, 'archive')[0], y: arrive(MARSH, 'archive')[1], label: 'Leave the archive' },
    lvls: [[4, 5], [5, 6], [6, 7], [7, 7]], bossRoom: 'The flooded reading room', boss: 'archivist', guards: 'droplet',
    platforms: [[220, 180, 200, 120], [980, 180, 200, 120], [600, 560, 200, 120], [200, 700, 160, 110], [1040, 700, 160, 110]],
    floors: [[['droplet']], [['droplet'], ['eelstrike'], ['droplet', 'eelstrike']], [['droplet', 'jelly'], ['eelstrike', 'jelly'], ['warden2', 'droplet']]] },
  { key: 'spire', name: 'The Sky Spire', el: 'wind', ground: '#1a1d2a', speck: '#262b40', hazard: 'gust', out: { zone: 'crag', x: arrive(CRAG, 'spire')[0], y: arrive(CRAG, 'spire')[1], label: 'Climb down' },
    lvls: [[4, 5], [5, 6], [6, 7], [7, 7]], bossRoom: 'The open summit', boss: 'sovereign', guards: 'zephyr',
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
  ysolde: ['Welcome to the Quiet Hearth. We have no rooms free, but the fire is warm.', 'Travellers say the marsh south of here has been colder every night. Strange, this time of year.', 'Maren was a battle mage once, you know. She will not talk about it.'],
  pell: ['The imps keep burning my fences. Every season the same.', 'You want to learn earth magic? Dig a field for a summer. That teaches patience, at least.', 'Rain has been strange lately. It falls sideways when the wind comes off the crag.'],
  harl: ['Four roads leave Hollowmere: east to the Cinder Road, south to the Saltmarsh, west up to Stormcrag, north to the old quarry. Pick one; they are all rough at first.', 'Every road ends at a dungeon, and something big guards each door.', 'The old mine past the quarry: miners came back saying the walls breathe. Nobody goes down any more.', 'Word is, each time one of those dungeons falls, everything out there gets angrier. Keep that in mind.'],
  bram: ['Can you do the fire trick again? The big one?', 'Maren says if I practise I can make a ball of water. I made a puddle.', 'I saw a bird made of lightning over the crag! Nobody believes me.'],
};

const ROADS = ['cinder', 'marsh', 'crag', 'quarry'];
export const QUESTS: QuestDef[] = [
  { id: 'q1', name: 'Trouble on the roads', giver: 'tobin', desc: 'Defeat 12 creatures on any of the four roads out of Hollowmere.', goal: { kind: 'kills', zone: ROADS, n: 12 }, xp: 60 },
  { id: 'q2', name: 'A road guardian', giver: 'tobin', desc: 'Each road ends at a dungeon with a guardian in front of it. Defeat any one of them.', goal: { kind: 'boss', enemy: ['warden', 'witch', 'tempest', 'colossus'] }, xp: 160, requires: 'q1',
    reward: 'Old Maren will teach you a second element.' },
  { id: 'q3', name: 'Beneath the road', giver: 'tobin', desc: 'Go down into any of the four dungeons and defeat the master at the bottom.', goal: { kind: 'boss', enemy: ['forgemother', 'archivist', 'sovereign', 'stoneheart'] }, xp: 360, requires: 'q2' },
  { id: 'q4', name: 'All four roads', giver: 'tobin', desc: 'Defeat the guardians of all four roads.', goal: { kind: 'boss', enemy: ['warden', 'witch', 'tempest', 'colossus'], n: 4 }, xp: 700, requires: 'q3' },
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
  { id: 'blink', name: 'Blink', desc: 'Your dash goes 40% further and keeps you untouchable a little longer.', branch: 2, tier: 1, fx: { dash: 1 } },
  { id: 'stride', name: 'Long stride', desc: 'You run 25% faster.', branch: 2, tier: 2, fx: { run: .25 } },
  { id: 'slip', name: 'Slipstream', desc: 'Your dash cooldown is 40% shorter.', branch: 2, tier: 3, fx: { dashCd: .4 } },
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

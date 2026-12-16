import type { El, Ent, Enemy, Fx, Mods, Player, Proj, TrapE, Summon, Zone, Tele, Txt, WaveE, Form } from './types';

/** The view is always 600 units tall; its width follows the window's shape, so wider screens see more of the world. */
export const VH = 600;
export let VW = 960;
/** The world is drawn at this scale, so you see more of it; the interface keeps its size. */
export const ZOOM = .8;
/** How much of the world fits on screen, in world units. */
export const worldView = (): [number, number] => [VW / ZOOM, VH / ZOOM];
export function setViewWidth(w: number): void { VW = Math.max(600, Math.min(1800, Math.round(w))); }
export type Mode = 'start' | 'play' | 'menu' | 'dead';

export function blankEnt(): Omit<Ent, 'team' | 'x' | 'y' | 'r' | 'hp' | 'max' | 'sp'> {
  return {
    st: { fire: 0, earth: 0, wind: 0, water: 0, steel: 0, plant: 0, frost: 0, lightning: 0, steam: 0, sand: 0 },
    held: 0, iceT: 0, burnDps: 0, burnStacks: 0, rootDps: 0, steamDps: 0, sandDps: 0, bleedDps: 0, erode: 0, stun: 0, kx: 0, ky: 0, stagHits: [], chillN: 0, soak: 0, lavaT: 0, stunCd: 0, mag: { fire: 1, earth: 1, wind: 1, water: 1, steel: 1, plant: 1, frost: 1, lightning: 1, steam: 1, sand: 1 }, frozen: 0, web: 0, webId: 0,
  };
}

/** Everything that lives only while the game runs: the current zone's entities and effects. */
export const W = {
  mode: 'start' as Mode,
  time: 0,
  P: { team: 'player', x: 600, y: 420, r: 12, hp: 100, max: 100, sp: 190, mana: 60, maxMana: 60, speedBuff: 0, dashCd: 0, iframes: 0, tempo: 0, ...blankEnt() } as Player,
  /** The trouble happening here, if any (troubles.ts). */
  trouble: null as import('./troubles').Trouble | null,
  /** Someone's words in a speech bubble over them, and the card that sums up a trouble's ending. */
  bubble: null as { who: string; text: string; t: number } | null,
  /** A deed just written: the book opens on it when the timer runs out (main.ts). */
  openDeed: null as { id: string; t: number } | null,
  /** The aftermath picture still to take for a deed (render.ts). */
  snapAfter: null as { id: string; trouble: string; t: number; tries: number } | null,
  card: null as { title: string; sub: string; rows: import('./troubles').CardRow[]; c: string; good: boolean; big: boolean; t: number; life: number } | null,
  E: [] as Enemy[], PR: [] as Proj[], TR: [] as TrapE[], WV: [] as WaveE[], TE: [] as Tele[],
  ZN: [] as Zone[], SU: [] as Summon[], FX: [] as Fx[], TX: [] as Txt[],
  delayed: [] as { t: number; fn: () => void }[],
  cds: [0, 0, 0, 0],
  cam: { x: 0, y: 0 },
  keys: {} as Record<string, boolean>,
  mouse: { x: VW / 2, y: VH / 2, l: false, r: false },
  counters: { pulses: 0, traps: 0, steamHits: 0, sandCasts: 0, frostHits: 0, lightningCasts: 0, windCasts: 0, waterHits: 0, lightningHits: 0, tempoCasts: 0, convergeCasts: 0, earthHits: 0, backdraft: 0, geyser: 0, novas: 0 },
  pulseT: 0, orbitA: 0, orbitHit: new Map<Ent, number>(),
  deadT: 0, talkTo: '' as string,
  /** Seconds left in which hits carry an extra element (Convergence). */
  converge: 0,
  secondWind: 0,
  /** Seconds until the dungeon's next hazard. */
  hazT: 2,
  /** Held spells, one per slot: tick timer, seconds held, whether it is running. */
  chan: [0, 1, 2, 3].map(() => ({ t: 0, held: 0, on: false, ang: 0, reach: 0 })),
  /** Orbiting balls to draw, and the aura radius while an aura is held (0 when not). */
  orbs: [] as { x: number; y: number; r: number; el: El }[], aura: { r: 0, el: 'fire' as El },
  beamHits: new Map<Ent, number>(),
  /** Enemy orbs circling their caster (the Forgemother's Orbit). */
  EO: [] as { owner: Enemy; ang: number; R: number; t: number; el: El; dmg: number; x: number; y: number; hitAt: number; near: number }[],
  /** Dungeon hazards: tide state and the current gust. */
  tide: { phase: 0, high: false }, gust: { t: 0, warn: 0, dx: 0, dy: 0 },
  bossDown: {} as Record<string, boolean>,
  /** Your walking velocity, which lags behind your input on ice. */
  slide: { x: 0, y: 0 },
  /** The element of the last spell you cast: the mage's staff gem glows with it. */
  gemEl: null as El | null,
  /** Presentation only: zone name banner, fade between zones, screen shake, clickable HUD areas. */
  banner: { name: '', sub: '', t: 0 },
  fade: 0,
  /** The raised shield (Shield form): seconds left, how long it lasts, facing, half-width of its arc, radius. */
  shield: { t: 0, total: 0, age: 0, ang: 0, half: 0, R: 44, el: 'fire' as El, mods: null as Mods | null, dmg: 0, touched: new Set<Ent>() },
  /** Retort: the next spell after a block deals more. Sanctuary: seconds of reduced damage after a perfect block. */
  retort: false, sanct: 0,
  /** Holding Shift while moving: faster, but no casting. */
  running: false,
  shake: 0,
  /** The grimoire is open: the world is drawn without text or interface. */
  quiet: false,
  hudBtns: [] as { x: number; y: number; w: number; h: number; act: 'book' | 'char' | 'pause' | 'journal' | 'card' }[],
};

export function after(t: number, fn: () => void): void { W.delayed.push({ t, fn }); }
export function ring(x: number, y: number, r: number, c: string, life = .35): void { W.FX.push({ type: 'ring', x, y, x2: 0, y2: 0, r, c, w: 4, life, t: life }); }
export function line(x: number, y: number, x2: number, y2: number, c: string, w = 3, life = .25): void { W.FX.push({ type: 'line', x, y, x2, y2, r: 0, c, w, life, t: life }); }
export function txt(x: number, y: number, s: string, c: string, big = false): void { W.TX.push({ x, y, s, c, t: big ? 1.3 : .8, big }); }

export const enemiesNear = (x: number, y: number, r: number): Enemy[] => W.E.filter(e => e.hp > 0 && Math.hypot(e.x - x, e.y - y) < r + e.r);
export function nearestEnemy(x: number, y: number, r: number, skip: Ent[] = []): Enemy | null {
  let best: Enemy | null = null, bd = r;
  for (const e of W.E) {
    if (e.hp <= 0 || skip.includes(e)) continue;
    const d = Math.hypot(e.x - x, e.y - y);
    if (d < bd) { bd = d; best = e; }
  }
  return best;
}
/** Is the point inside a line segment of half-width hw? Returns distance along it, or -1. */
export function onSegment(px: number, py: number, x: number, y: number, x2: number, y2: number, hw: number): number {
  const dx = x2 - x, dy = y2 - y, L = Math.hypot(dx, dy) || 1, ux = dx / L, uy = dy / L;
  const t = (px - x) * ux + (py - y) * uy, d = Math.abs(-(px - x) * uy + (py - y) * ux);
  return t >= 0 && t <= L && d <= hw ? t : -1;
}
/** Is the point (with radius r) inside the raised shield's arc in front of you? */
export function shieldCovers(x: number, y: number, r = 0): boolean {
  const s = W.shield, P = W.P;
  if (s.t <= 0) return false;
  const dx = x - P.x, dy = y - P.y, d = Math.hypot(dx, dy);
  if (d > s.R + r + 10) return false;
  let da = Math.atan2(dy, dx) - s.ang; da = Math.atan2(Math.sin(da), Math.cos(da));
  return Math.abs(da) <= s.half;
}
/** Is a source at (x, y) in front of the raised shield (for attacks that come from a distance)? */
export function shieldFaces(x: number, y: number): boolean {
  const s = W.shield, P = W.P;
  if (s.t <= 0) return false;
  let da = Math.atan2(y - P.y, x - P.x) - s.ang; da = Math.atan2(Math.sin(da), Math.cos(da));
  return Math.abs(da) <= s.half;
}
export type SpellKey = { el: El; form: Form };

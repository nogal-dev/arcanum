// What blocks what in a zone. Three kinds of solid (the same as tools/carto/shapes.py):
//   0 tall: trees, boulders, walls, buildings. They block walking and magic, so they give cover.
//   1 low: small rocks, stumps, logs, water, chasms. They block walking; magic flies over them.
//   2 lava: you can walk into it, but it burns.
//   3 ice: you can walk on it, but you slide.
// Shapes are kept in a coarse grid per zone, so each check only looks at the few shapes nearby.
import { ZONES, ZoneDef } from './data/world';
import { S } from './state';

export const TALL = 0, LOW = 1, LAVA = 2, ICE = 3;
interface Shape { round: boolean; x: number; y: number; r: number; w: number; h: number; k: number }
const CELL = 160;
let builtFor = '', grid = new Map<number, Shape[]>();

function shapesOf(z: ZoneDef): Shape[] {
  const out: Shape[] = [];
  const rects = z.solids ? z.solids.rects : (z.houses || []).map(([x, y, w, h]) => [x, y, w, h, TALL] as [number, number, number, number, number]);
  const circles = z.solids ? z.solids.circles : z.rocks.map(([x, y, r]) => [x, y, r, TALL] as [number, number, number, number]);
  for (const [x, y, w, h, k] of rects) out.push({ round: false, x, y, r: 0, w, h, k: k ?? TALL });
  for (const [x, y, r, k] of circles) out.push({ round: true, x, y, r, w: 0, h: 0, k: k ?? TALL });
  return out;
}

function index(): Map<number, Shape[]> {
  if (builtFor === S.zone) return grid;
  builtFor = S.zone; grid = new Map();
  for (const s of shapesOf(ZONES[S.zone])) {
    const x0 = s.round ? s.x - s.r : s.x, y0 = s.round ? s.y - s.r : s.y, x1 = s.round ? s.x + s.r : s.x + s.w, y1 = s.round ? s.y + s.r : s.y + s.h;
    for (let gx = Math.floor(x0 / CELL); gx <= Math.floor(x1 / CELL); gx++) for (let gy = Math.floor(y0 / CELL); gy <= Math.floor(y1 / CELL); gy++) {
      const key = gx * 4096 + gy; let l = grid.get(key); if (!l) grid.set(key, l = []); l.push(s);
    }
  }
  return grid;
}

/** Every shape near (x, y) within reach, each once. */
function near(x: number, y: number, reach: number): Shape[] {
  const g = index(), out: Shape[] = [];
  for (let gx = Math.floor((x - reach) / CELL); gx <= Math.floor((x + reach) / CELL); gx++)
    for (let gy = Math.floor((y - reach) / CELL); gy <= Math.floor((y + reach) / CELL); gy++)
      for (const s of g.get(gx * 4096 + gy) || []) if (!out.includes(s)) out.push(s);
  return out;
}

const overlaps = (s: Shape, x: number, y: number, r: number) => s.round ? Math.hypot(x - s.x, y - s.y) < s.r + r
  : x > s.x - r && x < s.x + s.w + r && y > s.y - r && y < s.y + s.h + r;

/** Push a body out of everything it can't walk through (tall and low solids). Returns true if it touched one. */
export function pushOut(b: { x: number; y: number; r: number }): boolean {
  let hit = false;
  for (const s of near(b.x, b.y, b.r + 8)) {
    if (s.k === LAVA || s.k === ICE || !overlaps(s, b.x, b.y, b.r)) continue;
    hit = true;
    if (s.round) {
      const dx = b.x - s.x, dy = b.y - s.y, d = Math.hypot(dx, dy) || 1;
      b.x = s.x + dx / d * (s.r + b.r); b.y = s.y + dy / d * (s.r + b.r);
    } else {
      // out along the shallowest side
      const opts: [number, number, number][] = [[b.x - (s.x - b.r), -1, 0], [s.x + s.w + b.r - b.x, 1, 0], [b.y - (s.y - b.r), 0, -1], [s.y + s.h + b.r - b.y, 0, 1]];
      opts.sort((a, c) => a[0] - c[0]);
      const [d, ox, oy] = opts[0]; b.x += ox * d; b.y += oy * d;
    }
  }
  return hit;
}

/** Does magic of radius r at (x, y) hit something tall (a tree, a boulder, a wall)? */
export function blocksMagic(x: number, y: number, r: number): boolean {
  for (const s of near(x, y, r + 8)) if (s.k === TALL && overlaps(s, x, y, r * .6)) return true;
  return false;
}

/** Is (x, y) in lava? (A little inside the edge, so brushing past a pool is safe.) */
export function inLava(x: number, y: number): boolean {
  for (const s of near(x, y, 8)) if (s.k === LAVA && overlaps(s, x, y, -4)) return true;
  return false;
}

/** Is (x, y) on ice? */
export function onIce(x: number, y: number): boolean {
  for (const s of near(x, y, 8)) if (s.k === ICE && overlaps(s, x, y, 0)) return true;
  return false;
}

/** Would a body of radius r at (x, y) walk into something solid or into lava? Enemies use it to steer. */
export function badStep(x: number, y: number, r: number): boolean {
  for (const s of near(x, y, r + 8)) if (s.k !== ICE && overlaps(s, x, y, s.k === LAVA ? r * .5 : r)) return true;
  return false;
}

import type { Enemy, Fx, Mode, Player, Proj, Rune, Shape, Txt } from './types';

export const W = 800, H = 500;

/** Everything that lives only for the current run. */
export const world = {
  P: { x: W / 2, y: H / 2, hp: 100, r: 12 } as Player,
  E: [] as Enemy[], PR: [] as Proj[], RU: [] as Rune[], FX: [] as Fx[], TX: [] as Txt[],
  cds: { ball: 0, nova: 0, chain: 0, lance: 0, rune: 0 } as Record<Shape, number>,
  spawnLeft: 0, spawnT: 0, delay: 0,
  mode: 'tree' as Mode, inRun: false, deadT: 0, diedAt: 1,
  keys: {} as Record<string, boolean>,
  mouse: { x: W / 2, y: H / 2 }, mouseDown: false,
};

export type El = 'fire' | 'frost' | 'bolt' | 'earth';
export type Shape = 'ball' | 'nova' | 'chain' | 'lance' | 'rune';
export type NodeKind = 'core' | 'element' | 'shape' | 'power' | 'spec' | 'passive';
export type Mode = 'tree' | 'play' | 'dead';

export interface Player { x: number; y: number; hp: number; r: number }

export interface Enemy {
  x: number; y: number; r: number; sp: number;
  hp: number; max: number; dmg: number; c: string;
  /** Seconds left on each element's status: burning, chilled, shocked, staggered. */
  st: Record<El, number>;
  stun: number; kx: number; ky: number;
}

export interface Proj { x: number; y: number; vx: number; vy: number; life: number; el: El; dmg: number }
export interface Rune { x: number; y: number; t: number; el: El; dmg: number }
export interface Fx { type: 'ring' | 'line'; x: number; y: number; x2: number; y2: number; r: number; c: string; w: number; life: number; t: number }
export interface Txt { x: number; y: number; s: string; c: string; t: number; big: boolean }

export interface ElementDef { name: string; c: string; status: string; desc: string }
export interface ShapeDef { name: string; key: string; cd: number; dmg: number; desc: string }
export interface ComboDef { id: string; name: string; a: El; b: El; c: string; desc: string }

export interface TreeNode {
  id: string; name: string; desc: string;
  x: number; y: number;
  /** Unlocked when any one of these nodes is owned. */
  req: string[];
  kind: NodeKind; max: number; base: number; icon: string;
  el?: El; shape?: Shape;
}

export interface SaveData {
  gold: number; wave: number; best: number; kills: number;
  nodes: Record<string, number>;
  loadout: Partial<Record<Shape, El>>;
  found: Record<string, boolean>;
}

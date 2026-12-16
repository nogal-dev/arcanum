export type El = 'fire' | 'earth' | 'wind' | 'water' | 'steel' | 'plant' | 'frost' | 'lightning' | 'steam' | 'sand';
export type Form = 'ball' | 'lance' | 'nova' | 'channel' | 'shield' | 'chain' | 'trap' | 'wave' | 'orbit' | 'beam' | 'aura';
/** Anything that has a mastery track: an element or a form. */
export type MId = El | Form;
export type Team = 'player' | 'enemy';

/** Numbers that modify one spell, summed from mastery choices and the character tree. All are fractions (0.1 = +10%). */
export interface Mods {
  dmg: number; area: number; cdr: number; range: number; speed: number; crit: number;
  mana: number; statusDur: number; statusStr: number; vsStatus: number; combo: number;
  /** The element this spell is infused with, and the infused element's milestones it carries. */
  inf?: El | null; carry?: string[];
}
export type Stat = Exclude<keyof Mods, 'inf' | 'carry'>;

export interface Ent {
  team: Team; x: number; y: number; r: number; hp: number; max: number; sp: number;
  /** Seconds left on each element's status. */
  st: Record<El, number>;
  burnDps: number; burnStacks: number; rootDps: number; steamDps: number; sandDps: number; bleedDps: number;
  /** Extra damage taken from Erosion, 0 to 0.3. */
  erode: number;
  stun: number; kx: number; ky: number;
  /** Held in a sand cloud (seconds): barely able to move. Time spent on ice, toward freezing. */
  held: number; iceT: number;
  /** Times of recent staggers, for Petrify. */
  stagHits: number[];
  chillN: number;
  /** Layers of soak (water), 0 to 3. */
  soak: number;
  /** Time until lava burns this body again. */
  lavaT: number;
  /** Seconds until earth can stun this target again (fixed, separate from how long Staggered lasts). */
  stunCd: number;
  /** Status strength each status was applied with (1 = normal); scales its main number. */
  mag: Record<El, number>;
  frozen: number;
  web: number; webId: number;
}

export interface Player extends Ent {
  mana: number; maxMana: number; speedBuff: number; dashCd: number; iframes: number; tempo: number;
}

export interface Attack { el: El; form: Form; cd: number; range: number }
export interface EnemyDef {
  id: string; name: string; c: string; r: number; sp: number; hp: number; dmg: number; xp: number;
  attacks: Attack[];
  /** Takes a quarter damage unless staggered, stunned, frozen or cracked open. */
  armored?: boolean;
}
export interface Enemy extends Ent {
  def: EnemyDef; lvl: number; cd: number; aggro: boolean; hx: number; hy: number;
  tier: 'normal' | 'elite' | 'boss'; name: string; dmg: number; atkIdx: number;
  /** Which way it turns to get around obstacles (1 or -1). */
  steer?: number;
  /** The stand-in for a trouble (see troubles.ts): not a creature at all. */
  trouble?: string;
  /** Elites and bosses: resistance built up to each kind of control (CONTROL in data/magic.ts). */
  ccRes?: Record<'stun' | 'freeze' | 'root' | 'move', number>;
  /** When it last shrugged off control, so "Resists" doesn't flood the screen. */
  resistTxt?: number;
}

export interface Proj {
  team: Team; x: number; y: number; vx: number; vy: number; life: number;
  el: El; form: Form; dmg: number; r: number; pierce: number; hit: Ent[];
  child: boolean; bounce: number; homing: boolean; mods: Mods | null; near: number;
  /** Damage kept per bounce, seconds until a midair split (-1: none), split on impact, splash radius. */
  fall: number; scatter: number; splitImpact: boolean; sr: number;
  /** Times an enemy projectile can still rebound off the walls. */
  wall?: number;
  /** Element signature (balls): share of damage to the splash, knockback and stun on a direct hit, a jump to another
   * enemy, what it leaves on the ground (and whether it already did), and a bigger zone for meteors. */
  spct?: number; knock?: number; stun?: number; chain?: number; zone?: import('./data/magic').ZoneKind; zoned?: boolean; big?: boolean; cone?: number; chill?: number;
}
export interface TrapE {
  team: Team; x: number; y: number; t: number; trap: boolean; life: number;
  el: El; dmg: number; r: number; mods: Mods | null;
}
export interface WaveE {
  team: Team; x: number; y: number; dx: number; dy: number; dist: number; max: number; w: number;
  el: El; dmg: number; hit: Ent[]; mods: Mods | null; grow: boolean; push: boolean; crash: boolean; near: number;
  /** A wave rolling back after Rebound; it does not rebound again. */
  back?: boolean;
}
/** An enemy attack that warns before it lands, so it can be dodged. */
export interface Tele {
  kind: 'line' | 'ring' | 'chain'; x: number; y: number; x2: number; y2: number; r: number; w: number;
  t: number; total: number; el: El; form: Form; dmg: number;
  /** Set when the dungeon itself attacks: it teaches the element but no form. */
  hazard?: boolean;
}
/** Something left on the ground by a spell (element signatures): a whirlpool, a cloud, ice, a seed... */
export interface Zone { kind: import('./data/magic').ZoneKind; x: number; y: number; r: number; t: number; life: number; cd: number; el: El; dmg: number; mods: Mods; sprout?: boolean;
  /** Line zones (lances): the far end, half-width, and who was already caught (vines root each enemy once). */
  x2?: number; y2?: number; w?: number; got?: Ent[] }
export interface Summon { kind: 'sapling' | 'tornado'; x: number; y: number; t: number; el: El; dmg: number; cd: number }
export interface Fx { type: 'ring' | 'line'; x: number; y: number; x2: number; y2: number; r: number; c: string; w: number; life: number; t: number }
export interface Txt { x: number; y: number; s: string; c: string; t: number; big: boolean }

export interface ElementDef {
  id: El; name: string; c: string; kind: 'base' | 'derived'; parents?: [El, El];
  status: string; desc: string; ang: number;
  /** Base elements: a short line naming the way of playing it, shown above the description. */
  tag?: string;
  miles: Mile[];
}
export interface FormDef {
  id: Form; name: string; kind: 'start' | 'base' | 'derived'; parents?: [Form, Form]; desc: string; ang: number;
  miles: Mile[];
}
/** A milestone: one variation, or two to choose from plus what they become once both are unlocked. */
export type Mile = [number, string, string] | [number, string, string, string, string, string];

export interface ComboDef { id: string; name: string; a: El; b: El; c: string; desc: string }

export interface QuestDef {
  id: string; name: string; giver: string; desc: string;
  goal: { kind: 'kills'; zone: string | string[]; n: number } | { kind: 'boss'; enemy: string | string[]; n?: number };
  xp: number; requires?: string; reward?: string;
}

export interface CharNode {
  id: string; name: string; desc: string; branch: number; tier: number; keystone?: boolean;
  fx: Partial<Record<CharStat, number>>;
}
export type CharStat = 'run' | 'hp' | 'hpPct' | 'mana' | 'manaRegen' | 'move' | 'dmg' | 'dodge' | 'manaShield'
  | 'hpRegen' | 'learn' | 'dodgeLearn' | 'dash' | 'tempo' | 'sight'
  | 'secondWind' | 'manaCost' | 'overflow' | 'cdr' | 'dashCd' | 'armor' | 'reflex' | 'xp';

export interface Save {
  v: 2; started: boolean;
  /** Your mage's name (chosen or rolled when the game starts). */
  name?: string;
  /** Troubles: how each one ended, what each element did to each kind (kind:element), which were solved with what, and how many people you helped. */
  troubles?: Record<string, { state: 'done' | 'lost'; at: number; el?: El; fit?: string; razed?: boolean; by?: El; scar?: number }>; notes?: string[]; solved?: string[]; thanks?: number;
  /** Troubles you made worse on purpose: the seed of a karma system, later. */
  razed?: number;
  /** Your deeds: the record in your book of each scripted trouble the first time it ended. */
  deeds?: Deed[];
  /** Your race, chosen once at the start (older saves: human). */
  race?: import('./data/races').Race;
  xp: Record<MId, number>;
  picks: Record<string, 0 | 1>;
  off: string[];
  lvl: number; cxp: number; nodes: string[];
  slots: { el: El | null; form: Form | null; inf?: El | null; carry?: string[] }[];
  zone: string; px: number; py: number;
  /** active: under way; ready: finished, reward waiting with its giver; done: rewarded. */
  quests: Record<string, { state: 'active' | 'ready' | 'done'; n: number ; got?: string[] }>;
  found: Record<string, boolean>;
  /** Elements and forms you have seen in battle, which reveals them in the spellbook. */
  seen: string[];
  /** Seconds of doubled mastery and experience left, built up while away. */
  rested: number;
  /** When the game was last saved (ms since epoch). */
  lastSeen: number;
  /** Permanent rewards from first dungeon clears. */
  seals: string[];
  lessons: string[];
  kills: number;
  /** Seconds played in this slot. */
  played: number;
  /** Quests shown in the tracker, at most 3. */
  pinned: string[];
  /** Map version of the zone you saved in; a newer map means you start at its spawn. */
  zoneVer?: number;
  /** Your robe colour (a key of ROBES in render.ts). */
  robe?: string;
  /** Elements whose rune has already lit up on the grimoire's cover (the first-light flare plays once). */
  cover?: string[];
  /** The element you chose at the start: it sits at the heart of your grimoire's cover. */
  first?: string;
  /** The grimoire's leather: 'robe' (match your robe) or a robe colour name. */
  leather?: string;
}

/** A page of your book: how a trouble ended, in words, with a picture taken while it happened and what it earned. */
export interface Deed {
  id: string; trouble: string; name: string; outcome: 'saved' | 'lost' | 'razed';
  /** One line for the list ("You helped Pell save his farmhouse by dousing the flames with water."). */
  line: string;
  /** The situation as you found it, and what you did. */
  before: string; after: string;
  /** The reward ledger: what for, how much, colour. */
  rows: [string, string, string][];
  /** Pictures of the scene (small JPEGs): as you found it, and the aftermath of what you did; and the play time it happened. */
  snap: string; snap2?: string; at: number;
}

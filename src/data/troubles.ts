import type { El } from '../types';
/**
 * Troubles: situations in the world that magic can solve, beyond combat. Each one reacts to every element in its own
 * way (some help a lot, some a little, some make it worse), so the player does what makes sense and the world answers.
 * The element that did most of the work decides how well it fitted: perfect, good or works. Better fits teach more.
 */
export type Fit = 'perfect' | 'good' | 'works' | 'worse' | 'none';
export const FIT_NAME: Record<Fit, string> = { perfect: 'Perfect', good: 'Good', works: 'Works', worse: 'Makes it worse', none: 'No effect' };
/** A kind of trouble: how each element changes it. The same kind can happen in many places. */
export interface TroubleKind {
  id: string; name: string;
  /** What the bar measures, and how it starts and grows on its own (per second). */
  bar: string; start: number; grow: number;
  /** Seconds at full strength before it is lost. */
  grace: number;
  /** Change to the bar for every 25 damage of each element (negative helps). */
  react: Record<El, number>;
  fit: Record<El, Fit>;
  /** What happens, said once the first time each element touches it. */
  line: Record<El, string>;
}
export const KINDS: Record<string, TroubleKind> = {
  fire: {
    id: 'fire', name: 'A building on fire', bar: 'Fire', start: 70, grow: 1.2, grace: 25,
    react: { water: -10, sand: -10, frost: -8, steam: -5, earth: -6, fire: 6, wind: 8, plant: 5, lightning: 4, steel: 0 },
    fit: { water: 'perfect', sand: 'perfect', frost: 'good', steam: 'works', earth: 'works', fire: 'worse', wind: 'worse', plant: 'worse', lightning: 'worse', steel: 'none' },
    line: {
      water: 'Water douses the flames.', sand: 'Sand smothers the fire.', frost: 'Frost chokes the flames.', steam: 'Steam dampens it, a little.',
      earth: 'Earth buries the embers.', fire: 'Fire only feeds it!', wind: 'The wind fans the flames!', plant: 'Plants give it more to burn!',
      lightning: 'Lightning sparks it higher!', steel: 'Steel clangs off. Nothing changes.',
    },
  },
};
/** One trouble in one place. */
export interface TroubleDef {
  id: string; kind: string; zone: string; name: string;
  /** Where magic reaches it (centre and radius), and the area that burns, floods... (x, y, w, h). */
  x: number; y: number; r: number; area: [number, number, number, number];
  /** Who calls for help, what they shout, and what they say after. */
  who: string; cry: string; thanks: string; lost: string;
  /** Seconds of play before a lost one can happen again. */
  again: number;
}
export const TROUBLES: TroubleDef[] = [
  { id: 'farmfire', kind: 'fire', zone: 'hub', name: "Pell's farmhouse", x: 313, y: 1632, r: 205, area: [140, 1484, 346, 296],
    who: 'pell', cry: 'Fire! The farmhouse is burning! Somebody help!', thanks: 'You saved my home, mage. I won\'t forget it.',
    lost: 'It\'s gone... We\'ll build it again, somehow.', again: 300 },
];
/** The fits worth rewarding, best first. */
export const GOOD_FITS: Fit[] = ['perfect', 'good', 'works'];
export const REWARD: Record<'perfect' | 'good' | 'works', { mastery: number; xp: number }> = { perfect: { mastery: 40, xp: 60 }, good: { mastery: 28, xp: 40 }, works: { mastery: 18, xp: 25 } };

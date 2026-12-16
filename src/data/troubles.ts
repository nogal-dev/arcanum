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
  /** What the person in trouble shouts while you work: helping well, helping slowly, making it worse, still making it worse, and when all is nearly lost. */
  say: { help: string[]; slow: string[]; worse: string[]; angry: string[]; danger: string[] };
  /** What each element did, for the record in your book: as a past verb and as an -ing form. */
  did: Record<El, [string, string]>;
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
    say: {
      help: ['Yes, that\'s it! Keep going!', 'It\'s working, don\'t stop!', 'You\'re doing great!', 'More, more! It\'s dying down!'],
      slow: ['It\'s helping... but faster, please!', 'A little better... keep at it!', 'Slowly... it\'s slowly going out!'],
      worse: ['Stop! You\'re making it worse!', 'No, no, not that!', 'That\'s feeding the fire!'],
      angry: ['What are you doing?! STOP!', 'You\'re burning my home down!', 'Are you trying to burn it all?!'],
      danger: ['It\'s going to come down!', 'Hurry! The roof\'s going!', 'Please, it\'s nearly gone!'],
    },
    did: {
      water: ['doused the flames with water', 'dousing the flames with water'], sand: ['smothered the fire under sand', 'smothering the fire under sand'],
      frost: ['choked the flames with frost', 'choking the flames with frost'], steam: ['damped the fire down with steam', 'damping the fire down with steam'],
      earth: ['buried the embers under earth', 'burying the embers under earth'], fire: ['fed it more fire', 'feeding it more fire'],
      wind: ['fanned the flames with wind', 'fanning the flames with wind'], plant: ['gave it more to burn', 'giving it more to burn'],
      lightning: ['sparked it higher with lightning', 'sparking it higher with lightning'], steel: ['threw steel at it', 'throwing steel at it'],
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
  /** For your book: what you found, and how the person is helped (for "You helped Pell save his farmhouse by ..."). */
  before: string; helped: string;
  /**
   * What the person says about it afterwards. soon: while the aftermath is still there (by the element that saved it,
   * or lost). later: long after (thanks, and a memory of the element you used; or lost). razed: they won't talk to you.
   */
  memory: {
    soon: Partial<Record<El, string>> & { lost: string };
    later: { saved: string; by: Partial<Record<El, string>>; lost: string };
    razed: string[];
  };
  /** Seconds of play before a lost one can happen again. */
  again: number;
}
export const TROUBLES: TroubleDef[] = [
  { id: 'farmfire', kind: 'fire', zone: 'hub', name: "Pell's farmhouse", x: 313, y: 1632, r: 205, area: [140, 1484, 346, 296],
    who: 'pell', cry: 'Fire! The farmhouse is burning! Somebody help!', thanks: 'You saved my home, mage. I won\'t forget it.',
    lost: 'It\'s gone... We\'ll build it again, somehow.', again: 300,
    before: 'You found Pell\'s farmhouse in flames, and Pell in the yard shouting for help.', helped: 'helped Pell save his farmhouse',
    memory: {
      soon: {
        water: 'Everything\'s soaked through, but it\'s standing! Wet is better than ash, any day. Thank you, mage.',
        sand: 'I\'ll be shovelling sand for a week... but my house is still here. Thank you.',
        frost: 'Ice on my roof, and the fire gone! Strange magic, but it saved us.',
        steam: 'The whole place smells of wet smoke and hangs in a fog. Still, it stands. Thank you.',
        earth: 'Mud everywhere, and half the roof is dirt now. But it\'s still a roof. Thank you.',
        lost: 'There\'s nothing left... We\'ll start again. You tried, mage.',
      },
      later: {
        saved: 'Thank you again for saving my house that day.',
        by: {
          water: 'I still remember how you doused the flames with your water. Like a summer storm out of nowhere.',
          sand: 'I still find sand in my boots now and then. Worth every grain.',
          frost: 'My neighbours still talk about the day my roof froze over.',
          steam: 'That cloud of steam! For a moment I thought the whole farm had turned to fog.',
          earth: 'Half my garden ended up on the roof that day. I don\'t mind one bit.',
        },
        lost: 'The new house is smaller, but it\'s ours. Thank you for trying, that day.',
      },
      razed: ['Get away from my home! I know what you did!', 'Don\'t you ever come here again! I\'m calling the guards!', 'You! You burned my house down! Guards! GUARDS!'],
    } },
];
/** The fits worth rewarding, best first. */
export const GOOD_FITS: Fit[] = ['perfect', 'good', 'works'];
/**
 * Rewards, in parts the player sees one by one: saving it gives the base; the fit adds a bonus on top (perfect doubles
 * the base, good adds half, works adds nothing); the first time you solve a kind with an element adds the base again;
 * the form that carried it gets half the base. Finding out what an element does (any element, even one that makes it
 * worse) teaches a quarter of the base, once.
 */
export const BASE = { mastery: 20, xp: 30 };
export const FIT_BONUS: Record<'perfect' | 'good' | 'works', number> = { perfect: 1, good: .5, works: 0 };
export const FOUND_OUT = .25;
/** Troubles wait until you know at least this many elements (and one of them helps). */
export const MIN_ELEMENTS = 2;
/** Seconds of play the aftermath stays in the world, before the people clear it up (it fades over the last third). */
export const AFTERMATH = 600;

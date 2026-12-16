/**
 * The races you can play. Chosen once, at the start, like your first element. Each changes your mage's look and
 * gives one trait that works with every kind of magic: either small and steady, or strong with a cost, so none is
 * simply the best. All the numbers live here, to tune them in one place.
 */
export type Race = 'human' | 'elf' | 'dwarf' | 'halfling' | 'orc';
export interface RaceDef {
  name: string; trait: string; desc: string;
  /** The people of the Dungeon Cartographer's name generator; humans roll from any of the human peoples. */
  names: string[];
  fx: {
    charXp?: number;      // more character experience
    learnNew?: number;    // faster understanding of magic you have not opened yet
    deep?: number;        // faster mastery past base mastery
    hpPct?: number;       // maximum health
    dashCd?: number;      // dash cooldown (+ slower, - faster)
    dodgeLearn?: number;  // what dodging enemy magic teaches
    hitLearn?: number;    // what being hit by enemy magic teaches
  };
}
export const RACES: Record<Race, RaceDef> = {
  human: { name: 'Human', trait: 'Steady growth', desc: '+15% character experience.', names: ['castilian', 'northern', 'southern'], fx: { charXp: .15 } },
  elf: { name: 'Elf', trait: 'Quick to learn', desc: 'Magic you have not opened yet grows 30% faster. 10% less maximum health.', names: ['elf'], fx: { learnNew: .3, hpPct: -.1 } },
  dwarf: { name: 'Dwarf', trait: 'Deep roots', desc: 'Past base mastery, mastery comes 20% faster. +15% maximum health; your dash cooldown is 15% longer.', names: ['dwarf'], fx: { deep: .2, hpPct: .15, dashCd: .15 } },
  halfling: { name: 'Halfling', trait: 'Nimble', desc: 'Your dash cooldown is 25% shorter, and dodging enemy magic teaches 30% more.', names: ['halfling'], fx: { dashCd: -.25, dodgeLearn: .3 } },
  orc: { name: 'Orc', trait: 'Battle-hardened', desc: 'Being hit by enemy magic teaches 50% more. +10% maximum health; dodging teaches 25% less.', names: ['orc'], fx: { hitLearn: .5, hpPct: .1, dodgeLearn: -.25 } },
};
export const RACE_IDS = Object.keys(RACES) as Race[];

// The game, plus hooks for tests: everything a Playwright script needs under window.__t.
import '../../src/main';
import { W } from '../../src/world';
import * as ST from '../../src/state';
import { S, modsFor, xpForLevel, gain, levelOf } from '../../src/state';
import { hitEnemy, tickStatus, control, stunE, freezeE, rootE, shove } from '../../src/combat';
import { ZONES } from '../../src/data/world';
import { enterZone } from '../../src/game';
import * as SOL from '../../src/solids';
import { talk } from '../../src/quests';
import { castSlot } from '../../src/spells';
import { makeEnemy } from '../../src/enemies';
(window as any).__t = { W, S, ST, SOL, ZONES, hitEnemy, tickStatus, modsFor, xpForLevel, gain, levelOf, enterZone, talk, castSlot, makeEnemy, control, stunE, freezeE, rootE, shove };

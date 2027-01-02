class_name LateData
## What light leaves behind and what darkness wakes (v0.177, docs/luz-oscuridad.md). Damage is a share of the spell's own; distances in the world's units, times in seconds.

const SQ := 48.0
## What is built of them so far.
const FORMS := ["orb", "lance", "nova", "channel", "shield", "chain", "orbit", "wave", "beam", "trap", "barrier", "aura", "ring"]
const NOT_YET := "Light and darkness only have orbs, lances, novas, channels, shields, chains, orbits, waves, beams, traps, barriers and circling shields for now."

## Light: the flames on the ground.
const MOST := 8
const BURNS := 12.0
const FLASH := .15          # (each flame's, when you cast light)
const FLASH_BIG := .45      # (the standard's)
const REACH := 5 * SQ
const FLIES := .16          # (how long a flash takes to get there)
const APART := 22.0
const HELD_EVERY := 2.0
const BESIDE := 1.5 * SQ
const HEAL := .01           # (of your life, a second, beside one)
const SHINES := [190.0, .62]
const SHINES_BIG := [300.0, .85]
const STANDS := 8.0
## The orb's spark: how long it takes to get back, and what it heals.
const SPARK := .62
const SPARK_HEAL := .01

## Darkness: how many blows wake a shadow, how long they forget it, how long it fights, and how hard, a second.
const BLOWS := 3
const FORGETS := 10.0
const FIGHTS := 5.0
const HURTS := .25
const EVERY := .5
const RISES := .34
const NEXT := 8 * SQ        # (how far it goes for another, once its own has fallen)
const LURES := 4 * SQ       # (who else turns toward it)
const FAST := 330.0
const BY_LIGHT := 2.0       # (beside one of your flames)
const BY_LIGHT_BIG := 1.3
const BOSS_SIZE := .82
## The orb's hole.
const PULL := 1.5 * SQ
const DRAGGED := .25
const SHUTS := .42
const DRAGS := [.08, .42]
const ALONE := .5

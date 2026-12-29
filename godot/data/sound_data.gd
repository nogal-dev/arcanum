class_name SoundData
## What the game sounds like (v0.73): each sound's loudness, how much its pitch varies (so a sound played often never
## repeats exactly), how many of it may play at once and how soon it may play again. The files are
## assets/sounds/<id>_<n>.ogg, every variant n played in turn at random; tools/sound/make.py cuts them from the owner's
## library (Kenney, CC0; the Sonniss GDC 2026 bundle, royalty-free). Tune here, not in the code that plays them.

## db: loudness added to the file's own; pv: pitch varies by up to this much either way; max: at once; gap: seconds
## before the same sound may play again; bus: "fx" (effects) or "amb" (ambience, its own volume); far: in the world,
## how far it carries in pixels (0: heard the same everywhere, like the interface).
const SOUNDS := {
	"ui_click": {"db": -2, "pv": .04, "max": 2, "gap": .03},
	"ui_back": {"db": -2, "pv": .04, "max": 2, "gap": .03},
	"book_open": {"db": 0, "pv": .03, "max": 1, "gap": .2},
	"book_close": {"db": 0, "pv": .03, "max": 1, "gap": .2},
	"page": {"db": 0, "pv": .05, "max": 2, "gap": .08},
	"step": {"db": -4, "pv": .08, "max": 2, "gap": .12, "far": 600},
	"cast": {"db": -3, "pv": .1, "max": 3, "gap": .05, "far": 900},
	"dash": {"db": 0, "pv": .06, "max": 1, "gap": .1, "far": 900},
	"hurt": {"db": 0, "pv": .08, "max": 2, "gap": .1, "far": 900},
	"overcrit": {"db": 0, "pv": .04, "max": 2, "gap": .08, "far": 900},
	"fall": {"db": 2, "pv": .05, "max": 1, "gap": .3},
	"level": {"db": 0, "pv": 0, "max": 1, "gap": .5},
	"learn": {"db": 0, "pv": 0, "max": 1, "gap": .5},
	"chest": {"db": 0, "pv": .04, "max": 1, "gap": .3, "far": 900},
	"door_open": {"db": 0, "pv": .05, "max": 2, "gap": .1, "far": 900},
	"door_close": {"db": 0, "pv": .05, "max": 2, "gap": .1, "far": 900},
	"door_locked": {"db": 0, "pv": .05, "max": 1, "gap": .25, "far": 900},
	"hit_fire": {"db": -2, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	"hit_water": {"db": -2, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	"hit_lightning": {"db": -3, "pv": .12, "max": 4, "gap": .06, "far": 1100},
	"hit_frost": {"db": -2, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	"hit_earth": {"db": -2, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	"hit_steel": {"db": -3, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	"hit_wind": {"db": -2, "pv": .12, "max": 4, "gap": .06, "far": 1100},
	"hit_sand": {"db": -2, "pv": .12, "max": 4, "gap": .06, "far": 1100},
	"hit_plant": {"db": -2, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	"hit_steam": {"db": -2, "pv": .1, "max": 4, "gap": .06, "far": 1100},
	# (light and darkness, until they have their own)
	"hit_light": {"db": -4, "pv": .1, "max": 4, "gap": .06, "far": 1100, "of": "hit_frost", "pitch": 1.4},
	"hit_dark": {"db": -2, "pv": .06, "max": 4, "gap": .06, "far": 1100, "of": "hit_earth", "pitch": .68},
	"die": {"db": 0, "pv": .1, "max": 3, "gap": .05, "far": 1100},
	# the Sky Spire
	"wind_loop": {"db": 0, "bus": "amb"},
	"current": {"db": 0, "bus": "amb"},
	"gust": {"db": 0, "pv": .06, "max": 2, "gap": .5, "far": 2200},
	"gust_warn": {"db": 0, "pv": .05, "max": 2, "gap": .5, "far": 2200},
	"creak": {"db": -2, "pv": .1, "max": 3, "gap": .25, "far": 900},
	"grille": {"db": 0, "pv": .03, "max": 1, "gap": .8, "far": 2400},
	"latch": {"db": 0, "pv": .05, "max": 2, "gap": .2, "far": 1200},
	"drawbridge": {"db": 0, "pv": 0, "max": 1, "gap": 1.0, "far": 2400},
	"bell": {"db": 0, "pv": 0, "max": 4, "gap": .05, "far": 2400},
	"rod": {"db": 0, "pv": 0, "max": 1, "gap": 1.0, "far": 2400},
	"thunder": {"db": 0, "pv": .04, "max": 1, "gap": 1.0},
	"waystone": {"db": 0, "pv": 0, "max": 1, "gap": 1.0, "far": 1400},
	"organ": {"db": 0, "pv": 0, "max": 4, "gap": .05, "far": 2600},
	# Stoneheart Deep
	# the capital's workshops (v0.99)
	"hammer": {"db": -3, "pv": .04, "max": 5, "gap": .05, "far": 1300, "bus": "amb"},
	"mallet": {"db": -3, "pv": .05, "max": 4, "gap": .05, "far": 1100, "bus": "amb"},
	"furnace": {"db": 0, "bus": "amb"},
	"canal": {"db": 0, "bus": "amb"},
	"falls": {"db": 0, "bus": "amb"},
	# the quarter that goes quiet (v0.111). att: how fast it fades with distance (1.4 if it doesn't say)
	"pump": {"db": 2, "pv": 0, "max": 2, "gap": .5, "far": 9000, "att": .55},
	"groan": {"db": -2, "pv": .05, "max": 1, "gap": .8, "far": 1600},
	"drain": {"db": -2, "pv": .06, "max": 3, "gap": .2, "far": 1500, "bus": "amb"},
	"saw": {"db": -3, "pv": .05, "max": 3, "gap": .05, "far": 1300, "bus": "amb"},
	"loom": {"db": -3, "pv": .03, "max": 3, "gap": .05, "far": 1100, "bus": "amb"},
	"millstone": {"db": -2, "pv": 0, "max": 3, "gap": .05, "far": 1300, "bus": "amb"},
	"coins": {"db": 0, "pv": .06, "max": 2, "gap": .15},
	"drink": {"db": 0, "pv": .05, "max": 1, "gap": .3},
	"canary": {"db": 2, "pv": .03, "max": 1, "gap": .5},
	"sheep": {"db": 0, "pv": .06, "max": 2, "gap": .5, "far": 1500},
	"heart": {"db": 0, "pv": .03, "max": 2, "gap": .4, "far": 2600},
	# a master's mana bursting out
	"burst": {"db": 0, "pv": 0, "max": 1, "gap": 2.0},
	"burst_magic": {"db": 0, "pv": 0, "max": 1, "gap": 2.0},
}

## The belfry's four bells, as pitch: a minor tune (0, 3, 5 and 7 semitones up), the same notes as the hall's organ.
const BELL_PITCH := [1.0, 1.189, 1.335, 1.498]

## Footsteps: one every this many pixels you walk.
const STEP_EVERY := 70.0

## Volume steps in the options, as dB (off is silent).
const LEVELS := {"off": -80.0, "low": -12.0, "normal": -5.0, "high": 0.0}

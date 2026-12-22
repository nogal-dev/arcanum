class_name HeartData
## The Stoneheart's hall, under the slab (v0.90; docs/stoneheart-deep.md): what the mine dug down to, awake.
## Positions are in squares; the ground is carved by tools/carto/deep.py, whose shapes match these.

const T := 48.0
const MIDDLE := [23, 23]
const ROOM := 15.0            # nothing is marked farther than this from the middle

## Its body: how near it comes, its pace, and the pace once it is furious.
const R := 44.0
const KEEP := 105.0
const PACE := 62.0
const PACE_FURY := 74.0
const ATTACKS := [{"el": "earth", "form": "ball", "cd": 1.7, "range": 360, "keep": KEEP}, {"el": "earth", "form": "trap", "cd": 3.0, "range": 420, "keep": KEEP},
	{"el": "earth", "form": "lance", "cd": 2.6, "range": 380, "keep": KEEP}]
## Broken wide open it takes this many times the damage (shut, a quarter: Combat), and lies stunned at first.
const WIDE := 1.5
const WIDE_STUN := 2.2

## Its stomps: seconds between them, the warning, how far they reach, and the piece of roof each one cracks. hurt, you,
## foe: shares of health; open: seconds it stays broken if the roof falls on it.
const STOMP := {"every": 9.0, "fury": 7.0, "warn": 1.0, "r": 165.0, "dmg": 1.1}
const ROOF := {"r": 105.0, "secs": 4.4, "ahead": 170.0, "aside": 60.0, "hurt": .06, "open": 6.0, "you": .3, "foe": .6}

## The slab that covered it hangs over the middle from four hooks.
const SLAB := [17.5, 17.5, 11, 11]
const HOOKS := [[12.4, 12.4], [33.6, 12.4], [33.6, 33.6], [12.4, 33.6]]
const HOOK_NEED := 1.6        # two balls
const DROP := {"secs": 1.5, "hurt": .2, "open": 9.0, "you": .55, "foe": 1.0}

## Below this share of its health it stands in the middle and calls stones to it.
const FURY := .35
const CALL := {"every": 17.0, "stones": 8, "far": 13.5, "pace": 78.0, "gap": .45, "enough": 4, "heal": .015, "open": 7.0, "pulse": 2.3, "r": 175.0, "dmg": .9}
const STONE_R := .62

const BEAT := [1.5, .95]      # seconds between beats, calm and furious
const LAMPS := [[23, 42.4], [8.6, 27], [37.6, 18.8], [16, 9.4], [31, 37.4]]
const VEINS := [
	[[23, 23], [22, 28], [24.4, 33], [22.4, 38], [23.4, 47]], [[23, 23], [17.6, 21.6], [13, 24], [6, 22.4]], [[23, 23], [28.4, 24.4], [33, 22.2], [40, 24]],
	[[23, 23], [24.4, 17.6], [22, 13], [23.6, 6]], [[23, 23], [18.6, 27.6], [15.6, 32], [12, 34.6]], [[23, 23], [27.6, 18.4], [31, 13.6], [35, 11]],
]

const WOKE := "It wore the mine like armour. Stun it, or bring the roof down on it."
const SHUT := "Armoured: stun it, or lead it under the cracks"
const OPEN := "Broken open"
const HOOK_SAY := "A hook of the slab's. Four hold it up there."
const HOOK_OFF := "A hook gives way. The slab leans."
const LAST_HOOK := "The slab is coming down!"
const MISSED := "The slab breaks on the bare floor."
const CALLS := "It calls the stones to it. Break them before they arrive!"
const WHOLE := "The stones close over it again."
const STARVED := "Too few stones came. It is bare!"
const STILL := "The beating stops."

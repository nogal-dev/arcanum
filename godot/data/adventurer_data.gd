class_name AdventurerData
## The adventurers' guild, step one (v0.168, docs/aventureros.md): the house, the trial in the pit and the papers on the board.
## What is said is in AdventurerWords; the game is world/adventurers.gd. Places are in squares of 48.

const T := 48.0
const BADGE := "badge"          # the trial
const QUEST := "board"          # whatever papers you carry, as one page of the journal
const HALL := "advhall"
const PIT := "advpit"

## They don't take in a mage who has leaned this far into the dark (Karma.value), nor one the capital is after.
const TOO_DARK := -20.0

# ---------------------------------------------------------------- the pit

## The three gates in the north wall: middle and half its width, and how deep the cell behind is.
const GATES := [[8.5, 1.5], [15.0, 2.0], [21.5, 1.5]]
const WALL := 5.0
const CELL := 3.0
## What waits behind each: [kind, tier, levels over the zone's]. The middle one is not for somebody without a rank.
const BEHIND := [[["imp", "normal", 0], ["imp", "normal", 0]], [["brute", "elite", 3]], [["droplet", "normal", 0], ["droplet", "normal", 0], ["droplet", "normal", 0]]]
const TOO_MUCH := 1
const NEEDS := 2                # gates to win
const LEVELS := "rise"          # as hard as the creatures of
const LIFTS := .9               # seconds a gate takes to go up
const BENCH := [12.0, 21.2]     # where you wake if you fall
const BY_GATE := 78.0

# ---------------------------------------------------------------- the board

const AT_BOARD := [11.5, 3.6]
const BY_BOARD := 92.0
const HOLDS := 3                # papers you can carry at once
const UP := {"clear": 1, "carry": 1, "find": 1, "escort": 1, "alive": 1, "hunt": 1}
const REST := 1                 # days before the same paper can go up again
const XP := 60

## rag: where the stake with the red rag is. foes: [kind, how many]. lv: over the zone's lowest level.
## to: who gets the parcel; breaks: how many things in it, one gone with each blow you take; bees: running wakes them.
## A hunt (HuntData): met, the ordinary creature you must have seen first; alive, what is paid if it isn't dead. ember and iceblock are HuntData.LOADS.
## An escort (EscortData.CARTS) starts where the road comes into its zone; breaks, what is in the cart.
## alive: a creature to be got into a cage (CageData.JOBS).
## spots: where he is lost this time, and the road he has to be taken to. once: a story, that waits for you and doesn't come back.
const JOBS := {
	"hole": {"kind": "clear", "zone": "quarry", "rag": [148, 139], "foes": [["pebble", 4], ["brute", 1]], "lv": 1, "pay": 35},
	"willows": {"kind": "clear", "zone": "marsh", "rag": [92, 21], "foes": [["tide", 4], ["wisp", 1]], "lv": 1, "pay": 35},
	"stakes": {"kind": "clear", "zone": "cinder", "rag": [92, 66], "foes": [["imp", 4], ["devil", 1]], "lv": 1, "pay": 35},
	"horses": {"kind": "clear", "zone": "crag", "rag": [117, 63], "foes": [["hawk", 4], ["devil", 1]], "lv": 1, "pay": 35},
	"wheels": {"kind": "clear", "zone": "rime", "rag": [142, 60], "foes": [["rimeling", 4], ["archer", 1]], "lv": 1, "pay": 40, "when": "rime"},
	"sight": {"kind": "clear", "zone": "rise", "rag": [52, 28], "foes": [["hawk", 3], ["shaman", 1]], "lv": 0, "pay": 35},
	"flasks": {"kind": "carry", "zone": "hub", "to": "ysolde", "breaks": 6, "pay": 30},
	"lampglass": {"kind": "carry", "zone": "rime", "to": "leif", "breaks": 6, "pay": 40, "when": "rime"},
	"eggs": {"kind": "carry", "zone": "marsh", "to": "sanna", "breaks": 6, "pay": 35},
	"hive": {"kind": "carry", "zone": "hub", "to": "maren", "bees": true, "pay": 30},
	"flour": {"kind": "escort", "zone": "quarry", "breaks": 6, "pay": 50},
	"oil": {"kind": "escort", "zone": "cinder", "breaks": 6, "pay": 50},
	"cloth": {"kind": "escort", "zone": "crag", "breaks": 6, "pay": 50},
	"hay": {"kind": "alive", "zone": "cinder", "pay": 50},
	"fold": {"kind": "alive", "zone": "quarry", "pay": 50},
	"trough": {"kind": "alive", "zone": "marsh", "pay": 50},
	"corwen": {"kind": "find", "spots": [
		{"zone": "quarry", "at": [36, 149], "to": [100, 139]},
		{"zone": "marsh", "at": [24, 16], "to": [47, 20]},
		{"zone": "cinder", "at": [134, 91], "to": [112, 67]},
		{"zone": "crag", "at": [127, 104], "to": [119, 108]}], "pay": 30},
	"wenzel": {"kind": "find", "zone": "crag", "at": [97, 179], "pay": 30, "once": true, "after": 2},
	"roswitha": {"kind": "find", "zone": "marsh", "at": [112, 28.6], "pay": 40, "once": true, "after": 4},
	"agda": {"kind": "find", "zone": "hub", "at": [48.9, 40.8], "pay": 30},
	"fitch": {"kind": "find", "spots": SeekData.FITCH, "pay": 30},
	"osgood": {"kind": "find", "spots": SeekData.OSGOOD, "pay": 30},
	"ember": {"kind": "carry", "zone": "hub", "to": "harl", "pay": 40},
	"iceblock": {"kind": "carry", "zone": "hub", "to": "ysolde", "pay": 45, "when": "rime"},
	"iron": {"kind": "hunt", "zone": "cinder", "pay": 80, "alive": 50, "once": true, "after": 1, "met": "imp"},
	"beats": {"kind": "hunt", "zone": "rime", "pay": 80, "alive": 50, "once": true, "when": "rime", "met": "rimeling"},
	"heap": {"kind": "hunt", "zone": "marsh", "pay": 120, "alive": 80, "once": true, "rank": "C"},
	"sickles": {"kind": "hunt", "zone": "crag", "pay": 120, "alive": 80, "once": true, "rank": "C"},
	"deaf": {"kind": "hunt", "zone": "quarry", "pay": 150, "alive": 100, "once": true},
	"spikes": {"kind": "clear", "zone": "cinder", "rag": [168, 30], "foes": [["emberlancer", 1, "elite"], ["imp", 3]], "lv": 3, "pay": 65, "rank": "C"},
	"woodcut": {"kind": "clear", "zone": "marsh", "rag": [80, 51], "foes": [["archer", 2], ["lurker", 1, "elite"], ["wisp", 2]], "lv": 3, "pay": 65, "rank": "C"},
	"ledge": {"kind": "clear", "zone": "crag", "rag": [62, 103], "foes": [["zephyr", 3], ["devil", 1, "elite"]], "lv": 3, "pay": 65, "rank": "C"},
}
## What takes you up to rank C, and how many papers you must have had paid before.
const RISE := "deaf"
const RISE_AFTER := 4
const HIGH := 2                 # papers of rank C that hang at once
## One day in every so many, whoever is in your group goes with you for nothing; and what they cost on the others.
const FREE_EVERY := 3
const RANKS := "DCBAS"      # from the lowest up
const OWN := .5
## Your table in the hall, and whose seat is whose.
const TABLE := [7.0, 15.0]
const SEAT := {"brida": [9.1, 14.8], "gorm": [9.1, 14.8]}
## Papers of a higher rank: to be read, not taken.
const ABOVE := ["heap", "deaf"]
## Papers that ask nothing of you.
const NOTICES := ["nails", "boot", "jar", "chair", "song"]

const PACK := 120.0             # how far round the rag they are
const BY_RAG := 58.0
const BY_HIM := 74.0
const CALLS := [900.0, 6.5]     # from how far Corwen shouts, and how often
const HOME := 150.0             # near enough to his road
const LASTS := 40.0             # seconds Corwen lasts on the ground with nobody by him
const BLOW := .8                # one thing broken at most every so many seconds
## The hive: seconds of running that wake it, seconds that calm it, how long they sting and what each sting takes of your health.
const BEES := {"wake": 6.0, "calm": 9.0, "stings": 5, "every": .55, "bite": .03}

const ROPE := 60                # what Garrod offers
const SISTER := 30              # and Lisbet
const KARMA := {"rope_told": 4.0, "rope_paid": -5.0, "ros_hid": 5.0, "ros_told": -8.0}
const NEWS := 1.0               # days until what you told of Roswitha is known

## Who isn't in the house's own list (WorldData): those you meet outside.
const OUTSIDE := {
	"corwen": {"id": "corwen", "name": "Corwen", "role": "Mapmaker", "c": "#c8b890", "portrait": "corwen", "x": 0, "y": 0},
	"roswitha": {"id": "roswitha", "name": "Roswitha", "role": "Rakes salt", "c": "#d8a0a0", "portrait": "roswitha", "x": 0, "y": 0},
	"wenzel": {"id": "wenzel", "name": "Wenzel", "role": "Adventurer, rank D", "c": "#a8b8c8", "x": 0, "y": 0},
}

class_name ReedData
## "The night in the reeds" (v0.124, docs/zona-marisma-misiones.md): places, in squares of the marsh, and numbers. Distances
## without T are in units.

const QUEST := "reeds"
const ZONE := "marsh"
const CAMP := "reeds"
const T := 48.0

## Where you begin, with Wystan by his boat; and where he waits.
const YOU := [65.2, 105.4, 200.0]
const WYSTAN := [64.2, 106.6, 140.0]
const BOAT := [64.4, 109.5, 200.0]
const FIRE := [39.0, 113.3]
const FIRE_LIGHT := [330.0, .95, "#ffb060"]

## Who is there, as in DoorData.WATCH: with `four`, those who came back if you had already broken the camp.
const WATCH := [
	{"id": "chief", "kind": "chief", "at": [39.0, 111.7], "face": 90.0, "sweep": .3, "sit": true},
	{"id": "mug", "kind": "bandit", "at": [40.9, 114.0], "face": 205.0, "sweep": .35, "sit": true},
	{"id": "cult", "kind": "cultist", "at": [36.8, 114.3], "face": -30.0, "sweep": .4, "sit": true},
	{"id": "keeper", "kind": "thug", "at": [44.3, 112.5], "face": 0.0, "sweep": 1.3, "lamp": true, "four": true},
	{"id": "bridge", "kind": "bandit_archer", "at": [45.4, 105.9], "face": -35.0, "sweep": .6, "lamp": true, "stays": true, "four": true},
	{"id": "shore", "kind": "bandit_archer", "at": [50.2, 115.6], "face": -5.0, "sweep": .7, "lamp": true, "four": true},
	{"id": "rounds", "kind": "bandit", "at": [39.0, 106.8], "face": -90.0, "sweep": .5, "lamp": true, "four": true,
		"route": [[39.0, 106.6], [33.6, 109.6], [33.2, 116.0], [38.6, 119.0], [44.4, 117.4], [45.0, 108.4]]},
]
## By the fire they see less of what is outside it; and once you had broken their camp, those who are left look about more.
const DAZZLED := .5
const NERVES := 1.35

## Those they had tied: where, and which way they look. Gil limps.
const TIED := {"gil": [44.2, 114.5, 20.0], "marl": [44.2, 110.6, 20.0]}
## How long a knot takes you, beside them; move away and you begin again.
const KNOT := 2.2
const LIMP := .72
## How much of what they would see of you they see of whoever goes with you.
const THEM := .75
const ABOARD := 210.0
const HOME := 170.0
## Their boxes, with the irons in them and the table of tides.
const BOXES := [42.6, 112.5]

## The barge comes with the water: seconds of low tide left when you begin, a word before it turns, and its way in.
const TURNS := 185.0
const WARNS := 40.0
const BARGE_WAY := [[84.0, 103.6], [76.0, 107.4], [67.4, 112.6], [60.6, 116.4], [55.6, 114.6], [52.4, 113.4]]
const BARGE_SPEED := 82.0
const LANDING := [50.4, 113.2]
const BARGE_LIGHT := [300.0, .8, "#ffc98a"]
const HANDS := ["bandit", "thug"]
const WAITS := 26.0

## The fire: squares a second through the reeds, how far it jumps, how long each burns, what it does to you (share of your health a second),
## and how long those who are tied last once it is beside them.
const SPREAD := .82
const JUMP := 3.2
const BURNS := 5.5
const HURTS := .16
const TIED_LAST := 7.0
const LIGHTS := ["fire", "lightning"]

## Reeds round you: how near and how many hide you. Running in them shakes them, and so does wading.
const HIDE := 46.0
const HIDE_BY := 2
const SHAKE := 300.0
const WADING := 165.0

## The way out along the causeway, the evening after: along it, in squares.
const WALK_YOU := 47.6
const WALK := {"tilde": 54.2, "gil": 55.0, "nessa": 52.9, "perkin": 52.0, "marl": 56.8}
const STANDS := {"sanna": [94.6, 70.4], "abel": [95.2, 72.4], "wystan": [98.6, 76.0]}
## Who ends in the water: where, where the current takes them, and how long they last.
const WATER := [[[100.9, 78.8], [100.6, 79.2], 26.0], [[101.4, 80.2], [100.4, 79.7], 34.0], [[100.4, 80.8], [96.6, 81.4], 38.0]]
const HAND := 104.0
## (once, and only once, something puts ice under whoever is going down)
const HELD := 20.0
const LANTERNS := [44.0, 47.4, 50.6, 57.6, 61.0, 64.6, 68.2, 72.0]

## The boat somebody hid.
const HEAP := [14.9, 115.2, 70.0]

const XP := 340
const WORD := {"quiet": 16, "fight": 13, "lost": 4, "fire": 6, "deal": 6}
## What asking the chief for one of them costs you among the outlaws.
const EVEN := 14
const SHARE := .5

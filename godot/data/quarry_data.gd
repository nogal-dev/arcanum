class_name QuarryData
## Greystone Quarry's people and the barrier they hold (v0.117, docs/zona-cantera-misiones.md; world/quarry.gd): places and
## numbers. Places in squares; words are in QuarryWords, what they do in a fight in MateData.

const T := 48.0
const ZONE := "quarry"
const QUEST := "mouths"
## The creatures' three mouths, in the order the map gives them (zones/quarry.json, "quest"), and which packs live off each.
const MOUTHS := ["west", "north", "east"]
const PACKS := {"west": [3, 6, 11, 12, 13], "north": [14, 15], "east": [8, 9, 10, 16, 17]}
## Once the barrier is down at the pit's ramp nothing lives on the two high steps but beyond the falls (that is pack 18).

## Those who hold it: where each stands, by barrier, and which way they look (degrees).
const PEOPLE := ["thora", "dunstan", "jory", "berit", "ansel", "roald", "merrin", "aila"]
const POSTS := {
	1: {"thora": [90.8, 102.2, -110], "dunstan": [94.4, 103.6, -120], "jory": [84.6, 101.4, -80], "berit": [95.8, 106.4, 170], "ansel": [88.0, 104.4, -90],
		"roald": [80.0, 102.0, 175], "merrin": [79.4, 96.4, 185], "aila": [128.2, 76.6, -90]},
	2: {"thora": [106.6, 36.2, 150], "dunstan": [109.4, 39.8, 170], "jory": [104.0, 33.6, 130], "berit": [94.8, 144.6, 10], "ansel": [97.6, 139.6, 100],
		"roald": [107.2, 42.4, 150], "merrin": [101.0, 31.8, 120], "aila": [110.6, 44.8, 180]},
}
## The way Dunstan takes you up to the barrier, once the trench is clear.
const LEAD := [[98.4, 122.6], [97.4, 118.4], [95.8, 110.8], [93.6, 107.0], [94.4, 103.6]]
const LEAD_WAIT := 250.0
const BY_EAST := [[124.0, 60.0], [128.6, 68.0], [128.6, 76.0], [119.0, 84.0]]

## The barrier. Each piece: its points, which way out is (degrees), and its gates [x, y, wide]. Ends that touch rock go a little in.
const BARRIERS := {
	1: [{"pts": [[76.6, 90.2], [75.9, 97.4], [76.4, 109.2], [77.4, 115.8]], "out": 180, "gates": [[76.2, 104.2, 4]]},
		{"pts": [[83.2, 97.5], [90.9, 99.5]], "out": -76, "gates": [[86.9, 98.5, 4]]},
		{"pts": [[117.4, 72.1], [122.8, 72.5], [141.6, 74.6]], "out": -86, "gates": [[128.6, 73.15, 3]]}],
	2: [{"pts": [[98.2, 32.0], [105.9, 41.8]], "out": 142, "gates": [[102.0, 36.8, 4]]}],
}
const GATE_NEAR := 104.0
## The two gates of the Cartographer (v1047), by how wide they are: what they leave free, and where the frame turns (squares, in the piece).
const GATES := {3: {"free": 1.09, "pivot": [2.13, .34]}, 4: {"free": 2.51, "pivot": [3.34, .34]}}
const GATE_SWING := .45

# ---- the mouths
## While one is open, what comes up out of it when you are near: every so many seconds, up to so many at a time.
const MOUTH_NEAR := 620.0
const COMES := [7.0, 11.0]
const AT_ONCE := 3
## East: a row of oak wedges in the rock over it. What swells them, what only breaks the rock (and how many blows), how long from
## the last wedge to the fall.
const WEDGES := 5
const SWELLS := {"water": 1.0, "steam": .8, "frost": 1.0}
const BREAKS := ["earth", "steel", "fire", "lightning"]
const BLOWS := 7
const GIVES := 2.6
const CRACK_UP := 1.35          # how far behind the lip the rock is
const JORY_SECS := 2.4          # how long he takes with each wedge
## West: a crane left with its block hanging. Its foot and how long its arm is; the angle it was left at, how far it goes round,
## how it gathers way and loses it (radians a second), how near the mark the block has to fall (squares).
## Its picture's arm is four squares long and turns on that point of it (pixels).
const CRANE_ART := {"arm": 4.0, "axis": [99.2, 54.4]}
const CRANE := {"foot": [40.4, 47.9], "arm": 4.2, "rest": -78.0, "from": -100.0, "to": 78.0, "push": .5, "drag": .42, "top": .62, "near": .62}
const CUTS := ["steel", "fire", "lightning"]
const GUST := .38
const FALLS := .5
## North: the gallery is a map of its own (world/burrow.gd).

# ---- taking the barrier down
const START_BACK := 70.0        # the first cart, before the gate
const GAP := 262.0              # between one cart and the next, setting out; and the least there is on the way
const CLOSE := 236.0
const SPEED := [64.0, 64.0, 45.0]
const YOU_PUSH := 84.0
const CREW := [["roald", "merrin"], ["dunstan", "aila"], ["ansel", "berit"]]      # who pulls, who pushes
const STRUNG := 560.0           # the first waits if the last is farther behind than this
const WAIT_FOR_YOU := 640.0
const LET_GO := 210.0           # with a creature this near a cart, whoever takes it lets go
const WAVE_AT := [110.0, 63.4]
const WAVE_FROM := [118.6, 62.6]
const WAVE_TO := [[111.0, 61.2], [104.0, 59.8], [100.8, 58.9]]
const WAVES := [["pebble", "pebble", "spiker", "pebble", "pebble"], ["pebble", "brute", "pebble", "spiker", "pebble"], ["quaker", "pebble", "spiker", "pebble", "brute", "pebble"]]
const BEHIND := ["pebble", "spiker", "pebble"]      # for each mouth badly shut
const WAVE_GAP := 9.0
const WAVE_LONGEST := 34.0      # after the last has come down
const WORSE := .7               # carts of a second try

## A bowl of something hot, once the houses open: seconds of double learning, once a day in each.
const BOWL := 240.0
## The four houses you can go into once the barrier is down: where the pot is and what there is to look at, in squares of each.
const HOUSES := {
	"dunstan": {"pot": [3.5, .5], "look": [6.3, 5.4]},
	"old": {"pot": [4.5, .5], "look": [4.0, 4.4]},
	"thora": {"pot": [3.5, .5], "look": [5.0, .6]},
	"jory": {"pot": [.5, .5], "look": [4.5, 4.4]},
}
const WASHING := [92.3, 141.7, 8]      # Berit's line, out of doors again
## What gets about of you, by the carts that arrived; and your karma for telling Jory it was you who shut their road.
const WORD := {1: 6.0, 2: 8.0, 3: 10.0}
const OWN_UP := 2.0

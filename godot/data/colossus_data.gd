class_name ColossusData
## "A heap of stones", the quarry's third quest (v0.119, docs/zona-cantera-misiones.md §3; world/colossus.gd): places and numbers.
## Places in squares of the quarry, angles in degrees; words in ColossusWords.

const T := 48.0
const QUEST := "pile"
const YOU := [74.8, 46.2]
## Where each one stands: round the heap, that morning; and at the barrier, when it is already up and it has to be tried again
## (or when it was up before anybody came down).
const POSTS := {"roald": [73.5, 47.3, 115], "dunstan": [69.4, 47.2, 45], "merrin": [77.0, 50.4, 185], "thora": [77.6, 47.6, 160], "jory": [76.0, 44.6, 125], "aila": [71.2, 45.4, 85], "ansel": [79.0, 49.2, 175], "berit": [79.6, 46.8, 165]}
const AGAIN := [104.4, 34.6]
const STRIKES := ["roald", "aila", "merrin", "dunstan"]      # who puts the pick in: the first of them who is left
const BEGINS := 560.0      # it starts when you are this near

# ---- its body
const R := 56.0            # what can be hit of it
const FEET := 30.0         # what bumps into things
const PACE := 52.0
const TURN := 1.15         # how fast it turns, radians a second
const RISES := 2.2
const FRONT := .95         # its arms cover this much to each side of where it looks (radians)

# ---- the crack: what each of their stones opens (harder with each wedge in it), what a blow of yours does, and what it takes to
# bring it down on its knees once it is open
const STONE := [.075, .06, .05]
const CHIP := .02
const DOWN_WITH := 1.0
const HELD := 1.1          # a second of a channel, a beam...

# ---- on its knees: for how long, who runs to it with a wedge, how long the wedge takes, and what is left open if it gets up
const KNEELS := 17.0
const WEDGERS := ["roald", "aila", "merrin", "ansel", "dunstan", "thora"]
const DRIVES := 4.0
const WEDGES := 3
const SWELLS := ["water", "steam", "frost"]
const STAYS := .5
const FILL := [73.2, 58.2]      # where the pool is within reach of a bucket
const FILLS := 1.4

# ---- what it does. Each: how long it warns, how wide it lands, how hard; and how often
const FIST := {"t": .95, "r": 72.0, "k": 1.0, "every": 2.3}
const THROW := {"t": 1.35, "r": 62.0, "k": .9, "every": 2.9, "far": 640.0}
const STOMP := {"t": 1.05, "r": 170.0, "k": .8, "every": 7.0, "crowd": 3}
const SWIPE := {"t": 1.35, "r": 66.0, "k": 1.1, "every": 2.7, "first": 1.7}
const FASTER := .13        # with each wedge, that much sooner
const TOO := 1.35          # what lands on them, against what lands on you
const FELL_BY := 2.2       # and on whoever is driving the wedge
const COVER := 34.0        # your shield covers whoever is in the blow, if you are this near or in it
const STAGGER := .5        # a blow this hard stops the arm
const LOOKS_AT := 210.0    # on its knees, it would rather have you if you are in front of it, this near

## They cut stone: how hard they hit and are hit, how often they don't get out of the way, how much sooner it goes for them.
const ARM := .4
const FRAIL := 1.25
const CLUMSY := .42
const BAIT := .8
const RING := 236.0        # how far round it they keep
const SPLITS := 3.0

## Cut blocks lying about, that it picks up: [x, y, turn, picture].
const LOOSE := [[69.6, 53.4, 12, "block-1-1"], [74.8, 55.4, 70, "block-1-2"], [83.6, 50.6, -14, "block-1.5-1"], [86.6, 46.8, 40, "block-1-1"], [73.8, 61.8, 5, "block-1.5-2"],
	[80.8, 57.6, 52, "block-1-2"], [87.6, 57.2, -30, "block-1-1"], [75.4, 42.4, 20, "block-1.5-1"], [85.0, 54.8, 8, "block-1-2"], [66.4, 49.4, -50, "block-1-1"]]
const NEAR_BLOCK := 200.0

## When it is over: they stand round what is left of it.
const AFTER := {"thora": [2.6, -2.9, 125], "roald": [-.6, -3.1, 80], "dunstan": [-3.0, -2.2, 40], "merrin": [3.6, .4, 180], "jory": [1.2, -3.4, 100], "aila": [-3.5, .6, 0], "ansel": [3.8, -1.4, 160], "berit": [4.7, -.4, 175]}
const AFTER_YOU := [1.0, -2.3]
const DAYS := 6.0
const WORD := {true: 14.0, false: 10.0}      # what gets about of you: nobody lost in it, or somebody
const EXTRA := 120

# ---- the quarry at work (world/quarry_works.gd)
## The barrier in front of the mine, and who does what, where.
const BARRIER := [{"pts": [[67.8, 38.2], [69.9, 42.7], [76.4, 43.5], [77.8, 38.0]], "out": 90, "gates": [[73.15, 43.1, 4]]}]
const WORK := {"thora": [97.6, 47.0, 150], "dunstan": [96.4, 55.0, 185], "jory": [84.6, 53.0, 60], "berit": [94.8, 144.6, 10], "ansel": [97.6, 139.6, 100], "roald": [74.0, 47.8, 105], "merrin": [83.0, 47.6, 170], "aila": [144.6, 65.6, 120]}
## Who hits stone, with what in front of them, and how often.
const HAMMERS := {"roald": 1.15, "merrin": 1.5, "jory": 2.1}
const HEARD := 900.0
## Where cut blocks wait to go up, and where they are unloaded: [x, y, turn, picture].
## And in Hollowmere ([x, y, turn, picture, size, whether it stands in the way]).
const ABROAD := [[1142, 752, 6, "stack-1", 1.0, true], [1208, 800, -20, "block-1.5-1", 1.0, true], [1922, 1072, 0, "block-1.5-1", 1.0, false], [1994, 1072, 180, "block-1.5-2", 1.0, false]]
const STACKS := [[93.6, 54.6, 8, "stack-1"], [90.6, 59.8, -10, "stack-2"], [100.4, 45.4, 30, "stack-1"], [147.6, 64.6, 15, "stack-2"], [148.4, 71.8, -8, "stack-1"], [101.4, 122.8, 20, "stack-2"]]

## The incline: from its foot to the stone road; the wagon's speed, how far from it you can get in or call it.
const LINE := [[94.4, 57.45], [97.0, 58.0], [144.8, 68.17]]
const WAGON := {"most": 330.0, "gain": 150.0, "near": 84.0}

## A cart that goes out with stone along the road and comes back empty: its way, how fast, how long it waits at each end, who takes it.
const CART := [[100.6, 137.4], [101.5, 140.0], [103.0, 143.0], [105.4, 145.6], [108.4, 149.4], [112.5, 153.8], [116.6, 157.8], [118.4, 162.6], [119.0, 168.0]]
const CARTER := {"pace": 56.0, "waits": 9.0}

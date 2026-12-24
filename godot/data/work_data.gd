class_name WorkData
## The capital's second quarter, the workshops (v0.99): what moves and sounds there. Where the canals, falls, bridges and
## chimneys are comes with the zone (tools/carto/city.py); here is what is added by hand. Places are in squares (48 units).

const T := 48.0
## The capital's avenue opens when the lamps burn again (the lamps' quest): until then stakes shut it.
const SHUT := "The workshops are closed until the lamps burn again."
const OPENED := "The avenue to the workshops is open."

## What sounds: where, which sound, seconds between one beat and the next, how many beats before it rests, loudness and pitch.
## Each belongs to the terrace it stands on (Workshops.hushed silences them terrace by terrace).
const NOISES := [
	{"at": [31.4, 56.4], "id": "hammer", "beat": .62, "n": 7, "rest": 4.0, "db": 0, "pitch": .72},
	{"at": [103.67, 91], "id": "hammer", "beat": .34, "n": 9, "rest": 6.5, "db": -5, "pitch": 1.25},
	{"at": [68.6, 49.36], "id": "hammer", "beat": .5, "n": 4, "rest": 7.0, "db": -4, "pitch": 1.0},
	{"at": [23.9, 67.89], "id": "hammer", "beat": .28, "n": 6, "rest": 8.0, "db": -7, "pitch": 1.45, "who": "cutler"},
	{"at": [89.54, 78.17], "id": "mallet", "beat": .45, "n": 5, "rest": 5.0, "db": -2, "pitch": .9},
	{"at": [91.49, 56.49], "id": "loom", "beat": 1.0, "n": 9, "rest": 2.6, "db": 0, "pitch": 1.0, "who": "weaver"},
	{"at": [77.04, 38.43], "id": "mallet", "beat": .4, "n": 3, "rest": 9.0, "db": -4, "pitch": 1.1},
	# the masters' saws, on the top terrace
	{"at": [109, 36], "id": "saw", "beat": 1.0, "n": 7, "rest": 4.0, "db": 0, "pitch": .95},
	{"at": [89, 17.6], "id": "saw", "beat": .85, "n": 5, "rest": 5.5, "db": -4, "pitch": 1.15},
	{"at": [86.7, 25.4], "id": "saw", "beat": 1.1, "n": 6, "rest": 6.0, "db": -2, "pitch": .85},
	# the shut mill's stones, if it grinds again (v0.111)
	{"at": [90.81, 44.2], "id": "millstone", "beat": 2.35, "n": 40, "rest": 2.35, "db": 0, "pitch": 1.0, "who": "mill"},
]
## Those that a hand makes, and can stop when you go by; and how long they wait once you have.
const HANDS := ["hammer", "mallet", "saw", "loom"]
const SHUN_REST := 1.6
## Fires that roar: the foundry, the kilns, the glass furnaces.
const FIRES := [[31.4, 56.4], [49.8, 70.6], [55.6, 41.3]]
## How far a fire, a canal and a fall carry, in units.
const FIRE_FAR := 620.0
const WATER_FAR := 520.0
const FALL_FAR := 900.0

## The waterwheels, one below each fall: which fall, on which bank (-1 west, 1 east), and still: the shut mill's, which
## nobody has seen turn for years.
const WHEELS := [{"fall": 0, "side": -1}, {"fall": 1, "side": 1, "still": true}, {"fall": 2, "side": -1}]
const WHEEL_SPEED := .7  # radians a second
const WHEEL_SIZE := 66.0  # units for one square of the Cartographer's wheel
## The Crown's wall stands over the top fall: the water comes out from under it, this far (squares) from the hill's middle.
const CROWN := [118.0, -11.0, 38.3]
const WHEEL_DOWN := 118.0  # how far below its fall it stands

## The dyes that leave the dyers' house down the high canal, from that x on (squares), as [colour, where across the canal (-1 to 1)].
const DYE_FROM := 97.0
const DYES := [["#d8a13a", -.62], ["#b8485e", -.12], ["#5a4fb0", .42]]

## Boats: [picture, x, y, turned (degrees)].
const BOATS := [["barge", 66.6, 84.7, 4], ["barge-iron", 78.2, 93.1, 111], ["rowboat", 57.8, 87.2, 14], ["rowboat", 104.0, 100.2, 86], ["barge", 84.5, 97.0, -70]]

## Where the crane may point, in degrees: over the dock, and back over the quay's edge.
## The ropes of the barge under the crane: from its side to a post on the quay.
const MOORED := [[67.92, 82.65, 69.05, 82.5], [67.62, 86.9, 69.75, 85.0]]
const CRANE_ARC := [150.0, 250.0]
## The fountain in the middle of the basin: how much larger than the Cartographer's, and how far its jets reach (units).
const FOUNTAIN := 1.35
const JET := 33.0       # (its water ends at 43: they fall inside)

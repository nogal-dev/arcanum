class_name WorkData
## The capital's second quarter, the workshops (v0.99): what moves and sounds there. Where the canals, falls, bridges and
## chimneys are comes with the zone (tools/carto/workshops.py); here is what is added by hand. Places are in squares (48 units).

const T := 48.0
## The capital's avenue opens when the lamps burn again (the lamps' quest): until then stakes shut it.
const SHUT := "The workshops are closed until the lamps burn again."
const OPENED := "The avenue to the workshops is open."

## What sounds: where, which sound, seconds between one beat and the next, how many beats before it rests, loudness and pitch.
## Each belongs to the terrace it stands on (Workshops.hushed silences them terrace by terrace).
const NOISES := [
	{"at": [38, 58], "id": "hammer", "beat": .62, "n": 7, "rest": 4.0, "db": 0, "pitch": .72},
	{"at": [104, 90], "id": "hammer", "beat": .34, "n": 9, "rest": 6.5, "db": -5, "pitch": 1.25},
	{"at": [68, 49], "id": "hammer", "beat": .5, "n": 4, "rest": 7.0, "db": -4, "pitch": 1.0},
	{"at": [22, 66], "id": "hammer", "beat": .28, "n": 6, "rest": 8.0, "db": -7, "pitch": 1.45},
	{"at": [98, 80], "id": "mallet", "beat": .45, "n": 5, "rest": 5.0, "db": -2, "pitch": .9},
	{"at": [90, 58], "id": "mallet", "beat": .8, "n": 8, "rest": 3.0, "db": -7, "pitch": 1.3},
	{"at": [72, 34], "id": "mallet", "beat": .4, "n": 3, "rest": 9.0, "db": -4, "pitch": 1.1},
]
## Fires that roar: the foundry, the kilns, the glass furnaces.
const FIRES := [[37.5, 57], [52, 73], [57.5, 37.5]]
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
const BOATS := [["barge", 65.0, 86.6, 14], ["barge-iron", 71.5, 90.5, 70], ["rowboat", 63.4, 80.6, 32], ["rowboat", 104.0, 100.2, 86], ["barge", 84.5, 97.0, -70]]

## Where the crane may point, in degrees: over the dock, and back over the quay's edge.
const CRANE_ARC := [172.0, 262.0]

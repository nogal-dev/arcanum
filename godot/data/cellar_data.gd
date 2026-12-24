class_name CellarData
## The cellar under the shut mill (v0.111, docs/capital-silencio.md): the pump, the crack the sips come up through, and the
## six pipes that take the water to six workshops. Places in squares (48 units), matching tools/carto/halls.py ("mill");
## times in seconds. What they do is in world/cellar.gd; the words, in data/hush_words.gd.

const T := 48.0
const ZONE := "mill"
const LAND := [6.9, 12.4]         # where you land when you jump down
const LADDER := [4.7, 14.0]
const PUMP := [14.24, 9.9]        # (its spout is right over the pipe that goes up)
const PIVOT := [14.56, 9.9]       # what its lever turns on, and how long it is on her side
const LEVER := 1.6
const PUMP_R := 40.0
const STAND := [16.6, 9.9]      # Osanna, at the end of the lever
const REST := [16.6, 11.6]        # and once it stops
const DESK := [19.0, 15.9]
const LEDGER := [20.6, 17.3]

## Where the floor has split, as a line; what your magic finds of it, as circles.
const CRACK := [[11.2, 12.9], [12.2, 13.3], [12.9, 12.8], [13.9, 13.5], [14.9, 13.0], [15.9, 13.6], [17.1, 13.1]]
const CRACK_AT := [[12.2, 13.1], [14.0, 13.2], [15.9, 13.3]]

## The pipes, each with its workshop's mark: the way from the pump, where its tap is, and its basin [x, y, w, h].
const TAPS := [
	{"id": "bell", "pipe": [[13.6, 9.4], [11.7, 9.4], [11.7, 6.9], [7.4, 6.9], [7.4, 5.4]], "tap": [7.4, 6.35], "basin": [6.2, 4.15, 2.4, 1.1]},
	{"id": "glass", "pipe": [[14, 9.2], [14, 5.4]], "tap": [14, 6.35], "basin": [12.8, 4.15, 2.4, 1.1]},
	{"id": "tiles", "pipe": [[14.7, 9.4], [16.3, 9.4], [16.3, 6.9], [20.4, 6.9], [20.4, 5.4]], "tap": [20.4, 6.35], "basin": [19.2, 4.15, 2.4, 1.1]},
	{"id": "loom", "pipe": [[14.7, 10.3], [22.6, 10.3]], "tap": [21.65, 10.3], "basin": [22.75, 9.1, 1.1, 2.4]},
	{"id": "wire", "pipe": [[14, 10.6], [14, 16.6]], "tap": [14, 15.65], "basin": [12.8, 16.75, 2.4, 1.1]},
	{"id": "knives", "pipe": [[13.6, 10.4], [5.4, 10.4]], "tap": [6.35, 10.4], "basin": [4.15, 9.2, 1.1, 2.4]},
]
const TAP_NEAR := 52.0
const TURN := 1.0                 # to turn a tap
const STRAY := 18.0               # how far you may move before you let go of it
const FILL := 1.6                 # until a basin has enough to drink
const DRINKERS := 2               # how many drink at one basin

const BEAT := 3.0                 # a stroke of the pump: she is pumping for her life
const FIRST := 1.2
## How many come up at each stroke, by how many taps are open, and how many there may be at once.
const SPIT := [2, 2, 1, 1, 1, 1, 0]
const MOST := 6
const PLUG := 6.0                 # what a plugged crack holds
const GLOOM := .5
const WATER := Color("#58b7ea")

static func sq0(q: Array) -> Vector2: return Vector2(q[0], q[1]) * T

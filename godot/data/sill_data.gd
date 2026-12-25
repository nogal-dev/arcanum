class_name SillData
## "One single stone", the quarry's fifth quest (v0.121, docs/zona-cantera-misiones.md §5; world/sill.gd): places and numbers. Words in
## SillWords. Places in squares (the gate's in game units), angles in degrees.

const T := 48.0
const QUEST := "sill"
const GATE := "capgate"
const SIZE := Vector2(4, 2.5)          # of the stone, in squares
const NEAR := 62.0

# ---- the gate: where the sill lies (across the way in), who comes to see it, what a stone that walks moves each time you come back
const SILL := Vector2(888, 3216)
const RUSK := Vector2(1072, 3300)
const PALM := 14.0
const FARTHEST := 24
const AWAY := 60.0                     # seconds you have to have been elsewhere
const STACKS := [[1236, 3052, 6, "stack-1", .95], [1330, 3076, -14, "block-1.5-1", .95]]      # stone from Greystone, once more

# ---- cutting it: the bed on the step above the pit; nine wedges along its far side, and what they bear
const BANK := [102.8, 51.0]
const BANK_SIZE := Vector2(5.6, 3.5)
const WEDGES := 9
const GAP := 28.0                      # between one and the next
const WETS := ["water", "steam", "frost"]
const DROP := .36                      # what a spell gives the wedge it touches; and a held one, each time
const TICK := .055
const BESIDE := .34                    # what those beside it get of that
const POURS := 3                       # what a bucket is good for
const UNEVEN := .5                     # with more than this between the driest and the wettest, the crack goes for the wettest
const PULLS := .5                      # and how fast
const HEALS := .22
const TROD := .16                      # what a creature on top of a wedge takes from it, a second
const TROD_NEAR := 40.0
const BARREL := [105.9, 47.0]
## They come to the sound of stone creaking: when, what, and from where.
const COME := [[5.0, ["pebble", "pebble", "spiker"]], [21.0, ["pebble", "spiker", "pebble"]], [38.0, ["brute", "pebble"]], [58.0, ["spiker", "pebble", "pebble"]]]
const FROM := [[108.4, 41.8], [111.6, 57.0], [103.4, 40.6]]

# ---- finding it: six the capital never fetched. [x, y, turn, number, mark, where its crack is (squares from its middle; the sound
## one of the three with an arch and no cross is another each game)]
const STONES := [
	[63.6, 107.2, 7, 27, "arch", -1.5],
	[73.8, 106.4, -5, 30, "wave", 9.0],
	[75.4, 110.7, 4, 31, "arch", 1.55],
	[69.4, 96.5, -6, 28, "arch-cross", .1],
	[79.4, 96.2, 5, 33, "arch", -1.35],
	[81.0, 111.3, -3, 29, "wave-cross", 1.0],
]
const MAYBE := [0, 2, 4]
const RINGS := 2.8                     # how far from its crack a stone sings again
const SINGS := .8
const HALF := .34

# ---- bringing one down: the third of the ring's eight, those in front of it
const QUIET := [19.63, 24.2]
const FELLS := 3
const SHUT := 5                        # from when Berit and Ansel are at it: how far they are thrown
const SHOVE := 420.0

# ---- who is where meanwhile
const POSTS := {
	"jory": [100.2, 48.0, 60], "roald": [106.6, 50.8, 200], "aila": [101.6, 53.9, -80],
	"berit": [20.9, 25.7, 40], "ansel": [18.8, 26.1, 90],
}
const HELPS := ["merrin", "roald", "aila", "jory"]      # who has the chalk: the first of them there is
const CHALKS := [68.6, 104.0, 80]
const BENCH := [104.8, 134.0, 14]
const HOME := [19.9, 26.2]             # where you are when the cart has gone
## With one of the Quiet Ones gone they try the barrier at night again: who is there as you arrive.
const NIGHT := [["pebble", 74.4, 47.4], ["spiker", 71.2, 46.8], ["pebble", 77.6, 46.2]]
const NIGHTS := 300.0

const BREAKS := 3.0                    # days before a cracked one splits
const XP := 90
const KARMA := {"quiet": -12.0, "dust": -4.0, "leave": 1.0}
const BAD := {"quiet": 14.0, "broke": 12.0}
const WORD := 9.0

class_name HushData
## The quarter that goes quiet (v0.111, docs/capital-silencio.md): the three key houses that shut the workshops' water, the
## silence that is left, and the one thump that goes on. Places in squares (48 units), times in seconds.

const T := 48.0
const TURNS := 3                  # turns to shut a key

## The key houses. lvl: the terrace each shuts (the ground's level); at: the middle of its wheel; a: where its beam starts,
## in degrees. The three doors open on the same side, so you come in just behind the beam.
##   top   turns, and its ratchet keeps what you have turned
##   mid   unwinds as soon as you let go, and the bolt that holds it is across the room
##   low   all the water left pushes here: it kicks at every stroke of the thief's pump
const KEYS := [
	{"id": "low", "lvl": 0, "at": [88.0, 87.0], "a": 170.0},
	{"id": "mid", "lvl": 1, "at": [49.0, 35.0], "a": 170.0},
	{"id": "top", "lvl": 2, "at": [103.0, 34.0], "a": 170.0},
]
const RING := 55.0                # how far from the middle you walk
const BEAM := 76.0                # how long the beam is
const OFF := .48                  # how far behind the beam you stand, in radians
const PACE := 98.0                # units a second, walking it round
const HUB := 26.0

## The middle key: how fast it unwinds (turns a second, and how soon it gets there), what holds it and for how long, and
## where its bolt is. Past CATCH turns the bolt can bite.
const UNWIND := 2.2
const UNWIND_GAIN := 1.3
const HOLDS := ["earth", "frost", "plant", "steel", "sand"]
const HOLD := 7.0
const CATCH := 2.4
const BOLT := [50.7, 34.7]
const BOLT_NEAR := 46.0

## The low key: what a kick takes back, in turns, if you push against it, or if nobody holds it; and the rattle before it.
const KICK := .5
const KICK_LOOSE := .25
const RATTLE := .6

## The silence, from the moment the third key shuts: when Madda shuts each kiln, when the doors open, and the first thump.
const KILNS := [1.4, 2.5, 3.6]
const DOORS := [[3.2, "tools"], [3.8, "weaver"], [4.3, "cutler"], [4.7, "potter"], [5.3, "joiner"], [5.8, "dyers"], [6.4, "tanner"]]
const STILL := 2.0                # when those who walk the streets stop
const FIRST := 9.6
const BEAT := 4.2                 # seconds from one stroke of the pump to the next
const DUSK := Color(.05, .07, .17, .47)
## The mill: the middle of the house and its door.
const MILL := [93.0, 46.0]
const MILL_DOOR := [92.5, 48.5]
const HEAR_NOTHING := 3.0         # after you knock
const LIGHT := Color(1, .74, .36)

const LOCKED := "The water keys. Locked."
const KNOCK := "{key}  Knock"
const DROP := "{key}  Drop the bolt"
const TAKE := "{key}  Take hold of the beam"
## What opens for each person at the doors.
const LOOKS := {"tools": "carpenter", "weaver": "elder", "cutler": "villager_f", "potter": "mother", "joiner": "villager", "dyers": "girl", "tanner": "sailor"}

# ---------- the quest around it (v0.111)
const QUEST := "hush"
const JOBS := 2                   # commissions before Orsola tells you anything
const JOBS_FIX := 4               # and before the quarter does what you say
const KARMA := {"seal": -1.0, "truth": 3.0, "osanna": -5.0, "fix": 2.0, "lie": -2.0}
## What word leaves, and where: [zone, kind, how much].
const WORD := {
	"truth": [["capgate", "good", 12.0], ["workshops", "bad", 8.0]],
	"osanna": [["capgate", "good", 5.0], ["workshops", "bad", 7.0]],
	"fix": [["workshops", "good", 16.0]],
}
const HOLE := [94.0, 45.0]        # where the mill's floor gives way
const GUSH := 2.6                 # seconds the water comes out of its door
const FENN_AT := [50.45, 33.6]     # over the lever, clear of the beam
const FENN_HOLDS := 9.0
const ORSOLA_NEAR := 130.0        # she stops you at the last key's door
const SHUN := 360.0               # how near you the tools stop, if you gave them one name

## The yard before the Wheel, with everyone in it: where you stand to be asked, how near Aldith asks, and who is where.
const YARD := [68.4, 59.4]
const ASKS := 175.0
const CROWD := {
	"gate_sergeant": [66.9, 57.7], "wheel_master": [69.6, 55.9], "wheel_apprentice": [71.0, 55.6], "weaver": [65.0, 56.4], "dyer": [66.2, 55.6], "potter": [63.7, 57.9],
	"joiner": [63.3, 59.4], "canteen_cook": [64.0, 61.6], "tanner": [72.2, 56.9], "toolseller": [68.0, 55.2], "bargemaster": [65.2, 63.1], "cutler": [62.0, 58.6], "wiredrawer": [72.9, 58.4], "osanna": [70.6, 57.3],
}
## And the ones with no name here: [who (assets/people/town), x, y].
const EXTRAS := [["founder", 64.6, 58.9], ["glassblower", 60.4, 61.6], ["prover", 71.6, 58.3], ["patternmaker", 62.9, 56.4], ["proof_hand", 73.6, 57.0], ["foundry_lad", 65.0, 60.4], ["villager", 61.2, 60.2], ["villager_f", 64.3, 55.2], ["mother", 61.6, 62.6], ["carpenter", 63.6, 63.6], ["sailor", 66.8, 64.2], ["girl", 60.9, 57.4]]

## If the Wheel mends it: the lamps it puts up along the wall street of the old quarter, in that map's squares.
const NEW_LAMPS := [[31.0, 42.4], [29.8, 47.6], [29.0, 52.4], [28.2, 62.4]]

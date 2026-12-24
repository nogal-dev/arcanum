class_name HushData
## The quarter that goes quiet (v0.111, docs/capital-silencio.md): the three key houses that shut the workshops' water, the
## silence that is left, and the one thump that goes on. Places in squares (48 units), times in seconds.

const T := 48.0
const TURNS := 3                  # turns to shut a key

## The key houses. lvl: the terrace each shuts (the ground's level); a: where its beam starts, in degrees (as if the
## house stood straight; the wheel is in its middle, and what else is in it, in squares of its floor). The three doors open
## on the same side, so you come in just behind the beam.
##   top   turns, and its ratchet keeps what you have turned
##   mid   unwinds as soon as you let go, and the bolt that holds it is across the room
##   low   all the water left pushes here: it kicks at every stroke of the thief's pump
const KEYS := [
	{"id": "low", "lvl": 0, "a": 170.0},
	{"id": "mid", "lvl": 1, "a": 170.0},
	{"id": "top", "lvl": 2, "a": 170.0},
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
const BOLT := [3.3, 1.72]         # (it reaches from the wall to the ring's rim)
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
## The mill, in squares of its floor: its middle and its door.
const MILL := [3.0, 3.0]
const MILL_DOOR := [2.5, 5.5]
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
const HOLE := [4.0, 2.0]          # where the mill's floor gives way (in squares of it), and where you come up from below
const LADDER := [3.4, 3.6]
const GUSH := 2.6                 # seconds the water comes out of its door
const FENN_AT := [3.45, .6]       # over the lever, clear of the beam (in the middle key house)
const FENN_HOLDS := 9.0
const ORSOLA_NEAR := 130.0        # she stops you at the last key's door
const SHUN := 360.0               # how near you the tools stop, if you gave them one name

## The yard before the Wheel, with everyone in it: where you stand to be asked, how near Aldith asks, and who is where.
const YARD := [62.95, 56.89]
const ASKS := 175.0
const CROWD := {
	"gate_sergeant": [62.87, 54.62], "wheel_master": [66.1, 54.94], "wheel_apprentice": [67.37, 55.59], "weaver": [62.22, 52.41], "dyer": [63.66, 52.55], "potter": [60.27, 52.75],
	"joiner": [59.01, 53.66], "canteen_cook": [58.16, 55.8], "tanner": [67.48, 57.36], "toolseller": [65.3, 53.38], "bargemaster": [58.13, 57.72], "cutler": [58.51, 52.22], "wiredrawer": [67.07, 58.96], "osanna": [65.99, 56.66],
}
## And the ones with no name here: [who (assets/people/town), x, y].
const EXTRAS := [["founder", 60.33, 54.09], ["glassblower", 55.37, 53.52], ["prover", 66.13, 58.06], ["patternmaker", 60.6, 51.08], ["proof_hand", 68.5, 58.32], ["foundry_lad", 59.69, 55.51], ["villager", 56.88, 52.95], ["villager_f", 62.44, 51.04], ["mother", 56.6, 54.6], ["carpenter", 57.1, 58.4], ["sailor", 58.68, 59.59], ["girl", 58.42, 50.59]]

## If the Wheel mends it: the lamps it puts up along the wall street of the old quarter, in that map's squares.
const NEW_LAMPS := [[34.7, 28.4], [31.3, 40.5], [29.2, 52.4], [28.4, 63.7]]

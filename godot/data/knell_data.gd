class_name KnellData
## "The drowned bell" (v0.128, docs/zona-marisma-misiones.md §4): places in squares, and the numbers of the towing.

const QUEST := "knell"
const ZONE := "marsh"
const T := 48.0
const XP := 340

## Where it fell: in the nave, on the mud. And the empty casks, round the church.
const BELL := [132.6, 104.2]
const CASKS := [[129.4, 111.0], [138.4, 109.6], [125.0, 102.6], [135.0, 97.4]]
const NEED := 4             # to lift it out of the mud
const FEWEST := 3           # with fewer than these it goes down
const CASK_R := 17.0
const LOOKS := 96.0         # how near you are to look at it, or to tie something on
const MOORED := 420.0       # a boat left this near it stays, tide or no tide

# ---- towing
const REACH := 250.0        # from the boat, to take its rope
const ROPE := 128.0
const DRAG := .42           # how fast you row with it behind you
const FLOATS := .1          # how much water it takes
const STROKE := 2.7         # seconds between one sound and the next, while it moves
const HEARD := 520.0        # how far you see it ring
## What comes to it: after so many squares, so many of these. And what each cask can take.
const COMES := [[12.0, ["tide", "tide"]], [21.0, ["lurker", "tide"]], [31.0, ["tide", "lurker", "tide"]], [42.0, ["lurker", "lurker", "tide"]], [58.0, ["tide", "tide", "tide"]]]
const FROM := 640.0
const CASK_HP := 90.0
const LURES := .28          # they would rather have the bell than you

## Where it can hang: the frame, which way it stands, and the water before it.
const HOMES := {
	"hermitage": {"at": [104.4, 135.4], "turn": 8.0, "land": [110.0, 134.6]},
	"village": {"at": [115.8, 80.6], "turn": -4.0, "land": [121.2, 80.0]},
}
const LANDS := 210.0
## Their window, that looks out on the Archive: (squares) where it is and how it is turned.
const WINDOW := [105.0, 137.95, 8.0]

## Wystan, who rows out to you once it is on its way.
const WYSTAN := 1.2         # seconds after it first floats behind you
const WYSTAN_FROM := 480.0
const ROWS := 230.0

# ---- a boat of your own
const LANDINGS := [[118.8, 76.4], [94.4, 146.6], [204.4, 82.2], [144.6, 108.4], [117.4, 157.0], [152.0, 88.0]]
const FAST := 1.4
const OFF := 620.0          # it is brought where you don't see it
const BY := 1150.0

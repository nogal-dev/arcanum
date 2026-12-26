class_name FlowData
## "The flow" (v0.133, docs/zona-ceniza-misiones.md §1): places, in squares of the Cinder Road, and numbers. The way the lava takes comes
## with the map (tools/carto/ash.py, "ash.flow"); lengths along it are in squares too.

const QUEST := "flow"
const ZONE := "cinder"
const T := 48.0
const XP := 340

## It begins when you come this near the farm.
const FARM := [35.0, 53.0]
const NEAR := 15.0

## How far down the bed it is when you hear it, how fast it goes (squares a second), and how fast it runs into a hollow and
## fills it.
const FROM := 71.0
const SPEED := .62
const OPEN := 1.7           # with its way already settled (an open hollow, or a wall by one), it runs: nobody waits for that
const LAST := 1.6           # and so it does past the last of them
const ASIDE := .9
const FILLS := 7.0
## How wide it is with none, one, two or three of them led aside.
const WIDE := [3.4, 2.8, 2.1, 1.3]
const COOLS := 9.0           # and once it stops, this long until it can be walked on

## The one rule (v0.140): whatever you put across the bed, anywhere, stops it; it piles up against it, backs up the bed, and leaves by the
## lowest way there is. How high each thing stands (1: a good bank of earth); how high it has to be to leave by a hollow, shut or
## opened, and how much more for each square that the wall is below it.
const HIGH := {"earth": 1.0, "sand": .85, "water": .95, "frost": .95, "absorb": .95, "block": 1.1, "stone": .8, "steel": .5}
const ROCK_HIGH := .3
const SHUT := .55
const OPENED := .12
const SLOPE := .03
## The seconds it takes to climb a wall as high as 1, and how much sooner over each one that led it nowhere (there is more and more of it).
const CLIMBS := 14.0
const SOONER := .78
## The nearer the top it has to climb to find its way out, the more of it goes over: from this share of the wall's height, up to so much.
const SLOPS := .68
const SPILLS := .75
const THREAD := .7           # squares a second, that part of it
const COSTS := .25           # with this much of it reaching the farm, it is as if one hollow less had been filled
const TAMED := .32           # what one blow of water or frost takes from it
const APART := 1.7           # two walls nearer than this are the same one
const BED := 2.1             # how far from its middle the bed is still the bed

## Its three hollows, from the volcano's side to the farm's. hand: how it is led there with no more than your hands: the floodgate that
## still shuts the first ("gate"), a block you push across the bed ("block") and the thin wall of an old flow ("crust"). dam: a good
## place for a wall, just below it. The last is theirs: Wenna and Wat have been at it since the morning.
const BENDS := [
	{"hand": "gate", "dam": [92.6, 48.2], "at": [95.9, 50.4], "stand": [98.2, 51.2]},
	{"hand": "block", "dam": [66.6, 49.9], "at": [67.2, 53.6], "stand": [67.2, 55.0]},
	{"hand": "crust", "dam": [53.4, 48.9], "at": [57.4, 51.2], "stand": [59.8, 50.2]},
]
const GATE_SECS := 2.4
const BLOCK := [2.0, 1.0]
const PUSHES := 58.0         # units a second
const HOME_AT := 6.0         # near enough to its place, it slides in

## What shuts the bed: earth and sand at any time; water, frost and the fire drawn out of it, only with the lava there to be cooled.
const DAM := ["earth", "sand"]
const COOL := ["water", "frost"]
const HIT := .25
const HELD := .06
const HOT_FROM := 4.5        # squares before the bend
const THEIRS := .45          # what they have of it when you come,
const STONES := .006         # what they add a second,
const BEST := .85            # and as far as they get by themselves

## Its front, struck: water and frost hold it a moment (so many seconds each, and in all), fire and wind hurry it.
const HOLDS := 2.6
const MOST_HELD := 40.0
const HURRY := 3.0
const HURRIES := 1.9

## Fire creatures come down with it.
const KINDS := ["imp", "imp"]
const COMES := [16.0, 24.0]
const MOST := 4

## What it takes, by how many were led aside.
const ENDS := ["hives", "shed", "door", "held"]

## Where everybody is.
const AT_DAM := {"wenna": [51.4, 51.4, -40.0], "wat": [51.6, 46.6, 40.0]}
## (back to the yard first, and then behind the house, all together, that evening too)
const BACK := {"wenna": [41.0, 51.2], "wat": [40.4, 50.2]}
const YARD := {"wenna": [24.6, 54.4], "wat": [26.6, 55.2], "nell": [19.2, 53.2], "bess": [23.0, 55.4], "bryn": [18.4, 55.8]}
const HAY := [22.7, 50.7]
const FLOOR := [27.0, 48.0]
const STAKES := [47.8, 57.4]
const WAKE := [25.8, 50.2]
const SHED := [22.67, 48.875]
const HIVES := [19.6, 41.6]
const REST := 240.0

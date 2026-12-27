class_name SmokeData
## "The smoke" (v0.135, docs/zona-ceniza-misiones.md §1 and secrets A and E): who lights a fire in a buried village, what is under the rest of it,
## and the year that is missing from the stakes. Places in squares; the houses below are drawn by tools/carto/halls.py ("vega") and vega.py.

const T := 48.0
const QUEST := "smoke"
const ZONE := "cinder"
const BELOW := "vega"
const XP := 260

# ---- above
const NEAR := 150.0                    # from how far off the smoking chimney you can climb down it (its place is the map's)
const OUT := [149.7, 78.2]             # where he sits once he has come out
const POST := [223.4, 47.0]            # the iron post with its rings, by the valley door
const POST_BY := 130.0
const UP := [149.4, 79.9]              # where you come out
const RINGS := 5
const DRY := 1
const DRY_AFTER := 3
const VENT := 6                        # the one spout away from the springs, at the foot of the ledge
const LANDS := [203.6, 18.6]
const STAKE := [205.4, 18.9]           # the missing one, and what is at its foot
const HOLE := [78.9, 57.9]             # and where it should have been

# ---- below
const RUNGS := [4.9, 9.3]
const SPAWN := [5.2, 11.0]
const HE := [9.0, 13.5]
const STOVE := [7.0, 9.6]
const CUPBOARD := [11.45, 13.0]        # against the wall, before the hole
const SLIDES := [10.85, 15.15]         # as far as it goes, to one side and the other
const CLEAR := 1.7                     # and how far is out of the way
const SPEED := 60.0
const ASH := [18.85, 17.6]             # the second way is full of it
const ASH_R := .95
const HIT := .25                       # what a spell takes of it, of those that serve, and each armful by hand
const HANDFUL := .2
const DIG := .45                       # seconds between one and the next
const NAIL := [33.4, 25.35]            # behind the front door
const FIRST := [31.7, 24.6]            # the first stake of all
const LOOKS := {"table": [19.0, 13.6], "tongue": [21.9, 10.6], "marks": [16.6, 21.8], "beds": [22.4, 21.4], "loom": [32.9, 19.5], "first": [31.7, 24.5]}
const BY := 62.0

# ---- the pocket bellows
const PUFF_R := 150.0
const PUFF := 560.0

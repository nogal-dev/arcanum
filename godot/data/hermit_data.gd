class_name HermitData
## "What grows down there" (v0.130, docs/zona-marisma-misiones.md §6): the sea cave under the cliff and who lives in it. Places in
## squares; the cave is carved from here by tools/carto/small.py.

const T := 48.0
const QUEST := "hermit"
const ZONE := "marsh"
const CAVE := "seacave"
const XP := 340

# ---- the cave: its ways, half their widths, and its rooms
const CAVE_SIZE := [36, 54]
const CAVE_WAY := [[18, 12], [18, 21], [12, 27], [14, 35], [21, 40], [18.6, 54]]
const CAVE_WIDE := [2.2]
const CAVE_SIDE := [[13, 30], [25, 28.6]]
const CAVE_ROOMS := [[18, 11.6, 8.6], [12, 29, 4.4], [20, 38.4, 4.6], [18.8, 47, 5.2], [26, 28, 3.2]]
const SPAWN := [18.6, 50.4]
const HALL := [18, 12]
const HALL_R := 7.6                    # how far from its middle he goes
const DRY := [18, 18.6]                # where the water leaves you
const HOLE := [26, 28]                 # under the blowhole
const POOLS := [[10.4, 28, 1.9], [14, 31.4, 1.4], [21.6, 39.6, 1.8], [18, 36, 1.2]]
const GLOWS := [[9.2, 26.2], [15.6, 32.6], [23.6, 41], [16.6, 35], [14.6, 45], [22.6, 46.4], [24, 26.6]]
## Small ones, and what each wears.
const LITTLE := [["lantern", 16.4, 44.4], ["bucket", 21.4, 37], ["helmet", 13.2, 27.4], ["bucket", 23.6, 8.4], ["lantern", 11.8, 15.4]]

# ---- its water: how high the ground is, how high the water comes, and when
const FLOOR := .24
const POOL := .02
const LEDGE := .62                     # under the hole
const TOP := 1.0
const SLOPE := [21.4, 17.4]            # where the ground climbs to the hall
const LOW := .12
const HIGH := .8
const DEEP := .34
const TIDE := {"low": 95.0, "rise": 16.0, "high": 40.0, "fall": 12.0}
const SWEPT := .08
const BREATH := 5.0                    # seconds between two breaths of the hole
const UNDER := 82.0

# ---- him
const FOE := {"hermit": {"id": "hermit", "name": "The hermit", "c": "#d9764a", "r": 40, "sp": 0, "hp": 330, "dmg": 17, "xp": 90, "attacks": [{"el": "water", "form": "strike", "cd": 9.0, "range": -100}]}}
const LEVEL := 6
const SEES := 420.0
const FRONT := 1.25                    # the prow covers this much to each side of where he looks (radians)
const TURN := 1.5                      # how quickly he turns (radians a second)
const AIMS := 1.05                     # before he charges
const RUSH := 620.0
const LONG := 560.0
const WIDE := 46.0
const STUCK := 3.4                     # with the prow in the rock
const RESTS := [1.1, 2.0]
const SNAP_R := 128.0                  # the big claw, if you are on top of him
const SNAP := .7

# ---- the hull (tools/carto/marsh.py hull: 64 pixels a square)
const HULL := [158.8, 158.3, 62.0]
const HULL_AFTER := [121.0, 160.0, 20.0]
const HULL_R := 74.0
const ROPE := 300.0
const DRAG := .34
const REACH := 240.0
const FLOATS := .44                    # how high the water must be for it to come off the sand
const MOUTH := [109.0, 172.0]
const BY_MOUTH := 132.0
const LAND := [113.6, 173.2]
const LANDS := 250.0
const PROW := [112.2, 176.0]           # where he leaves the old one
const OUT := [128.0, 189.0]            # and where he goes
const BLOW := [85.6, 165.4]
const BLOW_YOU := [85.6, 168.4]
const LEDGE_YOU := [110.6, 173.6]
const LOOKOUT := [111.4, 183.0]

# ---- the house he takes, if nobody sees to it (its picture, and what of it is solid)
const NOHOME := [96, 57, 13, 13]
const TAKEN := [102.4, 63.2]

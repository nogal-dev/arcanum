class_name StormData
## "The storm" (v0.146, docs/zona-stormcrag-misiones.md §6 and §7): what La Calma has to be told before it lets you, the three things that
## have to be ready, and the first storm in forty years. What happens is in world/storm.gd (the table and the storm), world/prep.gd (the
## work) and world/basins.gd (the three basins), how it looks in world/storm_art.gd, the words in StormWords. Places are squares of the map.

const T := 48.0
const QUEST := "storm"
const ZONE := "crag"
const XP := {"ready": 900, "late": 350}
const KARMA := {"ready": 14.0, "late": -4.0}
const WORD := {"ready": [16.0, 6.0], "late": [12.0, 5.0]}      # in La Calma, in Hollowmere

# ---- the table
const TABLE := [61.8, 75.4]
const SEATS := {"hesper": [60.0, 74.4], "dagny": [61.2, 73.9], "tove": [62.6, 73.9], "ansgar": [63.8, 74.5], "brill": [63.8, 76.3], "corin": [62.6, 76.9], "mirrie": [61.2, 76.9], "isa": [60.0, 76.4], "wren": [59.3, 75.4]}
const GUEST := [64.4, 75.4]        # Wenna, if she has come up
const NEEDS := 2
## Her field, for a handful of it.
const FIELD := [33.3, 48.0]

# ---- the five nets: their two posts, the hammock each one has been (KiteData.NETS), and the house behind it
const NETS := [
	{"a": [53.0, 57.3], "b": [64.3, 56.5], "was": 1, "house": 2, "wide": [50.0, 66.0]},
	{"a": [25.8, 57.3], "b": [38.7, 57.7], "was": 0, "house": 0, "wide": [23.0, 39.0]},
	{"a": [76.4, 58.5], "b": [86.2, 66.9], "was": 2, "house": 5, "wide": [77.0, 91.0]},
	{"a": [41.0, 56.3], "b": [51.8, 56.3], "was": 3, "house": 6, "wide": [40.0, 52.0]},
	{"a": [67.0, 55.0], "b": [75.3, 55.6], "was": 4, "house": 7, "wide": [66.0, 76.0]},
]
const PULLS := 6.6                 # seconds of pulling with somebody at the other end, and alone
const ALONE := 12.5
const BRACES := ["steel", "plant"] # posts that iron or roots hold don't come down when it blows
const NEAR := 64.0
const PROVES := 3.0

# ---- what has to be tied: four roofs and three bridges, each in two places
const TIES := [
	{"house": 1, "at": [[31.3, 71.8], [30.3, 76.9]]},
	{"house": 2, "at": [[47.7, 74.0], [54.9, 73.1]]},
	{"house": 3, "at": [[60.5, 72.3], [67.5, 72.9]]},
	{"house": 4, "at": [[50.2, 78.2], [56.2, 79.4]]},
	{"bridge": 1, "at": [[69.5, 72.2], [78.4, 71.7]]},
	{"bridge": 2, "at": [[37.7, 73.4], [46.0, 74.6]]},
	{"bridge": 5, "at": [[53.1, 59.9], [64.1, 59.3]]},
]
const WREN := [57.4, 71.0]          # where she looks on from meanwhile
const TIGHTENS := 2.1              # seconds from slack to snapping
const TAUT := [.56, .86]           # let go between these, and it is well tied
const TESTS := 230.0               # how near your wind has to go off to try a knot

# ---- the cave under the village
const HEAP := [21.9, 57.0]
const DIGS := 11.0
const BY_MAGIC := .2
const DIG_BY := ["earth", "steel", "plant", "frost"]
const CAVE := "shelter"
const CAVE_SIZE := [36, 30]
const CAVE_ROOMS := [[10, 9, 5.2], [23, 8.6, 5.6]]
const CAVE_WAY := [[9, 9], [16, 8.6], [24, 9.4], [29, 14.4], [26, 21], [25, 30]]
const CAVE_WIDE := [3.2]
const CAVE_IN := [25.2, 27.2]
const CAPES := [8.6, 5.0]          # the row of them, from here to the right
const BENCHES := [[21.0, 6.2, 0], [25.0, 6.4, 6], [20.6, 11.2, -4], [25.4, 11.4, 8]]

# ---- the three basins (secret C)
const BASINS := [[22.0, 98.2], [18.6, 107.4], [19.6, 115.6]]
const SPILLS := [[[21.8, 99.2], [21.0, 101.0], [20.2, 104.0], [19.0, 106.4]], [[18.7, 108.4], [19.0, 110.0], [19.2, 112.6], [19.5, 114.6]]]
const DOOR := [22.6, 112.6]
const FILLS := .24                 # what one blow of yours puts in the top one; held forms, each second
const FILL_BY := {"water": 1.0, "steam": .7, "fire": .6}
const RUNS := 3.4                  # seconds from one to the next
const ROOM := "eyrie"
const ROOM_SIZE := [22, 20]
const ROOM_ROOMS := [[11, 7.6, 4.8]]
const ROOM_WAY := [[11, 7.6], [11.3, 14], [11, 20]]
const ROOM_WIDE := [2.4]
const ROOM_IN := [11.0, 17.4]
const PAINTED := [11.0, 4.6]

# ---- she flies
const PAN := 1.7                   # the view goes to her; she opens her wings; she falls; nothing; she comes up
const OPENS := 3.2
const FALLS := 5.0
const RISES := 6.6
const GONE := 10.4

# ---- the storm
const YOU := [58.6, 74.8]
const EVERY := 11.5
const WARN := 3.4
const BLOW := 1.7
const FIRST := 7.0
## Whose turn it is: the net it goes for, and whether it leaves a rope of it loose.
const BLOWS := [[0, false], [3, true], [1, false], [4, true], [2, false], [0, true], [3, false], [1, true], [4, false], [2, true], [0, false], [3, false], [1, false], [2, false]]
const WIND := Vector2(-.10, .995)
const PUSH := 250.0
const ELSE := 70.0                 # outside its way
const BEHIND := .16                # behind a net that holds
const REPAIR := 1.7
const FALL := .15                  # you are on a rope tonight: what going over costs
const COMES := 15.0
const FLOCK := [["hawk", "hawk"], ["devil", "devil", "hawk"], ["hawk", "devil"], ["devil", "devil"]]
const FLIES := 3                   # loose things in each blow, at most
const HITS := 1.0

# ---- whoever is missing
const MISSED := 26.0
const LASTS := 105.0
const HESPER := [66.6, 56.6]
const CORIN := [23.6, 59.9]
const HOLDS := 4.2
const STAY := 2.7                  # squares: when it blows they have to have you this near
const SAFE := 3.1

# ---- if nobody was warned
const RUN_YOU := [61.6, 45.0]
const RUN_TO := [61.0, 91.0]
const DOORS := [[27.2, 76.2], [33.4, 72.4], [51.4, 73.6], [63.9, 72.6], [55.3, 73.7], [83.9, 70.0], [46.2, 60.6], [71.7, 59.4]]
const HOMES := {"tove": 6, "corin": 5, "mirrie": 5, "isa": 5, "wren": 3, "dagny": 0, "ansgar": 2, "brill": 4, "hesper": 7}
## The houses it takes, and when; and the bridges that go behind you.
const FALLS_AT := {6: 45.0, 5: 60.0, 3: 72.0, 0: 86.0, 2: 98.0}
const SNAPS := {5: 40.0, 6: 62.0}
const LAST := 36.0                 # Hesper, if she still thinks he is up there
const RUN_ENDS := 135.0

# ---- and then it only rains
const RAIN := 15.0
const OUT := {"wren": [57.6, 72.2], "mirrie": [59.0, 76.6], "isa": [59.8, 77.0], "dagny": [61.6, 74.0], "tove": [55.6, 74.2], "brill": [57.0, 76.4], "ansgar": [63.4, 73.6], "corin": [60.8, 77.6], "hesper": [63.9, 77.9]}
const OUT_LATE := {"wren": [60.0, 90.2], "mirrie": [62.8, 90.6], "isa": [63.6, 91.0], "dagny": [64.8, 90.4], "tove": [58.4, 91.0], "brill": [57.4, 91.8], "ansgar": [59.4, 92.2], "corin": [63.6, 92.2], "hesper": [65.8, 92.0]}

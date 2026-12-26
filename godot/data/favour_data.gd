class_name FavourData
## "The wall" and "The pasture" (v0.136, docs/zona-ceniza-misiones.md §4): one favour of two, each done in one of three ways, and the third
## is to go and ask the others. Places are squares of the Cinder Road's map. What happens is in world/favour.gd, the words in FavourWords.

const T := 48.0
const ZONE := "cinder"
const QUESTS := {"wall": "wallwork", "pasture": "pasture"}
const XP := 380

# ---------------------------------------------------------------- the wall

## Across the gap where the old bed goes through the family's wall; and the other one, slanted, that turns it aside.
const WALL := [[46.6, 45.5], [46.6, 52.8]]
const SLANT := [[53.4, 46.0], [48.4, 54.6]]
const PARTS := 6
const HEAP := [42.6, 47.2]
const THICK := 34.0
## Each stretch: so much of it with a spell, with one that is held, or with the book; and with a stone of yours, Wat's or Nell's.
const HIT := .34
const HELD := .05
const STONE := {"you": .5, "wat": .5, "nell": .25}
const MAKES := ["earth", "steel", "sand", "frost"]
## What treads on it takes this much of it a second.
const TREADS := {"steel": .05, "earth": .12, "stone": .1, "frost": .28, "sand": .34}
const TREAD_R := 58.0
## Creatures come when so many stretches are up.
const WAVES := [2, 4]
const KINDS := ["imp", "imp", "imp"]
const FROM := [61.5, 49.4]
const WAT := [44.4, 46.4]
const NELL := [43.2, 45.6]
const LOADS := 1.1
const PLACE := 74.0

# ---------------------------------------------------------------- the pasture

## The last of the green, between the family's wall and the camp: grey with ash.
const PATCHES := [[49.4, 31.6], [52.8, 34.6], [49.6, 36.6], [56.4, 33.2], [55.8, 37.0], [51.6, 28.4]]
const PATCH_R := 92.0
const JOSS := [58.4, 34.4]
const CLEANS := {"water": .5, "steam": .34, "wind": 1.0, "plant": .5}
const CLEAN_HELD := .07
const BLOWN := .7             # what the wind takes from one, the next one gets
const CLEAN := .22
const FALLS := 11.0           # ash falls on one of them this often,
const FALLEN := .55           # this much,
const KEEPS := {"water": 26.0, "steam": 14.0, "wind": 0.0, "plant": 45.0}      # unless it is still wet, or the grass is new
const EATS := 7.0             # with all of them clean, this long

# ---------------------------------------------------------------- the night

const NIGHT_YOU := [70.2, 40.0]
const DOG := [29.6, 50.6]
const MEADOW := [32.2, 43.2]
const MEADOW_R := 210.0
const FIELD := [33.2, 48.0]
const PACE := 186.0           # how fast they come after you
const NEAR := 330.0           # and from how far; farther than this they stay where they are
const HEARS := 820.0          # how far the dog hears a goat walk, and you run
const GOAT := .13            # a second, for each, beside him
const RUNS := .5
const CALMS := .15
const EARS := [.34, .7]
const EATEN := 5.0
const LAMPS := [[[79.4, 27.8], 300.0, .8, "#ff9a4a"], [[25.4, 53.4], 250.0, .55, "#ffc98a"]]
const COLD := 2400.0          # seconds of play in which the farm has nothing to say to you

# ---------------------------------------------------------------- together

## yours: what goes through your hands before the creatures come; all: what it takes. from: where the camp's (or the farm's) load stands.
## who: [x, y, which way they look], at work; bread: round the loaf.
const WORK := {
	"wall": {"you": [55.6, 50.6], "from": [57.6, 46.6], "loads": [[57.8, 45.4], [60.4, 46.6]], "yours": 4, "all": 8, "came": [66.0, 50.6],
		"who": {"joss": [56.6, 48.0, 180], "tansy": [58.6, 49.0, 180], "odger": [60.6, 48.6, 180], "wat": [49.4, 48.6, 0], "wenna": [48.0, 50.6, 0], "bess": [48.0, 56.2, -60], "nell": [49.4, 57.2, -60]},
		"chain": [[57.6, 46.6], [56.4, 47.4], [54.4, 48.6], [52.4, 49.4], [51.0, 50.4]],
		"loaf": [51.4, 57.2]},
	"hay": {"you": [67.8, 40.4], "from": [66.8, 36.6], "loads": [[65.6, 36.4]], "yours": 4, "all": 8, "to": [70.0, 33.6], "came": [61.0, 43.4],
		"who": {"joss": [70.8, 32.6, 90], "tansy": [72.6, 32.8, 90], "odger": [75.0, 32.6, 90], "wat": [66.8, 38.8, -90], "wenna": [64.8, 39.6, -45], "bess": [63.0, 38.2, 0], "nell": [62.2, 36.0, 0]},
		"chain": [[66.8, 36.8], [67.4, 35.8], [68.4, 34.8], [69.2, 34.2], [70.0, 33.6]],
		"loaf": [65.6, 41.6]},
}
const FIGHTS := {"joss": 2, "wat": 2, "tansy": 1, "wenna": 1}
const FOES := ["imp", "imp", "brute", "imp", "devil"]
const PASSES := 1.05          # one to another, seconds
const LEVEL := 3
const REST := 90.0

## Where the goats winter, once both sides speak; and what stays of that day on each side.
const ORCHARD := [31.0, 40.6]
const SLEDGES := [[40.2, 54.6], [42.8, 55.6]]
const HAY := [69.4, 34.2]

# ---------------------------------------------------------------- the foreman comes down

const MEET := [71.0, 56.0]
const MEET_YOU := [69.0, 60.0]
const ROUND := {"aldous": [71.2, 53.4, 90], "bess": [68.7, 56.2, -20], "wenna": [66.4, 57.2, -30], "wat": [65.4, 54.4, 0], "nell": [66.8, 59.0, -50], "odger": [74.2, 55.6, 200], "tansy": [75.8, 57.2, 210], "joss": [76.2, 54.4, 180]}

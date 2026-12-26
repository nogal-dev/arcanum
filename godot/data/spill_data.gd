class_name SpillData
## "The great night" (v0.137, docs/zona-ceniza-misiones.md §5): places, in squares of the Cinder Road, and numbers. The two beds it can take
## come with the map (tools/carto/ash.py spill, "ash.spill"); lengths along them are in squares too, and times in seconds.

const QUEST := "spill"
const ZONE := "cinder"
const T := 48.0
const XP := 620
const LEVEL := 4

## How wide it is, how much of it there is when the night begins, and how fast it goes: down the valley, and past the fork.
const WIDE := 8.4
const FROM := 3.0
const SPEED := .55
const AFTER := {"camp": .46, "farm": 1.15}
const FILLS := 8.0          # it spreads over what it has come to
const BACK_AGAIN := 6.0     # you fell: it hasn't waited

## Where it can be held: where it leaves the river. How long it stands each time (its own skin, gone black, until it breaks), and what is
## left before it can be done again. By hand there are three heaps of rock, once each.
const NECK := [168.0, 42.4]
const NECK_R := 2.6
const HOLDS := [22.0, 19.0, 16.0, 13.0, 10.0, 8.0]
const REST := 3.5
const COOLS := {"water": .22, "frost": .25, "earth": .2, "sand": .2}
const HELD := .05
const HEAPS := [[161.8, 48.0], [166.6, 48.6], [170.6, 48.9]]
const HEAP_HOLD := 20.0
const HEAP_SECS := 1.5
const BRYN_HELPS := 1.3
const WHISTLES := 7.0       # Odger's mouth, left open, says so this long before

const OVER_IN := 3.0         # and anywhere else, a wall across the bed: it is over it in this long
const BY_BANK := 9.0         # a wall no further than this below the thin bank by the ravine (AshSecretData.BANK) sends it through there

## The fork: the Forge's iron blade, that shuts one bed or the other. By hand, with its wheel; or a bank of earth or sand at either mouth.
const WHEEL := [117.0, 51.0]
const TURNS := 2.2
const MOUTHS := {"camp": [109.6, 40.6], "farm": [108.6, 47.0]}
const MAKES := ["earth", "sand"]
const HIT := .25

## What stands in the gap by the farm, and how long it holds this one.
const WALLS := {"": 0.0, "magic": 7.0, "hand": 14.0, "black": 55.0}

## To wake them: the farm's bell and the camp's horn. From then on they carry out what they have, one thing after another.
const WAKES := {"farm": [30.6, 53.4], "camp": [80.6, 27.4]}
const THINGS := {"farm": ["seeds", "hives", "chest", "door"], "camp": ["glass", "sieves", "sledges", "tents"]}
const EACH := 37.0
const FEW := .55            # with everybody else up at the drain
const PILE := {"farm": [18.0, 60.6], "camp": [66.6, 30.0]}
const HOUSE := {"farm": [[27.6, 51.6], [24.4, 50.8], [30.2, 53.0], [21.8, 45.4], [26.4, 53.6]], "camp": [[78.0, 28.0], [82.6, 24.6], [84.8, 29.6]]}
const FOLK := {"farm": ["wenna", "wat", "nell", "bess"], "camp": ["tansy", "joss", "odger"]}
const SAFE := {"farm": [15.6, 57.4], "camp": [63.4, 33.0]}

const YOU := [162.0, 52.0]
const BRYN := [109.0, 66.0]           # the day before, by the road
const BRYN_FORK := [119.6, 51.4]
const BRYN_NECK := [164.6, 49.8]

## The drain: the rock that has it blocked, who digs and where from, what cools it.
const ROCK := [226.6, 90.2]
const ROCK_R := 1.5
const DIG := {"wat": [224.0, 88.2, 20.0], "joss": [223.6, 90.4, 0.0], "wenna": [224.2, 92.4, -20.0], "tansy": [224.6, 86.4, 40.0], "bryn": [225.0, 94.0, -40.0]}
const ALDOUS := [221.4, 89.0, 10.0]
const BRAVE := {"wat": 1, "joss": 2, "wenna": 1, "tansy": 2, "bryn": 2}
const DRAIN_YOU := [217.6, 90.4]
const HIDES := [219.8, 93.8]
const HIDE_COOLS := 16.0
const COOL_MOST := 30.0
const COOL_HIT := {"water": 4.0, "frost": 4.5, "steam": 1.5}
const DIG_SECS := 480.0               # what it would take one of them alone, with the stone cool and you there
const HOT := .5                       # with the stone hot
const AWAY := .6                      # without you
const LASTS := 46.0
const FOES_FROM := [209.0, 94.6]
const FOES := [["imp", "imp", "imp"], ["imp", "devil"], ["imp", "imp", "devil"], ["brute", "imp"]]
const FOES_EVERY := [22.0, 28.0]
const FIRST := 14.0

## Imps come out of it, wherever you are beside it.
const KINDS := ["imp", "imp"]
const COMES := [17.0, 25.0]
const MOST := 5

## The next morning.
const MORN := {"drain": [42.8, 53.4], "camp": [64.0, 58.0], "farm": [73.0, 33.4], "gone": [64.0, 58.0]}
const TABLE := [42.4, 49.6]
const AT_TABLE := {"wenna": [40.0, 50.6], "wat": [40.8, 48.0], "nell": [42.4, 47.4], "bess": [44.0, 47.6], "odger": [45.4, 48.4], "joss": [45.8, 50.2], "tansy": [44.4, 51.6], "aldous": [39.0, 49.0], "bryn": [38.0, 51.6]}
const NEW_CAMP := {"orchard": {"tansy": [40.6, 37.6], "joss": [42.8, 40.6], "odger": [38.0, 39.4]}, "road": {"tansy": [70.4, 54.4], "joss": [73.6, 55.2], "odger": [68.8, 57.0]}}
const NEW_TENTS := {"orchard": [[39.0, 35.4, -12.0, "#c9a24a"], [43.2, 37.8, 20.0, "#b0604a"], [36.4, 37.0, 44.0, "#76928a"]], "road": [[69.6, 52.0, 8.0, "#c9a24a"], [73.6, 52.6, -16.0, "#b0604a"]]}
const FARM_AT := {"wenna": [70.6, 34.6], "wat": [73.4, 35.8], "nell": [74.6, 32.0], "bess": [70.0, 31.4], "bryn": [68.0, 34.0]}
const BESS_AT := [48.6, 57.6]

const PURSE := 90
## Where somebody of theirs is buried, if it comes to that.
const GRAVE := {"farm": [52.6, 58.6], "camp": [70.8, 58.8]}
const PENS := {"orchard": [44.6, 37.6], "road": [76.0, 57.4]}
## Where the river of lava itself lights the night.
const GLOWS := [[181.5, 46.0], [177.0, 53.0], [176.0, 60.0], [177.4, 67.0], [178.0, 74.0], [175.0, 82.0], [170.0, 92.0], [162.0, 98.0], [195.0, 45.0], [206.0, 47.0], [218.0, 49.0]]

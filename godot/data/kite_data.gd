class_name KiteData
## La Calma's people and "The kite" (v0.144, docs/zona-stormcrag-misiones.md §2 and §3): the bridge over the Galecrag's chasm has been down
## for years, and a girl on the far side has a kite. What happens is in world/kite.gd and world/calma.gd, the words in KiteWords.
## Places are squares of the map.

const T := 48.0
const QUEST := "kite"
const ZONE := "crag"
const XP := 300

## The bridge that is down: its place among the map's bridges, and what it leaves open, cut to the chasm's edge.
const BRIDGE := 8
const GAP := [[56.5, 146.6], [58.6, 146.6], [58.7, 140.2], [56.6, 140.2]]
## Your post, on the south side, and where you stand to pull. Wren on the other side, and where the kite waits.
const POST := [57.4, 147.7]
const STAND := [57.0, 148.8]
const WREN := [55.4, 138.2]
const HOVER := [56.2, 143.2]
const CALLS := 9.0
## Where it may come down.
const SPOTS := [[54.4, 150.2], [60.6, 149.6], [51.8, 151.6], [62.4, 151.0], [57.0, 151.8], [59.0, 150.6]]
## How long it takes to come over, to sink, to be pulled off the ground, and to go back; how it swings; how low and near to catch it.
const COMES := 1.3
const SINKS := 4.6
const SNAG := 2.2
const BACK := 1.5
const SWING := 62.0
const LOW := .5
const CATCH := 66.0
const LEASH := 9.0
const NEW := 4.0      # (another kite, if you burn this one)

## The three pulls: a rope with the string, a hawser with the rope, and the bridge itself, whose boards they lay from the far side.
## How much of each you gain in a second, and how much slips away if you pull while it blows.
const PULLS := [.24, .17, .11]
const SLIPS := .42
## Partway along the boards, creatures come.
const COME_AT := .42
const WAVE := [["devil", 49.6, 150.6], ["devil", 65.0, 150.4], ["devil", 57.6, 154.0], ["hawk", 52.0, 154.4], ["hawk", 63.4, 154.0]]
## Those who come down from La Calma to help, and where they stand.
const HELP := {"ansgar": [58.9, 138.8], "brill": [56.7, 138.6]}
const FROM := [54.0, 133.6]

# ---------------------------------------------------------------- La Calma

## Where whoever isn't in their usual place is: Wren once the bridge is up, and Odo when he has climbed up to sell.
## The children, who go down to Hollowmere some days.
const GO_DOWN := ["wren", "mirrie"]
const WREN_HOME := [59.6, 71.2]
const ODO_UP := [48.6, 75.6]
## What there is to look at or use, and from how near. The nets that broke the wind, now hammocks; the pot; the wall; the baskets.
const NETS := [[30.2, 68.7, 12], [66.3, 75.5, -8], [80.8, 72.4, 20], [41.4, 60.0, -14], [73.6, 60.4, 8]]
## Corin's ropewalk, behind his house: its middle, and how long it is next to how it was drawn. His coils, and Tove's yarn on a bench.
const ROPEWALK := [84.95, 73.3, .8]
const COILS := [[82.9, 71.3, "coil-raw"], [82.2, 70.9, "coil-madder"]]
const YARN := [48.3, 61.6, ["skein-madder", "skein-indigo", "skein-ochre"]]
const POT := [57.6, 74.2]
const WALL := [18.0, 56.6]
const BASKETS := [66.6, 56.8]
const NEAR := 62.0
## A bowl a day: this many seconds of learning and gaining twice as much.
const BOWL := 240.0

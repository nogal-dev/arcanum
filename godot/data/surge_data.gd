class_name SurgeData
## "The great tide" (v0.129, docs/zona-marisma-misiones.md §5): places in squares, and its numbers.

const QUEST := "surge"
const ZONE := "marsh"
const T := 48.0
const XP := 420

## The Archive's window, and how near you have to be for it to begin. How high the sea comes, and how long it takes.
const WINDOW := [178.6, 118.6]
const NEAR := 380.0
const LEVEL := .7
const RISES := 5.0

# ---- the dyke
const DYKE_YOU := [146.6, 37.6]
const BOAT := [147.0, 43.0]
const GAPS := [[137.4, 42.6], [151.0, 39.4], [164.4, 36.2]]
const GAP_R := .95
const DYKE := 80.0             # seconds before the sea gets through by itself
const HOLDS := ["earth", "sand", "frost", "steel", "plant"]
const HIT := .2                # what one of your spells puts in; and a held one
const FLOW := .05
const SACKS := .05             # each second, each of them, if nothing is on top of them
const BOTHER := 190.0
const CREW := ["tilde", "marl"]
const COMES := 13.0            # seconds between those that come in with the water
const KINDS := [["tide", "droplet"], ["lurker"], ["tide", "tide"], ["droplet", "lurker"]]

# ---- those in the water, by the village's posts: where, and how long they last from when you leave the dyke
const PEOPLE := ["nessa", "gil", "corbin", "abel"]
const POSTS := [[107.5, 78.6, 44.0], [114.4, 66.6, 32.0], [120.0, 83.0, 56.0]]
const WARNED := 16.0           # (the monks' bell gives them this much more)
const HAND := 118.0

# ---- the wave
const BOARDS := [99.2, 77.2]    # where she stands
const YOU := [97.6, 74.6]       # and you, on the boards behind
const CROWD := {"sanna": [95.8, 72.4], "tilde": [95.6, 71.2], "marl": [94.6, 71.9], "nessa": [96.0, 70.6], "gil": [94.8, 70.2], "corbin": [95.4, 69.2], "abel": [94.2, 69.0], "wystan": [97.0, 73.4]}
const SEA := [103.4, 78.6]      # where it leaves her
const FREEZES := 3.6
const BIG := 7.4
const HITS := 9.4
const JUMPS := 11.0
const GOT := 14.6
const ENDS := 18.4

## The houses the sea takes, in order: [x, y, half its width, half its height, turned].
const HOUSES := [[111.5, 93.4, 4.4, 3.6, -17.0], [98.0, 89.6, 5.0, 4.2, 31.0], [89.6, 84.8, 4.8, 4.0, -34.0], [107.6, 71.0, 4.9, 4.0, 28.0], [86.2, 67.6, 4.8, 4.0, 33.0], [92.4, 58.6, 4.8, 4.0, 34.0], [75.6, 55.8, 4.6, 4.0, 34.0]]
const EACH := 2

## Where you wake up in the morning, and Sanna.
const DAWN := [94.0, 67.0]
## Inside the Archive, by the door.
const INSIDE := "archive1"
const DOOR := [17.4, 20.4]
const WORD := {"saved": 14, "lost": 8, "dead": 4}

class_name CageData
## Creatures to be taken alive (v0.178, docs/aventureros-encargos-nuevos.md): the guild's papers of kind "alive". It wants them for the pit, where
## whoever tries for a badge has to beat something. The game is world/cage.gd, what is said CageWords. Places in squares of 48.

const T := 48.0
const HURT := .5                # with less of its life left than this it counts as badly hurt
const PAYS := 35                # and that is what it pays then
const CAP := .2                 # no blow takes more of its life than this
const CAP_T := .5               # nor all those that land in so long

## what: the creature. at: where it is. cage, turn: where the cage stands and which way it opens. buckets: full ones, left there.
const JOBS := {
	"hay": {"what": "imp", "at": [38.6, 44.6], "cage": [23.4, 43.6], "turn": .1, "buckets": [[26.6, 41.8], [27.6, 42.1]]},
	"fold": {"what": "pebble", "at": [152.6, 156.4], "cage": [142.6, 159.4], "turn": .2, "buckets": []},
	"trough": {"what": "droplet", "at": [104.6, 34.4], "cage": [112.2, 43.0], "turn": -2.3, "buckets": [[102.8, 36.6], [103.8, 37.3]]},
}
const WAKES := 175.0            # this near it stirs
const DOOR := 62.0              # and this near the cage's middle it is in
const HAND_IN := 92.0           # with it in your arms
const BUCKET := 13.0
const THROWS := 135.0           # how far a bucket reaches

# ---- the salamander in the haystack
const STACK := [40.4, 44.0]
const STACK_R := 52.0
const COOLS := ["water", "frost"]
const COLD := 12.0              # seconds until it is hot again
const WARNS := 3.0              # the last of them, when it begins to smoke
const BURNS := .06              # of your health, if it is in your arms then
const LIGHTS := ["fire", "lightning"]
const DOUSES := ["water", "frost", "sand", "steam"]
const SPREADS := 7.0            # seconds the hay takes to be past saving
const ASH := 14.0               # and until there is nothing left
const HAY := 15                 # crowns the hay costs you

# ---- the sprite among the sheep
const BARE := 4.0               # seconds without a fist: it doesn't defend itself, and you can push it
const PUSH := 98.0              # how fast
const SHEEP := 6
const FOLD := 130.0             # how far round it they graze
const SHY := 66.0               # what comes this near them makes them move
const RUNS := 150.0

# ---- the drop in the trough
const KEEP := 52.0              # how near it comes to you
const HURRY := 78.0             # and how fast
const SPITS := 3.6              # seconds between one spit and the next
const DRIES := .2              # of its life each second on dry ground
const PUDDLES := [[104.6, 34.4, 54], [106.1, 36.0, 48], [109.0, 39.5, 46], [111.7, 42.5, 52]]      # x, y, how wide (units)
const WET := 60.0               # a puddle of yours
const LASTS := 45.0
const REACH := 250.0            # how far from you water makes one

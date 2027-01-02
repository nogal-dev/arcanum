class_name ClashData
## What two orbs of different elements do to each other when they meet in the air (v0.223, docs/cruce-hechizos.md). The element decides, whoever threw which; the rest cross
## without touching. Four pairs so far: the others come as their drawings do. Distances in pixels (48 a square), damage in shares of an orb's 100.

const SQ := 48.0
const PAIRS := ["earth-fire", "steel-earth", "sand-lightning", "wind-fire"]

## The halves of a rock: how far from the cut each one's middle falls (and back, the way the rock was going), how long it takes, and how long it stays.
const HALF := {"apart": .578 * SQ, "back": [.34 * SQ, .45 * SQ], "falls": .42, "lies": .58, "stays": 6.0, "cracks": .4, "goes": .7}
## The glass rod: where it is stuck, from where they met; from when it cuts; how near.
const ROD := {"foot": Vector2(-.56, .8) * SQ, "ready": .34, "stays": 6.0, "near": 7.0, "cut": .3, "stump": .75, "goes": .4}
## The fire that the wind takes round: straight for a bit, round, and let go between these two angles off the way it came from, for this far.
const TURN := {"on": .3 * SQ, "r": .56 * SQ, "secs": .28, "askew": [40.0, 60.0], "far": 3.0 * SQ}
## The rock, red hot: how long it takes, and how long what is left of it is seen.
const HEATS := .16
const SMASHED := 1.75
## The one that throws whatever you choose, from the F1 panel.
const THROWER := {"every": 1.7, "far": 560.0, "dmg": 6.0}

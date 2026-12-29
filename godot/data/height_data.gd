class_name HeightData
## Heights inside one map (v0.68): terraces, cliffs and ramps. Decided with the owner (20 December): a cliff stops you
## walking but not magic; at the edge you stop, and if you keep pushing (or dash) you jump down; falling hurts; being
## higher gives an advantage, to creatures as well as to you. Floors (scenes joined by stairs) are something else.

## How long you push against an edge before you jump down (a dash jumps at once).
const EDGE_HOLD := .4
## Damage of a fall, as a share of maximum health, by how many levels you fall (0, 1, 2, 3, and
## four or more, v0.141).
const FALL := [0.0, 0.0, .15, .35, .6]
## A creature thrown down a single level is hurt too (v0.175), as if it had been thrown against a wall; you jump it for nothing.
const FALL_ONE := .05
## A creature pushed off an edge is stunned a moment on landing (resisted by elites and bosses, as all control).
const FALL_STUN := .6
## How long a fall takes on screen.
const FALL_T := .25
## How fast whoever goes over the lip of a pit comes down its face, to the foot.
const SLIDE := 340.0
## Higher ground, per level above the target (at most MAX_DIFF levels count): more damage, and spells reach farther.
const DMG := .15
const RANGE := .2
const MAX_DIFF := 3

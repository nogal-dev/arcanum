class_name SpoutData
## "The big one" (v0.134, docs/zona-ceniza-misiones.md §3): the springs above the buried village. The great spout has been still for a month,
## because its strength gets out by four small mouths; stop them and it comes back. Who does what is in world/spout.gd, the words in
## SpoutWords. Places are squares of the Cinder Road's map.

const T := 48.0
const QUEST := "spout"
const ZONE := "cinder"
const XP := 300

## Which of the map's mouths (tools/carto/ash.py, VENTS): the great one, the four small ones, and the one that won't have you near.
const GREAT := 0
const MOUTHS := [1, 2, 3, 5]
const SHY := 4

## A mouth hurts and throws whoever is this close to it (in times its radius) while it blows: a share of your health, and how far (squares).
const NEAR := 1.55
const HURTS := .09
const THROWS := 3.4
const FOES := 26.0
## The great one doesn't hurt: it carries you, the way you face, once it is whole again.
const CARRIES := 8.0

## With each one stopped, the others blow so much oftener.
const FASTER := .42
## What holds: a stone from there, carried in your arms; or earth, steel or roots, so much of it with each spell that lands.
const HOLDS := ["earth", "steel", "plant"]
const HIT := .25
const HELD := .06
## Frost holds a moment and then it is spat out.
const ICE := 16.0

## The loose stones of the terrace.
const STONES := [[93.4, 91.0], [96.8, 82.6], [113.6, 79.9], [117.4, 85.2], [110.2, 95.4], [98.6, 95.0]]
const STONE_R := 20.0

const ODGER := [106.6, 79.6]
## The tub in the camp, and how long until its water is hot again.
const TUB := [85.2, 24.4]
const TUB_AGAIN := 240.0
const TEPID := .5

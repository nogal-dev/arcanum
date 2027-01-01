class_name ChickData
## "The mirror" (v0.143, docs/zona-stormcrag-misiones.md §1): the young bird of wind that steals Odo's mirrors, and the five of them
## she has set on the rocks of the pines so that her mother sees she is still there. Who does what is in world/chick.gd, the words in
## ChickWords. Places are squares of the Galecrag's map.

const T := 48.0
const QUEST := "mirror"
const ZONE := "crag"
const XP := 300

## How near Odo's cart (FogScene.cart_at) or the first mirror you must be for her to come.
const COMES := 12.0
const AFTER := 15.0      # seconds after the caravan is out of the fog

## Where she sits in the meadow, one after another, while she makes up her mind about you.
const PERCH := [[104.4, 190.0], [96.6, 190.1], [91.0, 188.4]]
## She lets you be this near while she doesn't know you; running, less. If you go for her, she takes this long to come back; if your
## magic touches her, this long, and she trusts you a little less.
const SHY := 3.4
const RUNS := 6.0
const AWAY := 10.0
const HURT := 26.0
## How near she must be for you to leave her something, and how far you have to step back.
const OFFER := 9.0
const BACK := 3.4
const TRUST := 3
const HAND := 2.0
const BUTTONS := 5

## How fast she flies, and how far ahead of you she goes when she shows you the way.
const SPEED := 330.0
const AHEAD := 6.5
## The way up, from Odo's cart to over the cloud, as you walk it.
const WAY := [[112, 192], [96, 193], [86, 187], [79.6, 182], [78, 178.4], [78, 169.4], [66, 169], [53, 167], [48.4, 162.4], [48.2, 153.8], [53, 151], [57.5, 147.8], [57.5, 139], [54, 134], [48, 130], [46.5, 128.4], [46.5, 119.8], [56, 118.4], [70, 116.4], [80, 112], [81, 109.6], [81, 102.4], [76, 101], [68, 100], [66, 98.4], [66, 91.4]]

## The five mirrors, each looking at the next, and the last at the lip of the cloud (END). off: how far from it you find it turned
## (radians). ill: what is wrong with it. from: the point of the way where you leave it to go to it.
const MIRRORS := [
	{"at": [89.0, 183.0], "off": .7, "ill": "", "from": 2},
	{"at": [58.0, 172.0], "off": -.8, "ill": "branch", "from": 6},
	{"at": [88.0, 160.6], "off": .9, "ill": "fallen", "from": 5, "lies": [85.6, 164.4]},
	{"at": [36.0, 132.0], "off": -.9, "ill": "misted", "from": 14},
	{"at": [85.0, 113.0], "off": .8, "ill": "", "from": 19},
]
const END := [66.0, 95.0]
const R := 27.0
## Turning one: how fast it goes at first and at most (radians a second), how soon it gets there, how near the next the light has to
## fall (squares) and for how long it has to stay there.
const TURN := .05
const TURN_MOST := .42
const TURN_UP := 1.6
const NEAR := 1.3
const STAYS := .45
const WIPES := 1.1

## The light, once the five look at each other: when each thing happens (seconds).
const GAP := 2.0
const EACH := .8
const OPENS := 3.2
const STILL := 2.6
## The path it opens through the cloud: half its width, in units, and how hard creatures are kept off it.
const WIDE := 150.0
const OFF_IT := 190.0
const LANE := 14      # (the point of the way where it begins)

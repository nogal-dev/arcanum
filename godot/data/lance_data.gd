class_name LanceData
## What each element's lance does (v0.176, docs/lanzas-orbes.md). Damage is a share of the lance's own; times in seconds. `reach`: how long it takes to go its
## whole length. `dmg` and `sep`: how the book says its damage, as in NovaData.

const SQ := 48.0
const LONG := 11 * SQ      # (how far a lance goes)
const MOST := 5            # (and how many it goes through)
const HALF := 14.0         # (half its width)
const LEAST := 2 * SQ      # (those that end where you aim never end nearer than this)
## Those that do something at their tip end where you aim.
const TIPS := ["water", "lightning", "light"]

const KINDS := {
	"fire": {"dmg": [1.0], "hit": 1.0, "more": .1, "reach": 1.05, "sway": 48.0, "half": 2.65 * SQ, "mouth": 34.0, "burn": 2.0, "tick": .4, "stay": .15, "after": 2.2,
		"desc": "A dragon of fire that goes from side to side. It grows with everyone it bites, and hits the next one harder; the ground burns where it has been."},
	"water": {"dmg": [.85], "hit": .85, "reach": .75, "after": 1.7,
		"desc": "A jet that carries everyone it hits to where you aim and leaves them there in a heap."},
	"earth": {"dmg": [1.235], "hit": .95, "reach": .7, "lead": 58.0, "stun": .5, "after": 1.5,
		"desc": "A crack runs out along the ground and fangs of rock come up behind it, each bigger than the last. They stun whoever they catch."},
	"wind": {"dmg": [.85], "hit": .85, "reach": .55, "back": .62, "near": 66.0, "after": .3,
		"desc": "Hooks everyone it goes through and brings them back to you."},
	"lightning": {"dmg": [1.05, .45], "sep": "+", "hit": 1.05, "clash": .45, "reach": .22, "pull": .54, "meet": .9, "alone": 4 * SQ, "iron": 6 * SQ, "stick": .5, "after": 1.3,
		"desc": "Charges them one plus and one minus, and a moment later they are drawn together and crash, two by two. One left over flies at the nearest wall, rock or tree."},
	"steel": {"dmg": [.9, 1.65], "sep": "-", "by": [.9, 1.15, 1.4, 1.65], "every": 3 * SQ, "long": [.72 * SQ, 1.2 * SQ, 1.75 * SQ, 2.5 * SQ], "reach": .8, "stand": 4.0, "after": 4.6,
		"desc": "A dagger that comes out bigger from each of three circles: the farther it gets, the harder it hits. It stays stuck at the end for four seconds, and whoever is thrown against its edge is cut."},
	"plant": {"dmg": [.85], "hit": .85, "dose": .15, "doses": 3, "reach": .85, "stay": 5.0, "wide": 20.0, "after": 5.6,
		"desc": "Brambles that stay for five seconds and poison whoever treads on them, more for every second they stand there."},
	"frost": {"dmg": [.9], "hit": .9, "reach": .62, "wall": 1.5, "end": .5, "after": 1.9,
		"desc": "Carries off the first one it hits on its point and leaves it frozen where it stops: three times as long if that is a wall."},
	"sand": {"dmg": [.9], "hit": .9, "reach": 1.3, "from": .25, "eats": 3, "spit": .26, "buried": 2.0, "mouth": 30.0, "after": 2.4,
		"desc": "A sand worm leaps in and out of the ground, swallows up to three and spits them out at the end half buried: for two seconds they can't walk."},
	"steam": {"dmg": [.9], "hit": .9, "stay": .1, "every": .5, "times": 6, "reach": .35, "from": .5 * SQ, "to": 1.5 * SQ, "open": 3.0, "after": 3.5,
		"desc": "Leaves a wall of steam that goes on widening for three seconds and scalds whoever is inside."},
	"light": {"dmg": [.85, .4], "sep": "+", "hit": .85, "flash": .4, "round": 1.5 * SQ, "reach": .3, "after": .6,
		"desc": "Goes through them all and stays standing at the end for eight seconds, with a burst of light as it lands: a great flame that fires three times as hard."},
	"dark": {"dmg": [.85], "hit": .85, "nail": 1.5, "reach": .5, "after": .5,
		"desc": "Nails their shadows to the ground: for a second and a half they can't get away from them."},
}

## Thrown against your blade (docs/choques.md): it cuts, and red hot it burns too. [fair, hard]
const EDGE := [.08, .12]
const EDGE_HOT := [.10, .15]
const HOT := 4.0

## Wind's orb: how long it holds them up, and how hard whatever strikes them there throws them.
const LIFT := .85
const LIFT_HIGH := 1.15
const BLOWN := 620.0
## Sand's orb: from inside its dust (or for a moment after, whoever took it) they miss, this often.
const MISS := {"normal": .5, "elite": 1.0 / 3, "boss": .2}
const EYES := 1.0
const ASTRAY := [.45, .85]

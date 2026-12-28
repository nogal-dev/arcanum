class_name TrapData
## What each element's trap does when it springs (v0.162, docs/trampas.md). Damage is a share of the trap's own.
## A trap sets itself, settles with a jolt, keeps still, and only then springs: never all in one motion.

## Of the time it takes in all (MagicData.TRAVEL.trapArm): when it has opened, and when its jolt is over and it is ready.
const SET := .65 / 1.15
const READY := .75 / 1.15
## One that lies in wait springs this long after somebody treads on it (at least).
const TRODDEN := .15

## blow: when it strikes. again: when it can go off a second time (Afterburst). life: how long there is anything of it to see.
const KINDS := {
	"fire": {"hit": 1.1, "far": .3, "reach": 1.6, "land": .35, "gone": 1.5, "again": .6, "life": 1.7,
		"desc": "Flares up and throws embers all round, which burn whoever was near but outside."},
	"water": {"hit": 1.1, "pull": .15, "blow": .42, "reach": 1.25, "again": .75, "life": 1.6,
		"desc": "Sinks and closes like a drop in a glass, dragging them in, and a column of water shoots up."},
	"earth": {"hit": .85, "land": .15, "air": .62, "high": 1.7, "drift": 330.0, "stun": .7, "again": .95, "life": 1.75,
		"desc": "A rock bursts out of the ground and throws them into the air. They land stunned."},
	"wind": {"hit": .7, "wall": .3, "air": .8, "high": 1.3, "throw": 900.0, "watch": .5, "again": 1.0, "life": 1.05,
		"desc": "A small whirlwind lifts them, turns them round once and throws each one a different way. Hitting a wall hurts."},
	"lightning": {"hit": .3, "times": 3, "every": .45, "hold": 1.0, "again": 1.2, "life": 1.12,
		"desc": "A cage of sparks shakes them three times. While it lasts they can neither walk nor attack."},
	"steel": {"hit": 1.4, "rest": .6, "mid": .4, "again": .5, "life": 1.15,
		"desc": "Blades come up all over it: very hard on the one in the middle, less on the rest."},
	"plant": {"hit": .2, "times": 4, "every": .5, "hold": 2.0, "again": 1.8, "life": 2.35,
		"desc": "Bursts into roots that hold them and squeeze four times. They can't walk, but they can still attack."},
	"frost": {"hit": .25, "ice": .05, "every": .5, "times": 6, "grip": 18.0, "pace": .42, "again": .6, "life": 3.4,
		"desc": "Turns the ground to ice: they slide without being able to stop or turn, and the ice climbs their legs."},
	"sand": {"hit": .13, "times": 5, "every": .4, "pull": 46.0, "again": 1.7, "life": 2.3,
		"desc": "Swallows them slowly toward the middle. They can get out, but it takes them a while."},
	"steam": {"hit": .8, "cloud": .05, "times": 4, "every": .5, "again": .7, "life": 2.8,
		"desc": "A jet of steam, and a cloud where whoever stays hits less hard."},
}
## A creature's is only its blow: what stays of it is seen for a moment and does nothing.
const THEIRS := {"earth": 1.1, "frost": .9, "plant": 1.1, "steam": .7, "sand": .7, "lightning": .45}

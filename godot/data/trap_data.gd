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
	"wind": {"hit": .7, "air": .8, "high": 1.3, "throw": 900.0, "again": 1.0, "life": 1.05,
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
	# (docs/luz-oscuridad.md) calls: how long it draws them in at most, and least; far: from how far
	"light": {"hit": 1.0, "calls": 1.6, "least": .5, "far": 4 * 48.0, "blind": 1.5, "boss": .5, "gone": .55, "again": 2.35, "life": 2.2,
		"desc": "A lit lantern. Those up to four squares away go to it like moths, and when they get there it bursts and leaves them blind for a second and a half. Masters don't go to it, and are blind for half a second."},
	# holds: how long they are down there; comes: how long before they come out its mouth opens under another's shadow
	"dark": {"hit": .8, "holds": {"normal": 1.0, "elite": .6}, "falls": .42, "comes": .5, "jumps": .16, "far": 8 * 48.0, "throws": 260.0, "again": 2.0, "life": 1.9,
		"desc": "A pit of shadow. They fall in, are gone for a second and come out through the shadow of another, crashing into them. With nobody else there, they come out where they fell and their own shadow rises. Masters don't fall in: it counts as three blows for their shadow."},
}
## A creature's strikes once, and what stays of it does what it looks like for as long as it is seen (v0.221, the owner's rule). This long:
const THEIRS := {"earth": 1.1, "frost": 1.5, "plant": 1.1, "steam": .7, "sand": .7, "lightning": .45}
## Under your feet. from: once it is there; until: how long before its end it is no longer much to look at. burn: of the trap's damage, every so often;
## hold: seconds, once; pace: how fast you walk in it; weak: what your hits do from inside; frost: you slide.
const LEFT := {
	"fire": {"from": .35, "until": .5, "burn": .12, "every": .5},
	"frost": {"from": .16, "until": .2},
	"plant": {"from": .3, "until": .25, "hold": .5},
	"lightning": {"from": .1, "until": .1, "hold": .5},
	"sand": {"from": .1, "until": .2, "pace": .5},
	"steam": {"from": .1, "until": .2, "weak": .75},
}

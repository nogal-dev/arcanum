class_name BarrierData
## What each element's barrier does (v0.214, docs/barreras.md, luz-oscuridad.md): you shut yourself in, it stands three blows, and when you open it, it bursts.
## Damage is a share of a normal hit. Distances in the world's units, times in seconds. `dmg`: on opening, and what each blow stopped adds (`blow`);
## `then`: the other rows of the book; `end`: how long after opening there is anything left of it.

const SQ := 48.0
const HIT := 14.0 / 16      # (a normal hit, from the barrier's own base)
const R := 2 * SQ
const REACH := 4 * SQ
const LASTS := 5.0
const RISES := .55
const LEAST := .35          # (it can't be opened sooner)
const BLOWS := 3
const DUE := .3             # (from the last blow until it opens: you see what it does to whoever struck)
const SAME := .2            # (a volley from the same hand is one blow)
const TOUCH := 12.0         # (how near its wall is leaning on it)
const GREAT := 1.4          # (a master's blow this much harder than its own opens it at once)

## What the masteries are worth.
const LONGER := 2.0
const PENT := .25
const WIDE := .25
const THORN := 1.5
const SOONER := 1.5
const AFTER := .4
const LAST_AT := .3
const LAST_EVERY := 60.0

const KINDS := {
	"fire": {"dmg": .9, "blow": .4, "shut": .3, "then": [["Whoever touches it", .3]], "opens": .1, "lap": 1.75, "turn": TAU * 1.12, "every": 1.0, "end": 3.0,
		"desc": "A phoenix's egg. It burns whoever touches it. Opened, the phoenix hatches and flies round you, wider and wider, setting alight all it passes over."},
	"water": {"dmg": .5, "blow": .4, "shut": .25, "pull": .4, "then": [["Whoever is close, each second", .25], ["As it pulls them in", .4]], "every": .4, "near": 40.0, "opens": .62, "throws": 1050.0, "end": 2.6,
		"desc": "A jellyfish. It stings whoever comes close and numbs their arm: they attack half as often. Opened, it pulls them all in and throws them out."},
	"earth": {"dmg": 1.0, "blow": .3, "opens": .55, "walk": 1.75, "far": 6 * SQ, "aside": 620.0, "half": 92.0, "end": 1.4,
		"desc": "A tortoise of stone. Nothing gets through, however many blows, but you can't cast inside. Opened, it walks off where you aim with you on top, and tramples whoever is in the way."},
	"wind": {"dmg": .6, "blow": .3, "slow": .5, "reach": 5 * SQ, "opens": .5, "end": 1.3,
		"desc": "A bell with no air. There is no wall, but what they throw drops to the ground, and whoever walks in goes at half the pace and can't cast. Opened, the air rushes back and crashes them all together."},
	"lightning": {"dmg": .6, "shut": .3, "bolt": .6, "then": [["Whoever is close, each second", .3], ["One bolt for each blow", .6]], "every": .4, "near": 40.0, "opens": .4, "bolts": [.32, .52, .72, .92, 1.12], "end": 1.9,
		"desc": "A ball of plasma. Its bolts go to whoever comes close, and each blow it stops lights one more inside. Opened, it bursts, and then those bolts go off one by one."},
	"steel": {"dmg": .8, "blow": .3, "shut": 0.0, "stun": .5, "beside": 40.0, "daze": 1.0, "reach": 5 * SQ, "opens": .55, "again": .55, "end": 3.3,
		"desc": "A huge bell. Whoever strikes it is stunned for half a second, and so are those beside them. Opened, it tolls and stuns everybody for a second."},
	"plant": {"dmg": .8, "blow": .3, "slap": .4, "heal": .03, "then": [["Each second, while it stands", .4]], "opens": .62, "sweep": .62, "knock": 760.0, "stands": 6.0, "slaps": 3.1 * SQ, "trunk": 40.0, "end": 8.3,
		"desc": "A hollow oak. Inside it you heal 3% a second. Opened, its branches sweep them all away, and it stays there for six seconds striking whoever comes near."},
	"frost": {"dmg": .6, "shut": .4, "then": [["The block it gives back", .4]], "opens": .4, "blocks": 12, "far": 6 * SQ, "slides": 1.15, "most": 2, "back": 380.0, "ice": 3.0, "end": 2.4,
		"desc": "An igloo. For each blow it gives a block back to whoever struck. Opened, all the blocks it has left come sliding out, two for each enemy at most, and the ground stays frozen."},
	"sand": {"dmg": .7, "tower": .4, "then": [["Each tower", .4]], "knees": 1.0, "opens": .35, "falls": .42, "long": 2.35 * SQ, "buried": 1.0, "end": 3.6,
		"desc": "A castle of wet sand. Each blow raises a tower on that side, and whoever struck sinks to their knees for a second. Opened, each tower falls on whoever raised it and buries them."},
	"steam": {"dmg": .7, "more": .25, "then": [["Each further touch", .25]], "back": 360.0, "opens": .3, "times": 8, "each": 2, "leg": .235, "seeks": 9 * SQ, "end": 1.4,
		"desc": "A balloon of sewn cloth. They bounce off it. Opened, it goes whizzing about by itself, scalding whoever it touches: eight bounces, and two more for each blow."},
	"light": {"dmg": .8, "blow": .3, "shares": .5, "rays": 3, "most": 7, "opens": .35, "end": 1.7,
		"desc": "A diamond. Each blow comes out on the other side as three rays, which share out half of what you would have taken. Opened, seven rays, one for each enemy."},
	"dark": {"dmg": .6, "most": 6, "flies": .5, "bites": 3.0, "ticks": 6, "heal": .02, "more": .01, "opens": .1, "end": 4.5,
		"desc": "A thousand bats. Blows go through you without hurting, and darken the shadow of whoever struck. Opened, they fly off to bite up to six enemies and bring you back life."},
}
const PER_BLOW := "Each blow stopped adds"

class_name ChainData
## What each element's chain does from one enemy to the next (v0.183, docs/cadenas.md, luz-oscuridad.md). Damage is a share of a normal hit (an orb's), distances in
## the world's units, times in seconds. `dmg` and `sep`: how the book says its damage. `leg`: how long it takes over a usual distance (LEG); `gap`: how long it
## stops at each; `one`: what changes when there is only one of them.

const SQ := 48.0
const HIT := 14.0 / 13.0      # (a normal hit, from the chain's own base)
const ROCK := 1.3             # (what every hit of earth does more)
const MOST := 3               # (how many it touches, before mastery)
const LEG := 2.7 * SQ
const NEAR := 160.0           # (from where you aim to the first, and from one to the next)
const FROM_YOU := 320.0
const OVER := 1.15            # (Overcharge, each jump)

const KINDS := {
	"fire": {"dmg": [.45, .9], "sep": "+", "leg": .26, "gap": .05, "wait": .3, "blast": .9, "more": .2, "blow": [55.0, 70.0], "after": 1.2,
		"desc": "A spark runs from one to the next and leaves a lit fuse behind it. Where it ends it blows up, and harder the more it has jumped."},
	"water": {"dmg": [.55, .3], "sep": "+", "fast": 270.0, "knock": .3, "alone": 2 * SQ, "after": 1.4,
		"desc": "A wave that strikes one and carries it into the next, and both into the third, until they are all in a heap. One by itself is swept away from you."},
	"earth": {"dmg": [1.1, .6, .3], "sep": "-", "fast": 336.0, "crack": .08, "r": [21.0, 14.0, 9.0], "whole": 27.0, "after": .7,
		"behind": 1.5 * SQ, "stone": 22.0, "apart": 32.0, "falls": .5, "stays": 6.0,
		"desc": "A boulder that breaks in two with every blow: one, two, four. If there is only one enemy, both halves stay behind it for six seconds: something to throw it against."},
	"wind": {"dmg": [.45], "leg": .27, "gap": 0.0, "passes": 3, "early": .4, "late": .32, "after": .3,
		"desc": "A curved blade of air that comes back to your hand. Press again as it reaches you and it flies once more for nothing, up to three times."},
	"lightning": {"dmg": [.45], "leg": .02, "gap": .1, "jumps": 8, "same": 3, "alone": 1.0, "after": .6,
		"desc": "The one that jumps the most: eight times, and it may come back to somebody it has already struck, three times at most. One by itself takes it all at once."},
	"steel": {"dmg": [.4, .7], "sep": "+", "leg": .2, "gap": .07, "alone": 1.1, "holds": 3.0, "half": .5, "far": 12 * SQ, "after": .7,
		"desc": "A real chain with barbs, that stays in them. Press again and you tear it out of all of them at once. Leave it three seconds and it comes away by itself, for half."},
	"plant": {"dmg": [.3], "each": .25, "lasts": 5.0, "leg": .34, "gap": 0.0, "to": 2, "brush": 9.0, "after": .6,
		"desc": "Ivy that takes hold of one and sucks it dry for five seconds. Whoever brushes against it catches it too, and if it dies, the ivy leaps to the two nearest."},
	"frost": {"dmg": [.6], "leg": .34, "gap": .07, "slow": [.7, .5], "for": 2.5, "freezes": 1.5, "alone": .35, "alone_for": 3.0, "after": .9,
		"desc": "The cold grows with each jump: each is slower than the last, and the final one freezes. One by itself is left very slow."},
	"sand": {"dmg": [.6], "leg": .24, "gap": .05, "lasts": 6.0, "ghost": 1.4 * SQ, "own": 1.5, "after": .6,
		"desc": "A mirage: each of them takes the next one for you, and its next blow is for that one. One by itself, or a master, strikes at the air."},
	"steam": {"dmg": [.4, .7], "sep": "+", "leg": .24, "gap": .05, "lasts": 4.0, "blow": 56.0, "to_next": .3, "most": 2, "after": .7,
		"desc": "It swells them up with pressure for four seconds. Hit one with anything and it bursts, and sets off the rest."},
	"light": {"dmg": [.6, .4, .45], "sep": "+", "leg": .24, "gap": .05, "lasts": 3.0, "shuts": 5 * SQ, "flat": 24.0, "half": 6.0, "after": .35,
		"desc": "Threads of light from where you stand to one enemy, and on to the next, that burn whoever crosses them. If they close a figure, all of it lights up."},
	"dark": {"dmg": [.45], "leg": .26, "gap": .05, "lasts": 4.0, "shares": .3, "after": .4,
		"desc": "Ties their shadows together for four seconds: whatever you do to one, the others feel a third of it. One by itself is tied to its own shadow, which rises against it."},
}

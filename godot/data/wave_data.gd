class_name WaveData
## What each element's wave does to the ground it goes over (v0.211, docs/olas.md, luz-oscuridad.md). Damage is a share of a normal hit. Distances in the world's units, times in
## seconds. `dmg` and `sep`: how the book says its damage. `half`: half its width; `reach`: how long it takes to go its whole way; `after`: how long there is anything to see of it then.

const SQ := 48.0
const HIT := 14.0 / 18.0      # (a normal hit, from the wave's own base)
const LONG := 300.0           # (how far it goes)
const START := 24.0           # (and how far before you it begins)
const STEP := 6.0             # (its way is kept in steps this long)
const DEEP := 14.0
const LEAST := .28            # (squeezed between two walls, never narrower than this share)
## Seeking: how far it looks, how much to either side, and how tight it turns (the radius never gets under this, or it would fold on itself).
const SEEK := {"near": 7 * SQ, "cone": 1.25, "bend": 1.75 * SQ}
const REBOUND := .6

const KINDS := {
	"fire": {"dmg": [.9, .4], "sep": "+", "half": 1.45 * SQ, "reach": 1.15, "burns": 3.0, "edge": 13.0, "again": .7, "after": 4.3,
		"desc": "A wide flare that leaves its two edges burning for three seconds: a corridor nobody gets out of without being burnt."},
	"water": {"dmg": [.7], "half": 1.45 * SQ, "reach": 1.35, "near": 2.1 * SQ, "after": 1.5,
		"desc": "Carries them all to the end and breaks there. Press again when it is near and you ride it. It doesn't climb steps or cross chasms."},
	"earth": {"dmg": [.5, 1.4], "sep": "-", "half": 1.95 * SQ, "from": .3, "reach": 1.35, "down": .5, "after": 2.5,
		"desc": "It starts small and gathers rocks as it goes: the farther away they are, the wider it is and the harder it hits. At the end it knocks them down."},
	"wind": {"dmg": [.7], "half": 1.5 * SQ, "reach": 1.1, "turn": 3.0, "throw": 430.0, "after": .55,
		"desc": "A blast of wind that turns toward where you aim as it goes, and sweeps them that way."},
	"lightning": {"dmg": [.65], "times": 4, "rows": [[1.0, .55, 2], [2.6, 1.05, 3], [4.3, 1.6, 4], [6.1, 2.15, 5]], "first": .08, "every": .3, "warn": .3, "round": .55 * SQ, "half": 2.15 * SQ, "reach": .98, "after": 2.0,
		"desc": "It doesn't run along the ground: four rows of bolts fall, each farther and wider. Whoever runs straight away from you takes several."},
	"steel": {"dmg": [.8, 1.6], "sep": "-", "half": 1.5 * SQ, "forge": .62, "reach": .4, "after": 1.35,
		"desc": "A great scythe's blade, and nothing else. The less life they have left, the harder it hits; if it kills somebody, you can cast it again at once. Masters don't give it back."},
	"plant": {"dmg": [.25, .6], "sep": "+", "half": .86 * SQ, "from": .25, "fast": 3.6 * SQ, "holds": 3, "life": 4.0, "every": .5, "reach": 4.0, "after": 1.1,
		"desc": "A ball of brambles that rolls by itself: a tumbleweed. It bounces off walls and rolls up to three of them, until it bursts four seconds later."},
	"frost": {"dmg": [.7], "half": 1.5 * SQ, "reach": 1.25, "stays": 5.0, "pace": {"normal": 1 / 3.0, "elite": .55, "boss": .7}, "freeze": 1.5, "after": 6.0,
		"desc": "Leaves deep snow for five seconds: they wade through it at a third of their pace, and there your frost freezes them in half the time. It doesn't slow you. Fire melts it."},
	"sand": {"dmg": [.65], "half": 1.5 * SQ, "reach": 1.9, "stays": 6.0, "back": 1.5 * SQ, "front": .42 * SQ, "least": .35, "climb": .22, "after": 6.7,
		"desc": "A dune that walks. Press again and it stops there; it stands for six seconds, and you can climb it: from above you hit harder and reach farther. They can hardly climb."},
	"steam": {"dmg": [.35], "half": 1.6 * SQ, "deep": 1.38 * SQ, "life": 6.0, "every": .5, "drift": 1.1 * SQ, "opens": .55, "lost": 1.5, "reach": 6.0, "after": .7,
		"desc": "A bank of fog that goes at your pace for six seconds and scalds whoever is inside. While you are in it they can't see you and strike blindly, even if you attack."},
	"light": {"dmg": [.8], "half": 1.6 * SQ, "behind": 1.6 * SQ, "reach": 1.3, "heals": .05, "after": .55,
		"desc": "Dawn is born behind you. As it goes by it heals you and yours 5% and clears what is on you; then it goes on to them."},
	"dark": {"dmg": [.65], "half": 1.6 * SQ, "reach": 1.2, "fear": 2.0, "rest": 6.0, "boss": .9, "after": .75,
		"desc": "Nightmares come along the ground with their arms out, and for two seconds whoever they reach runs from you. Masters only step back."},
}

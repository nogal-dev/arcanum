class_name OrbitData
## What each element's orbit does while you hold it, and when you let go (v0.186, docs/orbitas.md, luz-oscuridad.md). Damage is a share of a normal hit, by the
## second unless it says a blow. Distances in the world's units, times in seconds, turns in radians a second.
## `dmg` and `sep`: how the book says its damage. `r`: how far from you it goes round; `size`: how big what goes round is. `after`: how long there is anything to see once you let go.

const SQ := 48.0
const HIT := 14.0 / 9.0      # (a normal hit, from the orbit's own base)
const INNER := 16.0          # (whoever has got inside the ring is touched too, from here on)
const SATELLITE := 1.25      # (one more, where they can't be counted)
const OUTER := 1.55          # (Gemini's second ring, that goes the other way)
const OUTSIDE := ["fire", "water", "wind", "steel", "plant", "light"]      # (who has it; the others have twice as many in the same one)
const COPY := .35            # (what your shadow repeats)

## With the Seeking rune (v0.188, OrbitSeeker): how far it goes for them; fire: how far round him, how fast; water: how much more, for the time it isn't there; earth: how near you it comes; wind: how long a gust takes,
## how often there is one, how often for the same; steel: how long a stab takes, and between one and the next when let go; plant: how long a stem takes, and how often;
## frost: how fast the full one rolls, and how long between two; sand: the second circle; steam: how much quicker; light: how fast it circles, how often it burns; dark: how near.
const SEEK := {"reach": 3 * SQ, "far": {"sand": 4 * SQ, "lightning": 6 * SQ, "steam": 6 * SQ}, "round": .66 * SQ, "flies": 5.6 * SQ, "floods": 1.35, "close": 1.08 * SQ,
	"gust": .74, "gust_every": .52, "gust_each": 1.3, "throws": 520.0, "stab": .5, "shares": .075, "stem": 1.05, "stem_every": 1.5,
	"rolls": 4.6 * SQ, "full_every": 2.0, "second": 1.2 * SQ, "hurries": 1.37, "circles": 3.6, "sears": .44, "arm": .86 * SQ, "copies": .3}
const SEEK_SAYS := "The ring stays with you, and what goes round goes out to them and comes back, each element in its own way."

const KINDS := {
	"fire": {"dmg": [.45, 1.0], "sep": "-", "r": 1.3 * SQ, "size": 11.0, "turn": 3.1, "from": 3, "most": 8, "loses": 1.0, "after": .4,
		"desc": "It feeds on those it hits. It begins with three balls and each blow adds one, up to eight. After a second without hitting anybody it starts to lose them."},
	"water": {"dmg": [.6], "r": 1.66 * SQ, "sway": .48 * SQ, "size": 23.0, "turn": 2.15, "tide": 2.0, "every": .4, "push": 1150.0, "after": .55,
		"desc": "It rises and falls like the tide. As it opens it pushes them away, and as it comes back it drags them toward you."},
	"earth": {"dmg": [.9], "sep": "", "r": 1.55 * SQ, "size": .7 * SQ, "turn": TAU / 1.5, "again": .9, "throw": 520.0, "after": .85, "blow": true,
		"desc": "A single rock, huge and slow. It throws whoever it catches and cuts short what they were doing."},
	"wind": {"dmg": [.3, .85], "sep": "-", "r": 1.3 * SQ, "size": 15.0, "turn": [2.6, 8.0], "every": .3, "push": 210.0, "after": .4,
		"desc": "The only one you can keep up while you run. The faster you go, the faster it turns and the harder it hits, and it pushes them out of your way."},
	"lightning": {"dmg": [.75], "r": 1.14 * SQ, "size": 9.0, "turn": .8, "sparks": 5, "reach": 4 * SQ, "out": .07, "stays": .1, "back": .42, "rests": .41, "after": .3,
		"desc": "Five sparks that leap by themselves at whoever is after you, up to four squares away, and come back. They share themselves out."},
	"steel": {"dmg": [.35, .35], "sep": "+", "r": 1.28 * SQ, "size": 8.0, "turn": 2.5, "long": .98 * SQ, "every": .5, "most": 8, "claps": 3, "flies": 14 * SQ, "far": 8 * SQ, "stuck": 4.0, "after": .3,
		"desc": "It forges a sword every half second, up to eight, and they cut as they turn. Let go and they all fly to where you aim: each does as much again."},
	"plant": {"dmg": [.5], "r": 1.26 * SQ, "size": 14.0, "turn": 1.75, "flowers": 5, "fruit": 1.5, "lasts": 5.0, "heals": .02, "after": .5,
		"desc": "Where its flowers hit, a fruit falls. Walk over it and it heals you 2%; if they tread on it, they crush it."},
	"frost": {"dmg": [.3, 1.4], "sep": "-", "r": 1.34 * SQ, "size": [.15 * SQ, .5 * SQ], "turn": 2.6, "balls": 3, "fat": 3.0, "again": .25, "freezes": 1.5, "after": .7, "blow": true,
		"desc": "Snowballs that grow while they hit nobody. In three seconds they are full, and whoever a full one hits is frozen."},
	"sand": {"dmg": [.5], "r": 2.35 * SQ, "size": 9.0, "turn": 1.35, "opens": .85, "every": .4, "slow": 1 / 3.0, "after": .55,
		"desc": "Inside the circle, time goes slowly for them: their steps, their attacks and the spells that come in. Not for you."},
	"steam": {"dmg": [.55, .35], "sep": "-", "r": 4 * SQ, "size": 12.0, "turn": 1.95, "goes": 1.42 * SQ, "arms": 2, "after": .7,
		"desc": "They don't stay beside you: they open out in a spiral, growing, until they come undone four squares away."},
	"light": {"dmg": [.3, .1], "sep": "+", "r": 1.42 * SQ, "size": 10.0, "turn": 1.5, "from": 3, "most": 8, "calls": 6 * SQ, "flies": .62, "costs": 20.0, "heals": .01, "after": .4,
		"desc": "Three flames go round with you, and call those on the ground. Each one adds its own. They heal you, and stay where you let go. Lighting it costs 20 mana."},
	"dark": {"dmg": [.45], "r": 1.24 * SQ, "size": 30.0, "turn": 2.15, "every": .5, "waits": .12, "copies": .14, "after": .35,
		"desc": "Your own shadow gets up and goes round you, clawing. Whatever spell you cast, it repeats, at 35%."},
}

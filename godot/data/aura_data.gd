class_name AuraData
## What each element's aura does while you hold it, and when you let go (v0.215, docs/auras.md, luz-oscuridad.md): for three squares round you, your rules.
## Damage is a share of a normal hit, by the second unless it says otherwise. Distances in the world's units, times in seconds.
## `dmg`, `sep`: how the book says it; `then`: its other rows; `after`: how long there is anything to see once you let go.

const SQ := 48.0
const HIT := 2.0             # (a normal hit, from the aura's own base)
const R := 3 * SQ
const OPENS := .5
const EVERY := .25           # (how often what burns on and on is counted)

## What the masteries are worth.
const WIDER := 1.25
const POTENT := 1.25
const QUICK := 1.25
const WELL := 5              # (Mana well: one of mana a second for each, up to these)
const PUSH := 620.0
const SANCTUM := .01
const RELEASE := 1.5
const RELEASE_R := 1.3
const TWIN_AWAY := 3 * SQ    # (Gemini's other one)
const SEEK := 5 * SQ         # (Seeking: how far from you it goes, and how fast)
const SEEK_V := 4.4 * SQ

const KINDS := {
	"fire": {"dmg": [.6, 1.2], "sep": "-", "r": [2 * SQ, 4 * SQ], "grows": 3.0, "shrinks": 1.0, "edge": SQ, "inside": .5, "after": 1.9,
		"desc": "One single bonfire, with you inside. Stand still and it grows from two squares to four, and burns harder. Walk and it shrinks. It burns most at the edge; further in, half."},
	"water": {"dmg": [.9], "sep": "", "blow": true, "splash": .3, "beside": SQ, "then": [["Its splash, beside them", .3]], "every": 1.0, "slow": .6, "strong": .8, "downs": 2.0, "aims": 1.6 * SQ, "ring": 2.05 * SQ, "after": 1.1,
		"desc": "A lake, with something huge swimming in it. It slows them down, and every second the fish bites whoever you aim at. The water doesn't touch those who fly, but the fish does, and pulls them down into it."},
	"earth": {"dmg": [.25], "falls": [.4, 1.8], "then": [["When they fall", .4, 1.8]], "stones": 17, "full": 3.0, "rises": .7, "drop": .18, "after": 2.7,
		"desc": "Pieces of the ground come up and float round you, more and more of them for three seconds. They stop what is thrown at you. Let go and they all fall at once, and cut short what those underneath were doing."},
	"wind": {"dmg": [.75], "r": [1.5 * SQ, 3.5 * SQ], "laps": [1.5, 4.0], "speeds": 1.1, "throws": [5 * SQ, 2 * SQ], "spins": .05, "flings": .07, "after": .65,
		"desc": "A hurricane, and you in its eye. It carries them round, faster the nearer they are to you, and crashes them into whatever is in the way. Let go and each one flies off the way it was going."},
	"lightning": {"dmg": [.2], "step": .3, "then": [["Each square they move", .3]], "most": 1.3, "after": .45,
		"desc": "The air is charged. Each square an enemy moves in there costs it a spark, whether it walks or you throw it."},
	"steel": {"dmg": [1.2, .45], "sep": "-", "shares": [1.2, .65, .45], "pool": 1.9 * SQ, "reach": 2.5 * SQ, "after": .6,
		"desc": "A pool of liquid iron that bristles. All its spikes stretch toward the nearest one; with more about, they are shared out among up to three."},
	"plant": {"dmg": [.15], "most": 6, "every": 1.0, "then": [["Six doses", .9]], "r": 2.8 * SQ, "after": 1.1,
		"desc": "A ring of mushrooms, and their smoke. Each second they breathe it is one more dose of poison, up to six, and each dose goes on hurting every second. Once outside they lose one a second."},
	"frost": {"dmg": [.45], "bursts": .8, "then": [["Each figure, as it breaks", .8]], "away": 1.5 * SQ, "again": 3.0, "blast": SQ, "slow": .5, "secs": 2.0, "girth": 15.0, "after": 1.9,
		"desc": "A blizzard, and three figures of ice that do as you do. They don't know which one is you. Whoever breaks one has it burst in their face, and in three seconds there is another."},
	"sand": {"dmg": [.5], "mana": 6.0, "most": 5, "dry": 2.0, "fire": .5, "after": 2.0,
		"desc": "Everything dries up. It draws the water out of them and gives it to you as mana: with three inside it costs nothing, and with five you gain. Stone, iron and embers have none. Dried out, your fire lasts twice as long on them."},
	"steam": {"dmg": [.35], "r": 1.9 * SQ, "paces": [.52, .15], "builds": 2.7, "lends": 2.0, "most": 6.0, "quick": 2.0, "after": .9,
		"desc": "Steam puffs off your shoulders, faster and faster. For each second you hold it, you keep the rhythm for two more once you let go, up to six: your other spells come back twice as fast."},
	"light": {"dmg": [.5, 2.0], "sep": "-", "blow": false, "with": [.5, .8, 1.15, 1.55, 2.0], "without": [0.0, .25, .55, .9, 1.3, 1.3], "flame": 1.5 * SQ, "beat": 1.0, "leaves": 2.0, "after": .5,
		"desc": "Daylight that beats once a second, and every flame on the ground beats with it. The more of them that reach an enemy, the more it burns. And it leaves new flames."},
	"dark": {"dmg": [.8], "every": 1.0, "opens": .34, "heal": .02, "hunger": .04, "waits": .7, "least": .2, "costs": .5, "after": .55,
		"desc": "Your shadow spills out, and mouths open in it. It bites whoever treads on it and heals you 2% a second. With nobody inside it bites you, 4%. It costs half the mana, and shuts by itself when you are about to fall."},
}
## Those with no water in them, by what they are made of.
const PARCHED := ["stone", "iron", "ember", "salamander", "mantis", "pot"]

class_name BeamData
## What each element's beam does while you hold it (v0.213, docs/haces.md, luz-oscuridad.md). Damage is a share of a normal hit, by the second but where it says otherwise.
## Distances in the world's units, times in seconds. `dmg` and `sep`: how the book says it. `half`: half its width; `long`: how far it reaches; `goes`: how fast; `after`: how long
## there is anything to see of it once you let go.

const SQ := 48.0
const HIT := 2.0               # (a normal hit, from the beam's own base)
const EACH := .2               # (how often it hurts)
const LONG := 8 * SQ
const PRISM := 160.0           # (the two branches of that mastery, and how much of the damage they do)
const PRISM_K := .5
const TWIN := 14.0             # (Twin rays: how far to each side)
const GEMINI := .13            # (Gemini: how far apart, in radians)
const AHEAD := {"water": 60.0, "fire": 160.0, "dark": 170.0}      # (Distance: how far past its circle it points; the rest, 300)

const KINDS := {
	"fire": {"dmg": [.4, .9], "then": [["When it blows up", .9]], "half": 7.0, "long": LONG, "goes": 14 * SQ, "fuse": .5, "round": SQ, "apart": 30.0, "still": 1.0, "rest": 1.0, "after": 1.25,
		"desc": "A thin line that burns little. Its tip draws on the ground a streak that glows red and blows up behind it, half a second later. Keep it still and it blows up there once a second."},
	"water": {"dmg": [.7], "half": 12.0, "long": 11 * SQ, "goes": 12 * SQ, "falls": .38, "pool": [SQ, 2 * SQ], "grows": 2.0, "moved": 36.0, "dries": 1.6, "after": 2.0,
		"desc": "It goes over enemies and rocks and only hurts where it falls. The pool grows to twice its size in two seconds, and starts small again if you move it."},
	"earth": {"dmg": [.65], "half": 12.0, "long": LONG, "goes": 10 * SQ, "most": 2.0, "slow": .2, "boss": .6, "knees": 1.0, "person": .5, "after": 1.65,
		"desc": "Stones torn from the ground stick to them and weigh: they walk slower and slower. Let go and whoever is still in it falls to their knees, for up to a second."},
	"wind": {"dmg": [.45], "half": 20.0, "long": LONG, "goes": 24 * SQ, "wide": [.3, .3], "turns": .785, "fast": 2.0, "farther": 1.5, "more": .25, "sweeps": 5.5, "after": .5,
		"desc": "Whatever you cast through it goes twice as fast, farther, and hits 25% harder. Turn slowly and you steer it; turn sharply and it slips out. What they throw at you is turned aside."},
	"lightning": {"dmg": [.65], "then": [["Where it bounces", .25]], "half": 11.0, "long": 14 * SQ, "goes": 70 * SQ, "times": 3, "near": 3 * SQ, "spark": .25, "round": SQ, "rest": 1.0, "after": .16,
		"desc": "It bounces off walls, rocks and ice up to three times, and metal draws it. If it touches water it strikes everyone standing in it. Where it crosses itself it does double."},
	"steel": {"dmg": [.5, 1.1], "then": [["Sweeping", 1.1], ["Coming back", .6, 1.4]], "half": 6.0, "long": 10 * SQ, "goes": 17 * SQ, "back": 24 * SQ, "sweep": 230.0, "least": 55.0, "rest": 1.0, "tight": 2.0, "returns": [.6, 1.4], "after": .95,
		"desc": "A blade nailed where you aim and a taut thread to your hand. Walk and it sweeps them: near you it cuts hard, by the blade hardly at all. Let go and the blade comes back through them, harder the longer it was taut."},
	"plant": {"dmg": [.45], "boss": .65, "half": 17.0, "long": LONG, "goes": 9 * SQ, "opens": .35, "blooms": 2.5, "flower": 3.0, "sleeps": {"normal": 3.0, "elite": 1.5, "boss": 0.0}, "fades": 2.0, "more": 1.5, "after": 1.3,
		"desc": "Pollen. After two and a half seconds in it they blossom: the next blow of another spell hurts them half as much again. And meanwhile they sleep for three seconds. Masters don't sleep."},
	"frost": {"dmg": [.55, .8], "then": [["When the wall bursts", .8]], "half": 13.0, "long": LONG, "goes": 10 * SQ, "sets": .35, "stands": 4.0, "melts": .8, "holds": {"normal": 2.0, "elite": 1.0, "boss": 0.0}, "bursts": .8, "round": SQ, "knocks": 3,
		"every": .8, "gap": 34.0, "again": .22, "after": .5,
		"desc": "Let go and that line of ground becomes a wall of ice for four seconds: nobody gets through, nor what they throw, and whoever was in it stays inside, frozen. Press again and it bursts."},
	"sand": {"dmg": [.6, .9], "sep": "-", "half": 9.0, "long": LONG, "goes": 26 * SQ, "every": .1, "grows": 4.0, "wears": .1, "most": {"normal": .4, "elite": .4, "boss": .2}, "lasts": 6.0, "after": .2,
		"desc": "It files down claws and weapons: every second in it their blows do 10% less, down to 40%, for six seconds. And it hurts more the longer they stay in."},
	"steam": {"dmg": [.4, 1.5], "sep": "-", "half": 7.0, "wide": 21.0, "long": LONG, "goes": 26 * SQ, "fills": 4.0, "drops": 2.0, "turns": [9.0, .7], "fails": 3.0, "after": .45,
		"desc": "The pressure rises while you hold it and falls while you don't: the more there is, the harder it hits and the slower it turns. At the very top it bursts in your hands, and you are three seconds without it."},
	"light": {"dmg": [.5, .8, .4], "then": [["When they burst", .8], ["To those beside them", .4]], "half": 13.0, "long": LONG, "goes": 60 * SQ, "fills": 1.5, "keeps": 1.75, "fades": 3.0, "round": 1.5 * SQ, "gives": .5, "rest": 1.5, "chain": .35, "most": 3, "after": .3,
		"desc": "They fill with light until they burst, a second and a half later. The burst hurts whoever is near and half fills them, so that one sets off another."},
	"dark": {"dmg": [.5], "boss": .8, "half": 15.0, "long": LONG, "least": 2 * SQ, "goes": 14 * SQ, "drags": 4 * SQ, "holds": 3.0, "rest": 3.0, "after": .45,
		"desc": "Your shadow stretches to where you aim, and hands hold whoever it touches for three seconds and take them wherever you move your aim. Against a wall, they crash. They only scratch masters."},
}
## Masters the size of a person: earth brings them to their knees for a moment.
const PEOPLE := ["witch", "tempest"]

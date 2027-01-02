class_name RingData
## What each element's circling shields do (v0.217, docs/escudos-giratorios.md): three go round you by themselves, and each stops one blow or is thrown.
## Damage is a share of a normal hit. Distances in the world's units, times in seconds. `stop`: to whoever strikes you; `dmg`: thrown; `then`: the other rows of the book.

const SQ := 48.0
const HIT := 1.0            # (a normal hit, from this form's own base)
const N := 3
const LASTS := 12.0
const ROUND := SQ           # (how far from you they go)
const TURNS := 1.75         # (radians a second)
const BORN := .5            # (each one takes this to come out, a tenth after the one before)
const LEAST := .3           # (none can be thrown sooner)
const EVERY := .16          # (nor sooner than this after another)
const SAME := .2            # (a volley from the same hand is one blow)
const LEAD := .42           # (this long before a blow lands, the one whose turn it is goes there)
const GREAT := 1.4          # (a master's blow this much harder than its own: half of it reaches you)
const FAR := 9 * SQ
const THROWN := "Thrown"
const STOPS := "Whoever strikes you"
const WHOLE := "What you would have taken"

## What the masteries are worth.
const LONGER := 5.0
const HEAVY := .25
const ARM := .4
const SHARP := .4
const SPOILS := 8.0
const BREATH := .5
const SOONER := 1.0
const ROUND_EVERY := 30.0

## The runes: how near your aim whoever they go round must be (Distance); how long the one that comes back stays (Resonance); how many patches (Trail).
const AIM := 110.0
const ECHO := 4.0
const TRAILS := 3
const SEEKS := 5.5 * SQ

const KINDS := {
	"fire": {"stop": .6, "dmg": [.8, 1.3, 2.2], "sep": "-", "near": .7, "wide": [SQ, 1.35 * SQ, 2.05 * SQ], "v": 470.0, "r": 20.0,
		"desc": "Three barriers of flame. One bursts in the face of whoever strikes you, and burns up what they throw. Each one that goes leaves its fire to the others: thrown, the last is enormous."},
	"water": {"dmg": [.7], "stop": 0.0, "more": .5, "then": [["With a shot inside", 1.2]], "floats": 1.5, "drifts": 2.0, "speed": 62.0, "v": 330.0, "r": 20.0,
		"desc": "Three bubbles. Whoever strikes you ends up floating inside one for a second and a half. A shot stays in it, and that one stops no more. Thrown, it carries somebody off for two seconds."},
	"earth": {"stop": .5, "dmg": [.8], "more": .4, "then": [["Each shot behind it", .4]], "most": 5, "push": 330.0, "v": 400.0, "r": 20.0,
		"desc": "Three moons. What they shoot at you stays going round them, up to five shots. Whoever strikes you breaks one. Thrown, all it had caught goes behind it."},
	"wind": {"stop": .4, "dmg": [.7], "back": 3 * SQ, "spins": .5, "leaps": 4 * SQ, "stays": 2.5, "takes": 46.0,
		"desc": "Three whirls. Whoever strikes you is spun round and thrown back. Thrown, it throws you, four squares toward where you walk, and your dash stays ready. The whirl stays there for whoever follows."},
	"lightning": {"stop": .6, "dmg": [.6], "cable": .5, "then": [["The cables, each second", .5]], "every": .3, "near": 9.0, "stays": 6.0, "v": 620.0, "r": 16.0,
		"desc": "Three coils joined by cables. Each answers whoever attacks you, however far. Thrown, it sticks for six seconds with the cable still joined to you, and to the next one. The cables burn whoever touches them."},
	"steel": {"stop": .5, "dmg": [.6], "sep": "x3", "open": .5, "push": 260.0, "back": 620.0, "bounces": 3, "hops": 6 * SQ, "home": 1.5, "v": 680.0, "r": 20.0,
		"desc": "Three round shields. A shot goes back to its owner. Thrown, it bounces among three and comes back to you; the second time, it breaks. While it is out it doesn't cover you."},
	"plant": {"stop": 0.0, "dmg": [.6, 1.4, .5], "sep": "-", "heal": .04, "ripe": 3.0, "rots": 9.0, "wide": 1.35 * SQ, "doses": 3, "dose": .1, "v": 400.0, "r": 18.0,
		"desc": "Three fruits that ripen by themselves: green, ripe at three seconds, rotten at nine. A ripe one that stops a blow heals you 4%, and is the one that hits hardest. A rotten one poisons everybody round it."},
	"frost": {"stop": .3, "dmg": [.7], "shard": .25, "then": [["Each splinter", .25]], "slow": .5, "chills": 2.0, "bits": 3, "in": 34.0, "six": 6, "ices": 1.0, "wide": 1.5 * SQ, "v": 480.0, "r": 20.0,
		"desc": "Three flakes. The one that stops a blow breaks into three splinters that go on round you and cut. Thrown, a flake takes all the splinters with it; with six or more, they freeze for a second."},
	"sand": {"stop": .5, "dmg": [.6], "down": 1.0, "aside": 1.4 * SQ, "holds": .62, "hurls": 6 * SQ, "v": 430.0, "r": 20.0,
		"desc": "Three hands. One takes the arm of whoever strikes you and throws them to the ground. A shot, it catches and drops. Thrown, it picks somebody up and hurls them where you aim."},
	"steam": {"stop": 0.0, "dmg": [.6, .9, 1.3, 2.0], "sep": "-", "self": 1.0, "then": [["If it bursts by itself", 1.0]], "blows": 3, "red": 2.0, "wide": [.8 * SQ, SQ, 1.25 * SQ, 1.7 * SQ], "push": 420.0, "v": 400.0, "r": 20.0,
		"desc": "Three pots that stand three blows between them. The most swollen always takes the next. At the third it turns red hot: you have two seconds to throw it. The more blows it took, the harder it bursts."},
	"light": {"stop": 0.0, "dmg": [1.0], "heal": .5, "wide": 1.5 * SQ, "opens": .34, "falls": .34, "roots": 1.0, "v": 430.0, "r": 18.0,
		"desc": "Three halos. The blow they stop heals you for half of what it would have taken, and leaves a flame. Thrown, it opens over them, drops and shuts. It also covers whoever fights beside you."},
	"dark": {"stop": 1.0, "dmg": [.6], "out": .45, "takes": 9 * SQ, "wears": {"normal": 4.0, "elite": 2.0}, "first": .9, "again": .95, "hits": 1.5, "v": 440.0, "r": 20.0,
		"desc": "Three masks. The blow they swallow comes out whole from the shadow of another enemy. Thrown, whoever it lands on wears it, and attacks its own for four seconds."},
}

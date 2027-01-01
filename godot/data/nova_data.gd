class_name NovaData
## What each element's nova does (v0.175, docs/novas.md). Damage is a share of the nova's own; times in seconds from the cast, those of the owner's own
## drawings of them. `open`: when it gets to its edge. `again`: when a second one can follow (Echo). `life`: how long there is anything of it to see.
## `dmg` and `sep`: how the book says its damage: the first blow and the second ("6 + 7"), or from how much to how much ("10 - 21").

const KINDS := {
	"fire": {"dmg": [.8], "hit": .8, "open": .42, "again": .5, "life": 1.9,
		"desc": "Sets everyone alight. Whoever was already burning takes all that was left to burn at once."},
	"water": {"dmg": [.3, .4], "sep": "+", "hit": .3, "clash": .4, "open": .32, "spin": 1.65, "crash": 1.97, "ride": .64, "gap": .36, "near": .6, "far": 1.35, "again": 2.3, "life": 2.95,
		"desc": "A whirlpool with you in the middle carries them round, and then hurls them all together where you aim."},
	"earth": {"dmg": [.6, 1.3], "sep": "-", "edge": .6, "mid": 1.3, "fall": .3, "open": .54, "again": .7, "life": 1.95,
		"desc": "A giant's foot comes down. It cuts short whatever they were doing, and hits harder the closer they are."},
	"wind": {"dmg": [.7], "hit": .7, "open": .42, "throw": 600.0, "turn": .7, "again": .5, "life": .95,
		"desc": "Sweeps all round you: it throws them back and turns aside the magic that was flying at you."},
	"lightning": {"dmg": [.7, 1.2], "sep": "-", "hit": .7, "more": .1, "most": 1.2, "open": .42, "blow": .62, "again": .6, "life": 1.55,
		"desc": "A ring of lightning hooks on everyone it touches and goes off: the more of them, the harder it hits each one."},
	"steel": {"dmg": [.6, .9], "sep": "+", "hit": .6, "rest": .9, "spikes": 12, "go": .2, "open": .46, "turn": .58, "home": .80, "reach": 1.6, "again": 1.1, "life": 1.75,
		"desc": "Twelve spikes fly out. Those that hit nobody turn round and share themselves out among the nearest: all of them, if there is only one."},
	"plant": {"dmg": [.75], "hit": .75, "open": .42, "tie": .9, "hold": 4.0, "pull": 9.0, "again": 1.4, "life": 4.4,
		"desc": "Vines tie them to one another for four seconds: push one and it drags the rest. Alone, it is tied to the ground."},
	"frost": {"dmg": [.4, .45], "sep": "+", "hit": .4, "burst": .45, "shut": 1.0, "each": .13, "near": 58.0, "open": .30, "again": 1.4, "life": 2.9,
		"desc": "Shuts each one in ice for a second. Then the ice bursts, and its splinters hurt whoever is beside it. Strike it and it bursts sooner."},
	"sand": {"dmg": [.4, .15], "sep": "+", "hit": .4, "wall": .15, "every": .7, "open": .35, "hold": 3.35, "thick": 11.0, "push": 150.0, "again": 1.2, "life": 3.75,
		"desc": "A wall of sand turns round the edge for three seconds. They can't cross it, and touching it hurts them; you can walk out."},
	"steam": {"dmg": [.5], "hit": .5, "stay": .17, "every": .4, "times": 3, "from": .22, "far": 2.0, "wide": 17.0, "open": 3.5, "again": .8, "life": 4.0,
		"desc": "A slow ring that goes on opening to twice as far. It scalds whoever crosses it, and more whoever stays in it."},
	"light": {"dmg": [.45, .45], "sep": "+", "hit": .45, "open": .92, "from": .12, "turn": .8, "far": 1.5, "small": .2, "small_far": 1.75 * 48.0, "again": 1.0, "life": 1.2,
		"desc": "Two beams, one on each side of you, go round once, starting where you aim: each of them passes over everyone. Any flame they touch turns like a small lighthouse. Walls cut them short."},
	"dark": {"dmg": [.75], "hit": .75, "open": .34, "claw": .86, "again": 1.0, "life": 1.75,
		"desc": "Night falls round you. Everyone's shadow rises at once and claws them, and is darkened twice."},
}

## Seeking on a nova (v0.198, docs/novas.md): the nova opens as ever, and something of its own goes to each one just outside it (up to RuneData.TONGUES times as far).
## `corner`: how much longer than that the way may be when it goes round one. `from`: when it leaves, if the nova opens at its usual pace; `fast`: how fast it goes, in units a
## second, and `least`, `most`: how long it may take; `after`: how long something of it is seen once there. `starts`: how far round the ring, in radians, it comes loose.
const SEEK := {
	"corner": 1.35, "least": .2, "most": .7,
	"from": {"fire": .36, "water": .28, "earth": .5, "wind": .38, "lightning": .5, "steel": .5, "plant": .3, "frost": .34, "sand": .2, "steam": 2.85, "dark": .22},
	"fast": {"fire": 340.0, "water": 480.0, "earth": 300.0, "wind": 350.0, "steel": 420.0, "plant": 340.0, "frost": 270.0, "steam": 95.0},
	"takes": {"lightning": .25, "sand": .48, "dark": .46}, "slowest": {"steam": 1.8}, "quickest": {"steam": .8, "frost": .3, "plant": .28, "water": .3},
	"after": {"fire": .7, "water": .6, "earth": 1.3, "wind": .75, "lightning": .8, "steel": .95, "plant": .6, "frost": 1.5, "sand": .6, "steam": 1.7, "dark": 1.0},
	"starts": {"fire": 1.05, "water": 1.75, "wind": 1.35, "frost": .55, "steam": .42},
	# lightning: how far it leaps from one it has hit, and how long after the last leap it goes off; steel: how long the spike takes to turn in the air; frost: how long its pieces fly
	"leap": 3.2 * 48.0, "goes_off": .09, "turns": .1, "flies": .14,
	# sand: how much farther than them the wall goes, and how wide the bulge is, in radians; steam: how big the cloud is and how long it stays on them; dark: how long their shadow takes to get up
	"past": 22.0, "wide": .47, "cloud": 30.0, "stays": 1.3, "rises": .44,
	# light: if they are all within `arc`, both beams go that way, one `gap` behind the other, and come back: each pass takes `pass`; `beyond`: how far past the last of them, and `alone`, to each side of one alone
	"arc": PI / 2, "pass": .42, "gap": .17, "beyond": .44, "alone": .8, "back": .2}

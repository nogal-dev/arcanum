class_name ChannelData
## What each element's channel does while you hold it, and when you let go (v0.181, docs/canalizaciones.md, luz-oscuridad.md). Damage is a share of the
## channel's own a second (1 = what it was before they were told apart); a "blow" is that much all at once. Distances in the world's units, times in seconds.
## `dmg` and `sep`: how the book says its damage. `after`: how long there is anything to see once you let go.

const SQ := 48.0
const EACH := .15           # (seconds between one touch and the next)
const BLOW := 1 / EACH      # (a blow of 1 is a whole second's worth)
const REACH := 4.5 * SQ

const KINDS := {
	"fire": {"dmg": [.65, 1.5], "sep": "-", "reach": REACH, "shuts": 2.5, "wide": [.40, .038], "thick": [3.4, 5.0], "closed": .9, "after": .35,
		"desc": "A flamethrower that tightens. At first it burns everyone before you; in two and a half seconds it is a narrow flame that does far more harm, but only to the first it touches."},
	"water": {"dmg": [.9, .6], "sep": "-", "reach": REACH, "from": .55, "opens": 2.5, "wide": [.028, .46], "thick": [6.0, 4.4], "push": [2200.0, 640.0], "after": .45,
		"desc": "A jet that opens. At first it drives one enemy back into those behind; then it spreads into a fan that keeps everyone away."},
	"earth": {"dmg": [.95], "reach": REACH, "runs": 460.0, "trip": .5, "slow": .6, "again": 2.0, "boss": .85, "after": .9,
		"desc": "A furrow runs underground, beneath walls and other enemies, and the earth boils under the one you choose. Whoever treads on the furrow trips."},
	"wind": {"dmg": [.45], "reach": REACH, "near": 72.0, "tip": 26.0, "fast": 720.0, "heavy": .16, "more": 1 / 3.0, "elite": 1.5, "huge": 34.0, "trail": .25, "swung": 170.0,
		"throw": [560.0, 1080.0], "shove": 580.0, "after": .4,
		"desc": "A whirl lying on its side. Whoever its tip touches is caught and turns with it. Let go while you swing it and they are all thrown that way."},
	"lightning": {"dmg": [1.0, 1.4], "sep": "-", "reach": REACH, "near": 2.5 * SQ, "loose": 3.2 * SQ, "main": [1.0, .75, .6, .5], "rest": [0.0, .4, .35, .3], "pace": [0.0, .4, .6, .75],
		"elite": .3, "boss": .85, "jolt": .3, "every": [0.0, 1.5, 2.0, 3.0], "after": .25,
		"desc": "Nails one enemy to the spot. Whoever comes near shares the current, up to four in all: more harm among them, and less hold on each."},
	"steel": {"dmg": [.7, 1.15], "sep": "-", "reach": 2.7 * SQ, "grows": 5.0, "crack": .06, "most": .30, "lasts": 4.0, "blow": 1.5, "behind": .5, "out": 28.0, "near": 44.0, "after": .4,
		"desc": "A drill that grows and turns faster and faster on one enemy, who takes more and more damage from everything. At five seconds it goes right through."},
	"plant": {"dmg": [.6, .25], "sep": "+", "reach": REACH, "runs": 210.0, "spread": 3 * SQ, "each": 1.0, "most": 4, "tear": 5 * SQ, "slow": .1, "slowest": .5, "blow": .55, "root": .4, "held": 2.0,
		"gap": .45, "back": .30, "after": .3,
		"desc": "Roots run over the ground, wind round one enemy after another and slow them. Let go and they all turn to brambles at once: the longer they had someone, the worse."},
	"frost": {"dmg": [.75, .35], "sep": "+", "reach": 5.5 * SQ, "freezes": 2.0, "deep": 1.4, "holds": 3.0, "elite": 1.5, "numb": 3.0, "pace": .35, "fan": .61, "far": 3 * SQ, "smoke": 1.1 * SQ, "after": .5,
		"desc": "An icy breath. In two seconds it freezes the first it touches, and the cold bounces off and fans out behind onto the rest."},
	"sand": {"dmg": [.6], "reach": REACH, "fast": 640.0, "calm": 270.0, "wide": 22.0, "lasts": 5.0, "slow": .5, "gap": 9.0, "near": [34.0, 52.0], "least": 190.0, "area": 2600.0, "turn": .75,
		"holds": 2.5, "elite": 1.0, "crush": [1.0, 2.0], "boss": 1.0, "limp": 3.0, "after": .6,
		"desc": "You draw a strip of sand that slows them. Close the figure and the sand buries whoever is inside; let go and it crushes them."},
	"steam": {"dmg": [1.1, .5], "sep": "-", "reach": 3 * SQ, "wide": .17, "thick": 6.0, "blow": 1.3, "near": 2 * SQ, "throw": 4 * SQ * 6, "loads": [3.0, 2.0], "walk": 190.0, "run": 305.0, "kick": 330.0,
		"hurt": .05, "turned": 1.6, "turned_throw": 5 * SQ * 6, "in_time": 1.5 * SQ, "late": .1, "lost": 1.0, "after": .5,
		"desc": "Point-blank it is a cannon shot. After that the jet pushes you backwards, faster and faster, and you steer by aiming. Turn on someone just before you crash and it fires again."},
	"light": {"dmg": [.5], "reach": REACH, "flame": .12, "from": 5 * SQ, "after": .35,
		"desc": "A beam of light, and every flame on the ground adds its own on the same enemy."},
	"dark": {"dmg": [.6], "reach": REACH, "tears": 2.5, "fights": .25, "yours": 1.6, "after": .35,
		"desc": "You pull at their shadow until it comes off, and it fights the one you are holding. As many as you can tear off."},
}

## With the Seeking rune (v0.194, ChannelSeeker): it hooks onto the nearest to your aim within `cone`, and the others within `beside`; `reach`: how long its way may be,
## corners and all; it lets go further aside than `keep`, beyond `loose`, or after `lost` seconds with no way. `most`: how many at once (`many`: those that take more).
## fire, water, earth: the same to each. wind: `hunts`, how much its mouth hurries; `throw`, how hard they are thrown. lightning: `arc`, a blow of its way back to whoever
## crosses it, every `arc_each`; `bolt`, how fast it runs. steel: `pierce`, between one time through and the next; `again`, what those do; `wait`, how long it keeps its size
## with nobody; `inside`, how long he is on it; `aside`, the push he is left with. plant: `pull`, a push of half a square. frost: `back`, what comes back to the only one there is; `breath`, how fast.
## sand: `closes`. steam: `nearer`, how much nearer another has to be. light: `light`, what comes back, from `beyond` him. earth: `ring`, how far round.
const SEEK := {
	"cone": .44, "beside": PI / 4, "keep": PI / 3, "reach": 4.5 * SQ, "loose": 5.5 * SQ, "lost": .4, "most": 3, "many": {"lightning": 4, "plant": 4},
	"hunts": .85, "throw": 800.0, "arc": .4, "arc_each": .5, "bolt": 1500.0, "pierce": 1.5, "again": .5, "wait": .7, "inside": .3, "aside": 300.0,
	"pull": 138.0, "back": .5, "breath": 620.0, "closes": .45, "nearer": 48.0, "light": .4, "beyond": 74.0, "ring": 66.0,
}

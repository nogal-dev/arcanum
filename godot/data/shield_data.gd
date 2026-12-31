class_name ShieldData
## What each element's shield does with whoever strikes it (v0.182, docs/escudos.md, luz-oscuridad.md). Damage is a share of a normal hit (an orb's), distances in
## the world's units, times in seconds. Where there are two numbers, the second is for a perfect block. `dmg` and `sep`: how the book says its damage.

const SQ := 48.0
const HIT := 14.0 / 12.0      # (a normal hit, from the shield's own base)
const PERFECT := .2
const CLOSE := 2.2 * SQ       # (nearer than this, whoever strikes you is close)
const BEFORE := 12.0          # (Distance: the gap between it and whoever it is in front of)
const SEES := 210.0           # (Seeking: how near what is coming has to be for it to turn that way)
const STEPS := .08            # (Step: how long after the blow)
const RISES := .1
const DROPS := .22
const PAUSE := .08
const WHITE := .05
const RUN := .35              # (perfect blocks closer together than this pause only once)

const KINDS := {
	"fire": {"dmg": [.6, 1.2], "after": .7, "at": .05, "long": [1.25 * SQ, 2.5 * SQ], "half": [21.0, 40.0], "throw": 560.0,
		"desc": "Whatever strikes it sets off a blast in front of you. A perfect block doubles its size and its damage, and throws them back."},
	"water": {"dmg": [], "after": .8, "push": [280.0, 480.0], "back": .34, "speed": 460.0, "more": 1.5,
		"desc": "Pushes back whoever strikes you, and swallows what they throw. As it drops, all of it goes where you aim. Perfectly blocked, it does half as much damage again."},
	"earth": {"dmg": [.8], "after": 2.2, "falls": [.38, .42], "long": [1.45 * SQ, 2.5 * SQ], "half": .82 * SQ, "from": .98 * SQ, "stun": [.5, 1.0], "lies": [.45, 1.0],
		"desc": "A slab that topples onto whoever strikes it and stuns them. With a perfect block it is much longer and holds them down for a second."},
	"wind": {"dmg": [], "after": 1.0, "slip": 2.15, "slips": .4, "back": .5, "turns": .34, "throw": 864.0, "huge": 34.0, "step": 290.0, "drop": 2 * SQ, "speed": 480.0, "far": 9 * SQ,
		"desc": "Whoever strikes you goes past and is left with their back to you. With a perfect block they go round you and fly where you aim, and your dash is ready. What they throw passes you by."},
	"lightning": {"dmg": [.7, 1.1], "after": .6, "next": .55, "others": 2, "near": 3.5 * SQ,
		"desc": "Answers with a bolt to whoever attacked you, however far away. A perfect block cuts short what they were doing, and the bolt jumps to two more."},
	"steel": {"dmg": [], "after": .9, "open": .5, "push": 230.0, "speed": 460.0, "edge": 2.0,
		"desc": "Their weapon bounces off and leaves them open for half a second; what they throw flies off to one side. After a perfect block, your next spell within two seconds is a critical."},
	"plant": {"dmg": [], "after": 1.9, "holds": [.5, 1.5], "heals": [.02, .04],
		"desc": "The brambles hold whoever strikes them, and heal you once. A perfect block holds three times as long and heals twice as much."},
	"frost": {"dmg": [], "after": 1.9, "slow": .5, "chills": 2.0, "freezes": 1.5, "ice": [44.0, 76.0], "lasts": 3.0,
		"desc": "Whoever strikes it is half as fast for two seconds; what they throw freezes, and leaves slippery ice. A perfect block freezes them, or makes three times as much ice."},
	"sand": {"dmg": [], "after": .8, "stays": 4.0, "blows": [1, 2],
		"desc": "If it stops a blow, the sand goes on circling you for four seconds and stops one more by itself, wherever it comes from. Two, after a perfect block."},
	"steam": {"dmg": [], "after": 1.4, "lost": 1.0, "cloud": 1.35 * SQ, "stays": 3.0, "fools": 420.0,
		"desc": "Bursts in a cloud and they lose sight of you for a second. A perfect block leaves your shape in the steam, and they attack it for three."},
	"light": {"dmg": [.25], "after": 1.7, "rays": 5, "most": 4, "fan": .24, "long": 3 * SQ, "blind": 1.5,
		"desc": "The blow goes back out as five rays; whoever is big or close catches several. It lights a flame at your side. A perfect block blinds everyone in front of it."},
	"dark": {"dmg": [.4, .9], "after": 1.4, "claw": .1, "goes": .3, "back": .98, "far": 9 * SQ,
		"desc": "Your own shadow stands before you: it claws whoever strikes you and swallows what they throw. After a perfect block it goes after them, however far, and darkens their shadow twice."}}

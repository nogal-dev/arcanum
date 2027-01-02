class_name HuntData
## The adventurers' three first hunts (v0.170, docs/aventureros.md): a creature you know, to which something has happened. What is said is in
## HuntWords; the game is world/hunts.gd. Places in squares of 48, times in seconds.

const T := 48.0
## The papers, and what each is after.
const BEAST := {"iron": "ironimp", "beats": "beatling", "heap": "heap", "deaf": "deaf", "sickles": "sickles"}
## What each was before.
const WAS := {"ironimp": "imp", "beatling": "rimeling"}
const FOES := {
	"ironimp": {"id": "ironimp", "name": "The iron salamander", "c": "#8f9aa5", "r": 22, "sp": 70, "hp": 60, "dmg": 10, "xp": 24, "attacks": [{"el": "fire", "form": "orb", "cd": 2.2, "range": 330, "keep": 64}]},
	"beatling": {"id": "beatling", "name": "The one that beats", "c": "#9fdcf5", "r": 20, "sp": 78, "hp": 62, "dmg": 12, "xp": 28, "attacks": [{"el": "frost", "form": "orb", "cd": 1.9, "range": 330}]},
	"heap": {"id": "heap", "name": "The Heap", "c": "#8a6f52", "r": 38, "sp": 92, "hp": 150, "dmg": 13, "xp": 34, "attacks": [{"el": "", "form": "strike", "cd": 2.4, "range": 118}, {"el": "", "form": "stab", "cd": 3.0, "range": 330}]},
	"deaf": {"id": "deaf", "name": "The Deaf One", "c": "#b8b0a0", "r": 24, "sp": 60, "hp": 150, "dmg": 13, "xp": 44, "attacks": [{"el": "", "form": "strike", "cd": 2.4, "range": 72}, {"el": "", "form": "stab", "cd": 3.0, "range": 250}, {"el": "earth", "form": "wave", "cd": 9.0, "range": 640}]},
	"sickles": {"id": "sickles", "name": "The three sickles", "c": "#c9b48a", "r": 15, "sp": 190, "hp": 55, "dmg": 14, "xp": 16, "attacks": [{"el": "wind", "form": "strike", "cd": 2.4, "range": 112}]},
}
## trail: the way it went, from where it began; signs: what there is to look at along it; lair: where it is; lv: over the zone's lowest level.
const HUNTS := {
	"iron": {"trail": [[173.4, 50.8], [167.0, 50.6], [163.4, 49.4], [157.4, 48.6]], "signs": [[172.8, 50.8], [169.6, 50.9], [166.2, 50.4], [163.0, 49.3]], "lair": [157.4, 48.6], "lv": 2},
	"beats": {"trail": [[91.3, 35.8], [90.6, 38.4], [93.4, 42.6], [98.0, 45.6], [112.5, 45.0], [124.0, 47.6], [136.6, 34.0], [146.6, 31.6], [159.0, 30.0]], "signs": [[91.2, 35.8], [112.5, 45.0], [135.0, 35.6], [149.0, 31.4]], "lair": [159.0, 30.0], "lv": 2,
		"pools": [[156.6, 32.2, 62.0], [161.8, 31.6, 74.0], [158.6, 27.2, 54.0]]},
	"heap": {"trail": [[158.0, 45.6], [146.0, 48.4], [133.0, 51.0], [125.0, 49.4], [119.4, 47.4], [111.4, 45.0]], "signs": [[152.6, 46.8], [141.0, 49.4], [128.0, 50.2], [119.4, 47.4]], "lair": [111.4, 45.0], "lv": 3, "shore": 230.0},
	"deaf": {"trail": [[117.6, 45.6], [121.4, 46.0], [126.0, 43.4], [130.0, 46.0], [131.8, 48.6]], "signs": [[120.4, 46.0], [124.2, 51.6], [127.6, 43.8], [131.6, 48.6]], "lair": [126.0, 47.0], "lv": 3},
	"sickles": {"trail": [[78.6, 185.4], [78.2, 178.6], [77.4, 170.4], [70.0, 168.6], [60.0, 168.0], [52.0, 167.4], [44.2, 168.6]], "signs": [[78.2, 184.6], [73.4, 169.4], [57.2, 169.0], [41.6, 169.0], [36.9, 170.4]], "lair": [66.95, 191.8], "lv": 3},
}
## With the Forge's door shut the river has gone out: she looks for the heat of the springs then.
const COLD := {"trail": [[122.0, 70.4], [113.4, 69.4], [108.8, 72.4], [104.0, 74.6], [103.4, 78.2], [97.0, 78.4], [92.0, 81.4], [90.0, 84.6], [91.0, 88.0]], "signs": [[121.0, 70.5], [113.4, 69.4], [104.2, 73.4], [94.0, 80.2]], "lair": [91.0, 88.0]}

const WARY := 250.0            # they mind you from this near, or as soon as you strike them
const BY_SIGN := 70.0
const KARMA := 2.0             # for one that goes back to where it belongs

# ---------------------------------------------------------------- the iron salamander
const IRON_SCALE := 2.0        # beside an ordinary one
## How much of a blow gets through, and how fast she goes: cold, red hot.
const IRON_TAKES := [.06, 1.0]
const IRON_PACE := [.96, 1.85]
const HEAT_HIT := .34          # a spell of fire or steam
const HEAT_BURN := .2          # a second, burning
const HEAT_NEAR := .34         # a second, with lava within
const NEAR_LAVA := 120.0
const HEAT_IN := 1.4           # a second, in it
const COOLS := .1              # a second
const RED := .72               # from here on she is hot
const FORGETS := 2.4           # left alone this long, hot and beside the lava, she forgets you
const MELTS := 2.8             # in it, until the iron comes off

# ---------------------------------------------------------------- the one that beats
const BEAT := 6.0
const WARN := 1.0
const BEAT_R := 215.0
const HOLDS_IT := 2.6
const HOLDS_YOU := 1.2
const CHILL := 1.4
const ICE_TAKES := [.35, 1.5]  # as it is, and frozen
const STIFF_POOL := 2.6        # seconds a pool stays frozen after a beat
const BY_IT := 52.0

# ---------------------------------------------------------------- the Heap
const MANY := 100
const WIDE := 62.0             # half of it, together
const HEAP_TAKES := [.12, 1.0]
const LOOSE := 6.5             # seconds they run about before they find one another
const TIGHT := 2.6             # and how long nothing parts them after that
const PARTS := ["wind", "water", "earth", "fire"]        # these push or burst: they part it
const PART_FORMS := ["nova", "wave", "trap", "aura", "barrier"]     # and these, of any element
const FEW := .14               # when so few are left, they no longer know how
const REAR := 1.15
const REAR_R := 118.0
const RUSH := .95
const RUSH_LEN := 330.0
const RUSH_W := 30.0
const RUSH_T := .5
const LED := 2.3               # how much faster it goes behind the white ones
const VOLE := 104.0            # how fast one runs from you
const BY_WHITE := 40.0

# ---------------------------------------------------------------- what is carried
## from: where it is taken. lasts: seconds it takes to go, walking; run: that many times faster if you run; blow: what a blow takes away.
const LOADS := {
	"ember": {"zone": "cinder", "at": [81.6, 27.4], "lasts": 24.0, "run": 4.0, "blow": .34, "wet": 5.0, "cast": {"fire": .3, "water": -.3, "frost": -.2}},
	"iceblock": {"zone": "rime", "at": [90.2, 30.4], "lasts": 80.0, "run": 1.0, "blow": .1, "wet": 1.0, "cast": {"frost": .1, "fire": -.1, "steam": -.08}},
}
const BLOWS := 2.2             # seconds of blowing that bring a coal back whole
const DARK := .55              # from here down it says so
const SNOW := 146.0            # in Rimewater, this side of here nothing melts
const BY_LOAD := 84.0

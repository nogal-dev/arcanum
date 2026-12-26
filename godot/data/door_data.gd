class_name DoorData
## "The open door", the quarry's second quest (v0.118, docs/zona-cantera-misiones.md; world/open_door.gd): who is down there that
## night, where, and numbers. Places in squares of the quarry, angles in degrees; words in DoorWords.

const T := 48.0
const QUEST := "door"
const CAMP := "pit"

## Those with a lantern are outlaws like any other (their page in the bestiary too); Rook, who used to cut stone here, doesn't fight.
const FOES := {
	"lantern": {"id": "bandit", "name": "Bandit", "c": "#8a6a4a", "r": 13, "sp": 88, "hp": 40, "dmg": 9, "xp": 6, "person": "lookout", "faction": "outlaws",
		"attacks": [{"el": "", "form": "strike", "cd": 1.6, "range": 60}]},
	"rook": {"id": "rook", "name": "Rook", "c": "#a86a52", "r": 13, "sp": 84, "hp": 60, "dmg": 0, "xp": 10, "person": "rook", "faction": "outlaws",
		"attacks": [{"el": "", "form": "strike", "cd": 99.0, "range": 10}]},
}
## Where each one is and which way they look. seven: there too if you had already broken their camp. fire: sits at that one.
const WATCH := [
	{"id": "ramp1", "kind": "lantern", "at": [91.6, 43.4], "face": -28, "sweep": .7, "lamp": {}},
	{"id": "ramp2", "kind": "lantern", "at": [94.2, 47.4], "face": -78, "sweep": .8, "lamp": {}},
	{"id": "west1", "kind": "bandit_archer", "at": [70.2, 45.3], "face": 141, "sweep": .16, "fire": 0, "seven": true},
	{"id": "west2", "kind": "bandit", "at": [67.4, 48.0], "face": -49, "sweep": .16, "fire": 0},
	{"id": "east1", "kind": "thug", "at": [79.7, 44.5], "face": -38, "sweep": .16, "fire": 1, "seven": true},
	{"id": "east2", "kind": "bandit", "at": [82.2, 44.6], "face": -133, "sweep": .16, "fire": 1},
	{"id": "south1", "kind": "bandit_archer", "at": [80.2, 61.6], "face": -18, "sweep": .16, "fire": 2, "seven": true},
	{"id": "south2", "kind": "bandit", "at": [82.4, 62.8], "face": -103, "sweep": .16, "fire": 2},
	{"id": "rounds", "kind": "lantern", "at": [71.0, 55.3], "face": -40, "sweep": .4, "lamp": {}, "seven": true,
		"route": [[71.0, 55.3], [74.6, 50.0], [76.2, 45.0], [77.4, 41.8], [83.0, 41.4], [87.0, 42.2], [86.8, 47.0], [85.6, 50.6], [82.6, 56.4], [74.6, 59.6]]},
	{"id": "edge", "kind": "lantern", "at": [77.0, 33.4], "face": 0, "sweep": .4, "lamp": {}, "seven": true,
		"route": [[85.6, 33.0], [86.6, 35.8], [93.0, 36.0], [86.6, 35.8], [85.6, 33.0], [80.0, 33.2], [73.0, 33.8], [66.0, 33.8], [73.0, 33.8], [80.0, 33.2]]},
	{"id": "lookout", "kind": "lantern", "at": [57.0, 57.0], "face": -14, "sweep": .95, "lamp": {"reach": 520.0, "half": .4, "strength": 1.0, "round": 70.0, "glow": .5, "c": "#ffd9a0"}, "stays": true, "high": true, "seven": true},
	{"id": "rook", "kind": "rook", "at": [72.9, 38.5], "face": -80, "sweep": .06, "stays": true, "seven": true},
]
## Whoever looks into a fire doesn't see far into the dark: this much of what the others do.
const DAZZLED := .5

## The three fires: how far they light and how much; what puts them out, what lights them; how long after somebody misses the light, how
## far off, and how long they take over it.
const FIRES := [[68.6, 46.6], [81.0, 43.2], [82.0, 61.0]]
const FIRE := [330.0, .95, "#ffb060"]
const DOUSES := ["water", "wind", "sand", "frost", "steam"]
const LIGHTS := ["fire", "lightning"]
const MISSED := 1.0
const MISSED_FAR := 620.0
const RELIGHT := 5.0

## Rook's corner: his lamp, the crate and how often what is in it beats; how he works.
const LAMP := [74.0, 38.9]
const LAMP_LIGHT := [165.0, .85, "#ffc98a"]
const CRATE := [75.4, 39.4]
const TIPS_AT := Vector2(-34, 10)      # where he stands to tip it, and sits on it afterwards
const BEAT := 4.0
const TAP := 1.5

## The quarrymen that night: behind the barrier's gate, and by the door once it is over (with you).
const POSTS := {"thora": [104.0, 37.6, 150], "dunstan": [103.0, 34.8, 130], "jory": [105.4, 34.4, 140], "roald": [104.9, 39.4, 160], "merrin": [101.2, 34.2, 120], "aila": [106.6, 37.4, 155], "ansel": [107.2, 39.8, 165], "berit": [108.0, 36.4, 160]}
const YOU := [105.6, 36.2]
const GATE := [102.0, 36.8]
const DOWN := {"thora": [73.6, 41.2, -100], "dunstan": [69.0, 39.6, -20], "jory": [77.2, 41.0, 180], "roald": [78.6, 41.8, 190], "merrin": [71.0, 43.4, -60], "aila": [70.0, 41.6, -40], "ansel": [76.4, 44.8, -120]}
const DOWN_YOU := [72.2, 40.9]
const DAWN := [105.6, 36.2]
## Those who come down shouting when you are seen (Berit stays at the gate), by where, and those the night can take.
const CHARGE := ["roald", "thora", "aila", "merrin", "dunstan", "ansel", "jory"]
const CHARGE_WAY := [[102.0, 36.8], [99.4, 39.0], [94.6, 42.8]]
const MORTAL := ["ansel", "roald", "merrin", "aila"]
const BLEED := 9.0
## They cut stone, they don't fight: how hard they hit and are hit, against what a companion does and bears, and how often they don't
## get out of the way; and how much sooner the outlaws go for them than for you, with their picks and their shouting.
const ARM := .4
const FRAIL := 2.1
const CLUMSY := .55
const BAIT := .55
## How long each outlaw takes to get up with the alarm (at least, and at most this much more); and how long one who has given up
## waits for you before a quarryman ties him up.
const ROUSED := [.3, 2.4]
const TIES := 6.0
const LAMPS := {"thora": [190.0, .7], "merrin": [190.0, .7]}      # who carries one down

## The rope ladder on the west wall, by where they come and go: who walks the edge minds it, and comes down it if there is trouble
## (seconds). And the one who was away that night: his way there, along the ledge.
const CLIMB := 1.3
const LADDER := [53.4, 42.6]
const RUNNER := [[58.6, 34.6], [55.6, 37.6], [53.2, 40.9]]

## What each answer moves in you, and what gets about. (Eleven people in one night count together about as much as a camp.)
const SHARE := .35
const LIE := -9.0
const WORD := {"unseen": 12.0, "seen": 9.0}
const EXTRA := 160            # experience, if nobody saw you
const HALF_XP := .5           # of the quest's, for a night in which there was nobody

## Three days after the lie: what climbs out finds the barrier asleep.
const TURNS := 3.0
const LOOSE := [["spiker", 80.4, 46.0], ["pebble", 82.6, 48.4], ["brute", 78.4, 52.6], ["pebble", 87.0, 45.0], ["spiker", 90.4, 49.6], ["quaker", 75.6, 46.4], ["pebble", 70.4, 52.0]]
## Your half, where he said it would be.
const HALF := [65.8, 42.6]

## Piles of stones for those who fall, by the trench; whoever comes to live in the two empty houses; and Rook, if he is tied up there.
const LEFT := {"ansel": "hammer", "roald": "pick", "merrin": "pick", "aila": "bucket"}      # (what lies on each)
const GRAVES := [[104.5, 135.4], [106.5, 135.2], [102.7, 135.0], [105.4, 137.2]]
const BY_GRAVE := [102.6, 136.5, -30]
const HOMES := {"hedda": [105.0, 153.9, -120], "wilmot": [81.4, 139.0, 70]}
const WHEEL := [84.4, 151.5]
## Whoever came back hangs the washing out by their house: the first family, and the second.
const WASHING := [[101.6, 158.4, 62], [74.8, 134.8, 96]]

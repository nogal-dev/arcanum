class_name BeaconData
## "Three flashes" (v0.127, docs/zona-marisma-misiones.md): places, in squares of the marsh, and numbers. Distances without T are in units.

const QUEST := "beacon"
const ZONE := "marsh"
const CAMP := "beacon"
const HOUSE := "keeper"
const T := 48.0
const XP := 360

const BLOW := {"el": "", "form": "strike", "cd": 1.6, "range": 60}
const KNIFE := {"el": "", "form": "shot", "cd": 2.3, "range": 340}
const FOES := {
	"smuggler": {"id": "bandit", "name": "Smuggler", "c": "#4f6a78", "r": 13, "sp": 92, "hp": 42, "dmg": 9, "xp": 6, "person": "smuggler", "faction": "outlaws", "attacks": [BLOW]},
	"smuggler_knife": {"id": "bandit", "name": "Smuggler", "c": "#4f6a78", "r": 12, "sp": 82, "hp": 32, "dmg": 9, "xp": 6, "person": "smuggler", "faction": "outlaws", "attacks": [KNIFE, BLOW]},
	"lisle": {"id": "lisle", "name": "Lisle", "c": "#8a4a5a", "r": 14, "sp": 90, "hp": 82, "dmg": 12, "xp": 18, "person": "lisle", "faction": "outlaws", "attacks": [KNIFE, BLOW]},
}

const TOWER := [197.6, 65.8]
## On the mud between the drowned wood and the headland: they go to any light of yours, and leave you the way. Lit, few stay.
const WISPS := [[145.4, 85.6], [148.0, 81.8], [151.6, 79.4], [149.6, 80.4], [146.6, 83.8]]
const WISPS_LIT := 2
## Its door, and where you stand before it.
const DOOR := [196.12, 68.36]
const CRATES := [196.4, 73.4]
const QUAY := [203.0, 79.0]
const BELL := [200.6, 72.4]

## Lisle, at the keeper's table (squares of the house), and the rest about the headland: who, where, which way they look.
const AT_TABLE := [2.0, 2.5, 0.0]
const MEN := [
	{"id": "quay", "kind": "smuggler", "at": [202.2, 76.4], "face": 80.0},
	{"id": "crates", "kind": "smuggler_knife", "at": [198.6, 71.4], "face": 160.0},
	{"id": "tower", "kind": "smuggler", "at": [195.0, 70.0], "face": 100.0},
	{"id": "door", "kind": "smuggler_knife", "at": [193.4, 67.4], "face": 200.0},
	{"id": "north", "kind": "smuggler", "at": [194.2, 61.8], "face": 265.0},
]
## How near Lisle, the crates and the lighthouse's door have to be.
const TALKS := 132.0
const NEAR := 78.0
const BY_DOOR := 60.0

## The one who runs to the lamp: how long after the alarm, how fast, how long he takes to light it up there; and those who come to it.
const RUNS := 1.4
const HURRY := 1.55
const LIGHTS := 7.0
const COMES := 5.0
const BOAT_WAY := [[208.4, 97.0], [206.6, 89.0], [205.0, 81.6]]
const BOAT_SPEED := 128.0
const CREW := ["smuggler", "smuggler_knife", "smuggler"]
const THROWN := .4            # what coming down takes from him, of his health

## The evening: the boat you row, from the village's quay; where you land, and who waits there.
const START := [116.0, 74.6]
const LAND := 190.0           # from the quay's end
const YOU := [202.6, 77.4]
const ABEL := [203.3, 78.2]
const EVE := [
	{"id": "lisle", "kind": "lisle", "at": [201.8, 75.5], "face": 65.0},
	{"id": "left", "kind": "smuggler", "at": [200.7, 74.2], "face": 60.0},
	{"id": "right", "kind": "smuggler", "at": [201.6, 74.0], "face": 75.0},
	{"id": "crates", "kind": "smuggler_knife", "at": [198.2, 72.0], "face": 40.0},
	{"id": "house", "kind": "smuggler_knife", "at": [195.6, 69.8], "face": 40.0},
]
## The two covered boats by the quay, and where whoever was in them lands on it.
const HIDDEN := [[200.4, 80.2, 70.0], [205.6, 76.0, 62.0]]
const OUT := [[201.6, 75.6], [202.8, 75.8], [201.2, 73.6], [202.4, 74.2]]
## Who may owe you enough to come, and how long they last on the ground.
const HELP := ["corbin", "tilde", "marl", "gil"]
const LASTS := 16.0
## Taking Abel away, if you change your mind: how long it takes them to have him in the boat.
const DRAG := 17.0

const SHARE := 150
const SHARE_MORE := 300

const WORD := {"out": 16, "trap": 22, "lost": 6}
const TRUST := {"out": 6.0, "trap": 7.0, "lost": 3.0}
const SOLD_KARMA := -20.0
const SOLD_WORD := 24
const ENEMIES := 14
## Each of them counts this much, for what you do with whoever yields.
const PART := .5

## Where Abel is once it is lit, and the salt ship by the village; the beam: how fast it turns, how far, how wide.
const AT_HOME := [195.4, 69.4]
const SHIP := [122.6, 71.6, -8.0]
const BEAM := [.32, 2100.0, .10]

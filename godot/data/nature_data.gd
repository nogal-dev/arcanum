class_name NatureData
## What creatures are made of, and how each of your elements shows on them (docs/naturalezas.md). A reaction is something
## that happens, never more or less damage. The rules are in world/natures.gd.

const LEARN_COLOR := Color("#ffd76a")
const STIR_COLOR := Color("#ff6a4a")
## Seconds before the same element can do it again to the same creature; for a guardian, any of them.
const AGAIN := 6.0
const AGAIN_STIR := 10.0
const AGAIN_BOSS := 12.0
## shrink: how much of its reach is left, and how long it waits for that attack. slow: how much slower. crack: how long it
## stays cracked, and the stun of the next hit. spread: how near, and to how many. sweep: how much farther a push goes, and
## for how long. stir: how much of the wait for its next attack is left (never less than the warning, Foretell.LEAD).
const SHRINK := .5
const SHRINK_SECS := 6.0
const SLOW := .4
const SLOW_SECS := 3.0
const CRACK_SECS := 3.0
const CRACK_STUN := .8
const SPREAD_NEAR := 150.0
const SPREAD_MAX := 2
const SWEEP := 2.0
const SWEEP_SECS := .6
const STIR := .5
## Stacks of burning that split stone.
const HOT_STONE := 3

const WORDS := {
	"cut": "Cut short",
	"shrink": "Shrinks",
	"slow": "Slows",
	"crack": "Cracks",
	"spread": "Spreads",
	"sweep": "Swept away",
	"stir": "Stirred up",
}

## Each nature: its name and who is made of it (people and the dungeon masters are of none).
const NATURES := {
	"ember": {"name": "Made of embers", "who": ["imp", "cinderling", "flarecaller", "emberlancer", "warden"]},
	"stone": {"name": "Made of stone", "who": ["brute", "pebble", "spiker", "quaker", "minegolem", "colossus"]},
	"water": {"name": "Made of water", "who": ["droplet", "eelstrike", "jelly", "warden2", "inkling", "paperfrog", "penfish", "scrollsnake", "octoreader", "inkcrab"]},
	"frost": {"name": "Made of frost", "who": ["archer", "rimeling", "glacier", "witch", "rimeheart", "frostworm", "icespider"]},
	"air": {"name": "Made of air", "who": ["devil", "wisp", "hawk", "zephyr", "galecaller", "skylancer", "tempest", "windweasel", "nightjar", "sickles"]},
	"iron": {"name": "Made of iron", "who": ["sentinel", "forgegolem", "stormsentry"]},
	"plant": {"name": "Made of plants", "who": ["lurker"]},
}

## What each element does to each nature: the reaction and the line in your bestiary.
const TABLE := {
	"ember": {
		"fire": ["stir", "It feeds on it, and its next attack comes sooner."],
		"water": ["cut", "Just before it attacks, it puts out what it was preparing."],
		"earth": ["shrink", "It covers the flame: its next attack reaches half as far."],
		"wind": ["sweep", "It carries it off like a spark, twice as far."],
		"frost": ["slow", "It numbs it, and it moves slowly."],
		"sand": ["shrink", "It smothers the flame: its next attack reaches half as far."],
	},
	"stone": {
		"earth": ["stir", "It is more of the same stone, and its next attack comes sooner."],
		"fire": ["crack", "Heated enough, with three stacks of burning, the rock splits: the next hit stuns it."],
		"water": ["slow", "It soaks in and weighs it down."],
		"wind": ["shrink", "It wears it away: its next attack reaches half as far."],
		"steel": ["crack", "It goes in like a chisel: the next hit stuns it."],
		"plant": ["slow", "The roots get into its cracks and hold it back."],
	},
	"water": {
		"water": ["stir", "It drinks it in, and its next attack comes sooner."],
		"fire": ["shrink", "It boils away: its next attack reaches half as far."],
		"earth": ["slow", "It turns to mud."],
		"wind": ["sweep", "It scatters it, twice as far."],
		"frost": ["slow", "It thickens almost to ice."],
		"plant": ["shrink", "The roots drink it: its next attack reaches half as far."],
		"lightning": ["spread", "The water carries it to those nearby."],
	},
	"frost": {
		"frost": ["stir", "It is its own cold, and its next attack comes sooner."],
		"fire": ["cut", "Just before it attacks, it melts what it was preparing."],
		"earth": ["crack", "The ice splits with the blow: the next hit stuns it."],
		"wind": ["sweep", "It slides on its own ice, twice as far."],
		"steel": ["crack", "The edge splits the ice: the next hit stuns it."],
		"steam": ["shrink", "It melts little by little: its next attack reaches half as far."],
	},
	"air": {
		"wind": ["stir", "It spins faster with it, and its next attack comes sooner."],
		"fire": ["spread", "The flame travels with it to those nearby."],
		"water": ["shrink", "The rain weighs it down: its next attack reaches half as far."],
		"earth": ["slow", "It fills with dirt and grows heavy."],
		"sand": ["slow", "It fills with sand and grows heavy."],
	},
	"iron": {
		"steel": ["stir", "It mends itself with it, and its next attack comes sooner."],
		"fire": ["shrink", "It softens the metal: its next attack reaches half as far."],
		"water": ["crack", "On burning iron, it splits it: the next hit stuns it."],
		"frost": ["crack", "On burning iron, it splits it: the next hit stuns it."],
		"earth": ["crack", "It dents the plate: the next hit stuns it."],
		"lightning": ["spread", "It jumps from iron to iron, to those nearby."],
		"steam": ["slow", "It rusts its joints."],
	},
	"plant": {
		"plant": ["stir", "It takes root in it, and its next attack comes sooner."],
		"fire": ["spread", "It burns, and passes it on to those nearby."],
		"wind": ["shrink", "It strips its leaves: its next attack reaches half as far."],
		"steel": ["cut", "Just before it attacks, it prunes what it was preparing."],
		"frost": ["slow", "It puts it to sleep for the winter."],
	},
}

## Old Maren on her first spell: the same element as yours, on the wrong creature.
const ASK_MAREN := "What was your first spell?"
const TALES := {
	"fire": "My first spell was fire, like yours. I threw it at an ember salamander, very proud of myself. It lit up like a feast day and had its next one in the air before I did. I ran home with my sleeve smoking.",
	"water": "My first spell was water, like yours. I threw it at a droplet, of all things. It drank it to the last drop and came back for me, quicker than before. I was drying my boots for three days.",
	"earth": "My first spell was earth, like yours. I threw it at a pebble sprite. It put my stone on its shoulder, as if I had made it a present, and threw me one of its own at once. I still have the mark.",
	"wind": "My first spell was wind, like yours. I threw it at a dust devil. It only spun faster, and it was on me before I could laugh. I found my hat a week later.",
}

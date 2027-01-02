class_name NatureData
## What creatures are made of, and how each of your elements shows on them (docs/naturalezas.md). A reaction is something
## that happens, never more or less damage. The rules are in world/natures.gd. Since v0.219 (the owner's) it goes by the body and not by the
## element: what is made of its element has the whole table; animals, and those of paper or glass, only what would really happen to them.

const LEARN_COLOR := Color("#ffd76a")
const STIR_COLOR := Color("#ff6a4a")
## Cutting an attack short is a matter of timing, as a perfect block is: only at the end of a charge that is seen, for CUT seconds, or
## CUT_LONG when it takes longer than LONG. And never two in a row: after one, it has to get an attack out first.
const CUT := .5
const CUT_LONG := .8
const LONG := 1.5
## How long those with no picture of their own yet gather what they throw, so that it is seen.
const GATHERS := {"rimeling": .6}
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

## Each nature: its name and who is made of it (people and the dungeon masters are of none). What you find out is known of all of them; with
## "each", only of that one.
const NATURES := {
	"ember": {"name": "Made of embers", "who": ["cinderling", "warden"]},
	"stone": {"name": "Made of stone", "who": ["brute", "pebble", "spiker", "quaker", "minegolem", "colossus"]},
	"water": {"name": "Made of water", "who": ["droplet", "warden2"]},
	"frost": {"name": "Made of frost", "who": ["archer", "rimeling", "glacier", "rimeheart"]},
	"air": {"name": "Made of air", "who": ["devil", "wisp", "zephyr"]},
	"iron": {"name": "Made of iron", "who": ["sentinel", "forgegolem", "stormsentry"]},
	"plant": {"name": "Made of plants", "who": ["lurker"]},
	"coat": {"name": "Fur or feathers", "who": ["windweasel", "nightjar", "sickles", "hawk"]},
	"salamander": {"name": "An animal, with an ember in its throat", "who": ["imp"]},
	"mantis": {"name": "An insect, with iron pokers", "who": ["emberlancer"]},
	"pot": {"name": "An iron pot, with a fire inside", "who": ["flarecaller"]},
	"swims": {"name": "An animal of the water", "who": ["eelstrike", "jelly", "penfish"], "each": true},
	"reader": {"name": "An animal, with a book of paper", "who": ["octoreader"]},
	"paper": {"name": "Made of wet paper", "who": ["paperfrog"]},
	"parchment": {"name": "Made of parchment", "who": ["scrollsnake"]},
	"inkwell": {"name": "An animal, in a glass inkwell", "who": ["inkling"]},
	"tank": {"name": "An animal, in a glass tank", "who": ["inkcrab"]},
	"worm": {"name": "An animal that lives under the ice", "who": ["frostworm"]},
}

## What each element does to each nature: the reaction and the line in your bestiary. ("frost/cut": a second one of the same element.)
const TABLE := {
	"ember": {
		"fire": ["stir", "It feeds on it, and its next attack comes sooner."],
		"water": ["cut", "At the very end of its charge, when it shines, it puts out what it was preparing."],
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
		"fire": ["cut", "At the very end of its charge, when it shines, it melts what it was preparing."],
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
		"steel": ["cut", "At the very end of its charge, when it shines, it prunes what it was preparing."],
		"frost": ["slow", "It puts it to sleep for the winter."],
	},
	"coat": {"water": ["slow", "Soaked, it goes more slowly."]},
	"salamander": {
		"fire": ["stir", "It eats it, and its next attack comes sooner."],
		"water": ["cut", "With its throat swollen, at the last moment, it puts out the ember."],
	},
	"mantis": {
		"water": ["cut", "At the last moment before it throws them, its pokers go cold."],
		"frost": ["cut", "At the last moment before it throws them, its pokers go cold."],
	},
	"pot": {
		"fire": ["stir", "It comes to the boil sooner."],
		"water": ["cut", "At the last moment before it blows, it goes off the boil."],
		"frost": ["cut", "At the last moment before it blows, it goes off the boil."],
	},
	"swims": {"lightning": ["spread", "In the water, it goes on to those nearby."]},
	"reader": {"fire": ["cut", "At the last moment of its reading, it burns the page."]},
	"paper": {"fire": ["spread", "First it dries it; with three stacks of burning it catches, and passes it on to those nearby."]},
	"parchment": {
		"fire": ["spread", "It burns, and passes it on to those nearby."],
		"water": ["slow", "It goes soft, and moves slowly."],
	},
	"inkwell": {
		"water": ["crack", "On hot glass, it cracks it: the next hit stuns it."],
		"frost": ["crack", "On hot glass, it cracks it: the next hit stuns it."],
	},
	"tank": {
		"water": ["crack", "On hot glass, it cracks it: the next hit stuns it."],
		"frost": ["crack", "On hot glass, it cracks it: the next hit stuns it."],
		"frost/cut": ["cut", "As it is about to flick it at you, the ink freezes."],
	},
	"worm": {"fire": ["cut", "At the last moment before it bites, it makes it hide."]},
}

## Old Maren on her first spell: the same element as yours, on the wrong creature.
const ASK_MAREN := "What was your first spell?"
const TALES := {
	"fire": "My first spell was fire, like yours. I threw it at an ember salamander, very proud of myself. It lit up like a feast day and had its next one in the air before I did. I ran home with my sleeve smoking.",
	"water": "My first spell was water, like yours. I threw it at a droplet, of all things. It drank it to the last drop and came back for me, quicker than before. I was drying my boots for three days.",
	"earth": "My first spell was earth, like yours. I threw it at a pebble sprite. It put my stone on its shoulder, as if I had made it a present, and threw me one of its own at once. I still have the mark.",
	"wind": "My first spell was wind, like yours. I threw it at a dust devil. It only spun faster, and it was on me before I could laugh. I found my hat a week later.",
}

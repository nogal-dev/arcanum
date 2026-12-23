class_name StartData
## The words and numbers of a new game (v0.110, ui/new_mage.gd): the steps, the races as they are told there, and the
## little show of each element's first spell. What a race really does is in RaceData.fx.

const STEPS := {"race": "Race", "look": "Looks", "element": "Element", "name": "Name"}
const ORDER := ["race", "look", "element", "name"]

## Each race: a line about them, and what being one does ([1, ...] in your favour, [-1, ...] against).
const RACES := {
	"human": {"about": "They live everywhere and turn their hand to everything. Nothing comes easy to them, and nothing is beyond them.",
		"does": [[1, "+15% character experience"]]},
	"elf": {"about": "They live so long that they never stop learning new things, and they are quick at it. Sturdy they are not.",
		"does": [[1, "Magic you have not opened yet grows 30% faster"], [-1, "10% less maximum health"]]},
	"dwarf": {"about": "They go deep. What a dwarf takes up is never left half learned.",
		"does": [[1, "Past base mastery, mastery comes 20% faster"], [1, "+15% maximum health"], [-1, "Your dash takes 15% longer to come back"]]},
	"halfling": {"about": "Small and light on their feet. They learn from a blow by watching it go past.",
		"does": [[1, "Your dash comes back 25% sooner"], [1, "Dodging enemy magic teaches 30% more"]]},
	"orc": {"about": "They learn the hard way: whatever has hit them once, they know.",
		"does": [[1, "Being hit by enemy magic teaches 50% more"], [1, "+10% maximum health"], [-1, "Dodging teaches 25% less"]]},
}
const FOR_GOOD := "Your race is for good: you cannot change it later."

const LOOK_LATER := "You can change all of this later, on the Mirror page of your grimoire."
const FROM_ABOVE := "This is how you will look in the world"

const ELEMENT_H := "Your first element"
const ELEMENT_LEAD := "You are a wandering mage with almost nothing: one element, and the simplest form of magic, the orb. The rest you will learn by using magic and by facing it."
const ELEMENT_ASK := "Touch the four runes to see what each one does. You will come to master them all; choose the one you begin with."
const FIRST_SPELL := "Your first spell"
const NOT_YET := "Choose an element to go on"

const READY := "Ready to go"
const KEYS_H := "The controls"
const NEXT := "Next"
const BEGIN := "Begin"

## Where each element's rune is on the circle, in degrees: the way its road leaves Hollowmere.
const AT := {"earth": -90.0, "fire": 0.0, "water": 90.0, "wind": 180.0}

## The show of the first spell, in seconds: it is raised, it flies (at its own speed), and what it does is seen.
const RAISE := .5
const FLY := .55
const SEEN := 1.7

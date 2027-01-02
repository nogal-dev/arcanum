class_name SizeData
## How big each creature is (docs/tamanos.md): how tall beside a human mage, in hundredths, and how wide, in squares. The bestiary tells it in
## metres. The owner has still to close this table; the world draws its creatures by their own sizes until then.

const MAGE := 1.75        # a human mage, in metres
const SQUARE := 1.5       # a square, in metres
## Your own height, in metres.
const RACES := {"human": 1.75, "elf": 1.85, "dwarf": 1.35, "halfling": 1.1, "orc": 1.95}

const TALL := {"frostworm": 60, "icespider": 45, "windweasel": 26, "nightjar": 14, "sickles": 36, "ironimp": 90, "beatling": 100, "heap": 95, "deaf": 88, "droplet": 40, "inkling": 24, "paperfrog": 32, "penfish": 38, "scrollsnake": 30, "octoreader": 62, "inkcrab": 92, "wisp": 42, "imp": 45, "rimeling": 45, "cinderling": 45, "hawk": 50, "devil": 55, "zephyr": 55, "pebble": 55, "spiker": 65,
	"galecaller": 85, "assassin": 90, "archer": 92, "bandit_archer": 95, "tide": 97, "cultist": 100, "bandit": 102, "shaman": 103, "skylancer": 108, "chief": 112,
	"flarecaller": 80, "emberlancer": 140, "thug": 120, "witch": 120, "eelstrike": 34, "jelly": 60, "lurker": 125, "quaker": 130, "sentinel": 135, "warden2": 140,
	"stormsentry": 145, "brute": 145, "glacier": 175, "minegolem": 185, "forgegolem": 195, "tempest": 210, "sovereign": 230, "archivist": 230, "rimeheart": 240,
	"forgemother": 250, "stoneheart": 270, "warden": 320, "colossus": 360, "sip": 50, "gulp": 170}
## Not for people: nobody writes down how wide somebody is.
const WIDE := {"frostworm": .5, "icespider": 1.4, "windweasel": 1.1, "nightjar": .7, "sickles": 1.5, "ironimp": 1.3, "beatling": 1.2, "heap": 2.1, "deaf": 6.6, "droplet": .46, "inkling": .5, "paperfrog": .8, "penfish": 1.2, "scrollsnake": 1.6, "octoreader": 1.5, "inkcrab": 2.0, "wisp": .36, "imp": .65, "rimeling": .42, "cinderling": .52, "hawk": 1.0, "devil": .5, "zephyr": .5, "pebble": .64, "spiker": .68,
	"eelstrike": 1.8, "jelly": 1.6, "lurker": 1.2, "sentinel": 1.0, "warden2": 1.1, "stormsentry": 1.1, "quaker": 1.76, "brute": 1.91, "glacier": 2.0, "minegolem": 2.1,
	"flarecaller": .82, "emberlancer": 1.1, "forgegolem": 2.2, "tempest": 2.0, "sovereign": 2.3, "archivist": 2.5, "rimeheart": 2.6, "forgemother": 2.6, "stoneheart": 3.0, "warden": 4.0, "colossus": 3.9, "sip": .6, "gulp": 1.8}
## Those that hang in the air, and how high, in human mages (the drawing beside you).
const FLOATS := {"wisp": .25, "jelly": .15, "nightjar": .2}
## How much one differs from another of its kind: creatures hardly, people more, and there is only one of each master.
const VARIES := .05
const PEOPLE_VARY := .1

## How many you have to beat to know how tall and wide it is, and then to draw it beside you and know how much they differ (owner: fewer where
## few of them live). Before that, by eye. Those there is only one of, at once.
const TIMES := [5, 20]
const TIMES_FEWER := {"icespider": [2, 5], "nightjar": [3, 10], "shaman": [3, 10], "lurker": [3, 10], "archer": [3, 10], "eelstrike": [2, 3], "penfish": [3, 10], "scrollsnake": [3, 10], "octoreader": [2, 3], "inkcrab": [2, 5], "flarecaller": [3, 10], "emberlancer": [3, 10], "forgegolem": [3, 10],
	"glacier": [2, 5], "galecaller": [2, 5], "sentinel": [2, 5], "quaker": [2, 5], "skylancer": [2, 5], "stormsentry": [2, 5],
	"bandit": [2, 5], "bandit_archer": [2, 5], "thug": [2, 5], "assassin": [2, 5], "cultist": [2, 5], "chief": [2, 3],
	"jelly": [2, 3], "warden2": [2, 3], "minegolem": [2, 3]}

## By eye, and what you write under the drawing: up to this many times your height.
const BY_EYE := [[.38, "It doesn't come up to my knee.~size"], [.62, "It comes up to my waist.~size"], [.88, "It comes up to my chin.~size"], [1.12, "About as tall as me.~size"],
	[1.35, "A head taller than me.~size"], [1.75, "I come up to its shoulder.~size"], [2.3, "I come up to its belly.~size"], [99.0, "I don't even come up to its waist.~size"]]
## And something of its own, for those the Cartographer has drawn from the front.
const OWN := {"pebble": "And its fists nearly drag along the ground.", "spiker": "Its claws touch the ground without its bending down.",
	"brute": "And that is bent over as it is.", "quaker": "And that is sitting down."}

const HEAD := "Its size"
const NOT_YET := "I would have to see one lying still."
const MORE := "A few more, and I will be able to measure it."
const HOW_MUCH := "Are they all like this one?"
const TALL_AS := "Height"
const WIDE_AS := "Width"
const SOME := "some {a} {unit}"
const BETWEEN := "between {a} and {b} {unit}"
const COMPARE := "Draw it beside me"
const BACK := "Back to its page"
const MEMORY := "Beside me, drawn from memory."
const ME := "me"

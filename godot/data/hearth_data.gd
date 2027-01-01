class_name HearthData
## Conjuring with nothing about to answer (v0.82; docs/conjurar-en-el-mundo.md, sections 6 to 8): the campfire and
## light. They are the only free conjurings. None of them teaches mastery, so nobody lights fires to level.

const REACH := 130.0          # how near a stalk, torch or campfire answers
const AHEAD := 62.0           # how far in front of you a thing is made

## The campfire. Beside it, health and mana come back (shares of the maximum a second, on top of your own); each base
## element you have adds its part. You rest by it for as long as you like (Rest), and once you are up it is out.
const CAMP_ROOM := 30.0       # how much room it takes
const SEAT := 54.0            # how far from it you sit
const HELD := .35             # seconds you stay put once you are up, unless you let go of the stick first
const CAMP_HP := .035
const CAMP_MANA := .04
const CAMP_EARTH := 1.35      # a wall round it: this much faster
const CAMP_WIND := 1.25       # a breeze: this much faster too
const CAMP_WATER := .015      # a spring: this much more health, and it clears what is on you
const RING := 104.0           # the wall: nothing on foot gets in, nor what it throws
const HANGS := [2.5, 44.0]     # where your sparks go: this far round from where your shoulders point, this far off
const WALL_N := 15            # its pieces, how deep each is (half), how long they take to come up, from the one farthest from you to those at your back, and how long they wait for your people
const WALL_R := 15.0
const WALL_UP := 1.07
const WALL_WAITS := 1.6
## Getting up after REST seconds beside it gives what each part gives, for GIFT_SECS; again only GIFT_WAIT after that.
const REST := 10.0
const GIFT_SECS := 180.0
const GIFT_WAIT := 600.0
const SETTLED := .08          # less damage taken
const FRESH := 1.35           # statuses on you run out this much faster
const TAILWIND := .08         # faster on foot
const GIFTS := {
	"earth": {"name": "Settled", "desc": "You take 8% less damage"},
	"water": {"name": "Fresh", "desc": "Statuses on you run out 35% faster"},
	"wind": {"name": "Wind at your back", "desc": "You move 8% faster"},
}

## Light: how far each reaches (world units) and how strong, in the dark.
const WISP_SECS := 90.0
const WISP := [430.0, .6]
const WISP_WIND := [580.0, .75]
const LANTERN := [700.0, .9]
const LANTERN_DRINKS := .6    # the share of the mana you recover that the lantern drinks
const TORCH := [400.0, .8]
const SHROOMS := [210.0, .5]
const CAMP := [520.0, .9]
const EMBER := [120.0, .4]
const STALK_SECS := 60.0
const MOST := 12              # torches and mushrooms a zone keeps; one more, and the oldest goes
## A rock of your own: a weight that stays where you set it, one at a time.
const ROCK_R := 29.0
const ROCK_WEIGHS := 2         # against you
const DRINK := 8.0            # mana for putting out a fire of yours (less than a conjuring costs)

const LINES := {
	"campfire": "A campfire.",
	"wisp": "A will-o'-wisp. It follows you.",
	"stirred": "The wind stirs the wisp: brighter, and for twice as long.",
	"lantern": "Caught sparks. They shine while your mana feeds them.",
	"lantern_off": "You let the sparks go.",
	"lantern_dry": "No mana left: the sparks go out.",
	"stalk": "A dry stalk grows. It would burn well.",
	"shrooms": "Mushrooms glow in the dark. They will stay.",
	"torch": "The stalk catches: a torch that stays lit.",
	"rock": "A heavy rock. You can carry it, and it stays until you raise another.",
	"out": "You take the fire back.",
}
## What the wheel calls each one (Conjure.options).
const NAMES := {
	"campfire": "Campfire", "wisp": "Will-o'-wisp", "stirred": "Stir the wisp", "lantern": "Spark lantern", "lantern_off": "Let the sparks go",
	"stalk": "Dry stalk", "shrooms": "Glowing mushrooms", "torch": "Torch", "rock": "Rock",
}
## The ones made from nothing, anywhere: your last choice among them is remembered.
const FREE := ["campfire", "wisp", "stirred", "lantern", "lantern_off", "stalk", "shrooms", "rock"]
## Those you put somewhere: you choose the spot, up to PLACE_REACH from you. How much room each takes.
const PLACED := {"stalk": 14.0, "shrooms": 14.0, "rock": ROCK_R}
const PLACE_REACH := 240.0
## What you can do by the fire, and what leads you to one.
const WAIT := "Wait"
const UP := "Get up"
const SIT := "Press {key} to rest by the fire"
const RELIGHT := "Press {key} to light your fire again and rest"
const HUNTED := "Not while something hunts you."
const HOMES := "Not here, among people's homes."
const NO_ROOM := "No room for it here."
const HIDDEN := "You can't reach there from here."

## The field notes: what you have found, in order. absorb: found by the other verb.
const NAME := "Campfire and light"
const NOTES := [
	{"id": "campfire", "el": "fire", "name": "Campfire", "line": "Out of a fight. You sit down beside it and get health and mana back; get up and it goes out. Water and wind give you more, and earth raises a wall that stops whatever goes on foot."},
	{"id": "wisp", "el": "fire", "name": "Will-o'-wisp", "line": "Fire, in the dark. A small light that follows you for a while."},
	{"id": "stirred", "el": "wind", "name": "Will-o'-wisp, then wind", "line": "It shines further and lasts twice as long."},
	{"id": "lantern", "el": "lightning", "name": "Spark lantern", "line": "The brightest light. It drinks your mana until you conjure lightning again."},
	{"id": "stalk", "el": "plant", "name": "Dry stalk", "line": "Grows anywhere and withers after a minute."},
	{"id": "shrooms", "el": "plant", "name": "Glowing mushrooms", "line": "Plant, in the dark. A faint light that stays."},
	{"id": "rock", "el": "earth", "name": "Rock", "line": "A weight that stays where you set it. One at a time: a new one, and the old one crumbles."},
	{"id": "torch", "el": "fire", "name": "Stalk, then fire", "line": "A torch that stays lit. Absorbing its fire puts it out."},
]

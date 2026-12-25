class_name SinkingData
## "The sinking road" (v0.123, docs/zona-marisma-misiones.md): places, in squares of the marsh, and numbers. The way itself, and
## the stretch of it that gives way, come with the map (tools/carto/marsh.py, "quest").

const QUEST := "sinking"
const ZONE := "marsh"
const T := 48.0

## Who goes with the cart (Mates, in every pose), and where each is when nothing is up: [x, y, looking to].
const CREW := {"tilde": [95.5, 72.9, 130.0], "marl": [94.7, 69.0, 70.0], "perkin": [97.6, 74.3, 200.0]}
## Sanna's door, and where she stands once she has come out of it.
const DOOR := [98.95, 64.1]
const OUT := [97.4, 64.7]

## Along the way, in squares: where the cart waits, where the fog comes down, where it stops for the lights, where it stops before
## the planks and where you may let go of it, and where the ship's boat is.
const START := 41.6
const FOG := 74.0
const STOP := 94.0
const EDGE := 99.4
const OVER := 111.4
const END := 114.6
const BOAT := [145.7, 108.8, 68.0]
const SPEED := 88.0
const YOU_PUSH := 74.0
## They wait for you if you fall behind.
const FAR := 620.0

## The fog: how much you see round you, in units.
const CLEAR := 300.0
const FOG_SECS := 5.0

## The yellow one: a man with a lantern on a pole. The way he goes, the soft ground across it, and those who lie in wait by it.
const YELLOW := [[131.6, 96.6], [127.4, 99.4], [122.4, 101.6], [117.6, 102.6], [112.0, 103.4]]
const MUD := [122.0, 101.7, 3.1]
const LURKING := [[["thug", 118.6, 105.6], ["bandit", 124.2, 97.6]], [["bandit", 118.6, 105.6], ["bandit_archer", 117.4, 98.4]]]
## He keeps this far ahead, at this pace or yours; he sees this far, in a cone this wide to each side; and hears you run from here.
const AHEAD := 330.0
const LEAD := [118.0, 215.0]
const SEES := 430.0
const CONE := 48.0
const HEARS := 210.0
const GRAB := 62.0
const MIRE := .34

## The white ones: how many, where they drift, from how far they see a light, and how long they have to be at it.
const PALE := [147.6, 84.6]
const PALES := 6
const PALE_SEES := 1150.0
const GATHER := 3.6
## The lighthouse, whose three flashes they go to.
const LIGHTHOUSE := [197.6, 65.8]

## The blue one: where it waits, and the plates of ice under your feet if you go after it. Seconds from the first creak.
const BLUE := [148.0, 97.4]
const PLATES := [[146.3, 98.0], [147.2, 97.7], [148.1, 97.5], [149.0, 97.3], [149.9, 97.1], [150.8, 97.0], [151.7, 96.9], [152.6, 96.8]]
const GIVES := 6.5
const PLATE := 36.0
const MELTS := 14.0
## The loose board, along the way.
const BOARD := 102.1

## What had already happened, by the light you left for last.
const CART_LOST := [118.6, 102.2, 188.0]
const TILDE_LOST := [120.8, 100.7]
const SUNK_CART := 105.6
const DROWNING := [152.0, 98.0]
const LASTS := 70.0
## (it goes faster with them on top of him, and slower if something else has their eye)
const PRESSED := 1.7
const EASED := .55

const WORD := {"ship": 14, "men": 6, "sea": 8}

class_name BurrowData
## The gallery behind Greystone Quarry's north mouth (v0.117, world/burrow.gd; its ground, tools/carto/burrow.py): a short one,
## held up by five rotten props. Places in squares.

const T := 48.0
const ZONE := "burrow"
const SIZE := [27, 36]
## Its middle, from the nest at the end to the way out, and how wide it is to each side.
const WAY := [[17.5, 6.5], [13.0, 11.5], [9.0, 16.0], [10.5, 21.5], [15.5, 25.0], [14.5, 30.5], [14.0, 36.0]]
const WIDE := [2.5]
## The props, the deepest first, and how many blows each bears (what is held counts little by little).
const PROPS := [[15.3, 8.7], [10.6, 13.6], [9.3, 19.0], [13.5, 23.0], [15.3, 27.9]]
const PROP_R := .55
const BEARS := 2.0
const TICK := .3
## Once a prop goes: how long its stretch of roof holds, and how long between one stretch and the next when they follow by themselves.
const HOLDS := 2.3
const FOLLOWS := 1.15
## Fire runs from one prop to the next, and they give out in order.
const BURNS := 3.4
const CATCHES := .3
const HURT := .4            # of your life, if the roof gets you
const SPAWN := [14.0, 33.4]
const NEST := [[18.2, 6.2, "spiker"], [16.6, 4.9, "pebble"], [19.6, 7.6, "pebble"], [9.4, 16.6, "pebble"]]

const WORDS := {
	"in": "{key}  Go into the gallery",
	"prop": "Rotten.",
	"creak": "The roof is talking.",
	"wrong": "The roof came down with a hollow behind it.",
	"caught": "You crawl out between the stones. Behind you there is still a gap.",
}

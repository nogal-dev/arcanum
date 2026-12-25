class_name WitchData
## "The one who freezes it" (v0.126, docs/zona-marisma-misiones.md): places, in squares of the marsh, and numbers. Distances without T
## are in units.

const QUEST := "witch"
const ZONE := "marsh"
const WHO := "witch"
const HOUSE := "witch"
const T := 48.0
const XP := 340

## Her ring of ice, and how far from its middle she goes; where you come onto it; and the part of the old road she holds from there.
const RING := [168.6, 121.0]
const REACH := 372.0
const YOU := [157.0, 116.6]
const HOLD := [155.6, 114.6]
const HOLD_R := 1.7
## Where Wystan waits, in his boat, and how far off she greets you if you know what she does.
const EDGE := [159.6, 125.6, -40.0]
const GREETS := 330.0
const NOTICES := 430.0
const TALKS := 120.0

## The plates of ice from the foot of her hill to the ring, and how big each is.
const TRAIL := [[112.6, 181.4], [113.6, 175.0], [114.6, 168.0], [117.6, 160.4], [123.0, 152.0], [131.0, 146.4], [141.0, 141.4], [151.0, 134.6], [158.4, 129.0], [161.6, 126.2]]
const STEP := 46.0
const PLATE := 34.0

## She turns her back: when first, how often, for how long, and how long something of yours already on its way doesn't count.
const FIRST := 9.0
const EVERY := 11.0
const BACK := 4.8
const GRACE := .9
## The times she has to turn and find you haven't hit her. A blow at the road with one of these holds it with her.
const TURNS := 3
const HOLDS := ["earth", "steel", "frost", "plant"]
const HELD := .34
const HELD_FLOW := .09
## On trial she doesn't fall: under this share of her health she turns at once.
const FLOOR := .25

## The ice that opens: how often, how long it warns, how long it stays open, how big, how many, and what falling in costs you.
const HOLE_EVERY := 6.5
const HOLE_WARNS := 1.35
const HOLE_STAYS := 11.0
const HOLE_R := 62.0
const HOLES := 4
const HOLE_HURTS := .12

## Her death: when she speaks, when the flame leaves her lantern, when it gets to the house, and when the view comes back.
const DIES := {"one": .7, "two": 4.6, "flame": 8.6, "house": 11.4, "back": 16.0, "end": 17.4}

## Inside her house, in its own squares: her bed, the table, the shelf; and where she is when she is at home.
const BED := [1.4, 1.2]
const TABLE := [2.5, 2.5]
const SHELF := [2.6, .3]
const AT_HOME := [3.8, 2.2, 150.0]

## Where you can look under the boards, from a boat, at low water.
const PILES := [148.4, 103.0]
const PILES_NEAR := 190.0
const LOW := .26

const KNEW_KARMA := -14.0
const TRUST_KARMA := 8.0
const WORD := {"dead": 10, "truth": 4, "lie": 8, "wystan": 14}
## Where you are when things happen in the village.
const DOOR := [93.4, 67.6]
## What each stretch that goes looks like going: seconds between them.
const GOES := 1.5

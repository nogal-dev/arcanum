class_name TideData
## The Saltmarsh's tide and its boats (v0.122; docs/zona-marisma.md). Heights are the ground's own (tools/carto/marsh.py): the
## tide only says how high the water stands.

## Where the water stands at low and at high tide; and once the Drowned Archive is quiet (the seal "tides"), when it drops for good.
const LEVEL := {"low": .16, "high": .52}
const AFTER := {"low": -.02, "high": .16}
## Seconds of each part. It is slow; a bell turns it at once.
const TIDE := {"low": 240.0, "rise": 18.0, "high": 120.0, "fall": 18.0}
## How much water over the ground you wade in, and how much takes your feet away.
const WADE := .02
const DEEP := .09
const SINK := .25
const SWEPT := .1
## They are at home in it.
const SWIM := ["tide", "lurker", "wisp", "droplet", "eelstrike", "jelly"]

## The bells on their frames: the village's, the causeway's end, the lighthouse's landing.
const BELLS := [[4972.8, 3792.0], [7171.2, 5481.6], [9628.8, 3475.2]]
const NEAR := 72.0

## A boat: how fast it goes, how it gathers way, how much water it needs, how near you get in from, and how far you step out.
const ROW := 215.0
const WAY := 1.5
const FLOAT := .07
const REACH := 104.0
const BY_ROPE := 170.0
const STEP := 92.0

const RISING := "The bell calls, and the sea comes in."
const FALLING := "The bell calls, and the sea goes out."
const TURNING := "The water is already on its way."
const IN := "The tide is coming in."
const SWEPT_SAY := "The water takes your feet and leaves you on dry ground."
const BELL_SAY := "Press {key} to ring the bell"
const BOARD := "Press {key} to take the boat"
const LAND := "Press {key} to step out"
const NO_CONJURING := "Not from a boat: it would tip over."

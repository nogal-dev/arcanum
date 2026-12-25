class_name MateData
## Those who fight on your side (v0.117, world/mates.gd): numbers. Distances in game units, times in seconds.

## How they walk, run and follow you, and how near they stay.
const WALK := 118.0
const RUN := 205.0
const FOLLOW := 96.0          # they come after you from farther than this
const LAG := 260.0            # and run from farther than this
const APART := 30.0           # between one and another
const APART_FIGHT := 42.0     # and round something they are fighting
## What a person bears: this much at level 1, more in harder zones as creatures do.
const HP := 74.0
const CART_HP := 150.0
const GROWS := 1.1
## Fear: how near a creature has to be for someone with no courage to crouch, and for how long after it has gone.
const SCARED := 250.0
const SCARED_SECS := 1.6
## Stones: from how far, how often, how hard, how many miss, how long they fly; and how far they keep.
const THROW := 330.0
const THROW_CD := [2.3, 3.4]
const STONE := 8.0
const MISS := .3
const WIND_UP := .55
const FLY := .42
const KEEP := 150.0
## The pick, for what comes too close.
const PICK := 58.0
const PICK_CD := 1.5
const PICK_DMG := 9.0
## Fallen, they get up by themselves; with you or another beside them, sooner.
const DOWN := 11.0
const HELP := 70.0
const HELPED := 3.0
const UP_WITH := .5
## Whoever may not get up lasts this much less with one of the others on top of them.
const PRESSED := 1.8
## A creature goes for whoever is nearest, counting them this much farther than you (over 1: it prefers you), and doesn't
## change its mind for less than this. What you hit turns on you for a while.
const LESS := 1.15
const STICK := .75
const ANGRY := 4.0
const CART_LESS := 2.0
## How often they talk while there is a fight; and how close two of them have to be for one's words to cover the other's:
## then only one is heard.
const BARK := 5.0
const VOICES := Vector2(210, 52)

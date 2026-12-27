class_name DropData
## "A drop" (v0.155, docs/zona-rimewater-misiones.md §1): places, in squares of Rimewater, and numbers. What is said is in DropWords.

const T := 48.0
const QUEST := "drop"
const ZONE := "rime"
const XP := 300
const GOOD := 6                      # karma for telling them, and for lying to them
const LIE := -14
const SORRY := 6

## The wall's face, from its south end to its north end; its picture is as long as this, from left to right.
const FACE := [87.0, 62.0, 48.0]     # x where you stand, and y at the picture's left and right ends
const BY_WALL := 80.0
const WIDE := 3840.0

## Where they stand: always, when the bell calls them, and afterwards.
const ILSE := [91.2, 57.8]
const CALLS := 420.0                 # she calls out when you come this near
const BELL := [105.7, 55.9]
const BY_BELL := 84.0
const RALLY := {"ilse": [105.4, 58.6], "gro": [103.6, 59.4], "anders": [107.4, 59.6], "sunniva": [108.6, 58.2], "leif": [102.4, 58.0], "eskil": [101.0, 60.6]}
const BEFORE_YRSA := [90.2, 54.2]
const COMES := 4.0                   # seconds after the bell before anything can be said

## The graves Eskil has dug, all empty.
const GRAVES := [[97.0, 67.2], [99.4, 67.5], [101.8, 67.1], [104.2, 67.4], [97.6, 71.3], [104.4, 71.2]]

## The fish: where it is in the lake, what opens the ice round it, and the pail.
const FISH := [110.4, 76.9]
const FISH_R := 1.1
const STRIKE := .13
const STRIKE_EVERY := .38
const CLOSES := .28                  # what each beat shuts of it again
const OPENS := {"fire": .5, "steam": .5, "steel": .5, "earth": .45, "lightning": .4}
const HELD := .04                    # held in the hand, each time it lands
const PAILS := [[92.4, 57.5], [92.9, 58.4]]
const BY_PAIL := 96.0
const WAKES := 14.0                  # seconds in the pail before it moves; and what it takes after each beat
const SEES := 460.0

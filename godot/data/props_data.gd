class_name PropsData
## "Props" (v0.165, docs/zona-rimewater-misiones.md §4): places, in squares of Rimewater, and numbers. What is said is in PropsWords.

const T := 48.0
const QUEST := "props"
const ZONE := "rime"
const XP := 350
const GOOD := 5                      # karma for each prop, up to three; and for the ledge, if they have all gone up
const WORD_GOOD := 20.0
const REST := 40.0                   # seconds after the last quest before Leif calls
const CALLS := 900.0

## Leif's three boxes, against the foot of the wall: the middle, and half of how long and how wide they are inside. The wall is on their left.
const BOXES := {
	"street": {"p": [85.1, 63.2], "half": [1.6, .72]},
	"lake": {"p": [86.8, 88.0], "half": [1.6, .72]},
	"cut": {"p": [78.5, 34.4], "half": [1.85, .66]}}
const NEAR := 900.0                  # they only work with you there

## The water: how much of a box each thing fills. In the cut, with the blocks in, there is a third of it left to fill.
const POURS := {"orb": .22, "lance": .24, "nova": .2}
const POUR := .18
const POUR_HELD := .025
const BOOK := .5
const STEAM := .3                    # steam's share of that
const GAPS := 3.0
const DRIES := {"fire": .18, "lightning": .0}      # what fire takes from the water, or from ice that isn't whole yet
const HAND := .0115                  # what each pair of hands puts in, a second, with buckets
const LEIF := .05                    # and Leif, or Ragna, between the blocks

## On the lake it comes up by itself, once the ice in the box is open.
const OPENS := {"fire": .5, "steam": .5, "steel": .5, "earth": .45, "lightning": .4}
const HELD := .04
const STRIKE := .13
const STRIKE_EVERY := .38
const RISES := .13
const BY_BAR := 84.0
const BAR := [88.9, 86.8]

## What comes out of the ice, to water that isn't ice yet.
const FIRST := 3.0                   # seconds with water in the box before the first
const EVERY := 6.0
const MOST := 3                      # at once
const ALL := 9                       # at each box, each time you are here
const WET := .1
const TREAD := 46.0                  # how near the box they are at it from
const SPILLS := .15                  # what each knocks out of it, a second
const FROM := {"street": [[84.6, 58.6], [84.4, 60.4], [84.2, 57.2]], "lake": [[86.8, 91.2], [86.6, 92.8], [88.6, 91.8]], "cut": [[77.0, 30.9], [83.6, 38.6], [78.4, 30.8]]}

## The blocks of flood ice for the cut: half a side, how heavy, and where they lie; with Ragna, two are in already.
const BLOCK := 25.0
const BLOCKS := [[84.2, 31.4], [89.4, 32.2], [88.8, 36.8]]
const BLOCK_NEAR := [83.4, 33.0]
const SEATS := [[77.3, 34.4], [78.5, 34.4], [79.7, 34.4]]
const MOUTH := [80.9, 34.4]
const IN := 40.0
const SPEED := 58.0
const HELPED := 92.0

## Where they stand while there is work.
const ROW := {"ilse": [88.0, 61.2], "gro": [88.4, 58.6], "anders": [91.6, 57.4], "sunniva": [95.4, 57.2]}
const LEIF_AT := [89.6, 65.0]
const WAY := [[95.6, 40.0], [95.6, 56.0], [95.0, 65.0]]      # between the two, round the ice and the houses
const LEIF_CUT := [82.2, 32.6]
const RAGNA_AT := [87.2, 30.6]        # out of the way until the blocks are in
const RAGNA_CUT := [82.2, 32.6]
const ESKIL := [96.4, 65.6]

## The ledge over the quarry: where each has their place, and who goes with whom.
const UP := {"ilse": [90.6, 12.4], "gro": [93.8, 12.0], "anders": [88.4, 14.0], "sunniva": [93.4, 7.4], "leif": [85.6, 14.4], "solveig": [91.4, 14.4], "yrsa": [91.0, 9.4], "hemming": [82.8, 14.2], "torvald": [91.4, 6.8]}
const WITH := {"solveig": "ilse", "yrsa": "gro", "hemming": "anders", "torvald": "sunniva"}
const ASKED := ["ilse", "gro", "anders", "sunniva"]
const UNSEEN := 950.0                # they carry their things up while you aren't looking

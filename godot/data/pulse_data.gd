class_name PulseData
## The beat of Rimewater (v0.154, docs/zona-rimewater.md). Every so often the Heart inside the frozen flood beats, and whatever is wet
## freezes: a pale ring comes out of the flood and goes over the whole valley. Between one beat and the next you can melt; what you wet stays.

const T := 48.0
const EVERY := 30.0                  # seconds from one beat to the next
const WARN := 2.2                    # its light grows this long before
const SPEED := 1500.0                # how fast the ring goes, in units a second
const FAR := 6600.0                  # as far as this it still grips, less and less
const LEAST := .35                   # how much of it is left at the far end
const HOLDS := [.9, 1.9]             # how long it holds a wet creature: at the far end, and by the wall
const HOLDS_YOU := 1.3               # and you, if it catches you in the water

const HOLE := 74.0                   # a hole melted in the ice, its radius
const MELTS := {"fire": 1.0, "steam": .8}      # what opens one, and how wide
const MOST := 7                      # holes at once
const SOAKS := .5                    # how fast you go in the water
const GRIT := 96.0                   # sand on the ice: you don't slide on it
const GRIT_BEATS := 3                # until it has frozen over: this many beats

const POURS := {"orb": .5, "lance": .55, "nova": .5}      # how much of the crevasse a throw of water fills (the rest, by the default)
const POUR := .4
const POUR_HELD := .05
const CLEFT_R := 1.5                 # how near the middle of the crevasse the water has to land, in squares

## The shadow under the lake: it goes along the south shore, knocks where the river leaves, and turns back.
const SHADOW := [[86, 90], [90, 100], [97, 107], [107, 111], [118, 111], [127, 106], [133.5, 98.5], [136, 95]]
const PASSES := 80.0                 # seconds between one time and the next
const PASS := 13.0                   # how long it takes to get there
const KNOCKS := 4.2                  # and how long it stays, knocking

const CLEFT := "the crevasse"
const POURED := "Water at the bottom. It isn't ice yet."
const HELD := "The crevasse is full of ice. You can cross."
const DRY := "There is nothing down there to freeze."
const FIRST := "Something beat inside the ice. Whatever was wet has frozen."

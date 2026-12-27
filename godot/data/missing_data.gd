class_name MissingData
## "One is missing" (v0.157, docs/zona-rimewater-misiones.md §3): places, in squares of Rimewater, and numbers. What is said is in MissingWords.

const T := 48.0
const QUEST := "missing"
const ZONE := "rime"
const XP := 350
const GOOD := 6                      # karma if he wakes
const LET := -14                     # letting them take him, knowing it; with money or without
const THREAT := -4                   # throwing Ragna out
const LIE := -4                      # what you tell Sunniva
const WORD_GOOD := 20.0
const WORD_BAD := 16.0
const SHARE := 60                    # your part, if you ask for it
const REST := 45.0                   # seconds after the first one's story before Leif has finished counting

const CALLS := 900.0
const LEIF := [100.4, 58.6]          # where he waits for you, with his lamp and his list
const CUT := [76.6, 32.6]            # the long cut in Ragna's ice, and how near you look at it from
const BY_CUT := 96.0
const SUNNIVA_COMES := [93.6, 34.8]  # beside Ragna, if you tell her

## The sled: along the river to where the ice ends and a cart waits. In squares, and units a second.
const SLED := [[136.0, 95.0], [146.0, 95.6], [157.0, 94.6], [168.0, 94.6]]
const PACE := 20.0
const BY_SLED := 110.0
const HAULERS := [[-1.7, -.8], [-1.7, .9]]      # behind it, pushing

## The block: half its size (units), how heavy it is by hand, alone or with them at the other end, and what a spell gives it.
const HALF := Vector2(52, 31)
const HAND := 54.0
const HELPED := 88.0
const SLIDES := .55                  # how much of its speed the ice takes from it each second
const MOST := 92.0                   # (or it would be home before the first beat)
const SHOVES := {"wind": 80.0, "water": 62.0, "earth": 58.0, "steam": 30.0}
const HELD_SHOVE := .12              # of that, each time what you hold in your hand touches it

## The ice round him: 1 whole, 0 his face is bare. A second in the open takes this; twice that floating.
const MELTS := .024
const FLOATS := .05
const BACK := .4                     # what the beat gives back of its own water; all of it, if it was wet
const HEAT := {"fire": .3, "steam": .16, "lightning": .1}
const COLD := .5                     # and frost, at once
const PAIL_EVERY := 11.0             # with Ragna's people, a bucket over it this often
const BARE := 7.0                    # seconds with his face out before it takes something from him, and between one time and the next
const LIGHT := 3

## Where the ice opens between one beat and the next: rows of holes, from shore to shore. Seconds after the beat.
const LEADS := [[[145.6, 91.4], [145.2, 93.6], [145.6, 95.8], [145.2, 98.0], [145.6, 100.2]], [[125.6, 82.4], [125.0, 84.8], [124.0, 87.2], [123.4, 89.6], [122.4, 92.0], [121.8, 94.4]]]
const LEAD_R := 66.0
const OPENS := 13.0
const CREAKS := 3.0                  # it creaks this long before

const LAND := [110.0, 79.2]          # where it comes ashore, below the village
const LANDS := 165.0
const ROUND := {"sunniva": [111.4, 75.9], "leif": [108.0, 76.4], "ilse": [106.6, 77.0], "gro": [114.8, 76.5], "ragna": [109.2, 75.6]}
const THAWS := 9.0                   # seconds from uncovering him until he is out: less than there is between two beats
const STANDS := [110.0, 76.6]
const GRAVE := 4                     # which of Eskil's, if he doesn't wake
const TORVALD := [106.2, 63.4]       # where he lives afterwards: Sunniva's

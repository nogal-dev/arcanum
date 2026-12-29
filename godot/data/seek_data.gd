class_name SeekData
## Three people somebody is looking for (v0.179, docs/aventureros-encargos-nuevos.md): places and numbers. The game is world/seek.gd, the words
## SeekWords. Places in squares of 48.

const T48 := 48.0
const IDS := ["agda", "fitch", "osgood"]

# ---------------------------------------------------------------- Agda, who waits for the boats

const HUB := "hub"
## The old jetty in the grass: where it leaves the bank and where it ends; it has always been there.
const JETTY := [[52.6, 39.4], [48.4, 41.0]]
## Where she waits: at the end of the jetty, and where she goes if you frighten her.
const WAITS := [[48.9, 40.8], [36.6, 40.6], [57.4, 36.0]]
const HOME := [49.4, 27.4]            # her door
const SITS := 17.0                    # seconds you wait with her
const BESIDE := 170.0                 # how near is with her
const SAYS := [1.0, 6.0, 11.5]        # when she says each thing
const LIT := [3.0, 15.0]              # while the lights cross the meadow
const SLOW := .72                     # how fast she walks, against anybody else
const AT_DOOR := 160.0
const FRIGHT := 1.0                   # what it costs you to tell her

# ---------------------------------------------------------------- Fitch, who owes money

const OWES := 25
## Where the two who look for him wait for the coach; the barrels; and the coach.
const FITCH := [
	{"zone": "quarry", "two": [146.0, 101.4], "barrels": [[139.2, 97.6], [141.6, 104.8], [136.4, 102.4]], "to": [148.6, 99.6]},
	{"zone": "cinder", "two": [50.6, 61.6], "barrels": [[56.8, 56.6], [59.6, 61.2], [55.2, 65.4]], "to": [47.6, 61.0]},
	{"zone": "crag", "two": [90.2, 196.6], "barrels": [[96.6, 193.0], [99.8, 197.6], [95.4, 200.6]], "to": [87.6, 195.6]},
]
const HIC := [2.6, 5.2]               # seconds between one and the next
const HEARD := 430.0
const BY_BARREL := 66.0
const BY_TWO := 92.0
const COACH := 200.0
## By the guild's door, while he is inside (capgate).
const DOOR := [[43.6, 73.4], [40.6, 73.6]]
const KARMA := {"paid": 3.0, "hid": 1.0}

# ---------------------------------------------------------------- Osgood, who gets stuck

## at: where he is; site: the crossing that takes you to him (CrossData), or "" where he is down in a crack; plant: what he went for.
const OSGOOD := [
	{"zone": "marsh", "at": [90.0, 112.0], "site": "reedgap", "plant": "sundew"},
	{"zone": "crag", "at": [111.4, 202.0], "site": "", "rims": [[111.4, 199.3], [111.4, 204.7]], "plant": "fern"},
	{"zone": "quarry", "at": [76.9, 82.8], "site": "floodedcut", "plant": "moss"},
]
const CALLS := [620.0, 7.0]           # from how far he shouts, and how often
const BY_HIM := 80.0
const REACH := 190.0                  # how near the crack you conjure
const SPARE := 6.0                    # he doesn't step on what is about to go
## In the crack: what each element makes, how long it takes, and how long he takes to come up.
const UP := {"earth": "rise", "steel": "ladder", "plant": "vines", "frost": "ramp", "wind": "lift"}
const FORMS := 1.3
const CLIMBS := 2.2

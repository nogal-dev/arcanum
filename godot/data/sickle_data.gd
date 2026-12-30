class_name SickleData
## The three sickles, the hunt of the Galecrag's nights (v0.180, docs/criaturas-noche.md; the game is world/sickles.gd, the words SickleWords).
## Places in squares of 48, times in seconds, the rest in units.

const T := 48.0
const ZONE := "crag"
const WHO := ["pull", "cut", "jar"]
const SHEET := {"pull": "sicklepull", "cut": "sicklecut", "jar": "sicklejar"}
const SCALE := 1.35
const R := 15.0

# ---------------------------------------------------------------- the healer's hut
const HUT := [40.6, 168.45]
const TURN := -.12
## Its walls and what stands in it, from its middle: where, and how big.
const WALLS := [[0, -2.0, 5.2, .24], [0, 2.0, 5.2, .24], [-2.5, 0, .24, 4.2], [2.5, -.95, .24, 1.9], [2.5, 1.5, .24, 1.0], [-2.0, -1.0, .9, 1.9], [-.5, -1.6, 2.0, .8], [2.0, -1.5, 1.0, .9], [-2.0, 1.5, .8, .8], [-1.0, 1.5, .7, .6]]
const JARS := [[1.7, -1.75], [2.1, -1.7], [1.85, -1.4], [2.25, -1.35], [1.62, -.9], [-1.35, 1.35], [-1.05, 1.45], [-2.35, .55], [-2.35, .2]]
const MOUND := [-3.85, 1.4]          # behind it, where the door doesn't look

# ---------------------------------------------------------------- the travellers' clearing
const FIRE := [66.95, 191.8]
const WAIT_R := 380.0              # how far from its cold fire you may wait
const WAIT := 4.0
const AGAIN := 20.0                # and how long until they come back, if you left

# ---------------------------------------------------------------- how they come and go
const COMES := 2.2
const GOES := 1.6
const FAR_OFF := Vector2(900, -330)
const RING := 25.0                 # how far from its middle each spins
const WHIRL := 74.0

# ---------------------------------------------------------------- what each does
const TRIP_WARN := .9
const TRIP_LEN := 128.0
const TRIP_W := 17.0
const TRIP := .28                  # of the damage of the one that cuts (14)
const DOWN := .85                  # on the ground
const HEAL_T := 1.8
const HEAL_AT := 1.15
const HEAL_YOU := .5               # of what they have taken from you: all of it, and at most this of your life
const STAY := 16.0
const BY := 120.0
const LEFT := 640.0                # farther than this from them, you have left

const PACE := 208.0
const RIM := 168.0                 # the one that trips goes round you at this
const TRIPS := 4.0
const TEND := 6.0
const MENDS := .15
const NEAR_IT := 40.0
const KEEPS := 250.0               # the one that heals, from you
const JAR_FLIES := 230.0
const JAR_LOST := 8.0              # and she can't heal for this long, though she finds it before

# ---------------------------------------------------------------- afterwards
const HURT := .55                  # with less than this of your life, one night, they come
const SETTLED := 2.5
const TENDS := .5                  # of your life

class_name DeepData
## Stoneheart Deep (v0.87; docs/stoneheart-deep.md): a mine whose workings are all about weight. Miners dug to something
## that beats, covered it with a great slab, and hung what holds it shut from four counterweights, one in each gallery.
## Positions are in squares; the ground itself is carved by tools/carto/deep.py, whose shapes match these.
## Built: the hall, the balance and the props. To come: the track, the golems, the sand counterweight, the master.

const T := 48.0
const NEAR := 100.0           # how near a lever or a winch answers

# ---------------------------------------------------------------- the hall

const HEART := [60, 48]
const SLAB := [54.5, 42.5, 11, 11]
## Each counterweight lifts a corner: the slab's corner, and where its chain comes out of the rock.
const CORNERS := {
	"balance": {"at": [54.5, 42.5], "from": [49.6, 40.4]},
	"props": {"at": [65.5, 42.5], "from": [70.4, 40.4]},
	"track": {"at": [65.5, 53.5], "from": [70.2, 55.4]},
	"golems": {"at": [54.5, 53.5], "from": [49.8, 55.4]},
}
## What opens the way down. (Until the track and the golems are dug out, the two on the north side.)
const OPENS := ["balance", "props"]
const DOWN := {"at": [60, 41.8], "zone": "deep2", "x": 700, "y": 860}
const WAYSTONE := [57.6, 61.5]
const WAKE := [60, 62]        # where you wake
## The ways from a finished gallery straight to the hall.
const SHORTCUTS := {"balance": [46.5, 36.2], "props": [73.5, 36.2]}
const SHORTCUT_R := 2.4

## The heart: seconds between beats, by corners lifted; its light runs along the veins at VEIN_SPEED squares a second.
const BEAT := [2.8, 2.2, 1.8, 1.45, 1.1]
const VEIN_SPEED := 26.0
const VEIN_FADE := .85
const VEINS := [
	[[60, 54], [58.6, 60], [61.4, 67], [59.4, 74], [62.5, 81], [59.6, 88], [60.6, 96]],
	[[54, 48], [48, 46.6], [42, 49], [36, 46.4], [30, 48.8], [25.4, 46.6], [24, 41], [26, 35], [22.6, 29.5], [26, 23], [23.6, 16.6]],
	[[66, 48], [72, 49.2], [78, 46.8], [84, 48.6], [90, 46.8], [95, 48.4], [96.2, 42], [93.8, 35], [96, 29], [94.6, 24]],
	[[55, 43], [51, 39.4], [47.4, 37.6], [43.4, 33.6], [38, 30.6], [36.6, 26]],
	[[65, 43], [69, 39.4], [72.6, 37.6], [76.6, 33.6], [82, 28], [86, 20.4]],
	[[55, 53], [51.6, 56.4]], [[65, 53], [68.4, 56.4]], [[60, 42], [61, 37]],
]
## Every so many beats, a rock comes loose over you (not in the hall): the ring warns first.
const FALL_EVERY := 3
const FALL := {"r": 55.0, "warn": 1.1, "spread": 150.0}
## The miners' lamps, some still burning.
const LAMPS := [[56.4, 70], [63.6, 77], [55.6, 83], [48.2, 50.6], [33, 51.6], [22.8, 44.4], [71.6, 45.4], [87, 50], [97.7, 44.6], [27.6, 36.4], [8, 32], [41.4, 24], [91.6, 31.4], [81, 21], [109, 22]]
const LAMP := [250.0, .75]
const HEART_LIGHT := [560.0, .85]
const YOUR_LIGHT := 430.0
## Seconds the view goes to the slab when a corner lifts.
const GLANCE := 3.4

# ---------------------------------------------------------------- the balance

## The cart's rails, from the ore chute to the platform that sinks. The cart starts at CART_AT squares along them.
const RAILS := [[36, 34], [15.5, 34], [15.5, 19.6]]
const BEND := 3.0              # how wide the bend is, in squares
const CART_AT := 25.4
const CART_R := .78
const PUSH := {"empty": 2.7, "full": 2.1}   # squares a second, with your hands on it
## A blow of these elements shoves it (squares a second for a ball), and it rolls on, slowing by ROLL a second.
const SHOVES := ["earth", "wind", "water"]
const SHOVE := {"empty": 5.0, "full": 3.4}
const ROLL := 3.0
const CHUTE := [37.6, 34]
const CHUTE_LEVER := [37.4, 31.8]
## The platforms: the one that takes the load, and the one that takes you. The hole round each is a square wide.
const LOAD := [13, 17, 5, 5]
const LIFT := [31, 14, 5, 6]
const PITS := [[12, 16, 1, 6], [18, 16, 1, 6], [13, 16, 5, 1], [30, 14, 1, 6], [36, 14, 1, 6]]
const WHEELS := [[15.5, 12.6], [33.5, 11.4]]
const ON_LOAD := 32.6         # the cart is on the platform from here along the rails
## What each thing weighs, against you.
const WEIGHS := {"cart": 1, "ore": 2, "you": 1}     # (rocks say their own, Grip.rocks)
## Loose rocks you can carry, each as heavy as you: two on the platform do what the ore does.
const LOOSE := [[9.5, 25], [40.5, 26], [29, 36]]
const LOOSE_R := 22.0
const SWING := .5             # how fast the platforms move (their whole way in 1 / SWING seconds)
const SAG := -.4              # how far yours goes down with nothing on the other
const WINCH := [25, 9.6]

# ---------------------------------------------------------------- the props

const PLATE := [95, 19]
const PLATE_R := 3.6
const CEILING_R := 7.6
## Knocking out the first four brings the ceiling down. The painted two hold up the way out.
const PROPS := [[88.6, 14.2], [101.4, 14.2], [88.6, 23.8], [101.4, 23.8], [92.7, 33.4], [97.3, 33.4]]
const HOLDING := 4            # how many of them, from the first, hold the ceiling
const PROP_R := .55
const PROP_NEED := 1.0        # one ball
const BURNS := 2.2            # fire doesn't break one, it burns through
const COLLAPSE := 2.6         # seconds from the last prop to the ceiling on the floor
const CRUSH := .55            # share of your health, if you are still under it
const CRUSH_FOE := .9
const SHUT := [92, 36.6, 6, 2.6]    # the way out, when it comes down
const SHUT_NEED := 4.0
const CEILING_NEED := 4.0     # earth, from afar

# ---------------------------------------------------------------- words

const ORE := "{key}  Open the chute"
const WINCH_SAY := "{key}  Let the counterweight go"
const DOWN_SAY := "{key}  Crawl down under the slab"
const PAINTED := "Painted: these two hold up the way out"
const NO_CART := "There is no cart under the chute."
const FILLED := "Ore fills the cart to the brim."
const LIGHTER := "With nothing on the other end, you only sink."
const EVEN := "What is on the other end weighs just what you do."
const PLATE_YOU := "The plate gives a finger's width under you. It wants far more."
const PLATE_ROCK := "The plate sinks a hand's width. It wants far more."
const CREAK := "The ceiling groans. Get out from under it!"
const OUT_DOWN := "The way out comes down!"
const OUT_CLEAR := "The way out is clear again."
const LIFTED := {
	"balance": "The counterweight drops. Far off, a corner of the slab lifts.",
	"props": "The ceiling drives the plate down. Far off, a corner of the slab lifts.",
}
const OPENED := "The slab hangs crooked now: there is room to crawl under its north side."
const WAYSTONE_SAY := "The waystone wakes. If you fall in the mine, you will wake here."

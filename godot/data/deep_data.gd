class_name DeepData
## Stoneheart Deep (v0.87; docs/stoneheart-deep.md): a mine whose workings are all about weight. Miners dug to something
## that beats, covered it with a great slab, and hung what holds it shut from four counterweights, one in each gallery.
## Positions are in squares; the ground itself is carved by tools/carto/deep.py, whose shapes match these.
## The hall, its four galleries and the sand counterweight; its master is in HeartData.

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
## What opens the way down: all four.
const OPENS := ["balance", "props", "track", "golems"]
const DOWN := {"at": [60, 41.8], "zone": "deepboss", "x": 1104, "y": 2064}   # (deep2 and deep3, the browser's floors, are no longer on the way)
const WAYSTONE := [57.6, 61.5]
const WAKE := [60, 62]        # where you wake
## The ways from a finished gallery straight to the hall.
const SHORTCUTS := {"balance": [46.5, 36.2], "props": [73.5, 36.2], "track": [70.4, 61.4], "golems": [49.6, 61.4]}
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
	[[55, 53], [51.6, 56.4], [48.6, 63], [44, 69.6], [38, 73], [32.4, 76]], [[65, 53], [68.4, 56.4], [71.4, 63], [75, 69.6], [80.4, 73], [85, 79]], [[60, 42], [61, 37]],
]
## Every so many beats, a rock comes loose over you (not in the hall): the ring warns first.
const FALL_EVERY := 3
const FALL := {"r": 55.0, "warn": 1.1, "spread": 150.0}
## The miners' lamps, some still burning.
const LAMPS := [[56.4, 70], [63.6, 77], [55.6, 83], [48.2, 50.6], [33, 51.6], [22.8, 44.4], [71.6, 45.4], [87, 50], [97.7, 44.6], [27.6, 36.4], [8, 32], [41.4, 24], [91.6, 31.4], [81, 21], [109, 22],
	[80.4, 57.6], [75, 76], [90.6, 86.4], [98.4, 70.6], [107, 82], [112, 60], [20.8, 57.6], [39.6, 66.8], [10, 68.6], [10, 86], [44.6, 78], [110, 44.8]]
const LAMP := [250.0, .75]
const HEART_LIGHT := [560.0, .85]
const GLOOM := .64   # how dark it is out of any light (1 is black): the rock's layers must still show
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
const WEIGHS := {"cart": 1, "ore": 2, "you": 1, "golem": 6}     # (rocks say their own, Grip.rocks)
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

# ---------------------------------------------------------------- the track (v0.89, deep_south.gd)

## The rails with both switches right: down, over the chasm (CrossData.SITES.deep1) and up to the pit. A switch set wrong
## leads into its dead end instead.
const TRACK := [[78, 61], [78, 82], [88, 82], [88, 74], [109, 74], [109, 64]]
const DEAD := [[88, 88], [104, 84]]
const SWITCHES := [[91, 79.4], [104, 70.4]]
const LOCKS := [28.0, 52.0]   # how far along the rails each switch is
const SWITCH_GAP := .6        # seconds without a blow before another one throws it again
## Squares a second; wait: before an empty cart is hauled back; plough, bump, fall: shares of health (whoever is run
## over, a dead end, staying in it to the last).
const RIDE := {"gain": 1.1, "most": 6.4, "back": 7.5, "wait": 3.0, "plough": .35, "bump": .08, "fall": .25}
const PIT := [109, 62.4]
const PIT_R := 2.1
const BASKET := [107.6, 61, 2.8, 2.8]
const BASKET_NEED := 2        # a raised rock, or two loose ones; the cart is plenty
const GANGWAY := [94, 63.5]

# ---------------------------------------------------------------- the golems

## The corridor's boulder: rolls from one hole to the other, and another comes after a rest. you, foe: shares of health.
const BOULDER := {"y": 59.8, "from": 9.5, "to": 41.0, "r": 2.2, "speed": 8.6, "rest": 3.4, "you": .45, "foe": .6}
const HOLDS_BOULDER := 2      # a rock this heavy stops it
const HALL := [7, 65.6, 40, 24.4]
const WEIGH := [27, 78]
const WEIGH_R := 4.6
const WEIGH_NEED := 6
const WEIGH_SECS := 1.8       # seconds of enough weight, lying still, to bring it down
const GOLEMS := [[14, 72], [40.5, 73], [38, 86.4]]
const NEXT_GOLEM := 3.0
## The mine's golem (Bandits.kind): slow, close, and heavy enough.
const FOES := {"minegolem": {"id": "minegolem", "name": "Mine golem", "c": "#8a7a6c", "r": 42, "sp": 62, "hp": 150, "dmg": 15, "xp": 14,
	"attacks": [{"el": "earth", "form": "nova", "cd": 3.0, "range": 135}, {"el": "earth", "form": "ball", "cd": 2.6, "range": 300}]}}

# ---------------------------------------------------------------- the sand counterweight

const DOOR := [101.4, 46.2, 1.2, 3.6]
const TANK := [99, 45.2]
const TANK_POST := [96.6, 44.0]
const SACK := [98.2, 46.9]
const TANK_NEED := 2.4        # two balls of sand
const TANK_SAYS := {
	"water": "The water runs out through the seams.", "earth": "The stones jam in its narrow mouth.", "frost": "The ice jams in its narrow mouth.",
	"wind": "It swings on its chain, empty.", "steam": "The steam drifts out again.", "fire": "Iron and old wood. It only gets warm.",
	"plant": "A root feels its way in, and out again.", "steel": "It rings hollow.", "lightning": "It rings hollow."}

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
	"track": "The basket plunges into the pit. Far off, a corner of the slab lifts.",
	"golems": "The plate goes down under the weight. Far off, a corner of the slab lifts.",
	"balance": "The counterweight drops. Far off, a corner of the slab lifts.",
	"props": "The ceiling drives the plate down. Far off, a corner of the slab lifts.",
}
const OPENED := "The slab hangs free from its four chains. The way down is open."
const WAYSTONE_SAY := "The waystone wakes. If you fall in the mine, you will wake here."
const RIDE_IN := "{key}  Climb in"
const HAUL := "{key}  Climb in and be hauled back"
const JUMP := "{key}  Jump out"
const RIDE_SAY := "It is all downhill. The switches ahead turn if you hit them."
const DEAD_END := "A dead end. The chain hauls the cart back up."
const DEAD_FAR := "A dead end. Climb in, and the chain will haul you back."
const LATE := "You went down with it, and climbed out just in time."
const BASKET_YOU := "The basket gives a little under you. It wants more, and to keep it."
const GANGWAY_SAY := "Its chain drags a gangway of iron across the chasm."
const HELD_BOULDER := "The rock holds it."
const WOKE := "The mine's golems still guard it."
const WEIGH_YOU := "The plate barely stirs under you."
const WEIGH_SHAKES := "It is heavy enough! But on its feet it only shakes the plate."
const FELL_OUT := "It crumbles where it fell. Another one stirs."
const TANK_FULL := "The sand's weight pulls the chain, and the stone door slides up."

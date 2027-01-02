class_name NightFoeData
## The creatures that only come out at night (v0.180, docs/criaturas-noche.md): the Galecrag's and, since v0.212, Rimewater's (RimeFoeData). Times in seconds, lengths in units (48 a
## square). What they do is in world/night_foes.gd.

## Pixels wide beside the drawing; what each stands on; how far its picture reaches from its middle.
const SCALE := {"windweasel": 1.15, "nightjar": 1.0, "frostworm": 1.0, "icespider": 1.15}
const ELITE := 1.2
const FEET := {"windweasel": 11.0, "nightjar": 12.0, "frostworm": 13.0, "icespider": 15.0}
const OUT := {"windweasel": 24.0, "nightjar": 24.0, "frostworm": 21.0, "icespider": 28.0}

# ---------------------------------------------------------------- the wind weasel
## She runs round you, closer at each turn, and as she closes the ring she cuts.
const FAR := 178.0            # how wide the first turn is
const CLOSE := 74.0           # and how near she stops
const TURNS := 3.4            # seconds from one to the other
const PACE := 205.0
const COMES := 260.0          # from farther than this she just comes for you
const TIRES := 6.5            # going round this long without closing, she cuts from where she is
const WARN := 1.0
const FIXED := .3             # this long before it lands she no longer turns with you
const REACH := 112.0
const WIDE := 13.0
const SPRINGS := 52.0         # what she leaps forward as she cuts
const LEAP := .16
const AFTER := .95            # and then off she goes
const APART := 1.1            # between the cut of one and that of the next

# ---------------------------------------------------------------- the nightjar
const TREAD := 42.0           # as near as this and it wakes
const BURST := 62.0           # how far its wings throw you
const PUSH := 96.0            # two squares
const FLIES := [200.0, 300.0]
const WINGS := 235.0          # how fast it goes
const HIGH := .85             # how high, as the wind of a trap lifts
const EDGE := 250.0           # never nearer than this to anywhere you could be thrown over
const GLINT := 300.0          # its eyes give back what light there is, from this near
const EYE := Color("#ffb45a")
## Where one may lie, in squares: on the roads, where the ground is warm. Those with an edge near are left out by themselves.
const LONE := {"crag": [["nightjar", 7],
	[[52, 199.6], [40, 203.6], [69, 199.6], [88, 195.4], [84, 187.6], [106, 193.2], [126, 193.6], [114.6, 187], [120.4, 172], [121.6, 158], [118.2, 142], [119.6, 130], [62, 168.4], [72, 169.2], [52, 152.6], [54, 133.6], [57, 120], [70, 117.4]]],
	# (by the bare trees of the glass wood, far from the five that ring)
	"rime": [["icespider", 1], [[114, 9.4], [108, 16.9], [116, 12.9], [102, 11.4], [102.5, 21.4], [103, 14.9]]]}

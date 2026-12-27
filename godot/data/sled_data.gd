class_name SledData
## Wren's sled (v0.148, docs/zona-stormcrag-misiones.md): the frozen gully from the high snow to the meadow, what you do on the way down, how
## fast she goes, and Brill's basket up. The gully itself comes with the map ("gully", tools/carto/crag.py). In squares and seconds.

const ZONE := "crag"
const QUEST := "sled"
const XP := 250
const T := 48.0

const SLED := [102.0, 44.0]          # where the sled leans
const TOP := [100.6, 44.4]           # where you sit down on it
const WREN_TOP := [98.8, 43.7]
const WREN_BASE := [97.6, 180.4]
const NEAR := 74.0

## The way down: from where, where the cloth is, and where the snow leaves you.
const FROM := 45.6
const LINE := 174.0
const END := 180.2
## How fast it goes by itself, with your heels in the snow, and how soon it gets there.
const FAST := 8.6
const BRAKE := 4.4
const GAIN := 3.4
const STEER := 5.2
const HOLD := 7.0             # how soon it answers when you lean
## Out of the middle there is little snow; and nobody goes farther than this to a side.
const SOFT := 2.35
const SOFT_FAST := 5.4
const SIDE := 2.75
## A jump: how long in the air, and how long until the next. A rock costs you nearly all your speed, and throws you aside.
const AIR := .62
const AGAIN := 1.0
const ROCK := .92
const CRASH := .22
const HURT := .04             # of your health
## Ridges of hard snow, [y, off]: they throw you far, and faster.
const RAMPS := [[69.0, .7], [95.5, .4], [113.4, -.3], [129.6, -.4], [150.6, .8]]
const RAMP_WIDE := 1.0
const RAMP_AIR := 1.05
const BOOST := 2.6
const BOOST_FOR := 1.7
## The gusts take you toward the east side.
const BLOWN := 1.5

## Wren, by how many times you have beaten her: her pace, and when she leaves (she can't count to three the second time).
const PACE := [8.95, 9.1]
const LEAVES := [0.0, .9]
const COUNT := 3.0

## She doesn't speak to you for this long (seconds played). Then the sled is yours.
const SULKS := 420.0

## Brill's basket: at the foot of the cloud, and by La Calma's edge.
const LOW := [50.0, 128.4]
const HIGH := [64.6, 78.0]
const LIFT := 2.4
## How high your eyes are along the gully, [y, height]: quickly into the cloud, so that it doesn't hide the rocks ahead.
const EYES := [[45.6, 7.0], [72.0, 6.6], [77.0, 4.0], [102.0, 3.0], [114.0, 2.1], [174.0, 0.0]]
const SEES := 3.2
const AHEAD := 190.0

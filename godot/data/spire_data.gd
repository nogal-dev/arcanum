class_name SpireData
## The Sky Spire of our own (v0.71; docs/design-notes.md, "Dungeons of our own"). A round tower open to the sky: each
## floor a ring of stone around a central shaft, with turrets out on bridges. The shaft is a rising current: each
## floor's puzzle (windmills turned by gusts that vanes send their way, or by wind magic) opens the grille over its
## shaft, and the current climbs one floor higher. Falls off an edge land on the floor below, where you fell.
## Every floor shares one frame (C is the tower's axis), so a fall keeps its place. Distances are in squares (T units)
## from C, angles in degrees (0 east, 90 south). Drawn in code until the Cartographer's pieces come
## (para-cartografo-aguja-del-cielo.md).

const T := 48.0
const C := Vector2(2400, 2400)
## Floors by number: the zone, and how it is built.
##   ground: floor 1 stands on the crag (ground everywhere; the hall is a ring of wall with a door and windows).
##   ring {r, arches [[angle, width]]}: a floor in the air; a low parapet runs round it, open at each arch.
##   turrets [{at, r, arches, gaps}], bridges [[from, to, width]]: platforms out in the air, and the ways to them.
##   bases [[angle, distance, r]]: the turrets' feet on floor 1, solid masonry.
##   pillars [[angle, distance]]: tall columns; the wind doesn't reach behind them.
##   vanes [{at, dir}] (dir in steps of 45 degrees), mills [{at}]; need: how many mills must turn at once.
##   gusts: the arches the wind comes through, in turn ("ring:i" or "turret:t:i").
const FLOORS := {
	1: {"zone": "spire1", "ground": true, "shaft": 4.0,
		"hall": {"r": 24.0, "door": [90, 3.5], "windows": [[30, 2.0], [150, 2.0], [210, 2.0], [270, 2.0], [330, 2.0]]},
		"bases": [[225, 24.0, 5.0], [315, 24.0, 5.0]],
		"pillars": [[0, 15.0], [60, 15.0], [120, 15.0], [180, 15.0], [240, 15.0]],
		"gusts": ["hall:0", "hall:1", "hall:2", "hall:3", "hall:4"],
		"vanes": [{"at": [11.4, -6.6], "dir": 0}],
		"mills": [{"at": [11.4, 2.4], "weight": "light"}],
		"need": 1,
		"waystone": [3.0, 18.0],
		"rocks": [[-14, 30, 1.2], [15, 33, 1.0], [-24, 36, .9], [27, 28, 1.3], [-31, 22, 1.1], [33, 14, .9]]},
	2: {"zone": "spire2", "shaft": 4.0,
		"ring": {"r": 22.0, "arches": [[30, 2.5], [90, 2.5], [150, 2.5], [210, 2.5], [270, 2.5], [330, 2.5]]},
		"turrets": [{"at": [38.5, 0.0], "r": 7.0, "arches": [[0, 2.5]], "gaps": [[180, 4.0]]}],
		"bridges": [[[21.0, 0.0], [32.0, 0.0], 4.0]],  # radial: bridges leave a ring along a line through both centres
		"pillars": [[0, 13.0], [60, 13.0], [120, 13.0], [180, 13.0], [240, 13.0], [300, 13.0]],
		"ring_gaps": [[0, 4.0]],
		"gusts": ["ring:0", "ring:1", "ring:2", "ring:3", "ring:4", "ring:5", "turret:0:0"],
		"vanes": [{"at": [10.5, -6.05], "dir": 2}, {"at": [41.5, 0.0], "dir": 4}],
		"mills": [{"at": [2.5, -6.05], "weight": "heavy"}, {"at": [41.5, -4.0], "weight": "heavy"}],
		"need": 2},
}
## Above the last of our floors, the current still takes you to the old third floor for now (v0.72 builds the rest).
const ABOVE := {"zone": "spire3", "x": 700, "y": 860}
## Creatures that fly: they cross the air and the shaft, and never fall.
const FLYERS := ["zephyr", "skylancer"]

## The wind: each arch in turn warns, then blows; a gust runs across the floor from its arch, GUST_W squares wide.
const WARN := 1.2
const BLOW := 1.6
const GAP := .6
const GUST_W := 2.0
const GUST_PUSH := 1500.0
## A vane sends a gust on along its arrow, this many squares.
const VANE_REACH := 9.0
## Mechanisms have weight and inertia (owner, 21 December; the rule for every dungeon): magic gives a mechanism
## momentum, which runs down by DECAY a second, and it works while its momentum is at least its weight. The puzzle's own
## gust always fills it (MOMENTUM_MAX), so every puzzle can be solved with no magic at all; magic is another way, never
## the only one. A light mechanism opens to one ball (the first floor, to teach it). A heavy one turns once and stops to
## a ball: it wants a held form for a few seconds, blows in quick succession, or the gust for one and magic for the
## other. Great ones (later) want the gust and magic together.
const MILL_R := 1.0
const WEIGHT := {"light": 1.0, "heavy": 4.0, "great": 7.0}
const MOMENTUM_MAX := 8.0
const DECAY := 1.0
## Momentum one blow of wind gives, by form; held forms (channel, beam, aura, orbit) give HELD a second while they touch.
const IMPULSE := {"ball": 1.2, "lance": 1.6, "chain": 1.0, "nova": .9, "wave": .9, "trap": .9, "shield": .5}
const HELD := 2.4
## Hits on one mill closer together than this are one blow (a ball's impact and its blast).
const BLOW_GAP := .3
const HELD_FORMS := ["channel", "beam", "aura", "orbit"]
## The current: standing still in an open shaft lifts you after RISE seconds; you pause PAUSE at each landing.
const RISE := 1.2
const PAUSE := 1.0
## A fall of one floor hurts this share of your health, more from higher (to the courtyard from floor 3 or 4).
const FALL := [0.0, .12, .2, .28, .35]

const PILLAR_R := .8
const NEAR := 56.0

const VANE_TURN := "Press {key} to turn the vane"
const WAYSTONE := "The waystone wakes. If you fall in the Spire, you will come back here."
const OPENED := "The grille over the shaft slides open. The current rises higher."
const FELL := "You fell to the floor below."
const BACK := "You come back at the waystone."

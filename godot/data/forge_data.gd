class_name ForgeData
## The Ember Forge of our own (v0.77, floors 1 and 2; docs/design-notes.md, "Dungeons of our own"). You go down inside
## the volcano, in the dark: the molten metal is the light. A furnace beats and sends a pour along channels in the
## floor; sluices choose its way; where it ends is a mould with cold metal in it. What counts is heat: the pour brings
## it, and so does fire magic straight onto the mould (as wind turns a mill). Drawn in code until the Cartographer's
## pieces come. Distances are in squares (T units) from the floor's top-left corner.

const T := 48.0
## Floors by number:
##   size, walls [[x, y, w, h]] (tall), pillars [[x, y]], heaps [[x, y, r]] (slag, low).
##   river {x, y, w, h}: lava too deep to wade; nothing crosses but a cast bridge.
##   furnace {at, r, lever}: where the pour starts, and the lever that calls the next one early.
##   channels [{pts, to}]: the first starts at the furnace. to: "gate:i", "mould:i" or "pit" (the slag pit, a dead end).
##   gates [{at, outs}]: a sluice sends the pour down one of its channels; the first is how you find it.
##   plugs [{chan, at, weight}]: slag shutting a channel; `at` is squares along it. Melts to fire, or to PLUG_POURS pours.
##   moulds [{at, r, weight, makes}]: "lift" (the counterweight that frees the lift) or "bridge:i".
##   bridges [[x, y, w, h]]: spans over the river.
##   hammers [{at, w, h, off}]: trip hammers, each striking its box in turn (off: its share of the beat).
##   down {at}, up {at}: the lift to the next floor and back. waystone [x, y].
const FLOORS := {
	1: {"zone": "forge1", "size": [56, 44],
		"walls": [[0, 0, 56, 2], [0, 2, 2, 42], [54, 2, 2, 42], [2, 42, 24, 2], [30, 42, 24, 2],
			[2, 28, 22, 1.5], [32, 28, 14, 1.5], [50, 28, 4, 1.5]],
		"pillars": [[20, 12], [34, 8], [18, 23], [36, 24], [12, 35], [44, 35], [21, 36], [35, 36]],
		"heaps": [[6, 24, 1.5], [8.5, 25.5, 1.0], [51, 32, 1.3], [5, 39, 1.2], [50, 5, 1.4], [24, 5, 1.1]],
		"furnace": {"at": [12, 8], "r": 2.5, "lever": [16, 8.5]},
		"channels": [
			{"pts": [[12, 10.5], [12, 18], [28, 18]], "to": "gate:0"},
			{"pts": [[28, 18], [28, 24.5], [23, 24.5]], "to": "pit"},
			{"pts": [[28, 18], [40, 18], [40, 12]], "to": "mould:0"}],
		"gates": [{"at": [28, 18], "outs": [1, 2]}],
		"moulds": [{"at": [40, 10.5], "r": 1.3, "weight": "light", "makes": "lift"}],
		"down": {"at": [48, 19]},
		"waystone": [31.5, 37.5]},
	2: {"zone": "forge2", "size": [72, 48],
		"walls": [[0, 0, 72, 2], [0, 46, 72, 2], [0, 2, 2, 44], [70, 2, 2, 44],
			[2, 28, 16, 1.5], [31, 28, 7, 1.5],
			[44, 8, 16, 1.5], [44, 17.5, 16, 1.5]],
		"pillars": [[8, 14], [20, 22], [33, 22], [10, 36], [20, 40], [32, 42], [64, 12], [64, 34], [52, 42], [52, 26]],
		"heaps": [[5, 5, 1.5], [6, 42, 1.3], [35, 5, 1.1], [67, 43, 1.6], [48, 30, 1.0], [67, 5, 1.2], [34, 32, .9]],
		"river": [38, 2, 6, 44],
		"furnace": {"at": [14, 7], "r": 2.5, "lever": [18, 7.5]},
		"channels": [
			{"pts": [[14, 9.5], [14, 17], [26, 17]], "to": "gate:0"},
			{"pts": [[26, 17], [26, 8]], "to": "pit"},
			{"pts": [[26, 17], [31, 17], [31, 13.5], [38, 13.5]], "to": "mould:0"},
			{"pts": [[26, 17], [26, 37.5], [38, 37.5]], "to": "mould:1"}],
		"gates": [{"at": [26, 17], "outs": [1, 2, 3]}],
		"plugs": [{"chan": 3, "at": 27.0, "weight": "heavy"}],
		"moulds": [{"at": [41, 13.5], "r": 1.6, "weight": "heavy", "makes": "bridge:0"},
			{"at": [41, 37.5], "r": 1.6, "weight": "heavy", "makes": "bridge:1"}],
		"bridges": [[38, 12, 6, 3], [38, 36, 6, 3]],
		"hammers": [{"at": [48.5, 13.5], "w": 3, "h": 8, "off": 0.0}, {"at": [52.5, 13.5], "w": 3, "h": 8, "off": .33}, {"at": [56.5, 13.5], "w": 3, "h": 8, "off": .66}],
		"up": {"at": [8, 22]},
		"down": {"at": [64, 23]}},
}

## The pour: IDLE seconds between one and the next, a warning, then metal running at SPEED squares a second; it keeps
## running HOLD seconds once it has got where it goes, and glows COOL seconds more (it no longer burns).
const IDLE := 14.0
const WARN := 1.5
const SPEED := 9.0
const HOLD := 3.0
const COOL := 2.5
const CHANNEL_W := 1.0
## Heat works like the Spire's momentum (SpireData.WEIGHT, IMPULSE, HELD, DECAY): a mould melts once its heat reaches
## its weight. Then the metal sets for SET seconds and the piece is there for good.
const SET := 2.5
const PLUG_POURS := 2
## Fire left on the ground or splashed (no form of its own) warms only a little.
const SPLASH := .15

## Trip hammers: the beat, how long the shadow warns, and what a blow does (share of health; creatures too).
const BEAT := 3.6
const BEAT_WARN := .9
const CRUSH := .22
const CRUSH_FOE := .5
const CRUSH_STUN := .8

const RIDE := 1.2
const NEAR := 84.0  # far enough to stand clear of the metal

const SLUICE := "Press {key} to turn the sluice"
const LEVER := "Press {key} to call the pour"
const LIFT_DOWN := "Stand still on the lift to go down"
const LIFT_UP := "Stand still on the lift to go up"
const CAST_LIFT := "The counterweight is cast. The lift is free to go down."
const CAST_BRIDGE := "The metal sets hard. You have cast a bridge."
const PLUG_GONE := "The slag plug melts away."
const WAYSTONE := "The waystone wakes. If you fall in the Forge, you will come back here."

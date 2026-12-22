class_name ForgeData
## The Ember Forge of our own (v0.77, whole since v0.79; docs/design-notes.md, "Dungeons of our own"). You go down inside
## the volcano, in the dark: the molten metal is the light. A furnace beats and sends a pour along channels in the
## floor; sluices choose its way; where it ends is a mould with cold metal in it. What counts is heat: the pour brings
## it, and so does fire magic straight onto the mould (as wind turns a mill). Drawn in code until the Cartographer's
## pieces come (the floors, walls and metal are theirs since v0.81, baked by tools/carto/forge.cjs: run it again after
## moving any of them). Distances are in squares (T units) from the floor's top-left corner.

const T := 48.0
## Floors by number:
##   size, walls [[x, y, w, h]] (tall), pillars [[x, y]], heaps [[x, y, r]] (slag, low).
##   river {x, y, w, h}: lava too deep to wade; nothing crosses but a cast bridge.
##   furnace {at, r, lever}: where the pour starts, and the lever that calls the next one early.
##   channels [{pts, to}]: the first starts at the furnace. to: "gate:i", "mould:i", "pit" (the slag pit, a dead end),
##     "break:i" (broken there) or "feed:i" (a second furnace).
##   breaks [{at, r, next}]: a channel's missing piece: the pour spills there, unless steel conjured at it makes it whole;
##     then it goes on down channel `next`, which starts at the break (`gone` squares of it are the missing piece).
##   feeds [{at, r, room, door}]: an empty furnace; fed with metal, it opens `door` (a piece of wall) into `room`, hidden
##     under rock until then. Fire only warms it: it wants metal, not heat.
##   gates [{at, outs}]: a sluice sends the pour down one of its channels; the first is how you find it.
##   plugs [{chan, at, weight}]: slag shutting a channel; `at` is squares along it. Melts to fire, or to PLUG_POURS pours.
##   moulds [{at, r, weight, makes}]: "lift" (the counterweight that frees the lift) or "bridge:i".
##   bridges [[x, y, w, h]]: spans over the river.
##   hammers [{at, w, h, off}]: trip hammers, each striking its box in turn (off: its share of the beat).
##   reach, again, speed, bellows [{at, d}] (floor 3): the metal goes cold after `reach` squares; bellows blowing as it goes
##     by (at `d` squares) make it good for `again` more, and so does fire on its head.
##   lock {door, shapes} (floor 4): moulds that make "key:shape" send their piece to the door, which wants those shapes.
##   troughs [[x, y, w, h]], anvil (floor 5): the Forgemother's quenching pools, that anyone can walk through.
##   out {at}: the lift to the road, free once she has fallen.
##   dark: how black the dark is (.72 unless said).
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
			[28, 2, 1.5, 6.5], [29.5, 7, 2.5, 1.5], [34, 7, 4, 1.5], [36.5, 2, 1.5, 5],
			[44, 8, 16, 1.5], [44, 17.5, 16, 1.5]],
		"pillars": [[8, 14], [20, 22], [33, 22], [10, 36], [20, 40], [32, 42], [64, 12], [64, 34], [52, 42], [52, 26]],
		"heaps": [[5, 5, 1.5], [6, 42, 1.3], [67, 43, 1.6], [48, 30, 1.0], [67, 5, 1.2], [34, 32, .9]],
		"river": [38, 2, 6, 44],
		"furnace": {"at": [14, 7], "r": 2.5, "lever": [18, 7.5]},
		"channels": [
			{"pts": [[14, 9.5], [14, 17], [26, 17]], "to": "gate:0"},
			{"pts": [[26, 17], [26, 12.5]], "to": "break:0"},
			{"pts": [[26, 17], [31, 17], [31, 13.5], [38, 13.5]], "to": "mould:0"},
			{"pts": [[26, 17], [26, 37.5], [38, 37.5]], "to": "mould:1"},
			{"pts": [[26, 12.5], [26, 6]], "to": "feed:0", "gone": 3.0}],
		"breaks": [{"at": [26, 11], "r": 1.7, "next": 4}],
		"feeds": [{"at": [26, 4.5], "r": 1.4, "room": [28, 2, 10, 6.5], "door": [32, 7, 2, 1.5]}],
		"gates": [{"at": [26, 17], "outs": [1, 2, 3]}],
		"plugs": [{"chan": 3, "at": 27.0, "weight": "heavy"}],
		"moulds": [{"at": [41, 13.5], "r": 1.6, "weight": "heavy", "makes": "bridge:0"},
			{"at": [41, 37.5], "r": 1.6, "weight": "heavy", "makes": "bridge:1"}],
		"bridges": [[38, 12, 6, 3], [38, 36, 6, 3]],
		"hammers": [{"at": [48.5, 13.5], "w": 3, "h": 8, "off": 0.0}, {"at": [52.5, 13.5], "w": 3, "h": 8, "off": .33}, {"at": [56.5, 13.5], "w": 3, "h": 8, "off": .66}],
		"up": {"at": [8, 22]},
		"down": {"at": [64, 23]}},
	3: {"zone": "forge3", "size": [80, 56],
		"walls": [[0, 0, 80, 2], [0, 54, 80, 2], [0, 2, 2, 52], [78, 2, 2, 52],
			[24, 38, 12, 1.5], [48, 38, 12, 1.5]],
		"pillars": [[22, 8], [40, 8], [54, 8], [70, 9], [8, 24], [20, 44], [36, 47], [52, 47], [66, 40], [30, 26], [42, 21], [54, 26], [72, 22]],
		"heaps": [[5, 5, 1.5], [75, 5, 1.3], [5, 50, 1.4], [30, 50, 1.1], [47, 5, 1.0], [75, 50, 1.5], [18, 22, 1.0], [60, 50, 1.0]],
		"furnace": {"at": [12, 9], "r": 2.5, "lever": [8, 11]},
		"channels": [{"pts": [[12, 11.5], [12, 30], [24, 30], [24, 14], [36, 14], [36, 30], [48, 30], [48, 14], [60, 14], [60, 30], [70, 30]], "to": "mould:0"}],
		"speed": 6.0, "reach": 34.0, "again": 58.0,
		"bellows": [{"at": [18, 31.7], "d": 24.5}, {"at": [42, 31.7], "d": 80.5}, {"at": [65, 31.7], "d": 135.5}],
		"moulds": [{"at": [71.4, 30], "r": 1.4, "weight": "great", "makes": "lift"}],
		"hammers": [{"at": [30, 34.6], "w": 3, "h": 6.8, "off": 0.0}, {"at": [54, 34.6], "w": 3, "h": 6.8, "off": .5}],
		"up": {"at": [8, 40]},
		"down": {"at": [72, 42]},
		"waystone": [13, 43]},
	4: {"zone": "forge4", "size": [60, 60],
		"walls": [[0, 0, 60, 2], [0, 58, 60, 2], [0, 2, 2, 56], [58, 2, 2, 56],
			[20, 2, 1.5, 12], [38.5, 2, 1.5, 12], [20, 14, 8, 1.5], [32, 14, 8, 1.5],
			[8, 30, 5, 1.5], [47, 30, 5, 1.5]],
		"pillars": [[24, 22], [36, 22], [22, 44], [38, 44], [8, 12], [52, 12], [8, 42], [52, 42], [22, 53], [38, 53]],
		"heaps": [[5, 5, 1.4], [55, 5, 1.2], [5, 55, 1.3], [55, 55, 1.5], [14, 8, 1.0], [46, 9, 1.1]],
		"furnace": {"at": [30, 29], "r": 2.5, "lever": [34, 29.5]},
		"channels": [
			{"pts": [[30, 31.5], [30, 38]], "to": "gate:0"},
			{"pts": [[30, 38], [16, 38]], "to": "gate:1"},
			{"pts": [[30, 38], [44, 38]], "to": "gate:2"},
			{"pts": [[30, 38], [30, 45]], "to": "mould:0"},
			{"pts": [[16, 38], [16, 26]], "to": "mould:1"},
			{"pts": [[16, 38], [16, 48]], "to": "mould:2"},
			{"pts": [[44, 38], [44, 26]], "to": "mould:3"},
			{"pts": [[44, 38], [44, 48]], "to": "mould:4"}],
		"gates": [{"at": [30, 38], "outs": [3, 1, 2]}, {"at": [16, 38], "outs": [4, 5]}, {"at": [44, 38], "outs": [6, 7]}],
		"moulds": [{"at": [30, 46.5], "r": 1.5, "weight": "heavy", "makes": "key:star6"},
			{"at": [16, 24.5], "r": 1.5, "weight": "heavy", "makes": "key:crescent"},
			{"at": [16, 49.5], "r": 1.5, "weight": "heavy", "makes": "key:star5"},
			{"at": [44, 24.5], "r": 1.5, "weight": "heavy", "makes": "key:ring"},
			{"at": [44, 49.5], "r": 1.5, "weight": "heavy", "makes": "key:drop"}],
		"lock": {"door": [28, 14, 4, 1.5], "shapes": ["star5", "crescent", "drop"]},
		"up": {"at": [30, 54]},
		"down": {"at": [30, 7.5]}},
	5: {"zone": "forgeboss", "size": [44, 44], "dark": .42,
		"walls": [[0, 0, 44, 2], [0, 42, 44, 2], [0, 2, 2, 40], [42, 2, 2, 40],
			[2, 2, 6, 3], [2, 5, 3, 3], [36, 2, 6, 3], [39, 5, 3, 3], [2, 39, 6, 3], [2, 36, 3, 3], [36, 39, 6, 3], [39, 36, 3, 3]],
		"pillars": [[6, 14], [38, 14], [6, 30], [38, 30], [14, 37], [30, 37]],
		"heaps": [[11, 5, 1.0], [33, 5, 1.0]],
		"furnace": {"at": [22, 5.5], "r": 2.5, "lever": [26, 6]},
		"channels": [
			{"pts": [[22, 8], [22, 13]], "to": "gate:0"},
			{"pts": [[22, 13], [11, 13], [11, 33]], "to": "pit"},
			{"pts": [[22, 13], [33, 13], [33, 33]], "to": "pit"}],
		"gates": [{"at": [22, 13], "outs": [1, 2]}],
		"moulds": [],
		"troughs": [[14.5, 22, 4, 5], [25.5, 22, 4, 5]],
		"anvil": [22, 20],
		"up": {"at": [22, 38]},
		"out": {"at": [22, 30.5]}},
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

## How near you must be to conjure at a break; seconds the spill takes to spread and the hidden door to open.
const MEND_REACH := 220.0
const SPREAD := .8
const OPENING := 1.6
## What conjuring at a break does. Steel is the channel made whole; these fill the gap until the first pour.
const PATCH := {"earth": "Stone fills the gap.", "sand": "Sand fills the gap.", "frost": "Ice fills the gap.", "plant": "Roots fill the gap."}
const GIVES := {"earth": "The stone cracks in the heat and gives way.", "sand": "The metal washes the sand away.", "frost": "The ice melts at once.", "plant": "The roots burn away."}
const MENDED := "The channel is whole again."
const FED := "The old furnace wakes. Close by, stone slides aside."

## Bellows blow BLOW seconds for a push; wind magic works them too (seconds a blow is worth, by its impulse).
const BLOW := 9.0
const BLOW_WIND := 2.5
## Fire on the metal's head: squares it is good for, by the blow's impulse.
const REHEAT := 9.0
## Three pieces in the door: a moment, and it opens, or drops them.
const TRY := 1.4
## Conjuring that solves a site teaches the element: less for each other element tried there before (agreed 19 December).
const TRIES := [1.0, .6, .35, .15]
## What the elements that can't fill the gap do there.
const NOTHING := {"fire": "The broken lips glow red, and cool again.", "water": "The water runs away through the cracks.", "steam": "Steam hisses out of the gap.",
	"wind": "Dust lifts off the broken lips.", "lightning": "A spark leaps from lip to lip, looking for metal."}
## How near a secret must be to show its small sign, and how often it does.
const WHISPER_REACH := 300.0
const WHISPER := 2.8

const BELLOWS := "Press {key} to work the bellows"
const BROKEN := "The broken channel"
const COLD := "The metal goes cold on the way."
const LOCK_OPEN := "The three pieces turn together. The door is open."
const LOCK_NO := "The pieces don't fit. They drop back into their moulds."
## The Forgemother. Cold she is armoured and slow, and hits hard; red hot she takes your magic but is quick and furious,
## and leaves burning metal where she goes; quenched while hot, her armour cracks and she stands stunned.
## Heat: fire (by SpireData.IMPULSE and HELD) or running metal within HEAT_NEAR squares of her; past HEAT_HOT she is red hot
## until it falls under HEAT_COLD. Quenching: water or frost (the same impulses) up to QUENCH, or a trough at once.
const HEAT_MAX := 8.0
const HEAT_HOT := 4.0
const HEAT_COLD := 1.0
const HEAT_NEAR := 2.7
const HEAT_POUR := 3.5
const HEAT_DECAY := .35
const QUENCH := 3.0
const CRACK_SECS := 6.0
const CRACK_STUN := 3.0
const TROUGH_BACK := 22.0
const TAKES := {"cold": .3, "hot": 1.25, "cracked": 1.8}
## How fast she walks and how her attacks' clock runs, and how hard she hits.
const PACE := {"cold": 42.0, "hot": 78.0, "cracked": 30.0}
const CLOCK := {"cold": .7, "hot": 1.5, "cracked": .6}
const HITS := {"cold": 1.35, "hot": .9, "cracked": .8}
const TRAIL_GAP := 46.0
const TRAIL_SECS := 3.0
const TRAIL_R := 24.0
const TRAIL_HURT := .045
## Under this share of her health the furnace pours both ways at once, and sooner.
const FURY := .5
const FURY_IDLE := 7.0

const COLD_IRON := "Cold iron turns your magic"
const RED_HOT := "Red hot"
const CRACKED := "Her armour cracks!"
const FURY_LINE := "The furnace roars: metal runs down both sides."
const LIFT_OUT := "Stand still on the lift to go up to the road"
const SLUICE := "Press {key} to turn the sluice"
const LEVER := "Press {key} to call the pour"
const LIFT_DOWN := "Stand still on the lift to go down"
const LIFT_UP := "Stand still on the lift to go up"
const CAST_LIFT := "The counterweight is cast. The lift is free to go down."
const CAST_BRIDGE := "The metal sets hard. You have cast a bridge."
const PLUG_GONE := "The slag plug melts away."
const WAYSTONE := "The waystone wakes. If you fall in the Forge, you will come back here."

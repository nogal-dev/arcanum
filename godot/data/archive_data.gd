class_name ArchiveData
## The Drowned Archive (v0.91; docs/drowned-archive.md): a library that sinks with the marsh. Its workings are all about
## the level of the water. The tide rises and falls by itself; a room whose sluice is open follows it, a room whose sluice
## is shut keeps the water it had. Positions are in squares; the floors are built by tools/carto/archive.py.

const T := 48.0
const NEAR := 92.0            # how near a wheel, a bell or a bar answers

## The tide: seconds low, rising, high and falling. Low is 0, high is 2, in the levels of the floor (Heights).
const TIDE := {"low": 8.0, "rise": 3.0, "high": 7.0, "fall": 3.0}
const HIGH := 2.0
## How fast a room with its sluice open runs to the tide (levels a second).
const RUN := .8
## Water over the floor by more than WADE wets and slows you; by more than DEEP, you can't stand in it.
const WADE := .15
const DEEP := 1.2
const SLOW := .6
## A current runs through a room while its water moves: units a second, on whoever wades.
const CURRENT := 55.0
## Caught in deep water, this long until it takes you, and the share of your health it costs. It leaves you where you last
## stood dry.
const SINK := .2
const SWEPT := .1
## Creatures at home in the water: quicker in it, slower when it leaves them on the floor.
const SWIM := ["droplet", "eelstrike", "jelly", "warden2"]
const SWIM_SPEED := {"wet": 1.15, "dry": .7}

## Conjuring on a room's water: how fast it fills or empties (levels a second), how long an open sluice is held off
## after, how long ice holds, and how far from the water you can be (squares).
const FILL := 1.4
const HELD_OFF := 10.0
const ICE := 24.0
const REACH := 2.6
const DRINK := .3             # the mana that comes with absorbing it (a share of yours)

## The floors. rooms: a stretch of water {box, sluice, start, flow (which way it runs as it rises)}; without a sluice it
## always follows the tide. rafts: shelves that float, in line while the water is still, pulled apart by an open sluice
## (off, squares). bars: a way back that opens from one side.
const FLOORS := {
	1: {
		"rooms": {
			"desk": {"box": [6, 16, 36, 14], "wheels": [[30, 32.4]], "start": 0.0, "flow": [1, 0]},
			"nave": {"box": [62, 4, 6, 56], "flow": [0, 0]},
		},
		"rafts": [{"room": "desk", "at": [24, 18.35], "size": [4.4, 4.7], "off": -3.4}, {"room": "desk", "at": [24, 23], "size": [4.4, 4.7], "off": 3.4},
			{"room": "desk", "at": [24, 27.65], "size": [4.4, 4.7], "off": -3.4}],
		"bell": [36, 34],
		"bars": {"back": {"box": [48, 30, 4, .7], "from": [50, 28.8]}},
		"waystone": [21, 52.6], "wake": [18, 54],
		"lamps": [[13.4, 62.4], [22.6, 58.6], [14.6, 45], [22.4, 41.4], [15, 33], [33, 35.6], [40.6, 31.4], [22, 9.6], [40.6, 14.6], [8, 14.6], [52, 8], [59, 19], [47.2, 34], [47, 46], [37, 48.6],
			[69.6, 12], [69.6, 20], [79, 8], [83, 16.4]],
	},
	2: {
		"rooms": {
			"west": {"box": [18, 8, 36, 44], "flow": [0, 1]},
			"east": {"box": [62, 8, 36, 44], "wheels": [[58, 24], [101, 34]], "start": 2.0, "flow": [0, -1]},
		},
		"rafts": [],
		"bell": [58, 36],
		"bars": {},
		"waystone": [15.4, 36], "wake": [12, 32],
		"lamps": [[7, 30], [17, 24], [17, 36], [30.4, 12], [33.2, 47], [39, 32], [55, 12], [61, 20], [55, 27], [61, 41], [55, 48], [99, 24], [99, 36.4], [109, 30]],
		"page": [30.4, 46.4],
	},
}
const RAFT_SPEED := 3.4       # squares a second, pulled apart or drifting back
const LAMP := [300.0, .5]
const YOUR_LIGHT := 470.0

# ---------------------------------------------------------------- words

const WHEEL_SHUT := "[{key}] Open the sluice"
const WHEEL_OPEN := "[{key}] Shut the sluice"
const BELL_SAY := "[{key}] Ring for the tide"
const BAR_SAY := "[{key}] Lift the bar"
const SHUT_SAY := "The sluice shuts. The water stays as it is."
const OPEN_SAY := "The sluice opens. This room follows the tide now."
const RISING := "The bell rings, and the tide turns: the water is coming."
const FALLING := "The bell rings, and the tide turns: the water is going."
const TURNING := "The tide is already turning."
const SWEPT_SAY := "The water takes you, and leaves you where you last stood dry."
const BAR_UP := "The way back to the hall is open."
const FAR_SIDE := "The other half of the library. The floor between has sunk."
const WAYSTONE_SAY := "The waystone wakes. If you fall in the Archive, you will wake here."
const ROOM := "The water"
const FILL_SAY := "The water rises to the brim."
const EMPTY_SAY := "You drink the room dry. The floor shines."
const FREEZE_SAY := "The water freezes over, thick enough to walk on."
const THAW := "The ice gives way."

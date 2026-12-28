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
const SWIM := ["droplet", "eelstrike", "jelly", "warden2", "inkling", "paperfrog", "penfish", "scrollsnake", "octoreader", "inkcrab"]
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
	# (the third, v0.93: the quay stands at 3, a level over any tide. still: a stretch the tide doesn't reach; fixed: the
	# spring's, always full; top: its brim; drop: the wall over the water, whose face shows how low it is)
	3: {
		"rooms": {
			"sea": {"box": [18, 35, 12.5, 4], "flow": [1, 0], "top": 3.0, "drop": 3.0},
			"lower": {"box": [30.5, 35, 11, 4], "flow": [1, 0], "still": true, "start": 3.0, "top": 3.0, "drop": 3.0},
			"upper": {"box": [41.5, 35, 11, 4], "flow": [1, 0], "still": true, "start": .6, "top": 3.0, "drop": 3.0},
			"spring": {"box": [52.5, 35, 13.5, 4], "flow": [0, 0], "still": true, "fixed": true, "start": 3.0, "top": 3.0, "drop": 3.0},
			"shelves": {"box": [80, 22, 14, 22], "wheels": [[76, 29.2]], "start": 0.0, "flow": [0, 1]},
		},
		"rafts": [],
		"bell": [21.4, 30.8], "bell2": [75.6, 36.8],
		"bars": {},
		"waystone": [10.6, 29.6], "wake": [11, 32],
		"lamps": [[7, 35], [15, 27.4], [17.2, 33.6], [30, 30.6], [38, 27.2], [44, 29.6], [58.6, 30], [67, 29], [71, 30.4], [30, 23.2], [39.6, 14.8], [57, 15.4],
			[75, 33.8], [79.2, 37.4], [86.2, 29], [86, 23], [95, 27.4], [100.6, 21]],
	},
	# (the reading room, v0.94: its sluices, and all the rest of the fight, are in MasterData)
	4: {
		"rooms": {"hall": {"box": [8, 5, 28, 28], "flow": [0, 1], "held": 5.0}},
		"rafts": [], "bars": {},
		"waystone": [3.4, 16.4], "wake": [5, 19],
		"lamps": [[7.2, 15.8], [3, 22.4], [36.8, 15.8], [41, 22.4], [10.6, 16.6], [12.6, 10.6], [32.4, 10.6], [33.4, 16.6], [32.4, 26.4], [11.6, 26.4], [24.4, 8.6], [19.6, 28.4]],
	},
}
const RAFT_SPEED := 3.4       # squares a second, pulled apart or drifting back
const LAMP := [300.0, .5]
const YOUR_LIGHT := 470.0

# ---------------------------------------------------------------- the canal (floor 3)

## The canal's stretches from the sea to the spring, the gates between each two (x), and where each windlass stands.
const CANAL := ["sea", "lower", "upper", "spring"]
const CANAL_BOX := [18, 35, 48, 4]
const GATES := [30.5, 41.5, 52.5]
const WINDLASS_Y := 32.2
const EVEN := .08             # two waters this close are level: the gate between them can be opened
const POUR := 1.8             # how fast the water goes through an open gate (levels a second)
## The monks' boat: half its size (squares), where it starts, where the chain takes its load, how much water floats it.
const BOAT := [1.75, .95]
const BOAT_AT := 22.5
const DOCK := 62.8
const FLOATS := .5
const TOW := 150.0            # units a second, on the rope
const DRAG := .9              # how fast it loses the way a wave gave it (a second)
const HOIST := 2.6            # the seconds the chain takes to lift the load, and the great gate with it
const GREAT_GATE := [68, 30, .9, 4]
const CRANE := [66.7, 33.2]

# ---------------------------------------------------------------- the shelves that float

## Where each one starts (its centre) and its size, in squares. On the bottom, their backs are a level over the floor.
const SHELVES := [{"at": [90, 41], "size": [4, 2]}, {"at": [82, 42], "size": [2, 4]}, {"at": [85, 26], "size": [4, 2]}]
const SHELF_TOP := 2
const SHELF_FLOATS := .6      # this much water over the floor lifts them
const SHELF_PUSH := 92.0
const SHELF_DRAG := 1.5
const BUTTON := [77, 32.4]
const RETURN := 1.5           # seconds to go down into the floor and come up where they started
## What a wave, a jet or a gust does to a boat or a shelf: units a second for a full blow. Earth moves neither: they float.
const SHOVES := ["water", "wind"]
const SHOVE := 215.0

# ---------------------------------------------------------------- the baths

const MIRROR := [31.3, 13.95, 6.4, .9]       # in the room both are seen from above; from the front, FrontMirror and FrontShelf
const MIRROR_SHELF := [31.4, 14.11, 6.2, .44]
const BOOKCASE := [43, 13.95, 8, 1.2]
const BATH := [31.4, 18.6, 4.4, 2.25]
## The signs, on the glass and on the books' spines: three families that look alike, so that they have to be remembered well.
## Four are drawn: two of one family and one of each other.
const SIGNS := [["cup", "horns", "goblet"], ["moon", "moonback", "moondot"], ["fork", "forkbar", "forkdown"]]
const HIDDEN_ROOM := [40, 2, 14, 9.5]
const COVER_FROM := [60, 2]   # plain rock of the same size, to cover it with
const FOG := 15.0             # seconds the steam stays on the glass; it goes away before your eyes, looking or not
const WHITE := 30.0
const BREATH_EVERY := 5.0     # how often your own breath shows, and for how long (seconds)
const BREATH_T := 2.4
const LOOK := 1.5             # from how far off (squares) you can look into it, or at the books
const BACK := .7              # seconds four wrong books stay out
const SLIDES := 2.4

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

const TOW_SAY := "[{key}] Take the tow rope"
const GATE_SHUT := "[{key}] Let the water through"
const GATE_STOP := "[{key}] Stop the water"
const GATE_OPEN := "[{key}] Open the gate"
const GATE_CLOSE := "[{key}] Shut the gate"
const UNEVEN := "The water stands higher on one side, and holds the gate shut. It runs through now, until both are level."
const LEVEL_SAY := "Both sides are level."
const IN_THE_WAY := "The boat is in the way of the gate."
const AGROUND := "There isn't enough water to float the boat."
const ICED_IN := "The boat is caught in the ice."
const HOISTED := "The chain takes the stones from the boat, and their weight lifts the great gate."
const RESET_SAY := "[{key}] Press the stone"
const RESET_DONE := "The shelves go down into the floor, and come up where they were."
const ROLLS := "Afloat, a single shelf rolls under your feet."
const SETTLED := "The shelves settle on the bottom."
const MIRROR_NAME := "The mirror"
const MIRROR_LOOK := "[{key}] Look in the mirror"
const MIRROR_FOG := "The glass mists over. Someone drew on it with a finger."
const MIRROR_WET := "The water runs down the glass, and leaves it clean."
const MIRROR_WHITE := "Frost covers the glass, white from side to side."
const MIRROR_DRY := "The glass dries. It is very clean."
const MIRROR_NO := "Nothing stays on the glass."
const BOOKS_LOOK := "[{key}] Look at the books"
const BOOK_SAY := "Pull the book"
const BOOK_BACK := "Push it back"
const BOOKS_NO := "The four books slide back."
const BOOKS_YES := "Something gives behind the wall. The bookcase moves aside."

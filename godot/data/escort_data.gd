class_name EscortData
## The carts you go along with (v0.174, docs/aventureros-encargos-nuevos.md): the adventurers' guild's papers of kind "escort". The game is
## world/escort.gd, what is said EscortWords. Places in squares of 48, along each zone's own road.

const T := 48.0
const N := 6                    # things in a cart

## who drives; what is in it; speed; the way. stops: how much of the way has gone by when somebody comes, and who [kind, how many]: thieves take a
## thing and run, spitters set fire to what is in the cart, foes go for you. calm: what comes instead once there are no gusts (Nest.breath).
const CARTS := {
	"flour": {"who": "bertil", "load": "sack", "speed": 32.0, "way": [[119, 169.5], [117, 158], [108, 149], [101.6, 140.6]],
		"stops": [[.22, {"thieves": ["pebble", 1], "foes": ["pebble", 1]}], [.5, {"thieves": ["pebble", 2]}], [.78, {"thieves": ["pebble", 2], "foes": ["pebble", 1]}]]},
	"oil": {"who": "hazel", "load": "barrel", "speed": 62.0, "way": [[3, 60.4], [14, 62], [30, 58], [46, 60], [62, 66], [80, 60], [84, 48], [86, 38], [84.6, 33]],
		"stops": [[.2, {"spitters": ["imp", 1], "foes": ["imp", 1]}], [.45, {"spitters": ["imp", 2]}], [.68, {"spitters": ["imp", 1], "foes": ["imp", 1]}], [.86, {"spitters": ["imp", 2]}]]},
	"cloth": {"who": "tobbe", "load": "cloth", "speed": 46.0, "way": [[140, 195.6], [128, 194], [112, 192], [96, 193], [76, 198], [63, 197.6]],
		"stops": [[.4, {"foes": ["hawk", 2]}]],
		"calm": [[.18, {"thieves": ["hawk", 1]}], [.42, {"thieves": ["hawk", 2]}], [.68, {"thieves": ["hawk", 1], "foes": ["hawk", 1]}], [.86, {"thieves": ["hawk", 2]}]]},
}

const WAITS := 430.0            # farther from you than this, the cart stops
const FROM := 430.0             # how far from it they come out
const FIGHT := 330.0            # one of them this near and it stops too
const PATIENCE := 16.0          # but not for ever, if they don't come
const HORSE := 98.0             # the horse goes this far ahead of the cart's middle
const CART := [58.0, 104.0]     # how much of the ground each takes
const HORSE_IS := [28.0, 78.0]
const TALK := 96.0

const SNATCH := 54.0            # near enough to take something
const FLEES := 138.0            # quicker than you walk, slower than you run
const GONE := 900.0             # too far to be seen again
const PICK := 36.0
const BACK := 118.0             # near enough to put it back

const SPITS := [250.0, 1.5, 5.0]      # from how near a salamander spits at the load, how long it swells first, and how long between two
const FLIES := .7               # what it spits is that long in the air
const SPREADS := 6.0            # seconds until a burning barrel lights the next
const LASTS := 10.0             # and until there is nothing left of it
const DOUSES := ["water", "frost", "sand"]
const LIGHTS := ["fire", "lightning"]
const AGAIN := .3               # one barrel put out or lit at most every so many seconds

const LOOSE := 2                # bolts about at once: with so many, the gust takes no more
const BLOWS := [250.0, 380.0]   # how fast a gust carries one off
const LAMP := [Color("#ffc870"), 230.0]
const COLOURS := ["#b8443c", "#3f6f9c", "#c8963a", "#5c8a4c", "#8a4f8c", "#d8cdb4"]

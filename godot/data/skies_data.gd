class_name SkiesData
## How it all ends up after "The nest" and "The storm" (v0.147, docs/zona-stormcrag-misiones.md, "Cómo queda todo"): where it rains and
## when, who moves where, what grows. What is done with it is in world/skies.gd; the words, in SkiesWords.

const T := 48.0
const CRAG := "crag"
const HUB := "hub"
const ASH := "cinder"

# ---- the rain: it comes off the mountain, goes over Hollowmere and ends on the ash, one after another
const ZONES := {"crag": 0.0, "hub": 210.0, "cinder": 420.0}      # how long it takes to get there
const ROUND := 1080.0         # from one rain to the next
const RAINS := 230.0          # how long one lasts
const FIRST := 170.0          # and the first time you come to each place it is raining, for this long
const COMES := 9.0            # seconds in which it begins and stops
const DROPS := 170
const DARK := Color(.13, .17, .25, .20)

# ---- the cloud and the wind
const HANGS_LOWER := 1.0      # with no wind left: a height lower
const THICKER := .72          # and you see this much of what you saw in it
const EAST := 11.0

# ---- La Calma
const BARREL := 15.0
## Limp flags across the plaza, once there is no wind: [from, to] in squares.
const STRINGS := [[[55.4, 72.2], [64.8, 72.0]], [[54.8, 75.2], [59.0, 78.4]], [[60.4, 78.6], [66.0, 75.4]]]

# ---- those who lost their house in it, once you have left the mountain
const GONE_DOWN := {"tove": [1756, 1196], "corin": [1716, 1290], "isa": [1666, 1264], "dagny": [1796, 1212], "ansgar": [1592, 1168], "wren": [1640, 1200], "mirrie": [1690, 1228]}
const CHILDREN := ["wren", "mirrie"]
const LINE := [[1608, 1132], [1800, 1158]]

# ---- the well of Hollowmere
const WELL := [1440, 1176]
const RIM := 34.0
const NEAR := 108.0

# ---- the ash
const ROAD := [[42, 60], [46, 60], [62, 66], [80, 60], [98, 64], [116, 70], [134, 72], [150, 66], [166, 68]]
const TUFTS := 760
const GROWS := 3.0            # days until it is as thick as it gets
const FIELD := [29.8, 45.2, 7.0, 5.8]

# ---- the feather
const FEATHER := {"ready": [61.4, 78.3], "late": [61.4, 88.8]}
const DRIFTS := 7.0           # seconds it takes to come down

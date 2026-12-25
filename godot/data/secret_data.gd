class_name SecretData
## What Greystone Quarry's hill keeps (v0.120, docs/zona-cantera.md; world/quarry_secrets.gd): the stone that walks and the room under the
## nine, the shepherd's sheep, a chest on an islet and a block somebody left half split. Places in squares; words in SigneWords.

const T := 48.0

# ---- the nine. Its place in the ring, where it stands meanwhile, and what it does when nobody looks
const RING := [24.0, 20.0]
const GAP := [23.83, 25.6]
const LONE := [41.4, 130.0]
const TURN := 1.0                 # how it is turned (degrees)
const LOOKED := 1.15              # what is nearer than this to where you look (radians) is looked at
const WAKES := 300.0              # you have to have been this near
const PACE := 124.0               # it goes a little slower than you
const LOSES := 620.0              # farther than this it stops, and waits
const STOPS := 88.0               # how near it stays, if you are standing still
const TOUCH := 50.0               # and if it gets this near, it pushes you and goes back where it was
const CAUGHT := 60.0              # (once it has come this far after you)
const SHOVE := 520.0
const SHADE := Vector2(46, 48)
const HOME_NEAR := 150.0          # it goes to its place by itself from here
const CRUMB := 16.0
## The room: its middle and the way down (tools/carto/small.py), where the plumb line hangs, the wall with the nine on it.
const ROOM := "under"
const ROOM_WAY := [[9.0, 8.0], [9.0, 13.0], [9.0, 20.0]]
const ROOM_SIZE := [18, 20]
const ROOM_WIDE := [1.5]
const ROOM_SPAWN := [9.0, 17.2]
const HANGS := [9.0, 7.6]
const WALL := [9.0, 4.1]

# ---- the shepherd and Clover
const GERDA := [141.4, 153.4]
const CLOVER := [[46.0, 10.6], [52.4, 9.4], [59.0, 10.2], [66.0, 11.4], [73.0, 11.6], [77.0, 11.9]]
const SLIPS := [78.0, 17.6]       # where she comes out below
const CLOVER_HOME := [143.6, 150.2]
const TROT := 150.0
const SHY := 190.0

# ---- the islet's chest, the block with its dry wedges
const CHEST := [77.0, 82.7]
const BLOCK := [147.7, 138.4, 24]
const SPLITS := ["water", "steam", "frost"]
const WETS := 3.0
const TICK := .2                  # a held form, each time it touches
const NEAR := 58.0
const XP := {"clover": 60, "block": 50, "ring": 120, "chest": 40}
const MASTERY := 30.0             # water's, for the block

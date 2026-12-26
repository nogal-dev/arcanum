class_name PorterData
## "The door from inside" (v0.138, docs/zona-ceniza-misiones.md §6): the Guardian before the Ember Forge, the wheel that shuts the valley's door, the
## drain dug by day if it wasn't on the great night, and what the valley is like with its river gone out. Places in squares.

const T := 48.0
const QUEST := "wheel"
const ZONE := "cinder"
const ROOM := "forgeboss"
const TUBE := "tube"
const XP := 540

# ---- the Guardian
const WHO := "warden"
const POST := [213.0, 79.0]
const LEASH := 760.0               # past this it lets you be, and goes back to its place
const MENDS := .05                 # of its life each second, once it is back
const KNEELS := .16                # with Aldous behind you: what it has left when he stops you
const WAITS := [204.5, 78.0]       # where he stays while you fight
const SCRAP_BY := 88.0
const ASIDE := [223.2, 79.2]       # where it stands from then on, and he by it
const BY_IT := [220.6, 80.6]
const RISES := 2.6
const WALK := 84.0
const KEEPS := 230.0               # nothing comes nearer to the door than this

# ---- the wheel, in the last room of the Forge
const WHEEL := [5.4, 22.0]
const DOOR := [0.5, 19.2, 1.7, 5.6]
const TURNS := 5
const SECS := 2.5
const SLIPS := 1.7                 # let go halfway, it runs back this much faster
const GIVES := .42                 # with the drain blocked
const FOES_AT := 2
const FOES := ["cinderling", "imp", "cinderling"]
const FOES_FROM := [[14.0, 33.0], [22.0, 34.0], [30.0, 33.0]]

# ---- the drain, by day
const DIG_SECS := 300.0            # one of them alone, on warm stone
const YOU := 2.0
const COOLED := 1.5
const LEVER := [225.6, 92.8]
const FOES_EVERY := 21.0
const CREW := ["wat", "joss", "tansy", "bryn"]

# ---- the river gone out
const EAST := [169.6, 40.6]        # the two ends of what the first flow left empty when it ran out from under its own skin
const WEST := [56.0, 49.2]
const MOUTH_BY := 84.0
const HOUSE := [128.0, 64.4, 7.0, 5.0, 8.0]
const HOUSE_LOOK := [128.4, 69.4]
const STAKE := [54.4, 56.8]        # farther back than any of the last six

# ---- the empty tunnel (carved by tools/carto/small.py)
const TUBE_SIZE := [62, 28]
const TUBE_WAY := [[6, 17], [15, 13], [25, 18.4], [35, 14.6], [45, 19], [56, 15]]
const TUBE_WIDE := [2.3]
const TUBE_SIDE := [[45, 18], [46.4, 11], [48.4, 6]]
const TUBE_ROOMS := [[6, 17, 3.4], [25, 18.4, 4.4], [45, 18.4, 3.6], [56, 15, 3.4], [48.4, 6.2, 2.9]]
const UP_W := [5.2, 16.4]
const UP_E := [57.0, 14.6]
const TUBE_IN := {"w": [7.4, 17.2], "e": [54.6, 15.4]}
const LOOKS := {"lines": [20.4, 14.2], "drops": [35.0, 12.7], "stake": [45.4, 21.0], "leaf": [48.4, 5.2]}
const BY := 74.0

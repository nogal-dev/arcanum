class_name SigneData
## "Three and one", the quarry's fourth quest (v0.120, docs/zona-cantera-misiones.md §4; world/signe.gd): places and numbers. Words in
## SigneWords. Places in squares, angles in degrees.

const T := 48.0
const QUEST := "three"
const ZONE := "covered"

# ---- the covered gallery (its ground: tools/carto/small.py): its middle, from where it fell in to the way out, and half its width
const SIZE := [24, 38]
const WAY := [[12.4, 5.6], [12.2, 11.0], [11.6, 15.5], [8.6, 19.8], [10.2, 25.2], [14.0, 29.4], [13.2, 38.0]]
const WIDE := [1.7]
const SPAWN := [13.4, 35.2]
## The door, across it, and the bar on the side of the way out; whoever is behind it; where the roof came down.
const DOOR := [11.95, 13.2, 6.0]
const DOOR_W := 3.7
const SHE := [13.05, 11.75]
const FALL := [12.4, 6.4]
## Three lamps on their nails, in the order they came out: the first by the way out, the last by the door.
const LAMPS := [["ansel", 12.05, 33.6], ["rook", 12.25, 31.6], ["dunstan", 13.45, 14.9]]
const GUIDE := [12.9, 17.2, -100]      # Thora, when it is she who takes you
const GUIDE_YOU := [11.0, 18.4]

# ---- in the mine: the board with four hooks as you come in, and her name by her counterweight
const BOARD := [58.0, 90.6, 90]
const CHALK := [111.6, 66.4, -8]
const NEAR := 62.0

# ---- out on the hill
const GRAVE := [108.3, 136.6]
const LAMP := [-.55, 1.35]             # hers, by Thora's door (squares of that house)
const OLD := [146.4, 134.4, 10]        # where Dunstan sleeps, in the old quarry; and his fire
const OLD_FIRE := [148.3, 134.7]
const BESIDE := [95.0, 46.2, 20]        # and, if he told it himself, where he works: three steps from her
const WAITS := [115.6, 161.4, 60]      # where Thora waits for you, once she knows what you kept from her
const CRATE := [93.4, 47.4, 14]         # a crate of ore with your name on it, beside her

# ---- when: in days of play (KarmaData.DAY)
const EVENING := .3                    # before Dunstan's house is empty
const MORNING := .6                    # before he tells everybody, and she is buried
const CLEARS := 3.5                    # before they clear the north of the high step, and find the door
const CLEARS_IF_NOT := 1.5             # sooner, if you came back with nothing

# ---- what it moves
const XP := 260                        # for telling (whatever you tell)
const KARMA := {"thora": 3.0, "truth": 4.0, "lie": 0.0, "lamp": -3.0, "none": 0.0}
const COLD := 16.0                     # what gets about of you, when they find out

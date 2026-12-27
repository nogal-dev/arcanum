class_name NestData
## "The nest" (v0.145, docs/zona-stormcrag-misiones.md §3 to §5): the old man at one end of an anchor's chain, the bird of wind at the
## other, and what you do with the chain once he is dead. Who does what is in world/nest.gd, how it looks in world/nest_art.gd, the words
## in NestWords. Places are squares of the Galecrag's map.

const T := 48.0
const QUEST := "nest"
const ZONE := "crag"
const WHO := "tempest"
const XP := 600

## Her: where the middle of her is, which way she looks, and where the shackle is on her leg. The nest round it all.
const MUM := [69.7, 13.0]
const MUM_LOOKS := 3.0
const MUM_K := 1.25                # how much bigger than drawn
const ANCHOR := [68.4, 16.4]
const HEAD := [63.0, 12.4]
## Her nest (the Cartographer's, 15 by 10 squares): its middle, how far out the middle of its rim is, and the way in, over three planks,
## where her leg and the chain come out. He fights outside it.
const NEST := [70.3, 13.2]
const RIM := [6.25, 3.8]
const RIM_R := 40.0
const GAP := [67.95, 16.6]
const GAP_R := 1.75
## The rest of the chain: down from the nest and through the rings of the Spire's door.
const TAIL := [[60.6, 21.6], [60.0, 25.6], [58.0, 28.0], [51.0, 28.6], [42.0, 27.6], [35.0, 26.6], [33.0, 25.0]]
const RINGS := [[32.7, 24.4], [29.3, 24.4]]
const DOOR := [31.0, 25.6]
const SPIRE := "spire1"

# ---- the fight
const CHAIN := 9.0                 # squares: he gets no farther than this from her
const HOME := [61.6, 16.6]
const NOTICES := 9.0
const LEAVES := 23.0               # you have gone: he is as he was
const HOLDS := 4.0                 # seconds he has to hold her each time she pulls, with his hands full
const DRAGS := 11.0
const SNAPS := 1.05                # from when she begins to pull until the chain goes tight, and what that is worth
const SNAP_W := 20.0
const SNAP_DMG := 1.5
const SNAP_PUSH := 420.0
const TAKES := 1.7                 # how much harder he is hit then, and the rest of the time
const GUARDS := .75
const HANDS := 74.0                # what he reaches with them
const HANDS_CD := 1.7
const CALL := 7.0                  # how near you have to be for him to hear his name
const LOOKS := 5.0
const BASKET_R := 118.0            # he doesn't step here
const EASES := .3                  # right under her, the wind goes over your head

# ---- the chain
const CRACK := [63.6, 19.0]
const OPENS := 7.0                 # seconds at the shackle by hand, and at the anchor
const NAILS := 5.0
const SLIPS := .16                 # each second it blows, while you hold the shackle
const BY_MAGIC := .34
const OPEN_BY := ["steel", "fire", "frost", "sand"]
const NAIL_BY := ["steel", "earth"]
const FREE_KARMA := 5.0
const LIE_KARMA := -4.0
const LATE_KARMA := 2.0

# ---- Corin, on the last bridge, and what he asks you for
const CORIN := [64.0, 56.4]
const SPOT := [69.6, 60.9]         # where the crown goes
const HIDES := [64.8, 60.2]
const PUT_BY := 3.0
const BACK := 3.4
const COMES := 2.4                 # she flies in, looks, hops up to it, and looks at you
const WAITS := 2.2
const HOPS := 1.6
const TRUSTS := 2.0
const SACK := 5.0
const SOLD_KARMA := -28.0
const SCARED_KARMA := 3.0
## The wind once her child is gone: what is left of it, by days.
const DIES := [1.0, .5, 0.0]

const HESPER_AWAY := [66.6, 57.9]
const HESPER_DOOR := [69.4, 59.4]
const DINNER := 300.0

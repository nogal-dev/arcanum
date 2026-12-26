class_name AshSecretData
## The Cinder Road's last three secrets (v0.139, docs/zona-ceniza-misiones.md, B, C and D): the piece of the valley that the lava never
## touched, behind its ravine; the stubborn tree, whose dry roots go off to a spring; and the spout that won't have anybody near. What
## happens is in world/ash_secrets.gd, the words in AshSecretWords. Places are squares of the Cinder Road's map.

const T := 48.0
const ZONE := "cinder"

# ---- the valley as it was. The river's old bed goes by the ravine, with a thin bank of old crust between them: break it while there is
# lava in the bed, and an arm of it runs into the ravine, fills it and, once cold, is a way across.
const BANK := [159.2, 37.6]
const ARM := [[160.2, 41.7], [159.7, 39.6], [159.0, 37.2], [158.4, 34.4]]
const ARM_WIDE := 2.6
const POOL := 2.7
const PASSES := 27.0                 # how far down the bed that is
const RUNS := 1.1                    # squares a second
const FILLS := 6.0
const COOLS := 10.0
const CUT := 2.5                     # of the ravine's edge, what the pool bridges (squares round its middle)
const BANK_BY := 84.0
const BANK_HIT := .25                # twice as much with what breaks stone
const BREAKS := ["earth", "steel", "lightning"]
const PULLS := .125                  # and each armful by hand
const HAND := .35                    # seconds between one and the next
const RELIEF := 8.0                  # the lava lower down stands still so long: this is lava that doesn't go there

const TREE := [155.5, 30.1]
const TREE_BY := 100.0
const BENCH := [151.0, 28.0]
const XP_MESA := 160

# ---- and the way up to it from the empty tunnel (PorterData.LOOKS.leaf)
const CRACK_HIT := .2
const COMES_UP := [143.7, 28.4]
const CRACK_BY := 70.0

# ---- the apple's pips, by the farm (or by the tents, if there is no farm any more)
const PIPS := {"farm": [40.4, 50.6], "camp": [88.8, 32.2]}
const XP_APPLE := 80

# ---- the stubborn tree: where its roots come out of the ground, from the tree to the spring
const STUBBORN := [69.0, 79.0]
const STUBBORN_BY := 165.0
const ROOTS := [[66.6, 82.6], [60.9, 86.8], [54.6, 92.4], [46.6, 94.2], [41.6, 90.8]]
const LINE := [[68.6, 80.6], [66.6, 82.6], [64.4, 84.6], [60.9, 86.8], [57.4, 89.8], [54.6, 92.4], [50.4, 94.6], [46.6, 94.2], [41.6, 90.8], [36.0, 88.4], [31.6, 87.4]]
const SPROUTS := [[67.9, 84.3], [62.8, 88.6], [52.6, 90.6], [47.6, 91.8], [43.4, 93.2]]      # and where a young tree comes up beside each
const WAKES := ["water", "plant", "steam"]
const ROOT_HIT := .34
const ROOT_R := 1.3
const ROOT_BY := 78.0
const GROWS := 6.0
const SPRING := [29.6, 87.0]
const SPRING_R := 2.1
const SPRING_AFTER := 2.4
const XP_ROOTS := 240
const COINS := 60                    # what Wenna gives you for a well that never dries again
const SLOWS := .7                    # the great night's lava, over ground with water under it

# ---- the farm's bucket
const BUCKET := [37.2, 54.6]
const BUCKET_CAMP := [94.6, 80.6]    # (if there is no farm)
const BUCKET_R := 12.0
const WELL := [36.1, 54.1]
const FILL_BY := 74.0

# ---- the spout that won't have you near
const SHY_NEAR := 5.0                # squares: whoever comes this close, it blows, and doesn't stop
const AGAIN := 1.1                   # and burns again each so often
const HUSH := 6.0                    # its steam taken in, it's quiet this long
const ICE := 11.0
const SHY_HIT := .25
const HELD := .06
const PUSHES := ["earth", "steel", "plant"]
const REACH := 98.0
const FALLS := [88.8, 90.7]
const PICK := 66.0
const XP_STONE := 120

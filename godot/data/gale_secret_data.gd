class_name GaleSecretData
## The Galecrag's last four secrets (v0.148, docs/zona-stormcrag-misiones.md): the watchman's post, the hawks' crag, the snow on the old pass and
## the shadow that isn't yours. In squares of the zone and seconds.

const ZONE := "crag"
const T := 48.0

# ---------------------------------------------------------------- A: the watchman's post
## Where it hangs from the lip of the high snow, and how it leans with it; its floor is one height below. What is in it, from its middle.
const POST := [44.1, 47.02]
const POST_TURN := -.2224
const POST_LIP := [[48.0, 44.6], [39.6, 46.5]]      # the stretch of the lip it is nailed to
const POST_HALF := 1.5
const POST_FOOT := 12.0          # how much of the face there is over its floor, in units
const BOOK := [.45, .15]
const GLASS := [.62, -.35]
const HORN := [.95, .7]
const RAIL := [-.4, 1.05]        # where you look out from (ui/front_lookout.gd)
const IRONS := [-1.0, -1.05]     # the way back up
const POST_NEAR := 50.0

# ---------------------------------------------------------------- B: the hawks' crag
const HAWK := [89.0, 56.6]
const MIRRORS := [[87.7, 57.8, "mirror-oval", -.5], [88.5, 58.5, "mirror-hand", .9], [89.6, 58.2, "mirror-vanity", .2]]
const MIRRORS_PAY := 40
## The old rope down to the village's east crag.
const ROPE := [[87.2, 58.3], [84.6, 67.5]]
const SLIDES := 1.15

# ---------------------------------------------------------------- D: the snow on the old pass
## Its outline, and where a blow counts.
const SNOW := [[96.7, 1.2], [99.2, .4], [101.8, 1.0], [104.4, 3.4], [104.1, 7.0], [103.3, 10.6], [101.6, 12.7], [99.2, 13.1], [97.6, 11.4], [96.9, 6.0]]
const DRIFT := [100.6, 6.8]           # the middle of its drawing, and how much bigger than it was drawn
const DRIFT_SIZE := Vector2(1.27, 1.16)
const SNOW_HITS := [[99.4, 4.2], [100.6, 7.4], [100.2, 10.6]]
const SNOW_R := 2.3
const BLOWS := ["fire", "lightning", "earth"]
const POLE := [100.9, 13.7]        # the post of the old snow fence that props it
const PULL_FOR := 1.6
const CRACKS := 1.3
const GOES := 1.5
const CART := [99.6, 6.2]
const CARTER := [99.6, 8.3]
const HEAP := [110.6, 8.0]        # where it ends up, down in the valley

# ---------------------------------------------------------------- E: the shadow that isn't yours
## How far from you your shadow falls on the cloud (the higher you are over it, the more, and then some), and which way the light goes.
const FAR := 2.43
const MORE := 2.43
const LOW := 5.5
const LIGHT := [.5, .866]
const MAGE := [25.2, 31.0]
const SITS := 4.5
const SEAT := [.42, -.35]         # beside her, from the middle of the stone

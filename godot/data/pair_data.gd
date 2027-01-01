class_name PairData
## Two conjurings one after the other on the same trouble (v0.206): "first+second". Each pair settles it. mend: the first had made it worse, and this
## puts it right (never better than good); the others are two that help a little and together are perfect. Nobody tells you there are any: you find them,
## and the field notes keep them. An element that harms and is the first of no mending pair gives no second chance.

const PAIRS := {
	"drought": {
		"frost+fire": {"mend": true, "fit": "good", "line": "A low flame crosses the frost, and the field drinks what melts.", "did": ["thawed the frost into water with fire", "thawing the frost into water with fire"]},
		"frost+steam": {"mend": true, "fit": "good", "line": "Warm steam settles on the frost, and the field drinks what melts.", "did": ["thawed the frost into water with steam", "thawing the frost into water with steam"]},
		"earth+plant": {"fit": "perfect", "line": "Green spreads over the turned earth, and keeps the damp in.", "did": ["turned up damp earth and covered it with green", "turning up damp earth and covering it with green"]}},
	"mud": {
		"water+frost": {"mend": true, "fit": "good", "line": "The pond freezes to the bottom, and the wheels stand on a hard track.", "did": ["froze the pond into a hard track", "freezing the pond into a hard track"]},
		"frost+plant": {"fit": "perfect", "line": "On hard ground the roots don't slip, and the cart comes out in one pull.", "did": ["froze the bog and hauled the cart out with roots", "freezing the bog and hauling the cart out with roots"]}},
	"ice": {
		"lightning+plant": {"mend": true, "fit": "good", "line": "Roots find the cracks, and pull the split ice out piece by piece.", "did": ["pulled the split ice out with roots", "pulling the split ice out with roots"]},
		"steel+steam": {"fit": "perfect", "line": "Steam goes down the borehole, and the ice melts from the inside.", "did": ["bored through the ice and melted it from the inside", "boring through the ice and melting it from the inside"]}},
	"rocks": {
		"water+plant": {"mend": true, "fit": "good", "line": "Roots knit the wet slope together, and drag the mud off the road.", "did": ["held the wet slope with roots", "holding the wet slope with roots"]},
		"frost+fire": {"fit": "perfect", "line": "Fire on frozen stone: every boulder cracks through and crumbles.", "did": ["froze the boulders and cracked them with fire", "freezing the boulders and cracking them with fire"]},
		"fire+frost": {"fit": "perfect", "line": "Frost on red-hot stone: every boulder cracks through and crumbles.", "did": ["heated the boulders and cracked them with frost", "heating the boulders and cracking them with frost"]}},
	"fog": {
		"sand+water": {"mend": true, "fit": "good", "line": "Rain falls through the fog, and brings the dust down with it.", "did": ["washed the dust out of the fog", "washing the dust out of the fog"]},
		"fire+wind": {"fit": "perfect", "line": "Warm air lifts the fog, and the breeze carries it off.", "did": ["warmed the fog and blew it away", "warming the fog and blowing it away"]},
		"wind+fire": {"fit": "perfect", "line": "Warm air lifts the fog, and the breeze carries it off.", "did": ["warmed the fog and blew it away", "warming the fog and blowing it away"]}},
	"fire": {
		"steam+frost": {"fit": "perfect", "line": "The damp cloud turns cold, and falls as rain over the whole roof.", "did": ["turned a damp cloud to rain over the roof", "turning a damp cloud to rain over the roof"]}},
}

## What they say to you when you have made it worse and it can still be put right, by the element you used.
const ASK := {
	"drought": {"frost": "You've frozen my shoots! That mends nothing!"},
	"mud": {"water": "That's a pond now! My cart is going under!"},
	"ice": {"lightning": "You've cracked the rim, and it's still frozen!"},
	"rocks": {"water": "Now half the hill is coming down as mud!"},
	"fog": {"sand": "Dust, on top of the fog? We can't even breathe!"},
}
const MEND := ["Put it right", "Walk away"]
## It is saved, but it could be better.
const BETTER := "That will do, mage. Thank you... unless you had something better in mind?"
const SETTLE := ["Leave it so", "Try something better"]
## When you go off without putting it right: first a cry, and then you have left.
const DONT_GO := "You can't leave it like this!"
const LEFT := "So you meant it. Everyone will hear of this."

## Seconds from the conjuring to the question (you see first what it did), and to the ring coming back by itself.
const WAIT := {"harm": 2.4, "settled": 1.8, "help": 1.2}
## How far beyond where you can conjure at it they cry out, and how far is having left.
const CRY := 60.0
const GONE := 420.0


static func of(kind: String, first: String, second: String) -> Dictionary:
	return PAIRS.get(kind, {}).get("%s+%s" % [first, second], {}) if first != "" else {}


## Can what this element did be put right?
static func mends(kind: String, first: String) -> bool:
	for id in PAIRS.get(kind, {}): if id.begins_with(first + "+") and PAIRS[kind][id].get("mend", false): return true
	return false

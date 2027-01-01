class_name PairData
## Two conjurings one after the other on the same trouble (v0.206): "first+second". Each pair settles it. mend: the first had made it worse, and this
## puts it right (never better than good); the others are two that help a little and together are perfect. Nobody tells you there are any: you find them,
## and the field notes keep them. look: the ending it has of its own in the scene (without one, the second element's).
## soon, later: what they say of it, while it is there to be seen and long after.
## before: what the deed says of the first one, when it isn't what it does by itself. An element that harms and is the first of no mending pair gives no second chance.

const PAIRS := {
	"drought": {
		"frost+fire": {"mend": true, "fit": "good", "line": "A low flame crosses the frost, and the field drinks what melts.", "did": ["thawed the frost into water with fire", "thawing the frost into water with fire"]},
		"frost+steam": {"mend": true, "fit": "good", "line": "Warm steam settles on the frost, and the field drinks what melts.", "look": "hielo-vapor", "soon": "I had that field dead and buried, and it drank its own frost!", "later": "Frost first, and then a warm mist. I still don't know whether I should have hugged you or chased you off.", "did": ["thawed the frost into water with steam", "thawing the frost into water with steam"]},
		"earth+plant": {"fit": "perfect", "line": "Green spreads over the turned earth, and keeps the damp in.", "look": "tierra-planta", "soon": "Turned and covered, all in one go! What do I do with the rest of the week?", "later": "Under all that green the soil never dries. I don't even know what it's called.", "did": ["turned up damp earth and covered it with green", "turning up damp earth and covering it with green"]}},
	"mud": {
		"water+frost": {"mend": true, "fit": "good", "line": "The pond freezes to the bottom, and the wheels stand on a hard track.", "look": "agua-hielo", "soon": "First you sink me, and then you lift me out on ice! Next time, start with the second part.", "later": "You nearly drowned my cart, and I still tell it as a good story.", "did": ["froze the pond into a hard track", "freezing the pond into a hard track"]},
		"frost+plant": {"fit": "perfect", "line": "On hard ground the roots don't slip, and the cart comes out in one pull.", "look": "hielo-planta", "soon": "Two roots and a sheet of ice, and out it slid like a sled! The mule is still thinking about it.", "later": "The mule looks for ice now before she pulls. She liked that.", "did": ["froze the bog and hauled the cart out with roots", "freezing the bog and hauling the cart out with roots"]}},
	"ice": {
		"lightning+plant": {"mend": true, "fit": "good", "line": "Roots find the cracks, and pull the split ice out piece by piece.", "look": "rayo-planta", "soon": "You split the ice and the roots carried it off, piece by piece. The crack in the rim... we'll live with it.", "later": "The crack in the rim's still there. I run my thumb along it while the bucket fills.", "before": "cracked the rim with lightning", "did": ["pulled the split ice out with roots", "pulling the split ice out with roots"]},
		"steel+steam": {"fit": "perfect", "line": "Steam goes down the borehole, and the ice melts from the inside.", "look": "acero-vapor", "soon": "A hole, steam down the hole, and the whole sheet went under! Not one stone touched.", "later": "I've explained it to everyone, the hole and the steam. They nod. They don't believe me.", "did": ["bored through the ice and melted it from the inside", "boring through the ice and melting it from the inside"]}},
	"rocks": {
		"water+plant": {"mend": true, "fit": "good", "line": "Roots knit the wet slope together, and drag the mud off the road.", "look": "agua-planta", "soon": "I thought you'd buried us, I'll be honest. And now the hill has a net on it!", "later": "That net of vines still holds the hill. It has caught more stones than I have cut.", "did": ["held the wet slope with roots", "holding the wet slope with roots"]},
		"frost+fire": {"fit": "perfect", "line": "Fire on frozen stone: every boulder cracks through and crumbles.", "look": "hielo-fuego", "soon": "Frozen, then burnt, and down they went to gravel! We're keeping that gravel.", "later": "We patch the road with your gravel. Good, sharp stuff.", "did": ["froze the boulders and cracked them with fire", "freezing the boulders and cracking them with fire"]},
		"fire+frost": {"fit": "perfect", "line": "Frost on red-hot stone: every boulder cracks through and crumbles.", "look": "fuego-hielo", "soon": "Red-hot, and then frost on top! When they cracked I felt it in my teeth.", "later": "I still hear that crack whenever somebody drops a plate.", "did": ["heated the boulders and cracked them with frost", "heating the boulders and cracking them with frost"]}},
	"fog": {
		"sand+water": {"mend": true, "fit": "good", "line": "Rain falls through the fog, and brings the dust down with it.", "look": "arena-agua", "soon": "Dust first, and then a rain of mud! I'm brown from hat to boots, and I can see the road.", "later": "I still shake sand out of the cart. And then I remember the rain that came after it.", "did": ["washed the dust out of the fog", "washing the dust out of the fog"]},
		"fire+wind": {"fit": "perfect", "line": "Warm air lifts the fog, and the breeze carries it off.", "look": "fuego-viento", "soon": "Little fires, a warm breeze, and the whole fog went over the edge like milk off a table!", "later": "I've sold that story in four towns. Nobody believes the part where the fog pours.", "did": ["warmed the fog and blew it away", "warming the fog and blowing it away"]},
		"wind+fire": {"fit": "perfect", "line": "Warm air lifts the fog, and the breeze carries it off.", "did": ["warmed the fog and blew it away", "warming the fog and blowing it away"]}},
	"fire": {
		"steam+frost": {"fit": "perfect", "line": "The damp cloud turns cold, and falls as rain over the whole roof.", "look": "vapor-hielo", "soon": "You made a cloud over my own roof, and then made it rain! Just there, and nowhere else!", "later": "One rain cloud, over one house. My neighbours asked if you could do their turnips.", "did": ["turned a damp cloud to rain over the roof", "turning a damp cloud to rain over the roof"]}},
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


## The one that left this ending.
static func left(look: String) -> Dictionary:
	if look != "": for kind in PAIRS: for id in PAIRS[kind]: if PAIRS[kind][id].get("look", "") == look: return PAIRS[kind][id]
	return {}


static func of(kind: String, first: String, second: String) -> Dictionary:
	return PAIRS.get(kind, {}).get("%s+%s" % [first, second], {}) if first != "" else {}


## Did this element, made with the book, come first in something that has a second half? (the scene then shows it as far as that second half begins)
static func begun(t: Dictionary, el: String) -> bool:
	if el == "" or t.first != el or t.get("cdid", {}).get("create:" + el, 0.0) < absf(t.did.get(el, 0.0)) * .5: return false
	for id in PAIRS.get(t.def.kind, {}): if id.begins_with(el + "+") and not PAIRS[t.def.kind][id].get("mend", false): return true
	return false


## Can what this element did be put right?
static func mends(kind: String, first: String) -> bool:
	for id in PAIRS.get(kind, {}): if id.begins_with(first + "+") and PAIRS[kind][id].get("mend", false): return true
	return false

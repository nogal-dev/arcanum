class_name SettleData
## Where the settlements' pieces stand (v0.75, Cartographer v972): the farms, hamlets and carts that give each
## trouble its reason (a field beside the house that works it, a well in the middle of its hamlet, a loaded cart that
## can't leave the road). Each piece is {p, x, y}: p a piece of assets/settle/settle.json, (x, y) its centre in the
## zone. Houses face south (their doors and long shadows are drawn that way). Fences: "fence" rows {fence: "x", y, from,
## to, gate} run along x in whole squares (the shadows fall one way, so no turned fences yet), with the gate at the square nearest `gate`.

const ZONES := {
	# the quarryman's cart, loaded with cut stone, stopped on the road below the rockslide
	"quarry": [{"p": "quarryCart-loaded", "x": 3672, "y": 2610}],
	# Wenna's farm: her house and wood shed west of the field, a fence along its south side with the gate in the middle
	"cinder": [
		{"p": "house-ash", "x": 760, "y": 1100},
		{"p": "woodShed-ash", "x": 772, "y": 1262},
		{"fence": "x", "y": 1318, "from": 880, "to": 1240, "gate": 1060},
	],
	# the hamlet of Rimewater around its well
	"rime": [
		{"p": "house-snow", "x": 2230, "y": 470},
		{"p": "woodShed-snow", "x": 2378, "y": 494},
		{"p": "cottage-snow", "x": 1800, "y": 350},
		{"p": "cottage-snow", "x": 2200, "y": 730},
	],
}

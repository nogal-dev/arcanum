class_name SettleData
## Where the settlements' pieces stand (v0.75, Cartographer v972): the farms, hamlets and carts that give each
## trouble its reason (a field beside the house that works it, a well in the middle of its hamlet, a loaded cart that
## can't leave the road). Each piece is {p, x, y}: p a piece of assets/settle/settle.json, (x, y) its centre in the
## zone. Houses face south (their doors and long shadows are drawn that way). Fences: a "pen" [x0, y0, x1, y1] in
## whole squares is fenced all round, with an open gate on side `gate` at the square nearest `at`.

const ZONES := {
	# the quarryman's cart, loaded with cut stone, stopped on the road below the rockslide
	"quarry": [{"p": "quarryCart-loaded", "x": 3672, "y": 2610}],
	# Wenna's farm: her house and wood shed west of the field, the field fenced all round, its gate toward the road
	"cinder": [
		{"p": "house-ash", "x": 760, "y": 1100},
		{"p": "woodShed-ash", "x": 772, "y": 1262},
		{"pen": [872, 992, 1256, 1328], "gate": "s", "at": 1060},
	],
	# the hamlet of Rimewater around its well
	"rime": [
		{"p": "house-snow", "x": 2230, "y": 470},
		{"p": "woodShed-snow", "x": 2378, "y": 494},
		{"p": "cottage-snow", "x": 1800, "y": 350},
		{"p": "cottage-snow", "x": 2200, "y": 730},
	],
}

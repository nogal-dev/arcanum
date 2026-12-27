class_name SettleData
## Where the settlements' pieces stand (v0.75, Cartographer v972): the farms, hamlets and carts that give each
## trouble its reason (a field beside the house that works it, a well in the middle of its hamlet, a loaded cart that
## can't leave the road). Each piece is {p, x, y}: p a piece of assets/settle/settle.json, (x, y) its centre in the
## zone. Houses face south (their doors and long shadows are drawn that way). Fences: a "pen" [x0, y0, x1, y1] in
## whole squares is fenced all round, with an open gate on side `gate` at the square nearest `at`.

## A house may be somebody's "home" (a villager's id): afraid of you, they run in and lock the door, and "hide" is their
## way in from the door, in squares from the house's corner (v0.76.1).

const CLOSE := "Press {key} to close"
const LOCKED := "Locked from inside"

const ZONES := {
	# the quarryman's cart, loaded with cut stone, stopped on the road below the rockslide
	"quarry": [{"p": "quarryCart-loaded", "x": 4819, "y": 6403}],
	# Wenna's farm: her house west of the field, the wood shed across the yard (her door and the way to it clear), the field fenced all round, its gate toward the road
	"cinder": [
		{"p": "house-ash", "x": 1296, "y": 2256, "home": "wenna", "hide": [[1.5, .6], [.6, .55]]},
		{"p": "woodShed-ash", "x": 1088, "y": 2346},
		{"pen": [1408, 2148, 1792, 2484], "gate": "s", "at": 1596},
	],
	# the hamlet of Rimewater around its well
	"rime": [
		{"p": "house-snow", "x": 4368, "y": 2410},
		{"p": "cottage-snow", "x": 4829, "y": 2429},
		{"p": "house-snow", "x": 5136, "y": 2141},
		{"p": "cottage-snow", "x": 5731, "y": 2448},
		{"p": "house-snow", "x": 4387, "y": 2976},
		{"p": "cottage-snow", "x": 4800, "y": 3043},
		{"p": "house-snow", "x": 5760, "y": 3139},
		{"p": "woodShed-snow", "x": 4608, "y": 2390},
		{"p": "woodShed-snow", "x": 5021, "y": 3014},
		{"p": "woodShed-snow", "x": 5952, "y": 2419},
	],
}

class_name FogData
extends RefCounted
## Odo's caravan lost in the fog, as the Cartographer draws it (v0.207; world/fog_scene.gd, ending_scene.gd). The pictures are assets/fog, by tools/carto/fog.cjs. Places
## are squares from the middle of the road; moments, seconds of each ending.

const PX := 84.0
const SCENE := {
	"folder": "fog", "px": PX, "size": Vector2(14.6, 11.8), "mid": Vector2(7.0, 3.6), "layers": {"ground": 1, "over": 7}, "film": 1, "top": 7,
	"clear": {"steel": "acero", "earth": "tierra", "plant": "planta", "wind": "viento", "fire": "fuego", "lightning": "rayo", "water": "arena-agua"}, "clear_out": {"steam": "absorber"},
	"worse": {"frost": "hielo", "water": "agua", "steam": "vapor", "sand": "arena", "earth": "grietas", "steel": "cuchillas"}, "worse_out": {},
	"plain": {}, "mild": {},
	# (the caravan doesn't set off until it is clear: they all stop before that)
	"waits": {"acero": [.7, 1.2, 1.8], "tierra": [.7, 1.2, 1.8], "planta": [.9, 1.4, 1.9], "viento": [.7, 1.1, 1.6], "fuego": [.7, 1.2, 1.8], "rayo": [.6, 1.0, 1.5],
		"absorber": [1.0, 1.7, 2.4]},
	"sinks": {"hielo": [.9, 2.4], "agua": [.9, 3.0], "vapor": [.9, 2.8], "arena": [.9, 2.6], "grietas": [.6, 2.4], "cuchillas": [.9, 2.4]},
	"begun": {"fire": 1.85},      # (the flames are lit, and the fog half eaten)
	"levels": 1, "turn": [4.0, 3.0], "fade": .5, "stir": 9.0, "live": 14.0,
}
const FOUND := .62                         # how thick it is as you find it, and how much more at its worst
const MORE := .75
const DARK := Color("#9eacb6")
const PALE := Color("#f7fafc")
## What each ending does to its colour and to the way it moves: {dark, pale, from, to (the seconds it takes), smooth, dust, roll, pull, see (how much of the caravan is seen through it)}.
const TINT := {
	"hielo": {"dark": Color("#a8c0d0"), "pale": Color("#f4fcff"), "over": [.5, 2.6], "see": .24},
	"agua": {"dark": Color("#92a0aa"), "pale": Color("#f7fafc"), "over": [1.5, 3.2], "see": .12},
	"vapor": {"dark": Color("#c4babc"), "pale": Color("#fffbf9"), "over": [.4, 2.2], "smooth": .6, "roll": .8, "see": .1},
	"arena": {"dark": Color("#ac8450"), "pale": Color("#e8ce9c"), "over": [.15, 1.9], "smooth": 1.0, "dust": 1.0, "see": .13},
	"arena-agua": {"dark": Color("#ac8450"), "pale": Color("#e8ce9c"), "over": [-1.0, -.5], "smooth": 1.0, "dust": 1.0, "see": .13},      # (what is left of it is still dust)
	"rayo": {"dark": Color("#9eacb6"), "pale": Color("#fff9de"), "over": [.3, 1.2]},
	"absorber": {"dark": Color("#9eacb6"), "pale": Color("#f7fafc"), "over": [.1, 1.2], "pull": 1.0},
}
const SEE := .22
const LIFTS := 40.0                        # what is left of it once they are out goes by itself, in these seconds
## Drawn out, it runs to your hands: when each place begins to clear, by how far from you it is (the furthest first).
const DRAWN := {"first": .35, "near": .235, "far": 9.9, "takes": 1.0, "until": 2.7}

## The caravan: where the shafts turn, seen from the middle of the cart; what stops your feet.
const HINGE := 1.03
const CART := Vector2(2.2, 1.35)
const MULE := Vector2(1.3, .5)
## What guards the edge, which stops your feet too.
const GUARDS := ["acero", "tierra", "planta"]
const EDGE := [Vector2(-5.6, 6.72), Vector2(-4, 6.85), Vector2(-2.4, 6.92), Vector2(0, 6.63), Vector2(1.6, 6.42), Vector2(2.7, 6.33), Vector2(3.8, 6.5), Vector2(6.6, 7.0)]
## What goes on burning while it all lasts: the flames along the road, and the ball of light over it.
const FLAMES := [Vector2(-4.05, -1.38), Vector2(-2.88, -1.38), Vector2(-1.71, -1.38), Vector2(-.54, -1.38), Vector2(.63, -1.33), Vector2(1.8, -1.17), Vector2(2.97, -1.01),
	Vector2(4.14, -.84), Vector2(5.31, -.68), Vector2(-3.75, .8), Vector2(-2.58, .8), Vector2(-1.41, .8)]
const BALL := Vector2(1.5, -.95)

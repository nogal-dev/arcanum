class_name WellData
extends RefCounted
## The frozen well as the Cartographer draws it (v0.204; world/well_scene.gd, ending_scene.gd). The pictures are assets/well, by tools/carto/well.cjs. Places are
## squares from the middle of the well; moments, seconds of each ending.

const PX := 96.0
const RIM := 1.08                             # how far its rim reaches
const SCENE := {
	"folder": "well", "px": PX, "size": Vector2(7.2, 6.4), "mid": Vector2(3.6, 3.3), "layers": {"ground": 1, "winch": 5, "over": 5},
	"clear": {"steam": "vapor", "fire": "fuego", "steel": "acero", "earth": "tierra", "plant": "planta"}, "clear_out": {"frost": "absorber-hielo"},
	"worse": {"frost": "hielo", "water": "agua", "wind": "viento", "lightning": "rayo"}, "worse_out": {"water": "absorber-agua"},
	"plain": {"sand": "arena"}, "mild": {"rayo": "chamusco"},      # (the rim only bursts once it is lost)
	"waits": {"vapor": [.9, 1.4, 1.9], "fuego": [.7, 1.2, 1.8], "acero": [1.0, 1.3, 1.6], "tierra": [.5, 1.5], "planta": [.6, 1.0, 1.42], "absorber-hielo": [.7, 1.2, 1.7], "arena": [.6, 1.2, 1.8]},
	"sinks": {"hielo": [1.0, 2.2], "agua": [1.3, 3.3], "viento": [.9, 2.4], "chamusco": [3.0, 3.0], "absorber-agua": [.9, 1.9]},
	"begun": {"steel": 1.9},
	"levels": 9, "turn": [4.0, 6.0], "fade": .5, "stir": 9.0, "live": 12.0,
}
## What runs to your hands when you draw it out: until when, from where, and its colours (edge, body, light).
const DRAWN := {
	"absorber-hielo": {"until": 1.9, "holes": [Vector2.ZERO, Vector2(.9, -.9), Vector2(-1.1, .6), Vector2(1.1, .7), Vector2(-.8, -1.0)], "wide": .6, "cols": [Color("#3a6f92"), Color("#c9e6f5"), Color.WHITE]},
	"absorber-agua": {"until": 1.9, "holes": [Vector2(-.28, .34), Vector2(.34, .3), Vector2(-.38, -.26)], "wide": .1, "cols": [Color("#173a66"), Color("#4fa3f0"), Color("#eaf8ff")]},
}
const FLAME := Vector2(-.25, .24)             # where the ember floats

class_name FieldData
extends RefCounted
## Wenna's dry field as the Cartographer draws it (v0.205; world/field_scene.gd, ending_scene.gd). The pictures are assets/field, by tools/carto/field.cjs. Places are
## squares from the middle of the field; moments, seconds of each ending. What a spell does here is not always what the book does: wind, frost and steel thrown at a
## field ruin it, and made with care they water it.

const PX := 96.0
const SCENE := {
	"folder": "field", "px": PX, "size": Vector2(10.4, 7.0), "mid": Vector2(5.6, 3.3), "layers": {"ground": 1, "plants": 1, "over": 1}, "film": 1,
	"clear": {"water": "agua", "steel": "acero", "wind": "viento", "steam": "vapor", "frost": "hielo", "plant": "planta", "earth": "tierra", "lightning": "rayo", "fire": "deshielo"},
	"worse": {"fire": "fuego", "sand": "arena", "frost": "helado", "wind": "barrido", "steel": "segado"}, "worse_out": {"plant": "absorber"},
	"plain": {}, "mild": {},
	"waits": {"agua": [1.4, 2.1, 2.8], "acero": [1.3, 2.9, 3.7], "viento": [1.3, 2.1, 2.9], "vapor": [1.5, 2.3, 3.0], "hielo": [1.2, 2.3, 3.1], "planta": [1.2, 1.9, 2.6],
		"tierra": [.9, 1.5, 2.1], "rayo": [1.3, 2.0, 2.7], "deshielo": [1.0, 1.7, 2.4]},
	"sinks": {"fuego": [.9, 2.4], "arena": [.9, 2.4], "helado": [1.0, 2.2], "barrido": [1.0, 2.6], "segado": [.6, 2.0], "absorber": [1.0, 2.4]},
	"levels": 9, "turn": [4.0, 3.0], "fade": .5, "stir": 9.0, "live": 12.0,
}
## The life of the plants, which runs to your hands.
const DRAWN := {"until": 2.9, "rows": [-1.72, -1.03, -.34, .35, 1.04, 1.73], "half": 2.5, "wide": .15, "cols": [Color("#2c5a2a"), Color("#9fdc5e"), Color("#f0ffd0")]}
const PUMP := Vector2(-3.53, 0)               # the pump's foot, which stops yours
const PUMP_R := .3

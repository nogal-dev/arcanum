class_name LandData
extends RefCounted
## Where what you make with the book arrives at a trouble (v0.206.2, the owner's rule: what comes of it grows from where the magic falls). In squares from the
## trouble's middle, as the map lies. Several places, several threads. None: nothing is thrown, it comes by itself (lightning, from the sky).
## A trouble that is not here takes it in its middle.

const AT := {
	"dryfield": {
		"water": [Vector2(-3, 0)],
		"steel": [Vector2(-3.5, 0)],
		"wind": [Vector2(-4.2, 0.9)],
		"steam": [Vector2(-1.5, 1.5)],
		"earth": [Vector2(-2.9, 1.5)],
		"plant": [Vector2(-2.2, 2)],
		"fire": [Vector2(-2.6, 1.95)],
		"sand": [Vector2(-3.2, 2.3)],
		"frost": [Vector2(0, 0)],
		"lightning": [],
	},
	"cartmud": {
		"earth": [Vector2(-1.63, 0.22)],
		"steel": [Vector2(-1.47, -2.23), Vector2(-2.59, -0.17)],
		"plant": [Vector2(-1.83, -2.8), Vector2(-3.09, -0.21), Vector2(3.96, 1.12), Vector2(3.03, 2.77)],
		"frost": [Vector2(-0.65, 1.13)],
		"sand": [Vector2(-0.51, 0.98)],
		"fire": [Vector2(-0.81, 0.8)],
		"wind": [Vector2(-3.9, -0.8)],
		"water": [Vector2(-1.8, -0.69)],
		"steam": [Vector2(-0.9, 0.75)],
		"lightning": [],
	},
	"frozenwell": {
		"steam": [Vector2(0, 0.1)],
		"fire": [Vector2(-0.3, 0.3)],
		"earth": [Vector2(-1.8, 0.3)],
		"steel": [Vector2(-0.27, 0.32)],
		"plant": [Vector2(-1.97, -0.8), Vector2(1.6, -1.07), Vector2(1.94, 0.4), Vector2(-0.17, -2), Vector2(0.79, 1.57), Vector2(-1.97, 0.4)],
		"frost": [Vector2(0, 0.2)],
		"sand": [Vector2(0, 0.3)],
		"water": [Vector2(0, 0.2)],
		"wind": [Vector2(-3.2, 0.6)],
		"lightning": [],
	},
	"fogroad": {
		"steel": [Vector2(-5.3, 6.7)],
		"earth": [Vector2(-5.3, 6.7)],
		"plant": [Vector2(-5.3, 6.7)],
		"wind": [Vector2(-5.5, 1.5)],
		"fire": [Vector2(-4.05, -1.38), Vector2(-3.75, .8)],
		"lightning": [Vector2(1.5, -.95)],
		"frost": [Vector2(-3.6, 1.6)],
		"water": [Vector2(-3.1, 1.6)],
		"steam": [Vector2(-2.5, 1.1)],
		"sand": [Vector2(.6, .9)],
	},
	"farmfire": {
		"sand": [Vector2(-2.3, 0), Vector2(0, 0), Vector2(2.3, 0)],
		"water": [Vector2(-4, 0), Vector2(0, -3.5), Vector2(4, 0), Vector2(0, 3.5)],
		"earth": [Vector2(4.35, .05), Vector2(4.35, -1.05)],
		"frost": [Vector2(-3.7, 0), Vector2(0, -3.2), Vector2(3.7, 0), Vector2(0, 3.2)],
		"steel": [Vector2(-.05, 1.4), Vector2(2.3, -.5), Vector2(-2.68, .55), Vector2(-2, -1.9)],
		"steam": [Vector2(-4, 0), Vector2(0, -3.5), Vector2(4, 0), Vector2(0, 3.5)],
		"wind": [Vector2(4.65, -.45)],
		"fire": [Vector2(1.1, -.9)],
		"plant": [Vector2(.9, 2.45)],
		"lightning": [],
	},
	"rockslide": {
		"earth": [Vector2(0.18, 1.39)],
		"frost": [Vector2(0.22, 1.69)],
		"plant": [Vector2(0.26, 1.64)],
		"steel": [Vector2(-2.5, -2.28), Vector2(1.54, -2.58), Vector2(-1.96, 2.23), Vector2(2.3, 1.62)],
		"sand": [Vector2(0.21, 1.59)],
		"fire": [Vector2(0.71, 0.81)],
		"wind": [Vector2(3.07, -0.6)],
		"water": [Vector2(-4, 0.4)],
		"steam": [Vector2(-2.59, 0.24)],
		"lightning": [],
	},
}
## And where it goes when the element has something else to do there: put right what was frosted, by the state it is in.
const THEN := {"dryfield": {"frosted": {"fire": [Vector2(-3.1, .9)]}}}


## And where the second of two that go together falls (PairData), by the ending they have.
const PAIRS := {
	"hielo-vapor": [Vector2(-2.6, 1.7)],
	"tierra-planta": [Vector2(-2.75, 2.1)],
	"agua-hielo": [Vector2(-.73, 1.06)],
	"hielo-planta": [Vector2(4.16, 1.19), Vector2(3.12, 2.9)],
	"rayo-planta": [Vector2(-1.9, -.85), Vector2(-.1, -1.78), Vector2(1.75, -1), Vector2(1, 1.75), Vector2(-1.95, .75)],
	"acero-vapor": [Vector2(-.27, .32)],
	"agua-planta": [Vector2(-2.62, .44), Vector2(.27, 1.64)],
	"hielo-fuego": [Vector2(.71, 1.17)],
	"fuego-hielo": [Vector2(.46, .24)],
	"arena-agua": [Vector2(-.9, .95)],
	"fuego-viento": [Vector2(-5.5, 1.5)],
	"vapor-hielo": [Vector2(1.35, -.45)],
}


## The places for an element at this trouble, in the world.
static func of(t: Dictionary, el: String) -> Array[Vector2]:
	var d: Dictionary = t.def
	var mid := Vector2(d.x, d.y)
	var at: Dictionary = AT.get(d.id, {})
	var out: Array[Vector2] = []
	var two: String = PairData.of(d.kind, t.first, el).get("look", "")
	if two != "":
		for p: Vector2 in PAIRS[two]: out.append(mid + p * TroubleArt.TILE)
		return out
	if not at.has(el): return [mid] as Array[Vector2]
	for p: Vector2 in THEN.get(d.id, {}).get(t.state, {}).get(el, at[el]): out.append(mid + p * TroubleArt.TILE)
	return out

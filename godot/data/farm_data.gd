class_name FarmData
extends RefCounted
## Pell's farmhouse on fire, as the Cartographer draws it (v0.208; world/farm_scene.gd, ending_scene.gd). The pictures are assets/farm, by tools/carto/farm.cjs. Places are
## squares from the middle of the house; moments, seconds of each ending.

const PX := 70.0
const SCENE := {
	"folder": "farm", "px": PX, "size": Vector2(13.9, 12.55), "mid": Vector2(6.1, 5.45), "layers": {"ground": 1, "roof": 1, "over": 3}, "film": 1, "top": 3,
	"clear": {"sand": "arena", "water": "agua", "earth": "tierra", "frost": "hielo", "steel": "acero", "steam": "vapor"}, "clear_out": {"fire": "absorber"},
	"worse": {"wind": "viento", "fire": "fuego", "lightning": "rayo", "plant": "planta"}, "worse_out": {},
	"plain": {}, "mild": {},
	"waits": {"arena": [.9, 1.3, 1.8], "agua": [.8, 1.1, 1.4], "tierra": [1.4, 1.9, 2.4], "hielo": [1.2, 1.9, 2.6], "acero": [.73, 1.18, 1.63], "vapor": [1.6, 2.4, 3.1], "absorber": [1.4, 2.0, 2.6]},
	"sinks": {"viento": [1.0, 5.3], "fuego": [.9, 5.1], "rayo": [.5, 4.9], "planta": [1.3, 5.9]},
	"strikes": {"rayo": [[0.0, .74], [.87, 1.57], [1.73, 2.43]]},
	"begun": {"steam": 2.7},      # (the cloud over the roof, and the fires half alive)
	"levels": 1, "turn": [4.0, 3.0], "fade": .6, "stir": 9.0, "live": 12.0,
}
const HALF := Vector2(3.46, 2.96)          # the roof
const WALL := Vector2(3.63, 3.13)
## The four fires it is found with: where, and how far each has burnt.
const FIRES := [Vector3(-2, -2, .95), Vector3(2.62, -.5, .95), Vector3(-2.75, .55, .72), Vector3(-.05, 1.4, 1.2)]
const GROWS := [.66, 1.0, 1.12]            # how big they are as it begins, at what the bar says when you find it, and at its worst
const FOUND := 70.0
const MOST := 12                           # fires at once, at the most

## The fire drawn out runs to your hands, one fire after another: when each begins, and how long it lasts.
const DRAWN := {"from": [.51, 1.03, .77, .25], "takes": 2.75}
const TUFT := [[Color("#7d1f10"), 1.25], [Color("#c93a17"), 1.1], [Color("#f0662a"), .9], [Color("#ff9a2e"), .68], [Color("#ffc95c"), .46], [Color("#fff0b0"), .26]]

const LIGHT := [300.0, 1.0, Color("#ff9a4a")]      # at night: how far, how strong
const RUIN := [Vector3(-1.2, -.6, .8), Vector3(1.6, 1.1, .7)]      # where the ruins go on smoking
## What the fire threw out round the ruins: [kind, which, where, turned].
const THROWN := [["ashPile", 0, Vector2(-4.2, 1.3), 0.0], ["ashPile", 1, Vector2(1.5, 3.75), 0.0], ["charredBeam", 0, Vector2(4.5, -1.7), .5], ["charredBeam", 1, Vector2(-1.5, 3.95), 1.9], ["charredBeam", 2, Vector2(-4.5, -1.6), 2.7],
	["brokenPlanks", 0, Vector2(3, 3.9), .8], ["brokenPlanks", 1, Vector2(-2.6, -3.85), -.5], ["roofBits", 0, Vector2(.9, -3.95), .4], ["roofBits", 1, Vector2(4.5, 1.9), 2.1], ["bucketTipped", 0, Vector2(4.9, .7), 2.2]]

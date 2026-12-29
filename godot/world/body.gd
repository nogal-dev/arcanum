class_name Body
extends CharacterBody2D
## Anything that takes hits and carries statuses: you and the creatures (Ent in the browser's types.ts).
## Field names follow the browser's, in snake_case, so combat code compares line by line. x and y are the position.

var team := "enemy"
var r := 12.0
var hp := 100.0
var max := 100.0
var sp := 0.0
## Seconds left on each element's status, and the strength it was applied with (1 = normal).
var st := {}
var mag := {}
var burn_dps := 0.0
var burn_stacks := 0
var root_dps := 0.0
var steam_dps := 0.0
var sand_dps := 0.0
var bleed_dps := 0.0
## Extra damage taken from Erosion, 0 to 0.3.
var erode := 0.0
## Eroded (wind's status): flat damage added to every hit, and when a held form last added it.
var wind_dmg := 0.0
var wind_t := -9.0
var stun := 0.0
## Knockback (and dash) velocity, which fades.
var kx := 0.0
var ky := 0.0
## Held in a sand cloud (seconds); time spent on ice, toward freezing.
var held := 0.0
var ice_t := 0.0
## Times of recent staggers, for Petrify.
var stag_hits: Array = []
var chill_n := 0
## Layers of soak (water), 0 to 3.
var soak := 0
var lava_t := 0.0
## Seconds until earth can stun this target again.
var stun_cd := 0.0
var frozen := 0.0
var web := 0.0
## The side it last went round something by (Creatures.steer).
var steer := 0
var web_id := 0
## Which floor of a house you are on (0: the ground and the street), and the stair you are climbing (world/storeys.gd).
var storey := 0
var stair := {}
## On the doorstep of a door upstairs that gives onto the street.
var sill := false

var x: float:
	get: return position.x
	set(v): position.x = v
var y: float:
	get: return position.y
	set(v): position.y = v


func _init() -> void:
	blank()


## Every status and effect cleared (blankEnt in the browser).
func blank() -> void:
	for e in MagicData.ELS + MagicData.LATE:
		st[e] = 0.0
		mag[e] = 1.0
	held = 0; ice_t = 0; burn_dps = 0; burn_stacks = 0; root_dps = 0; steam_dps = 0; sand_dps = 0; bleed_dps = 0; erode = 0; wind_dmg = 0; wind_t = -9
	stun = 0; kx = 0; ky = 0; stag_hits = []; chill_n = 0; soak = 0; lava_t = 0; stun_cd = 0; frozen = 0; web = 0; web_id = 0

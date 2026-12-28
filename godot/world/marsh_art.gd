class_name MarshArt
## The marsh's three common creatures, in the Cartographer's art (v0.161, docs/criaturas-nuevas.md): the mist wisp, a hand of mist that swings
## a lantern and throws you the light in it; the lurker, a plant whose mouth opens as another opens in the ground under you; and the frost
## archer. Pictures in assets/foes (tools/carto/pieces.cjs), as those of stone (StoneArt), which draws what is the same for all.

const T := 48.0
const PX := 128.0
const WALK := ["move1", "idle", "move2", "idle"]
const SWING := .2                 # seconds each of the lantern's eight pictures lasts
const LIGHT_FROM := Vector2(0, -.5) * T
## The light inside, from the ring it hangs by, in units, facing north: the lantern's rays come out of it.
const LIGHT := {"s0": Vector2(0, 0), "s1": Vector2(-.9, 9.5), "s2": Vector2(0, 13.1), "s3": Vector2(.9, 9.5), "s4": Vector2(0, 0), "s5": Vector2(-.9, -9.5),
	"s6": Vector2(0, -13.1), "s7": Vector2(.9, -9.5), "pull": Vector2(0, 11.9), "wind": Vector2(0, 20.5), "fling": Vector2(0, -2.7), "fill": Vector2(0, -9.4)}
const GLOW := Color("#bff4ff")

## The mouth in the ground (seconds): all of it is only seen but the bite, which is the trap itself.
const BITE := 1.1
const MAW_LIFE := 4.3
const MAW_R := 62.0
const CELL := 308.0


static func is_it(e: Enemy) -> bool: return e.def.id in ["wisp", "lurker", "archer"]


static func pose(e: Enemy) -> String:
	var ago := Run.time - e.cast_at
	match e.def.id:
		"wisp":
			if not StoneArt.dazed(e):
				if ago < .24: return "loose"
				if ago < .7: return "fill"
				if StoneArt.winding(e): return "pull" if e.cd > .32 else ("wind" if e.cd > .09 else "fling")
			return "s%d" % (int(Run.time / SWING + e.hx) % 8)
		"lurker":
			if ago < .06: return "crack"
			if ago < .13: return "half"
			if ago < .55: return "attack"
			if ago < .65: return "half"
			if ago < .75: return "crack"
		"archer":
			if ago < .14: return "reach"
			if ago < .32: return "draw"
			if ago < e.cast_len: return "attack"
			if ago < e.cast_len + .22 and e.cast_len > 0: return "loose"
	if StoneArt.dazed(e): return "idle"
	var v := e.velocity.length()
	if v < 10: return "breath" if e.def.id == "lurker" and sin(Run.time * 2.1 + e.hx) > .1 else "idle"
	return WALK[int(Run.time * clampf(v / (e.r * 1.1), 2.0, 8.0) + e.hx) % 4]


## It doesn't take a step while its mouths are open (owner).
static func still(e: Enemy) -> bool: return e.def.id == "lurker" and Run.time - e.cast_at < BITE


static func light_from(e: Enemy, ang: float) -> Vector2: return e.position + LIGHT_FROM.rotated(ang + PI / 2) * StoneArt.big(e)


## Under the lantern: what it lights, turning with its swing.
static func rays(e: Enemy, name: String, up: Vector2, turn: float, k: float) -> void:
	if not LIGHT.has(name): return
	var at: Vector2 = up + LIGHT[name].rotated(turn) * k
	var full := .6 if name == "fill" else (1.25 if name == "wind" else 1.0)
	e.draw_circle(at, 25 * k * full, Color(GLOW, .10), true, -1, true)
	e.draw_circle(at, 17 * k * full, Color(GLOW, .13), true, -1, true)
	for i in 4:
		var d := Vector2.from_angle(turn + PI / 4 + i * PI / 2 + PI / 4)
		var n := d.orthogonal()
		var far := 33 * k * full
		e.draw_colored_polygon(PackedVector2Array([at + d * 6 * k - n * 6 * k, at + d * 6 * k + n * 6 * k, at + d * far + n * 12 * k, at + d * far - n * 12 * k]), Color(GLOW, .14))


## The light in the air.
static func light(ci: CanvasItem, at: Vector2, r: float, v: Vector2) -> void:
	var d := v.normalized()
	for i in 4: ci.draw_circle(at - d * (6 + i * 6), r * (.8 - i * .18), Color(GLOW, .34 - i * .07), true, -1, true)
	ci.draw_circle(at, r + 7, Color(GLOW, .22), true, -1, true)
	ci.draw_circle(at, r + 1.2, Color("#2a5a70"), true, -1, true)
	ci.draw_circle(at, r, Color("#c9f3fb"), true, -1, true)
	ci.draw_circle(at - Vector2(1.4, 1.8), r * .6, Color.WHITE, true, -1, true)


# ---------------------------------------------------------------- the mouth in the ground

## It opens under whoever the lurker goes for; `trap`: the one in Run.TR that bites.
static func open(trap: Dictionary) -> void:
	trap.look = "maw"
	var turn := Run.rand() * .7 - .35
	Run.FX.append({"type": "maw", "x": trap.x, "y": trap.y, "t": MAW_LIFE, "life": MAW_LIFE, "c": Color.WHITE, "el": "plant", "tr": trap, "turn": turn, "flip": Run.rand() < .5,
		"wet": Tide.wades(Run.zone, Vector2(trap.x, trap.y))})


static func _cell(age: float) -> int: return clampi(int(age / .05), 0, 30) if age < 1.5 else clampi(30 + int((age - 1.5) / .1), 30, 58)


## Its teeth and lips go over you as they come out, and while it has hold of you; the rest of the time you are on top of it.
static func maw(ci: CanvasItem, f: Dictionary, over: bool) -> void:
	var age: float = f.life - f.t
	var bitten := age >= BITE - .02 and age < 1.5
	var on_top: bool = age < .42 or (bitten and f.tr.get("got", false))
	var k: float = f.tr.r / MAW_R * T / 96.0
	# in water the earth doesn't close over it: it goes under
	var a := 1.0
	if f.wet: a = 1 - smoothstep(1.7, 2.2, age)
	if a <= 0: return
	ci.draw_set_transform(Vector2(f.x, f.y), f.turn, Vector2(k, -k if f.flip else k))
	var n := _cell(age)
	var from := Rect2(n % 10 * CELL, n / 10 * CELL, CELL, CELL)
	var box := Rect2(-CELL / 2, -CELL / 2, CELL, CELL)
	if not over and not f.wet: ci.draw_texture_rect_region(StoneArt.pic("maw-under"), box, from)
	if over == on_top: ci.draw_texture_rect_region(StoneArt.pic("maw-over"), box, from, Color(1, 1, 1, a))
	ci.draw_set_transform(Vector2.ZERO)

class_name SipArt
extends Node2D
## A sip, or the Great Gulp, in the Cartographer's art (v0.116): a puddle of dark water that has stood up, all mouth, with
## what it drank seen through it. Its layers share one frame, so a shader lays them one on the other, tints what it drank and
## keeps it inside the body, and moves the whole as water would: its rim swells, its fingers sway, the light turns inside.
## The mouths and the tongue go apart. It is a child of its Enemy, drawn under its bars.

const PX := 160.0
const OVER := 1.3             # room round the frame for what swells out of it
const SHADER := "shader_type canvas_item;
uniform sampler2D inner1; uniform sampler2D inner2; uniform sampler2D rim;
uniform vec4 drank; uniform float t; uniform float sway; uniform float seen; uniform vec4 cold;
vec2 spin(vec2 p, float a) { return vec2(p.x * cos(a) - p.y * sin(a), p.x * sin(a) + p.y * cos(a)); }
void fragment() {
	vec2 p = (UV - .5) * 1.3;
	float r = length(p), a = atan(p.y, p.x);
	a += sway * .5 * sin(t * .9 + r * 9.) * smoothstep(.12, .5, r);
	r *= 1. + sway * (.6 * sin(a * 3. + t) + .4 * sin(a * 5. - t * 1.3));
	vec2 q = r * vec2(cos(a), sin(a)), uv = q + .5;
	if (max(abs(q.x), abs(q.y)) > .499) discard;
	vec4 b = texture(TEXTURE, uv), o = texture(rim, uv);
	vec4 i1 = texture(inner1, clamp(spin(q, t * .11) + .5, 0., 1.)), i2 = texture(inner2, clamp(spin(q, -t * .07) + .5, 0., 1.));
	float k = clamp(i1.a * i1.r * 1.25 + i2.a * i2.r * 1.05, 0., 1.) * drank.a * (.86 + .14 * sin(t * .8 + r * 14.));
	vec3 c = mix(b.rgb, drank.rgb, k);
	c = mix(c, mix(o.rgb, drank.rgb * 1.1, clamp(dot(o.rgb, vec3(.4, .5, .2)) * .75, 0., .45) * drank.a), o.a);        // (its light edge, not its ink)
	COLOR = vec4(mix(c, c * cold.rgb, cold.a), max(b.a, o.a) * seen);
}"

static var _texs := {}
static var _shader: Shader

var e: Enemy
var body := 1                 # which of the three it is
var turn := 0.0
var seed_ := 0.0
var gulp := false
var _skin: Node2D
var _top: Node2D
var _mat: ShaderMaterial
var _look := ""


static func tex(file: String) -> Texture2D:
	if not _texs.has(file): _texs[file] = load("res://assets/quests/" + file + ".webp")
	return _texs[file]


static func of(who: Enemy) -> SipArt:
	var s := SipArt.new()
	s.e = who
	s.gulp = who.def.id == "gulp"
	return s


func _ready() -> void:
	seed_ = randf() * 50
	body = 1 + randi() % 3
	turn = randf() * TAU
	show_behind_parent = true
	texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED     # (the tongue)
	if _shader == null:
		_shader = Shader.new()
		_shader.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = _shader
	_skin = Node2D.new()
	_skin.material = _mat
	_skin.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	_skin.draw.connect(_draw_skin)
	add_child(_skin)
	_top = Node2D.new()
	_top.texture_repeat = CanvasItem.TEXTURE_REPEAT_DISABLED
	_top.draw.connect(_draw_top)
	add_child(_top)


## How big its frame is, in units: a square for a sip, two for the Gulp, and more or less as the creature is.
func side() -> float: return (96.0 * e.r / 34.0 if gulp else 48.0 * e.r / 14.0) * (.3 + .7 * smoothstep(0, 1, e.fade))
func rising() -> bool: return gulp and e.fade < 1
func now_() -> float: return Run.time * (2.6 if e.drinking >= 0 else 1.5) + seed_


func _process(dt: float) -> void:
	if e == null: return
	# it leans the way it goes, and turns slowly on itself
	turn += dt * (.9 if e.drinking >= 0 else .16) * (1 if body != 2 else -1) * (0.0 if e.frozen > 0 or rising() else 1.0)
	var v := e.velocity.limit_length(140) / 140.0 if e.frozen <= 0 else Vector2.ZERO
	var a := v.angle()
	var long := .16 * v.length()
	_skin.transform = Transform2D(a, Vector2.ZERO) * Transform2D(0, Vector2(1 + long, 1 - long * .7), 0, Vector2.ZERO) * Transform2D(turn - a, Vector2.ZERO)
	var file := "gulp-grate" if rising() else "gulp-body" if gulp else "sip%d-%s" % [body, "frozen" if e.frozen > 0 else "body"]
	if file != _look:
		_look = file
		var own := "gulp" if gulp else "sip%d" % body
		_mat.set_shader_parameter("inner1", tex(own + "-inner1"))
		_mat.set_shader_parameter("inner2", tex(own + "-inner2"))
		_mat.set_shader_parameter("rim", tex("gulp-grateRim" if rising() else own + "-rim") if e.frozen <= 0 or gulp else tex(file))
	var c := Lamps.tint(e.drank)
	_mat.set_shader_parameter("drank", Color(c.lightened(.08), 0.0 if e.frozen > 0 and not gulp else 1.0))
	_mat.set_shader_parameter("t", now_() if e.frozen <= 0 else seed_)
	_mat.set_shader_parameter("sway", 0.0 if e.frozen > 0 else .1 if e.drinking >= 0 else .065)
	_mat.set_shader_parameter("seen", smoothstep(0, .35, e.fade))
	_mat.set_shader_parameter("cold", Color(1.5, 1.75, 1.9, (.75 if gulp else .5) if e.frozen > 0 else 0.0))
	for n in [self, _skin, _top]: n.queue_redraw()


func _draw_skin() -> void:
	var s := side() * OVER
	var t := tex(_look if _look != "" else "sip1-body")
	_skin.draw_texture_rect(t, Rect2(-s / 2, -s / 2, s, s), false)
	Hits.begin(e)
	Hits.lay(t, Vector2.ZERO, _skin.transform.get_rotation(), Vector2.ONE * side() / t.get_width())
	Hits.end()


## Its soft shadow on the ground, and while it drinks its tongue on the light.
func _draw() -> void:
	if e == null: return
	Lamps.Glow.halo(self, Vector2(3, 5), side() * .52, Color(0, 0, 0, .5 * e.fade))
	Lamps.Glow.halo(self, Vector2.ZERO, side() * .75, Color(Lamps.tint(e.drank), .2 * e.fade))
	if e.drinking < 0 or not (Cellar.on(Run.zone) or Lamps.w.lit.has(e.drinking)): return
	var to: Vector2 = (Cellar.mouth(e.drinking, e) if Cellar.on(Run.zone) else Lamps.w.at[e.drinking] + Vector2(0, 5)) - e.position
	tongue(self, to, 6.0 if not gulp else 9.5, Lamps.tint(e.drank), Run.time)


## A tongue from here to there, wavy, with a gulp now and then that comes back along it.
static func tongue(ci: CanvasItem, to: Vector2, w: float, c: Color, t: float) -> void:
	var L := to.length()
	if L < 6: return
	var n := maxi(4, int(L / 9))
	var side := to.orthogonal().normalized()
	var pts: Array[Vector2] = []
	for i in n + 1:
		var u := float(i) / n
		pts.append(to * u + side * (3 + w * .35) * sin(u * 7 - t * 9) * sin(PI * u))
	var tx := QuestArt.tex("tongue")
	var per := w * 5                 # (the strip is five times as long as it is wide)
	var cols := PackedColorArray([c, c, c, c])
	var at := 0.0
	for i in n:
		var a := pts[i]
		var b := pts[i + 1]
		var na := (pts[mini(n, i + 1)] - pts[maxi(0, i - 1)]).orthogonal().normalized() * w / 2
		var nb := (pts[mini(n, i + 2)] - pts[i]).orthogonal().normalized() * w / 2
		var u0 := at / per + t * 1.6
		at += a.distance_to(b)
		var u1 := at / per + t * 1.6
		ci.draw_polygon(PackedVector2Array([a - na, b - nb, b + nb, a + na]), cols, PackedVector2Array([Vector2(u0, 0), Vector2(u1, 0), Vector2(u1, 1), Vector2(u0, 1)]), tx)
	var g := QuestArt.tex("tongue-gulp")
	for k in 2:
		var u := 1 - fposmod(t * .9 + k * .5, 1.0)
		var i := clampi(int(u * n), 0, n - 1)
		var gw := w * 1.55
		ci.draw_set_transform(pts[i].lerp(pts[i + 1], u * n - i), (pts[i + 1] - pts[i]).angle())
		ci.draw_texture_rect(g, Rect2(-gw * .67, -gw * .5, gw * 1.34, gw), false, c.lightened(.2))
	ci.draw_set_transform(Vector2.ZERO)


## Where the Gulp has its mouths: [x, y, size, state] in its frame, from its middle.
const MOUTHS := [[0.0, 0.0, 1.41, "open"], [-.5, .36, .76, "closed"], [.52, .36, .71, "half"], [-.4, -.5, .71, "closed"], [.46, -.46, .65, "half"], [.03, .63, .59, "closed"]]


## The mouths: shut while it goes about, opening as it is about to strike, sucking round when it drinks.
func _draw_top() -> void:
	if e == null: return
	var ready := clampf(1 - e.cd, 0, 1)
	var state := "drink" if e.drinking >= 0 else "open" if ready > .55 else "half" if ready > .1 or e.fade < 1 else "closed"
	var s := side()
	var col := Color(.72, .9, 1, smoothstep(.3, .8, e.fade)) if e.frozen > 0 else Color(1, 1, 1, smoothstep(.3, .8, e.fade))
	if not gulp:
		_mouth(state, Vector2.ZERO, s * (1.0 + .07 * sin(now_() * 3)) * (1.12 if state == "open" else 1.0), turn * (3.0 if state == "drink" else 1.0), col)
		return
	var f := s / 2
	for i in 1 if rising() else MOUTHS.size():
		var m: Array = MOUTHS[i]
		# (the small ones open and close by themselves, each at its own time)
		var own := sin(Run.time * .9 + i * 2.1 + seed_)
		var st: String = ("open" if state != "drink" else "drink") if i == 0 else "drink" if state == "drink" and i % 2 else "open" if own > .75 else "half" if own > 0 else "closed"
		var at := (_skin.transform * Vector2(m[0], m[1])) * f
		_mouth(st, at, f * float(m[2]) * (1 + .06 * sin(now_() * 2 + i)) * (.6 + .4 * ready if i == 0 and state != "drink" else 1.0), turn * (3.0 if st == "drink" else 1.0) + i, col)
	if rising(): _bars(s)


func _mouth(state: String, at: Vector2, s: float, a: float, col: Color) -> void:
	_top.draw_set_transform(at, a)
	_top.draw_texture_rect(tex("mouth-" + state), Rect2(-s / 2, -s / 2, s, s), false, col)
	_top.draw_set_transform(Vector2.ZERO)


## The grate's bars across it while it squeezes through, bending as it comes (the same as in the ground, there).
func _bars(s: float) -> void:
	var out := Lamps.grate() - e.position
	var R := 17.5 + (s * .3 - 17.5) * smoothstep(.3, 1, e.fade)
	var up := 1 - smoothstep(.8, 1, e.fade)
	var u := Vector2.from_angle(deg_to_rad(-71.0))
	var n := u.orthogonal()
	for i in 6:
		var x := (i - 2.5) / 3.0
		var h := sqrt(maxf(0, 1 - x * x * .92)) * R
		var pts := PackedVector2Array()
		for q in 9:
			var v := q / 4.0 - 1
			pts.append(out + n * x * R * (1 + .35 * (1 - v * v) * e.fade) + u * v * h)
		_top.draw_polyline(pts, Color(.05, .05, .08, up), 5.2, true)
		_top.draw_polyline(pts, Color(.62, .63, .68, up), 2.6, true)


## One that falls bursts into drops, which soak into the ground.
func _exit_tree() -> void:
	if e == null or e.hp > 0 or Run.zone == null or not is_instance_valid(Run.zone) or not Run.zone.is_inside_tree(): return
	var s := Splash.new()
	s.position = e.position
	s.size = e.r
	s.tint = Lamps.tint(e.drank)
	Run.zone.add_child.call_deferred(s)


class Splash extends Node2D:
	var t := 0.0
	var size := 14.0
	var tint := Color.WHITE
	var _bits := []

	func _ready() -> void:
		z_index = -1
		for i in 9 if size < 20 else 22: _bits.append([randf() * TAU, randf_range(.7, 2.4) * size, randi_range(1, 4), randf_range(.7, 1.5)])

	func _process(dt: float) -> void:
		t += dt
		if t > 2.4: queue_free()
		queue_redraw()

	func _draw() -> void:
		var out := 1 - pow(1 - clampf(t / .35, 0, 1), 3)
		var a := 1 - smoothstep(1.2, 2.4, t)
		Lamps.Glow.halo(self, Vector2.ZERO, size * 2.0, Color(0, 0, 0, .4 * a))
		if t < .6: Lamps.Glow.halo(self, Vector2.ZERO, size * (1.2 + 3 * t), Color(tint, .6 * (1 - t / .6)))
		for b in _bits:
			var tx := SipArt.tex("drop-%d" % b[2])
			var s: Vector2 = tx.get_size() / SipArt.PX * 48.0 * b[3] * (1.0 if size < 20 else 1.6)
			draw_set_transform(Vector2.from_angle(b[0]) * b[1] * out, b[0] + PI)
			draw_texture_rect(tx, Rect2(-s / 2, s), false, Color(1, 1, 1, a))
		draw_set_transform(Vector2.ZERO)

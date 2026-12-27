extends "res://ui/front_wall.gd"
## Opening the ice round whoever comes out first (v0.156, "The first one"). One rule: a way all round them, and the block is loose. With magic in
## your hand (steam, fire, steel, lightning, earth, water) or with the buckets from the well. What each beat does is freeze over the edges of
## what you had opened, and all that is wet; and if their face is out by then with the rest still held, they wake inside. A small light in their
## chest is all they have left: it goes down when you hurt them.

const CO := 120                      # the ice, one cell every 16 units
const AT := Vector2(672, 62)         # where they are, on the screen, and how big
const BIG := .9
const CHEST := Vector2(320, 500)

var tool := ""                       # "" the buckets
var full := 1.0                      # how near the next bucket is
var who := ""
var thick := 1.0                     # how much ice there is over them
var left := PackedFloat32Array()     # and what is left of it, cell by cell
var dries := PackedFloat32Array()    # when each will be dry
var far := PackedFloat32Array()      # how far each is from them, in units
var body := 0                        # how many cells they take up
var pours := []
var cracks := []
var done := ""                       # "" / "out" / "dead"
var _heat := 0.0
var _wait := 0.0
var _since := 0.0
var _ask := 0.0
var _hurt := 9.0
var _deep: ShaderMaterial
var _first := true
var _told := ""                       # what is on the strip, and for how long it has been
var _told_t := 0.0
var _lines := ""                     # said already, so as not to repeat it at every beat


func build() -> void:
	resized.connect(queue_redraw)
	what = "thaw"
	who = Thaw.who() if Thaw.who() != "" else str(Thaw.w.get("pick", "solveig"))
	thick = ThawData.DEEP[who]
	_land = Control.new()
	_land.show_behind_parent = true
	_land.mouse_filter = MOUSE_FILTER_IGNORE
	add_child(_land)
	var q: Array = PEOPLE[who]
	_put("wall-ice", Vector2(AT.x - q[0], 0).clamp(Vector2(SIZE.x - DropData.WIDE, 0), Vector2.ZERO), Vector2(DropData.WIDE, SIZE.y))
	_img = Image.create(CO, ROWS, false, Image.FORMAT_RG8)
	_shape()
	if Thaw.w.has("ice") and Thaw.w.ice.who == who:
		left = Thaw.w.ice.left
		for i in mini(4, Thaw.w.beats): _freeze()
	else:
		left.resize(CO * ROWS)
		left.fill(thick)
	dries.resize(CO * ROWS)
	dries.fill(-1.0)
	Thaw.w.beats = 0
	_tex = ImageTexture.create_from_image(_img)
	_deep = _layer(true)
	_put("wall-" + who, AT, PAPER * BIG)
	if who == "solveig": _put("wall-hand", AT, PAPER * BIG)
	_mat = _layer(false)
	_mat.set_shader_parameter("thick", .78 + .13 * thick)
	_paint()
	hand = AT + Vector2(-60, 300)
	words = ThawWords.LOOKS[who]


func _layer(under: bool) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = preload("res://ui/front_thaw.gdshader")
	m.set_shader_parameter("mask", _tex)
	m.set_shader_parameter("frost", tex("wall-frost"))
	m.set_shader_parameter("deep", under)
	var r := ColorRect.new()
	r.material = m
	r.size = SIZE
	r.mouse_filter = MOUSE_FILTER_IGNORE
	_land.add_child(r)
	return m


## Where they are, from their own picture, and how far everything is from them.
func _shape() -> void:
	far.resize(CO * ROWS)
	far.fill(1e6)
	body = 0
	for part in ["wall-" + who] + (["wall-hand"] if who == "solveig" else []):
		var im: Image = tex(part).get_image()
		if im.is_compressed(): im.decompress()
		for y in ROWS: for x in CO:
			var p := ((Vector2(x + .5, y + .5) * CELL - AT) / (PAPER * BIG) * Vector2(im.get_size())).floor()
			if p.x < 0 or p.y < 0 or p.x >= im.get_width() or p.y >= im.get_height() or far[y * CO + x] == 0: continue
			if im.get_pixelv(p).a > .4:
				far[y * CO + x] = 0
				body += 1
	var d := CELL * 1.41
	for y in ROWS: for x in CO: far[y * CO + x] = minf(minf(far[y * CO + x], _far(x - 1, y) + CELL), minf(_far(x, y - 1) + CELL, minf(_far(x - 1, y - 1), _far(x + 1, y - 1)) + d))
	for y in range(ROWS - 1, -1, -1): for x in range(CO - 1, -1, -1): far[y * CO + x] = minf(minf(far[y * CO + x], _far(x + 1, y) + CELL), minf(_far(x, y + 1) + CELL, minf(_far(x + 1, y + 1), _far(x - 1, y + 1)) + d))
func _far(x: int, y: int) -> float: return far[y * CO + x] if x >= 0 and y >= 0 and x < CO and y < ROWS else 1e6
func away(p: Vector2) -> float: return _far(clampi(int(p.x / CELL), 0, CO - 1), clampi(int(p.y / CELL), 0, ROWS - 1))


func _over_watch() -> bool: return false
func on_wall() -> Vector2: return hand
func _dot(i: int) -> void: _img.set_pixel(i % CO, i / CO, Color(clampf(left[i] / thick, 0, 1), clampf((dries[i] - t) / ThawData.WET, 0, 1), 0))
func _paint() -> void:
	for i in CO * ROWS: _dot(i)
	_dirty = true


# ---------------------------------------------------------------- opening it

## Take away k of the ice within r of there.
func melt(p: Vector2, r: float, k: float, wet := false) -> void:
	if done != "": return
	if _first:
		_first = false
		Thaw.choose(who)
	for y in range(maxi(0, int((p.y - r) / CELL)), mini(ROWS, int((p.y + r) / CELL) + 1)): for x in range(maxi(0, int((p.x - r) / CELL)), mini(CO, int((p.x + r) / CELL) + 1)):
		var q := (Vector2(x + .5, y + .5) * CELL).distance_to(p) / r
		if q >= 1: continue
		var i := y * CO + x
		left[i] = maxf(0, left[i] - k * (1.0 - smoothstep(.62, 1.0, q)))
		if wet: dries[i] = t + ThawData.WET
		_dot(i)
	_dirty = true


func hurt(why: String) -> void:
	if done != "" or _hurt < 1.0: return
	_hurt = 0.0
	_heat = 0.0
	Sound.play("hit_frost", null, 2, .6)
	words = why
	if Thaw.hurt() > 0: return
	words = ThawWords.GONE
	done = "dead"
	_since = 0.0
	raise_hand()


func raise_hand() -> void: _was = Vector2.INF


func _tool(dt: float) -> void:
	var q: Dictionary = ThawData.TOOLS.get(tool, {})
	if tool == "" or tool == "water":
		var was := full
		full = minf(1, full + dt / float(q.get("every", ThawData.PAIL.get(Drop.told(), 2.0))))
		if was < 1 and full >= 1 and tool == "": Sound.play("latch", null, -16, .8)
		return
	if q.has("blow") or not (Input.is_action_pressed("interact") or Input.is_action_pressed("cast_1") or Input.is_action_pressed("ui_accept")):
		_was = Vector2.INF
		_heat = maxf(0, _heat - dt * .7)
		return
	var from := hand if _was == Vector2.INF else _was
	_was = hand
	var n := maxi(1, ceili(from.distance_to(hand) / 20.0))
	for i in n:
		var p := from.lerp(hand, (i + 1.0) / n)
		melt(p, q.r, float(q.k) * dt / n * (1.0 + from.distance_to(hand) / 90.0 if tool == "steel" else 1.0))
		if tool == "steel" and away(p) < q.near: hurt(ThawWords.CUT)
	if _sound <= 0:
		_sound = .18
		Sound.play({"steel": "hit_steel", "fire": "hit_sand"}.get(tool, "hit_water"), null, -16, 1.5)
	if tool != "fire": return
	if away(hand) >= q.near:
		_heat = maxf(0, _heat - dt * .7)
		return
	_heat += dt
	if _heat > .3: words = ThawWords.TOO_NEAR
	if _heat > ThawData.BURNS: hurt(ThawWords.BURNT)


func _blow() -> void:
	var q: Dictionary = ThawData.TOOLS[tool]
	_wait = ThawData.BLOWS
	melt(hand, q.r, q.blow)
	Sound.play("hit_steel", null, 0, .6)
	for k in 5: cracks.append({"p": _jag(hand, Vector2.from_angle(k * TAU / 5 + hand.x), 150 + 60 * sin(hand.y + k * 2)), "t": 0.0})
	if away(hand) < q.near: return hurt(ThawWords.CRACKED)
	if who != "solveig": return
	for c in ThawData.CRACK: if hand.distance_to(Vector2(c[0], c[1])) < ThawData.CRACK_NEAR: return hurt(ThawWords.RAN)


static func _jag(p: Vector2, u: Vector2, l: float) -> PackedVector2Array:
	var out := PackedVector2Array([p])
	for i in 5: out.append(p + u * l * (i + 1) / 5.0 + u.orthogonal() * 16 * sin(i * 2.3 + p.x))
	return out


func _pour() -> void:
	full = 0.0
	pours.append({"p": hand, "at": hand, "side": 1.0 if hand.x >= AT.x + 320 * BIG else -1.0, "t": 0.0, "y": 0.0, "way": PackedVector2Array([hand])})
	Sound.play("hit_water", null, -2, .9)


func _run(dt: float) -> void:
	var q := ThawData.POUR
	for p in pours:
		p.t += dt
		var to: float = minf(1, p.t / q.t) * q.long
		while p.y < to:
			p.y += 24.0
			# (it runs down, and round whoever is in there)
			p.at.y += 24.0
			for i in 12: if away(p.at) < 54: p.at.x += 12.0 * p.side
			p.way.append(p.at)
			melt(p.at, q.wide, q.k * 24.0 / q.wide * .62 * (1.0 - .6 * p.y / q.long), true)
	pours = pours.filter(func(p): return p.t < q.t)


# ---------------------------------------------------------------- the beat, and whether it is loose

## What it does to the ice: over the edges of what is open, on what was half melted, and on all that is wet.
func _freeze() -> bool:
	var old := left.duplicate()
	var again := false
	for y in ROWS: for x in CO:
		var i := y * CO + x
		if old[i] >= thick: continue
		var k: float = ThawData.BACK if old[i] > 0 else 0.0
		for j in [i - 1 if x > 0 else i, i + 1 if x < CO - 1 else i, i - CO if y > 0 else i, i + CO if y < ROWS - 1 else i]: if old[j] > thick * .5:
			k = maxf(k, ThawData.CREEP)
			break
		if dries.size() > i and dries[i] > t:
			k = maxf(k, .75)
			again = true
			dries[i] = -1.0
		left[i] = minf(thick, old[i] + k * thick)
	return again


func _beat() -> void:
	_beaten = 0.0
	Sound.play("heart", null, 0, .7)
	if done != "": return
	var face := face_open()
	if _freeze():
		words = ThawWords.REFROZE
		Thaw._d().wet = true
	_paint()
	if face: hurt(ThawWords.CHOKED)


func face_open() -> bool:
	var c := AT + FACE * BIG
	var n := 0
	var sum := 0.0
	for y in range(int((c.y - 80) / CELL), int((c.y + 80) / CELL) + 1): for x in range(int((c.x - 80) / CELL), int((c.x + 80) / CELL) + 1):
		if (Vector2(x + .5, y + .5) * CELL).distance_to(c) > 80: continue
		n += 1
		sum += left[y * CO + x]
	return sum / n < ThawData.FACE_OPEN * thick


## How many cells the block has that you have cut round, or 0 if the wall still holds it.
func block() -> int:
	var seen := PackedByteArray()
	seen.resize(CO * ROWS)
	var go := PackedInt32Array()
	for x in CO: for i in [x, (ROWS - 1) * CO + x]: if left[i] > 0.02 and seen[i] == 0:
		seen[i] = 1
		go.append(i)
	for y in ROWS: for i in [y * CO, y * CO + CO - 1]: if left[i] > 0.02 and seen[i] == 0:
		seen[i] = 1
		go.append(i)
	var k := 0
	while k < go.size():
		var i := go[k]
		k += 1
		if far[i] == 0: return 0
		var x := i % CO
		for j in [i - 1 if x > 0 else i, i + 1 if x < CO - 1 else i, i - CO if i >= CO else i, i + CO if i < CO * (ROWS - 1) else i]:
			if seen[j] == 0 and left[j] > 0.02:
				seen[j] = 1
				go.append(j)
	var n := 0
	for i in CO * ROWS: if seen[i] == 0 and (left[i] > 0.02 or far[i] == 0): n += 1
	return n


# ---------------------------------------------------------------- each frame

func update(dt: float) -> void:
	_sound -= dt
	_beaten += dt
	_hurt += dt
	_since += dt
	_wait -= dt
	for c in cracks: c.t += dt
	cracks = cracks.filter(func(c): return c.t < 2.5)
	var m := view.pointer()
	if _mouse == Vector2.INF: _mouse = m
	if m.distance_to(_mouse) > 2:
		_mouse = m
		hand = m
	var free := not view.raised and view.cast < 0 and done == ""
	if free:
		var v := Controls.move_vector()
		if v.length() < .2: v = Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
		hand += v * SPEED * .6 * dt
		hand = hand.clamp(Vector2(60, 30), SIZE - Vector2(60, 40))
		_tool(dt)
		if tool != "" and Input.is_action_just_pressed("belt"):
			tool = ""
			full = 0.0
			Sound.play("latch")
	else: _was = Vector2.INF
	_run(dt)
	Pulse.w.t += dt
	if Pulse.w.t >= PulseData.EVERY:
		Pulse.w.t -= PulseData.EVERY
		_beat()
	Thaw.w.pt = Pulse.w.t
	Drop.w.pt = Pulse.w.t
	var warn: float = clampf((Pulse.w.t - PulseData.EVERY + PulseData.WARN) / PulseData.WARN, 0, 1)
	for q in [_mat, _deep]: q.set_shader_parameter("glow", maxf(warn * .6, 1.0 - _beaten / 1.4))
	if _dirty or fmod(t, .4) < dt:
		if not _dirty: for i in CO * ROWS: if dries[i] > 0: _dot(i)
		_dirty = false
		_tex.update(_img)
	_ask -= dt
	if done == "" and _ask <= 0 and not _first:
		_ask = .25
		_look_over()
	Thaw.w.ice = {"who": who, "left": left}
	if done != "" and _since > (2.6 if done == "out" else 3.6):
		Thaw.out(done == "out")
		view.close()
		return
	_told_t += dt
	if words != _told:
		_told = words
		_told_t = 0.0
	elif _told_t > 5 and done == "": words = ""
	queue_redraw()


func _look_over() -> void:
	var n := block()
	if n > 0:
		if n > body * float(ThawData.HEAVY.get(Drop.told(), 3.0)): words = ThawWords.HEAVY
		else:
			done = "out"
			_since = 0.0
			words = ThawWords.LOOSE
			Sound.play("creak", null, 2, .7)
	elif face_open() and not _lines.contains("a"):
		_lines += "a"
		Thaw._d().face = true
		words = ThawWords.AWAKE


func hints() -> Array:
	if done != "": return []
	var out := []
	if ThawData.TOOLS.get(tool, {}).has("blow"): out.append(["interact", ThawWords.H_BLOW])
	elif tool in ["", "water"]: out.append(["interact", ThawWords.H_POUR])
	else: out.append(["interact", ThawWords.H_OPEN])
	if tool != "": out.append(["belt", ThawWords.H_PAILS])
	return out


func press() -> bool:
	if done != "": return false
	if tool in ["", "water"]:
		if full >= 1: _pour()
	elif ThawData.TOOLS[tool].has("blow") and _wait <= 0: _blow()
	return true


func back() -> bool: return done != ""      # (not in the middle of pulling)
func stays() -> bool: return done != ""
func conjures() -> bool: return done == ""
func conjure(el: String) -> String:
	if not ThawData.TOOLS.has(el): return ThawWords.NOTHING
	tool = el
	full = 1.0
	_heat = 0.0
	return ThawWords.IN_HAND[el]


# ---------------------------------------------------------------- drawing

func _draw() -> void:
	if who == "solveig":
		var q := PackedVector2Array()
		for c in ThawData.CRACK: q.append(Vector2(c[0], c[1]))
		draw_polyline(q, Color(.04, .16, .22, .75), 9, true)
		draw_polyline(q, Color(.90, .99, 1, .8), 3, true)
		for i in range(1, q.size() - 1): draw_line(q[i], q[i] + Vector2(-70 if i % 2 else 60, 46), Color(.88, .98, 1, .55), 2.5, true)
	for c in cracks: draw_polyline(c.p, Color(.93, 1, 1, .9 * (1 - c.t / 2.5)), 4, true)
	_heart()
	for p in pours:
		var a: float = 1.0 - smoothstep(.6, 1.0, p.t / ThawData.POUR.t)
		for i in 30:
			var k: int = int(p.way.size() * Effects.hh(i * 7.7))
			var u: Vector2 = p.way[k] + Vector2((Effects.hh(i * 3.1) - .5) * 100, 24 * fmod(t * 5 + i * .3, 1.0))
			draw_line(u, u + Vector2(4, 40), Color(.80, .95, 1, .7 * a), 6, true)
	if done == "" and not view.raised and view.cast < 0: _hands()
	if done == "out":
		var k := minf(1, _since / 2.2)
		draw_rect(Rect2(Vector2.ZERO, SIZE), Color(.86, .96, 1, .85 * k * k))
	if done == "dead": draw_rect(Rect2(Vector2.ZERO, SIZE), Color(.02, .05, .09, .6 * minf(1, _since / 2.5)))
	if t > .5 and words != "" and not view.raised: _strip(T(words))


## What they have left: a small light where the heart is, that goes with the beat.
func _heart() -> void:
	var n: int = Thaw._d().light
	if n <= 0: return
	var p := AT + CHEST * BIG
	var k: float = n / float(ThawData.LIGHT)
	var b := exp(-_beaten * 1.6)
	var r := (26 + 34 * k) * (1 + .25 * b + .05 * sin(t * 2))
	var shiver := .5 + .5 * sin(t * 23) if _hurt < 1.2 else 1.0
	for i in 6: draw_circle(p, r * (1 + i * .45), Color(.72, 1, .97, (.17 - i * .022) * (.55 + .45 * k) * shiver), true, -1, true)
	draw_circle(p, r * .42, Color(.95, 1, 1, .85 * shiver), true, -1, true)


func _hands() -> void:
	var held: bool = _was != Vector2.INF
	if tool in ["", "water"]: return _pail(hand, full, tool == "")
	var c := Color(MagicData.ELEMENTS[tool].c)
	var q: Dictionary = ThawData.TOOLS[tool]
	draw_arc(hand, q.r, 0, TAU, 56, Color(c.lightened(.4), .75 if held else .4), 3, true)
	if held or _wait > ThawData.BLOWS - .2:
		for i in 6: draw_circle(hand, q.r * (1 - i * .15), Color(c.lightened(.25), .10), true, -1, true)
		for i in 14:
			var a := fmod(t * (1.2 + .1 * i) + i * .618, 1.0)
			draw_circle(hand + Vector2.from_angle(i * 2.4 + t * 2) * q.r * a, 9 * (1 - a) + 2, Color(c.lightened(.5), .8 * (1 - a)), true, -1, true)
	if _heat > 0: draw_arc(hand, float(q.r) + 14, -PI / 2, -PI / 2 + TAU * minf(1, _heat / ThawData.BURNS), 48, Color("#ff7a52"), 9, true)
	_palm(hand + Vector2(74, 92), false)


## A bucket, tipped when there is water in it, and coming up from below when there isn't.
func _pail(p: Vector2, k: float, theirs: bool) -> void:
	var ink := Color("#1d1218")
	draw_line(p, p + Vector2(0, 90), Color(.8, .95, 1, .30 if k >= 1 else .10), float(ThawData.POUR.wide))
	draw_set_transform(p + Vector2(92, -34 + 150 * (1 - smoothstep(.55, 1.0, k))), -1.05 if k >= 1 else .1, Vector2.ONE)
	var tub := PackedVector2Array([Vector2(-62, -58), Vector2(62, -58), Vector2(46, 62), Vector2(-46, 62)])
	draw_colored_polygon(tub, Color("#8a6242") if theirs else Color("#4c7fae"))
	for x in [-30, 0, 30]: draw_line(Vector2(x * 1.15, -56), Vector2(x * .85, 60), Color(ink, .45), 4, true)
	for y in [-26, 30]: draw_line(Vector2(-55 + .13 * (y + 26), y), Vector2(55 - .13 * (y + 26), y), Color("#6f7680"), 13)
	draw_polyline(tub + PackedVector2Array([tub[0]]), ink, 11, true)
	if k >= 1: draw_line(Vector2(-54, -58), Vector2(54, -58), Color("#a9e2f4"), 13, true)
	draw_arc(Vector2(0, -58), 60, PI, TAU, 24, ink, 7, true)
	draw_set_transform(Vector2.ZERO)

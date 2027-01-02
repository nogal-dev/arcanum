class_name RuneCircle
extends Control
## The circle of runes (runeCircle in the browser's ui.ts), drawn on a 400×400 square scaled to fit.
## kind "el": the elements, your first element at the heart, the other three base elements on a triangle around it,
## each element made from two others exactly between its parents (the three made from two outer elements on the ring,
## the three made with your first element halfway along its spokes). kind "fo": the forms, the orb at the heart.
## Each line is drawn in the colour of the parent it comes from. A rune is dark until you learn it, flares the first
## time it is seen lit on the cover, glows brighter as its mastery grows, and pulses past base mastery. Mastery shows
## as points orbiting the rune (runeOrbit). pick: inside the book, runes are buttons (unknown ones show "?"), the
## selected one is ringed, and a gold edge pulses where a choice waits.

signal picked(id: String)

const CX := 200.0
const CY := 200.0
const RR := 140.0
## The base elements clockwise from the east, as the roads out of Hollowmere.
const COMPASS := ["fire", "water", "wind", "earth"]
const FORM_RING := ["lance", "nova", "channel"]
const GOLD := Color("#ffd76a")
const RING := Color("#c9a65a")
## Where the orbit points sit for each count: one up; up and down; a triangle; a square; five around.
const ORBIT_AT := {1: [-90], 2: [-90, 90], 3: [-90, 30, 150], 4: [-90, 0, 90, 180], 5: [-90, -18, 54, 126, 198]}

var kind := "el"
var pick := false
var selected := ""
var _pos := {}
var _heart := ""
var _outer: Array = []
var _lines: Array = []  # [from, to, points]
var _flare := {}  # rune -> seconds since it first showed lit
var _hover := ""


func _init(k := "el", in_book := false) -> void:
	kind = k
	pick = in_book
	mouse_filter = MOUSE_FILTER_STOP if pick else MOUSE_FILTER_IGNORE
	focus_mode = FOCUS_ALL if pick else FOCUS_NONE
	custom_minimum_size = Vector2(240, 240)


func _ready() -> void:
	layout()
	if kind == "el" and not pick:
		# Runes seen lit for the first time on the cover flare once.
		var cover: Array = Save.d.get("cover", [])
		for e in _pos:
			if Rules.unlocked(e) and not cover.has(e):
				_flare[e] = 0.0
				cover.append(e)
		Save.d.cover = cover


## The element you started with (older saves: your strongest base element).
static func first_element() -> String:
	if Save.d.get("first"): return Save.d.first
	var best := "fire"
	for e in MagicData.BASE_ELS:
		if Save.d.xp[e] > Save.d.xp[best]: best = e
	return best


func _blend(ids: Array, a: String, b: String) -> String:
	for id in ids:
		var p: Array = Magic.def(id).get("parents", [])
		if p.has(a) and p.has(b): return id
	return ""


func _pt(deg: float, r := RR) -> Vector2: return Vector2(CX, CY) + Vector2.from_angle(deg_to_rad(deg)) * r


## Where every rune sits and the lines between them.
func layout() -> void:
	var ids: Array = MagicData.ELS if kind == "el" else MagicData.FORM_IDS.filter(func(f): return not f in ["shield", "barrier", "ring", "armour"])
	_pos.clear()
	_lines.clear()
	if kind == "el":
		_heart = first_element()
		var i0 := COMPASS.find(_heart)
		_outer = [3, 1, 2].map(func(k): return COMPASS[(i0 + k) % 4])
	else:
		_heart = "orb"
		_outer = FORM_RING.duplicate()
	_pos[_heart] = Vector2(CX, CY)
	var angs := [-90.0, 30.0, 150.0]
	for k in 3: _pos[_outer[k]] = _pt(angs[k])
	for k in 3:
		var a: String = _outer[k]
		var b: String = _outer[(k + 1) % 3]
		var d := _blend(ids, a, b)
		_pos[d] = _pt(angs[k] + 60)
		# arcs along the ring from each parent to the blend
		_lines.append([a, d, _arc(angs[k], angs[k] + 60)])
		_lines.append([b, d, _arc(angs[k] + 120, angs[k] + 60)])
	for k in 3:
		var e: String = _outer[k]
		var d := _blend(ids, _heart, e)
		_pos[d] = _pt(angs[k], RR / 2)
		_lines.append([_heart, d, PackedVector2Array([_pos[_heart], _pos[d]])])
		_lines.append([e, d, PackedVector2Array([_pos[e], _pos[d]])])


func _arc(from_deg: float, to_deg: float) -> PackedVector2Array:
	var p := PackedVector2Array()
	for i in 25: p.append(_pt(lerpf(from_deg, to_deg, i / 24.0)))
	return p


## Mastery as orbiting points: count n, of which `lit` are gold (deep mastery), and the ring lit at full mastery.
static func orbit(e: String) -> Dictionary:
	if not Rules.unlocked(e): return {"n": 0, "lit": 0, "full": false}
	var L := Rules.level_of(e)
	var b := Magic.base_max(e)
	var d := Magic.deep_max(e) - b
	if L >= Magic.deep_max(e): return {"n": 5, "lit": 5, "full": true}
	if L > b:
		var k := (L - b) * 10.0 / d
		return {"n": 5, "lit": 5 if k >= 9 else 4 if k >= 7 else 3 if k >= 5 else 2 if k >= 3 else 1, "full": false}
	var f := float(L) / b
	return {"n": 5 if f >= 1 else 4 if f >= .75 else 3 if f >= .5 else 2 if f >= .3 else 1 if f >= .1 else 0, "lit": 0, "full": false}


func _known(e: String) -> bool: return Rules.unlocked(e) or Rules.visible(e) or Save.d.xp[e] > 0


func _process(dt: float) -> void:
	for e in _flare: _flare[e] += dt
	queue_redraw()


## Screen scale of the 400-unit square.
func _k() -> float: return minf(size.x, size.y) / 400.0
func _origin() -> Vector2: return (size - Vector2.ONE * 400 * _k()) / 2


func _draw() -> void:
	var k := _k()
	draw_set_transform(_origin(), 0, Vector2(k, k))
	var c0 := Vector2(CX, CY)
	draw_arc(c0, 188, 0, TAU, 96, Color(RING, .85), 2.2, true)
	draw_arc(c0, 178, 0, TAU, 96, Color(RING, .5), 1.2, true)
	for i in 48:
		var a := i / 48.0 * TAU
		var r1 := 182.0 if i % 4 else 178.0
		draw_line(c0 + Vector2.from_angle(a) * r1, c0 + Vector2.from_angle(a) * 188, Color(RING, .6), 1.2, true)
	draw_arc(c0, RR, 0, TAU, 96, Color(RING, .5), 1.2, true)
	for ln in _lines:
		var from: String = ln[0]
		var to: String = ln[1]
		var on := Rules.unlocked(from)
		var both := on and Rules.unlocked(to)
		var c := Magic.color(from)
		if both:
			draw_polyline(ln[2], Color(c, .35), 6, true)
			draw_polyline(ln[2], Color(c, .95), 3, true)
		elif on: draw_polyline(ln[2], Color(c, .45), 2.4, true)
		else: draw_polyline(ln[2], Color("#0e0818", .5), 4, true)
	for e in _pos:
		var s := 46.0 if e == _heart else 41.0 if _outer.has(e) else 34.0
		_rune(e, _pos[e], s)
	draw_set_transform(Vector2.ZERO)


func _rune(e: String, at: Vector2, s: float) -> void:
	var on := Rules.unlocked(e)
	var L := Rules.level_of(e)
	var g := minf(1, float(L) / Magic.deep_max(e))
	var c := Magic.color(e)
	var r := s / 2 + 5
	var known := _known(e)
	var alpha := 1.0
	if on and L > Magic.base_max(e): alpha = .875 + .125 * cos(Time.get_ticks_msec() / 1000.0 * TAU / 2.4)
	# glow: soft rings in the rune's colour, stronger with mastery
	if on:
		for i in 6:
			var f := (i + 1) / 6.0
			draw_circle(at, r + (1 + 6 * g) * f * 1.3, Color(c, (.10 + .06 * g) * (1 - f)))
	var o := orbit(e)
	if o.n:
		var sc := r / 30.0 * .86
		var ro := 41.0 * sc
		var oc: Color = GOLD if o.full else c
		draw_arc(at, ro, 0, TAU, 48, Color(oc, .55 if o.full else .3), 1.6 * sc, true)
		if o.full: draw_arc(at, ro + 7 * sc, 0, TAU, 48, Color(GOLD, .55), 1.6 * sc, true)
		var angs: Array = ORBIT_AT[o.n]
		for i in angs.size():
			var p: Vector2 = at + Vector2.from_angle(deg_to_rad(angs[i])) * ro
			var lit: bool = i < o.lit
			var pc := GOLD if lit else c
			draw_circle(p, (6.2 if lit else 5.6) * sc, Color("#1a0f2c"))
			draw_circle(p, (6.2 if lit else 5.6) * sc - 1.5 * sc, Color(pc, .9 if lit else .75))
			if lit: draw_circle(p, 2.2 * sc, Color("#fff8dc"))
	draw_circle(at, r, Color("#1a0f2c"))
	var edge := Color("#0b0614")
	var ew := 3.0
	if e == _heart: edge = Color(RING, .9); ew = 2.5
	elif on: edge = Color(c, .55); ew = 2.0
	draw_arc(at, r - ew / 2, 0, TAU, 48, edge, ew, true)
	if pick and selected == e:
		draw_arc(at, r + 4, 0, TAU, 48, Color.WHITE, 2.5, true)
	if pick and Rules.pending(e) > 0:
		var p := .5 + .5 * sin(Time.get_ticks_msec() / 1000.0 * 4)
		draw_arc(at, r + 1.5, 0, TAU, 48, Color(GOLD, .5 + .5 * p), 2.5, true)
	if pick and _hover == e and known: draw_arc(at, r + 4, 0, TAU, 48, Color(Color.WHITE, .5), 1.5, true)
	if pick and not known:
		Ink.draw(self, Look.TITLE, roundi(s * .6), "?", at, Color("#8a7bb0"))
		return
	var ic := Color(c, (.5 + .5 * g) * alpha) if on else Color("#3e2b5c")
	if _flare.has(e):
		var t: float = _flare[e]
		if t < 1.6: ic = ic.lerp(Color.WHITE, clampf(1 - t / 1.6, 0, 1) * .8)
	Icons.draw(self, e, at, s, ic)


func _rune_at(p: Vector2) -> String:
	var q := (p - _origin()) / _k()
	for e in _pos:
		var s := 46.0 if e == _heart else 41.0 if _outer.has(e) else 34.0
		if q.distance_to(_pos[e]) <= s / 2 + 8: return e
	return ""


func _gui_input(ev: InputEvent) -> void:
	if not pick: return
	if ev is InputEventMouseMotion:
		var h := _rune_at(ev.position)
		if h != _hover:
			_hover = h
			mouse_default_cursor_shape = CURSOR_POINTING_HAND if h != "" and _known(h) else CURSOR_ARROW
			tooltip_text = _tip(h) if h != "" else ""
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
		var e := _rune_at(ev.position)
		if e != "" and _known(e):
			_choose(e)
			accept_event()
	elif has_focus() and selected != "":
		# A controller or the arrow keys: move to the nearest known rune in that direction.
		var dir := Vector2.ZERO
		if ev.is_action_pressed("ui_left"): dir = Vector2.LEFT
		elif ev.is_action_pressed("ui_right"): dir = Vector2.RIGHT
		elif ev.is_action_pressed("ui_up"): dir = Vector2.UP
		elif ev.is_action_pressed("ui_down"): dir = Vector2.DOWN
		if dir != Vector2.ZERO:
			var best := ""
			var bd := INF
			for e in _pos:
				if e == selected or not _known(e): continue
				var v: Vector2 = _pos[e] - _pos[selected]
				if v.normalized().dot(dir) < .5: continue
				var d := v.length() * (2 - v.normalized().dot(dir))
				if d < bd: bd = d; best = e
			if best != "":
				_choose(best)
				accept_event()


func _choose(e: String) -> void:
	selected = e
	picked.emit(e)


func _tip(e: String) -> String:
	if not _known(e): return tr("Unknown")
	var t := tr(Magic.def(e).name)
	if Rules.unlocked(e): t += " · " + tr("mastery {n}").format({"n": Rules.level_of(e)})
	else: t += " · " + tr("not learned yet")
	if Rules.pending(e): t += " · " + tr("{n} to choose").format({"n": Rules.pending(e)})
	return t

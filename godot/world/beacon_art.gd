class_name BeaconArt
extends SinkingArt
## How "Three flashes" looks (v0.127; what happens is in Beacon): the lamp and its beam, the smugglers' boats, Abel's two covered ones,
## the lighthouse's door and the salt ship. Stand-ins but the boats and the ship.


static func lay(zone: Zone) -> void:
	var v := BeaconArt.new()
	v.name = "Beacon"
	v.z_index = 1
	zone.add_child(v)


func _ready() -> void:
	var g := Gradient.new()
	g.set_color(0, Color.WHITE)
	g.set_color(1, Color(1, 1, 1, 0))
	g.add_point(.35, Color(1, 1, 1, .42))
	_soft = GradientTexture2D.new()
	_soft.gradient = g
	_soft.fill = GradientTexture2D.FILL_RADIAL
	_soft.fill_from = Vector2(.5, .5)
	_soft.fill_to = Vector2(1, .5)
	_shine = _layer(7, _draw_far)
	var add := CanvasItemMaterial.new()
	add.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	_shine.material = add
	_words = _layer(8, _draw_prompts)
	_words.visibility_layer = GameWorld.LABELS


func _here() -> bool: return get_parent() == Run.zone and Beacon.on() and Run.P != null


func _process(_dt: float) -> void:
	if not _here(): return
	for n in [self, _shine, _words]: n.queue_redraw()


func _light(p: Vector2, r: float, c: Color, a: float) -> void: _shine.draw_texture_rect(_soft, Rect2(p - Vector2.ONE * r, Vector2.ONE * r * 2), false, Color(c, a))


func _draw() -> void:
	if not _here(): return
	var q := Beacon.w
	if Beacon.lit() and _seen(Beacon.sq(BeaconData.SHIP), 1700): _ship()
	if not _seen(Beacon.sq(BeaconData.QUAY), 1900): return
	_door()
	if Beacon._d().crates: _irons(Beacon.sq(BeaconData.CRATES))
	for i in BeaconData.HIDDEN.size(): _covered(i)
	if not q.boat.is_empty(): _boat(q.boat.p, q.boat.ang, 1.25, q.boat.get("off", false))


func _ship() -> void:
	var t := _pic("marsh/ship.webp")
	var sway := Vector2(sin(Run.time * .5), cos(Run.time * .37)) * 2.0
	draw_set_transform(Beacon.sq(BeaconData.SHIP) + Vector2(10, 16), deg_to_rad(BeaconData.SHIP[2]))
	draw_texture_rect(t, Rect2(-t.get_size() * .39, t.get_size() * .78), false, Color(0, .05, .1, .32))
	draw_set_transform(Beacon.sq(BeaconData.SHIP) + sway, deg_to_rad(BeaconData.SHIP[2]))
	draw_texture_rect(t, Rect2(-t.get_size() * .39, t.get_size() * .78), false)
	draw_set_transform(Vector2.ZERO)


## Its door, from above: a lintel over a dark step, and a bar of light while somebody is in there.
func _door() -> void:
	var c := Beacon.sq(BeaconData.TOWER)
	var way := (Beacon.sq(BeaconData.DOOR) - c).angle()
	draw_set_transform(c + Vector2.from_angle(way) * 101, way - PI / 2)
	var p := Vector2.ZERO
	draw_rect(Rect2(p + Vector2(-25, -13), Vector2(50, 27)), Color("#2a2622"))
	draw_rect(Rect2(p + Vector2(-22, -10), Vector2(44, 21)), Color("#9a948a"))
	draw_rect(Rect2(p + Vector2(-17, -10), Vector2(34, 11)), Color("#4a3220"))
	for i in 3: draw_line(p + Vector2(-9 + i * 9, -10), p + Vector2(-9 + i * 9, 1), Color("#2b1c10"), 1.6)
	draw_line(p + Vector2(-22, 6), p + Vector2(22, 6), Color("#6f6a62"), 2)
	draw_set_transform(Vector2.ZERO)


func _irons(p: Vector2) -> void:
	draw_set_transform(p + Vector2(26, 22), .3)
	draw_rect(Rect2(-17, -13, 38, 30), Color(0, 0, 0, .3))
	draw_rect(Rect2(-20, -16, 38, 30), Color("#2b1c10"))
	draw_rect(Rect2(-17, -13, 32, 24), Color("#8a8478"))
	draw_colored_polygon(PackedVector2Array([Vector2(-17, -13), Vector2(4, -13), Vector2(-4, 2), Vector2(-17, 7)]), Color("#e6e1d6"))
	for k in 3:
		var c := Vector2(-6 + k * 8, 2 + (k % 2) * 5)
		draw_arc(c, 5, 0, TAU, 14, Color("#1d1a18"), 3.6, true)
		draw_arc(c, 5, 0, TAU, 14, Color("#6d6c70"), 1.8, true)
	draw_set_transform(Vector2.ZERO)


## One of Abel's boats, with its cover on; or thrown back, once whoever was under it is out.
func _covered(i: int) -> void:
	var h: Array = BeaconData.HIDDEN[i]
	var p := Beacon.sq(h) + Vector2(sin(Run.time * .7 + i * 2), cos(Run.time * .5 + i)) * 1.5
	var a := deg_to_rad(h[2])
	var off := smoothstep(0, .35, float(Beacon.w.get("sprung", 0.0))) if i * 2 < Beacon._d().help.size() else 0.0
	_boat(p, a, 1.0, false)
	draw_set_transform(p, a)
	var from := lerpf(-46, 18, off)
	var pts := PackedVector2Array()
	for k in 9: pts.append(Vector2(lerpf(from, 48, k / 8.0), -lerpf(24, 14, absf(k - 3.0) / 5.0) - 2 * sin(k * 2.1)))
	for k in 9: pts.append(Vector2(lerpf(48, from, k / 8.0), lerpf(14, 24, 1 - absf(5.0 - k) / 5.0) + 2 * sin(k * 1.7)))
	draw_colored_polygon(pts, Color("#6f6a55"))
	for k in 4: if lerpf(-34, 40, k / 3.0) > from: draw_line(Vector2(lerpf(-34, 40, k / 3.0), -17), Vector2(lerpf(-34, 40, k / 3.0) + 4, 17), Color("#56523f"), 3, true)
	pts.append(pts[0])
	draw_polyline(pts, Color("#2f2c22"), 2.4, true)
	draw_set_transform(Vector2.ZERO)


func _boat(p: Vector2, a: float, k: float, laden: bool) -> void:
	var t: Texture2D = preload("res://assets/quests/rowboat.png")
	var s := 128.0 / maxf(t.get_width(), t.get_height()) * k
	var turn := PI / 2 if t.get_height() > t.get_width() else 0.0
	for i in 2:
		draw_set_transform(p + (Vector2(6, 9) if i == 0 else Vector2.ZERO), a + turn, Vector2.ONE * s)
		draw_texture(t, -t.get_size() / 2, Color(0, .05, .1, .3) if i == 0 else Color.WHITE)
	if laden:
		draw_set_transform(p, a + PI / 2, Vector2.ONE * Player.SPR)
		draw_texture(Mate.pic("abel", "tied"), Vector2(-71, -72))
	draw_set_transform(Vector2.ZERO)


## The lamp up there: three flashes, somebody's candle on the stairs, or the light it was made for, turning.
func _draw_far() -> void:
	if not _here(): return
	var q := Beacon.w
	var p := Beacon.sq(BeaconData.TOWER)
	if q.flash >= 0 and q.flash < 2.7 and fmod(q.flash, .9) < .45:
		_light(p, 900, Color("#fff0c0"), .3)
		_light(p, 170, Color.WHITE, .7)
	elif not q.up.is_empty() and q.up.t < BeaconData.LIGHTS: _light(p + Vector2(0, 118 - 118 * q.up.t / BeaconData.LIGHTS), 46, Color("#ffb060"), .5 + .2 * sin(Run.time * 13))
	if q.mode == "eve":
		var l := Beacon.sq(BeaconData.BELL) + Vector2(0, -8)
		_light(l, 60, Color("#ffc070"), .7 + .06 * sin(Run.time * 9))
	if not Beacon.lit(): return
	var c := Color(MagicData.ELEMENTS[Beacon.el()].c).lightened(.35)
	if _seen(p, 1900):
		_light(p, 210, c, .5)
		_light(p, 70, Color.WHITE, .75)
	if not _seen(p, BeaconData.BEAM[1] + 1300): return
	for side in 2: _beam(p, Run.time * BeaconData.BEAM[0] + side * PI, c)


func _beam(p: Vector2, a: float, c: Color) -> void:
	for k in 3:
		var half: float = BeaconData.BEAM[2] * (1 - k * .28)
		var far: float = BeaconData.BEAM[1]
		var pts := PackedVector2Array([p])
		var cols := PackedColorArray([Color(c, .11)])
		for i in 7:
			var b := lerpf(-half, half, i / 6.0)
			pts.append(p + Vector2.from_angle(a + b) * far)
			cols.append(Color(c, 0))
		_shine.draw_polygon(pts, cols)


func _draw_prompts() -> void:
	if not _here() or Run.quiet: return
	var W := BeaconWords
	var l := Beacon.by("lisle") if Run.talk_to == "beacon:lisle" else null
	var s: String = {"beacon:lisle": W.SPEAK_TIED if l != null and l.yielded == "tied" else W.SPEAK, "beacon:crates": W.LOOK, "beacon:up": W.Q_UP, "beacon:light": W.LIGHT_ALONE}.get(Run.talk_to, "")
	if s == "": return
	if not s.contains("{key}"): s = "{key}: " + tr(s)
	Look.wtext(_words, Look.BODY, 13, tr(s).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

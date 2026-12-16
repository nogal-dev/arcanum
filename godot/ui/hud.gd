class_name Hud
extends Control
## The interface over the world (hud() in render.ts): the health orb, the spell slots, the experience line,
## notifications, the zone banner and the fade between zones. Drawn in the browser's 600-unit-tall space; each corner
## group is scaled by the interface size option, as anchor() does. Hidden while the book is open (Run.quiet).

const VH := 600.0
const TAU_ := TAU
const MOUSE := [preload("res://assets/ui/mouse-left.png"), preload("res://assets/ui/mouse-right.png")]

var world: GameWorld
var sc := 1.0


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE


func _process(_dt: float) -> void: queue_redraw()


## Draw the next group anchored at screen point p, scaled by the interface size option.
func _anchor(p: Vector2) -> void:
	sc = Save.hud_scale()
	draw_set_transform(p, 0, Vector2.ONE * sc)


func _draw() -> void:
	if world == null or world.zone == null or Run.mode == "start": return
	var ex0 := 0.0
	var ex1 := 0.0
	var VW := size.x
	if Run.fade > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.016, 0.047, minf(1, Run.fade)))
	if Run.quiet: return
	var P := world.player

	# --- bottom left: health and mana ---
	_anchor(Vector2(0, VH))
	_orb(Vector2(74, -92), 58)
	var left_edge := 170 * sc
	if Save.d.rested > 0:
		var time := "%d:%02d" % [int(Save.d.rested / 60), int(fmod(Save.d.rested, 60))]
		var t := tr("Rested ×2 · {time} · paused in the village" if world.zone.def.get("safe", false) else "Rested ×2 · {time}").format({"time": time})
		draw_string(Look.BODY, Vector2(12, -164), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#9fe6b8"))

	# --- bottom right: spell slots ---
	_anchor(Vector2(VW, VH))
	var SZ := 56.0
	var GAP := 8.0
	var sw := 4 * SZ + 3 * GAP
	var x0 := -14 - sw
	var y0 := -22 - SZ
	Look.frame(self, Rect2(x0 - 10, y0 - 10, sw + 20, SZ + 20))
	var tip := ""
	var dim := .4 if P.running else 1.0
	var mp := (get_local_mouse_position() - Vector2(VW, VH)) / sc
	for i in 4:
		var s: Dictionary = Save.d.slots[i]
		var x := x0 + i * (SZ + GAP)
		var box := Rect2(x, y0, SZ, SZ)
		var ok: bool = s.el != null and s.form != null and Rules.unlocked(s.el) and Rules.unlocked(s.form)
		var c := Color(MagicData.ELEMENTS[s.el].c) if ok else Color("#3a3666")
		Look.rrect(self, box, 9, Color(c, .13 * dim) if ok else Color(0, 0, 0, .4 * dim))
		Look.rrect_line(self, box, 9, Color(c, dim), 2 if ok else 1)
		if ok:
			var held: bool = MagicData.HELD.has(s.form)
			var on: bool = held and Run.chan[i].on
			var cd := 0.0 if held else clampf(Run.cds[i] / Spells.cooldown_of(s.el, s.form), 0, 1)
			var low: bool = P.mana < MagicData.FORM_BASE[s.form].mana * (.2 if held else 1.0)
			Icons.draw(self, s.form, box.get_center(), 32, Color(c, (.35 if low else 1.0) * dim))
			if cd > 0: _sweep(box, cd)
			if on:
				Look.rrect_line(self, box.grow(3), 11, Color(1, 1, 1, (.5 + .5 * sin(Run.time * 10)) * dim), 2)
			var inf = Rules.slot_infusion(i)
			if inf:
				var d := PackedVector2Array([Vector2(x + SZ - 9, y0 + 2), Vector2(x + SZ - 2, y0 + 9), Vector2(x + SZ - 9, y0 + 16), Vector2(x + SZ - 16, y0 + 9)])
				draw_colored_polygon(d, Color(MagicData.ELEMENTS[inf.inf].c, dim))
				draw_polyline(d + PackedVector2Array([d[0]]), Color("#0d0b1c"), 2, true)
			if held: draw_string(Look.BODY_BOLD, Vector2(x + SZ - 5 - 40, y0 + SZ - 5), tr("HOLD"), HORIZONTAL_ALIGNMENT_RIGHT, 40, 9, Color(1, 1, 1, .67 * dim))
			if box.has_point(mp) and Controls.device == Controls.Device.KEYBOARD:
				var mana: int = MagicData.FORM_BASE[s.form].mana
				tip = Magic.spell_name(s.el, s.form)
				if inf: tip += " · " + tr("infused with {el}").format({"el": tr(MagicData.ELEMENTS[inf.inf].name)})
				tip += " · " + (tr("{n} mana/s") if held else tr("{n} mana")).format({"n": mana})
		else: Ink.draw(self, Look.TITLE, 20, "+", box.get_center(), Color("#5b5689", dim))
		# the button that casts it, on the device you are using
		if i < 2 and Controls.device == Controls.Device.KEYBOARD and Controls.prompt("cast_%d" % (i + 1)) in ["LMB", "RMB"]:
			Look.rrect(self, Rect2(x + 3, y0 + 3, 18, 18), 4, Color("#0d0b1c", dim))
			draw_texture_rect(MOUSE[0 if Controls.prompt("cast_%d" % (i + 1)) == "LMB" else 1], Rect2(x + 2, y0 + 2, 20, 20), false, Color(1, 1, 1, dim))
		else:
			var key := Controls.prompt("cast_%d" % (i + 1))
			var w := maxf(16, 8 + Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x)
			Look.rrect(self, Rect2(x + 3, y0 + 3, w, 16), 4, Color("#0d0b1c", dim))
			Ink.draw(self, Look.BODY_BOLD, 11, key, Vector2(x + 3 + w / 2, y0 + 11), Color("#cfc9ef", dim))
	if tip != "":
		var w := Look.BODY.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20
		var tx := x0 + sw - w
		Look.rrect(self, Rect2(tx, y0 - 46, w, 26), 6, Color("#0d0b1cf0"))
		Look.rrect_line(self, Rect2(tx, y0 - 46, w, 26), 6, Color("#3a335f"), 1)
		Ink.draw(self, Look.BODY, 13, tip, Vector2(tx + w / 2, y0 - 33), Look.INK)
	if P.running: Ink.draw(self, Look.BODY_BOLD, 12, tr("Running: no casting"), Vector2(x0 + sw / 2, y0 - 22), Color("#cfc9ef"))
	var right_edge := VW - (sw + 34) * sc

	# --- experience: a thin line along the bottom, joining health and spells ---
	draw_set_transform(Vector2.ZERO)
	ex0 = left_edge + 10
	ex1 = right_edge - 10
	var lf := minf(1.0, float(Save.d.cxp) / Rules.char_need(Save.d.lvl))
	if ex1 > ex0 + 40:
		# Purple experience line in 10 segments, one for each 10% of the level.
		_meter(Rect2(ex0, VH - 13, ex1 - ex0, 7), lf, Color("#7d55d8"), Color("#c9a7ff"))
		for kk in range(1, 10): draw_rect(Rect2(roundf(ex0 + (ex1 - ex0) * kk / 10.0) - 1, VH - 13, 2, 7), Color("#05040c"))
		var m := get_local_mouse_position()
		if Controls.device == Controls.Device.KEYBOARD and m.y > VH - 22 and m.x > ex0 and m.x < ex1:
			var t := tr("Level {n} · {xp} / {need} experience").format({"n": Save.d.lvl, "xp": Save.d.cxp, "need": Rules.char_need(Save.d.lvl)})
			var w := Look.BODY.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20
			var tx := minf(ex1 - w, maxf(ex0, m.x - w / 2))
			Look.rrect(self, Rect2(tx, VH - 44, w, 26), 6, Color("#0d0b1cf0"))
			Ink.draw(self, Look.BODY, 13, t, Vector2(tx + w / 2, VH - 31), Look.INK)

	# --- boss bar: bottom centre, in the gap between health and spells, just above the experience line ---
	var boss: Enemy = null
	for e: Enemy in Run.E:
		if e.tier == "boss" and e.hp > 0 and e.aggro:
			boss = e
			break
	if boss:
		var bw := minf(400 * sc, ex1 - ex0 - 20)
		if bw > 120:
			draw_set_transform(Vector2((ex0 + ex1) / 2, VH), 0, Vector2.ONE * bw / 400)
			var c := Color(MagicData.ELEMENTS[boss.def.attacks[0].el].c)
			Look.frame(self, Rect2(-200, -96, 400, 62), c)
			Ink.draw(self, Look.TITLE, 14, boss.shown_name(), Vector2(0, -80), Color.WHITE)
			_meter(Rect2(-180, -67, 360, 11), boss.hp / boss.max, Color("#8a1f33"), Color("#ff5d73"))
			for k in range(1, 4): draw_line(Vector2(-180 + k * 90, -67), Vector2(-180 + k * 90, -56), Color("#0d0b1c"), 2)
			# how much it resists each kind of control right now: the fuller the bar, the less of that control lands
			for i in MagicData.CC_KINDS.size():
				var k: String = MagicData.CC_KINDS[i]
				var v: float = boss.cc_res.get(k, 0.0)
				var bx0 := -180.0 + i * 90
				var col := Color(MagicData.ELEMENTS[MagicData.CC_EL[k]].c, 1.0 if v > .01 else .35)
				draw_string(Look.BODY, Vector2(bx0 + 2, -42), tr(MagicData.CC_NAME[k]), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, col)
				draw_rect(Rect2(bx0 + 40, -48, 44, 5), Color("#0d0b1c", col.a))
				draw_rect(Rect2(bx0 + 40, -48, 44 * v / MagicData.CONTROL.boss.cap, 5), col)

	# --- notifications: bottom centre, above the experience line (and above the boss bar when there is one) ---
	_anchor(Vector2(VW / 2, VH))
	var TW := 380.0
	var ny := -110.0 if boss else -26.0
	var list := Run.toasts.duplicate()
	list.reverse()
	for t in list:
		var lines := _wrap(t.text, TW - 36, 13).slice(0, 3)
		var h := 12.0 + lines.size() * 16
		ny -= h
		var a := maxf(0, minf(1, minf(t.t * 2, (7 - t.t) * 4 + .2)))
		Look.rrect(self, Rect2(-TW / 2, ny, TW, h), 6, Color(Color("#0d0b1ce0"), .88 * a))
		Look.rrect(self, Rect2(-TW / 2, ny, 4, h), 2, Color(t.c, a))
		for i in lines.size(): draw_string(Look.BODY, Vector2(-TW / 2 + 14, ny + 19 + i * 16), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(t.c, a))
		if t.n > 1: draw_string(Look.BODY_BOLD, Vector2(TW / 2 - 8 - 40, ny + 19), "×%d" % t.n, HORIZONTAL_ALIGNMENT_RIGHT, 40, 12, Color(1, 1, 1, a))
		ny -= 6

	# --- zone banner, centre ---
	if Run.banner.t > 0:
		_anchor(Vector2(VW / 2, 0))
		var t: float = Run.banner.t
		var a := maxf(0, minf(1, minf((3.2 - t) / .4, t / .8)))
		Ink.draw(self, Look.TITLE, 34, Run.banner.name, Vector2(0, 170), Color("#e8e2ff", a), 6, Color(Look.OUTLINE, Look.OUTLINE.a * a))
		var w := Look.TITLE.get_string_size(Run.banner.name, HORIZONTAL_ALIGNMENT_LEFT, -1, 34).x / 2 + 24
		for sgn in [-1, 1]:
			var pts := PackedVector2Array([Vector2(sgn * w, 170), Vector2(sgn * (w + 160), 170)])
			draw_polyline_colors(pts, PackedColorArray([Color(Look.BRASS, a), Color(Look.BRASS, 0)]), 1.5, true)
		Ink.draw(self, Look.BODY_ITALIC, 15, Run.banner.sub, Vector2(0, 200), Color("#c9c2ec", a), 4, Color(Look.OUTLINE, Look.OUTLINE.a * a))
	draw_set_transform(Vector2.ZERO)

	# --- death ---
	if Run.mode == "dead":
		var c := Vector2(VW / 2, VH / 2)
		for k in 12:
			var f := 1.0 - k / 12.0
			draw_circle(c, 80 + 540 * f, Color(Color("#3a0712"), .08 + .05 * f))
		draw_rect(Rect2(Vector2.ZERO, size), Color(Color("#12060c"), .55))
		Ink.draw(self, Look.TITLE, 44, tr("You fall"), c + Vector2(0, -22), Color("#ffd9df"))
		Ink.draw(self, Look.BODY_ITALIC, 17, tr("Everything you learned stays with you."), c + Vector2(0, 20), Color("#d8b9c2"))
		_meter(Rect2(c.x - 100, c.y + 46, 200, 4), 1 - Run.dead_t / 2.2, Color("#8a1f33"), Color("#ff8fa0"))


## A cooldown: a dark sweep over the slot, clockwise from the top, for the part still to recover.
func _sweep(box: Rect2, f: float) -> void:
	var c := box.get_center()
	var pts := PackedVector2Array([c])
	var n := maxi(2, int(48 * f))
	for k in n + 1:
		var a := -PI / 2 + TAU * f * k / n
		var v := Vector2.from_angle(a)
		# clip the ray to the square (the corners are rounded only slightly)
		var t := minf(box.size.x / 2 / maxf(absf(v.x), .0001), box.size.y / 2 / maxf(absf(v.y), .0001))
		pts.append(c + v * t)
	draw_colored_polygon(pts, Color(0.02, 0.016, 0.047, .72))


## Health and mana as an orb: liquid that drains with your health, mana as an arc on its right side.
func _orb(c: Vector2, R: float) -> void:
	var P := world.player
	var f := clampf(P.hp / Rules.max_hp(), 0, 1)
	var mf := clampf(P.mana / P.max_mana, 0, 1)
	# glass and liquid
	draw_circle(c, R, Color("#0a0612"))
	var inner := R - 3
	var top := c.y + R - f * 2 * R
	var wave := 2.5 if f > .02 and f < .98 else 0.0
	var tops := PackedVector2Array()
	var bottoms := PackedVector2Array()
	var x := -inner
	while x <= inner + .01:
		var half := sqrt(maxf(0, inner * inner - x * x))
		var y := clampf(top + sin(x / 9 + Run.time * 2.4) * wave, c.y - half, c.y + half)
		tops.append(Vector2(c.x + x, y))
		bottoms.append(Vector2(c.x + x, c.y + half))
		x += 2
	var poly := PackedVector2Array()
	var cols := PackedColorArray()
	for p in tops:
		poly.append(p)
		cols.append(_liquid(p.y, c.y, R))
	for i in range(bottoms.size() - 1, -1, -1):
		poly.append(bottoms[i])
		cols.append(_liquid(bottoms[i].y, c.y, R))
	if f > 0 and Geometry2D.triangulate_polygon(poly).size() > 0: draw_polygon(poly, cols)
	# shine and rim
	var sh := c + Vector2(-R * .35, -R * .45)
	for i in 6: draw_circle(sh, R * .7 * (1 - i / 6.0), Color(1, 1, 1, .045))
	draw_arc(c, R, 0, TAU, 72, Look.BRASS, 3, true)
	draw_arc(c, R + 3, 0, TAU, 72, Color("#3a335f"), 1.5, true)
	# mana arc on the right, filling from the bottom up
	var a0 := PI * .42
	var a1 := -PI * .42
	var MR := R + 12
	_round_arc(c, MR, a1, a0, Color("#141032"), 8)
	if mf > 0: _round_arc(c, MR, a0 - (a0 - a1) * mf, a0, Color("#6f8cff"), 8)
	# numbers
	Ink.draw(self, Look.BODY_BOLD, 15, str(maxi(0, ceili(P.hp))), c + Vector2(0, -4), Color.WHITE)
	Ink.draw(self, Look.BODY, 12, "/ %d" % Rules.max_hp(), c + Vector2(0, 13), Color("#ffd3d9"))
	# mana as a bead threaded on the middle of its arc, so the number belongs to the bar
	var t := str(floori(P.mana))
	var w := maxf(28, Look.BODY_BOLD.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x + 14)
	var b := Vector2(c.x + MR, c.y)
	Look.rrect(self, Rect2(b.x - w / 2, b.y - 10, w, 20), 10, Color("#141032"))
	Look.rrect_line(self, Rect2(b.x - w / 2, b.y - 10, w, 20), 10, Color("#6f8cff"), 1.5)
	Ink.draw(self, Look.BODY_BOLD, 12, t, b, Color("#dfe6ff"))
	# level medal at the top left, clear of the mana arc
	var l := c + Vector2(-R * .74, -R * .74)
	draw_circle(l, 15, Color("#1b1638"))
	draw_arc(l, 15, 0, TAU, 40, Look.BRASS, 2, true)
	Ink.draw(self, Look.TITLE, 14, str(Save.d.lvl), l, Color("#f1ecff"))


func _liquid(y: float, cy: float, R: float) -> Color:
	return Color("#ff5d6e").lerp(Color("#6e0f22"), clampf((y - (cy - R)) / (2 * R), 0, 1))


## An arc with round ends (canvas lineCap 'round').
func _round_arc(c: Vector2, r: float, from: float, to: float, col: Color, w: float) -> void:
	draw_arc(c, r, from, to, 40, col, w, true)
	for a in [from, to]: draw_circle(c + Vector2.from_angle(a) * r, w / 2, col)


## A rounded bar filled to f, with a soft top light (meter() in render.ts).
func _meter(r: Rect2, f: float, c: Color, c2: Color) -> void:
	Look.rrect(self, r, r.size.y / 2, Color("#05040c"))
	var fw := r.size.x * clampf(f, 0, 1)
	if fw > 1:
		Look.rrect(self, Rect2(r.position, Vector2(maxf(r.size.y, fw), r.size.y)), r.size.y / 2, c.lerp(c2, .45))
		draw_rect(Rect2(r.position.x + r.size.y / 2, r.position.y + 1, maxf(0, fw - r.size.y), r.size.y * .3), Color(1, 1, 1, .19))
	Look.rrect_line(self, r, r.size.y / 2, Color(1, 1, 1, .1))


func _wrap(text: String, max_w: float, fs: int) -> Array:
	var out := []
	var cur := ""
	for w in text.split(" "):
		var t := w if cur == "" else cur + " " + w
		if Look.BODY.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x > max_w and cur != "":
			out.append(cur)
			cur = w
		else: cur = t
	if cur != "": out.append(cur)
	return out

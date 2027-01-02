class_name Hud
extends Control
## The interface over the world (hud() in render.ts): the health sphere, the spell slots, the experience line,
## notifications, the zone banner and the fade between zones. Drawn in the browser's 600-unit-tall space; each corner
## group is scaled by the interface size option, as anchor() does. Hidden while the book is open (Run.quiet).

const VH := 600.0
const TAU_ := TAU
const MOUSE := [preload("res://assets/ui/mouse-left.png"), preload("res://assets/ui/mouse-right.png")]

var world: GameWorld
var sc := 1.0


var _card_layer: Control
## The raised book for conjuring, on its own layer so it can shrink and fade as a whole.
var _book_layer: Control
var _book_k := 1.0
## What a click on the interface does instead of casting (hudBtns in the browser): [screen rect, action], rebuilt
## every frame as the interface is drawn.
var btns: Array = []


## The action under a screen point, or "".
func hit(p: Vector2) -> String:
	for b in btns:
		if b[0].has_point(p): return b[1]
	return ""


func _button(r: Rect2, act: String, at: Vector2, scale: float) -> void:
	btns.append([Rect2(at + r.position * scale, r.size * scale), act])


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_IGNORE
	texture_filter = TEXTURE_FILTER_LINEAR_WITH_MIPMAPS      # (the spells' pictures are drawn much smaller than they are)
	_book_layer = Control.new()
	_book_layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_book_layer.mouse_filter = MOUSE_FILTER_IGNORE
	_book_layer.draw.connect(_conjure_book_draw)
	add_child(_book_layer)
	# the trouble card fades as a whole, so it gets its own layer
	_card_layer = Control.new()
	_card_layer.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_card_layer.mouse_filter = MOUSE_FILTER_IGNORE
	_card_layer.draw.connect(_card)
	add_child(_card_layer)


func _process(_dt: float) -> void:
	queue_redraw()
	var C: Dictionary = Run.card
	_card_layer.visible = not C.is_empty() and not Run.quiet and Run.mode != "start"
	if not _card_layer.visible: btns = btns.filter(func(b): return b[1] != "card")
	if _card_layer.visible:
		_card_layer.modulate.a = clampf(minf(C.t / .3, (C.life - C.t) / .5), 0, 1)
		_card_layer.queue_redraw()


## A slip of paper with what you have just heard, over the notifications; then it goes into the book on your belt.
func _slip(top: float) -> void:
	if Run.slips.is_empty() or Run.mode != "play": return
	var s: Dictionary = Run.slips[0]
	if s.t == 0.0: Sound.play("page")
	s.t += get_process_delta_time()
	var go := clampf((s.t - Run.SLIP) / Run.SLIP_GO, 0, 1)
	if go >= 1:
		Run.slips.pop_front()
		return
	var lines := _wrap(s.text, 352, 15)
	var w := 388.0
	var h := 42.0 + lines.size() * 19
	var here := Vector2(size.x / 2, size.y) + Vector2(0, top - 10 - h / 2) * sc
	var belt := here
	if world.player != null: belt = world.player.get_global_transform_with_canvas().origin
	var k := go * go * (3 - 2 * go)
	var came := clampf(s.t / .22, 0, 1)
	draw_set_transform(here.lerp(belt, k) - Vector2(0, sin(PI * k) * 46) + Vector2(0, (1 - came) * 16), -.25 * k, Vector2.ONE * sc * lerpf(1, .06, k))
	var a := came * (1 - maxf(0, go - .8) * 5)
	var r := Rect2(-w / 2, -h / 2, w, h)
	draw_rect(Rect2(r.position + Vector2(2, 5), r.size), Color(0, 0, 0, .4 * a))
	draw_rect(r, Color("#efe3c2", a))
	draw_rect(Rect2(r.position, Vector2(5, h)), Color("#3f7f50", a))
	draw_rect(r, Color("#8a6a3a", a), false, 1.5)
	draw_string(Look.TITLE, r.position + Vector2(20, 25), s.head, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#6a2a1a", a))
	for i in lines.size(): draw_string(Look.BODY, r.position + Vector2(20, 46 + i * 19), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color("#3a2618", a))
	draw_set_transform(Vector2.ZERO)


## Draw the next group anchored at screen point p, scaled by the interface size option.
func _anchor(p: Vector2) -> void:
	sc = Save.hud_scale()
	draw_set_transform(p, 0, Vector2.ONE * sc)


func _draw() -> void:
	btns = []
	if world == null or world.zone == null or Run.mode == "start": return
	var ex0 := 0.0
	var ex1 := 0.0
	var VW := size.x
	var P := world.player
	var z: Dictionary = world.zone.def
	if Run.fade > 0: draw_rect(Rect2(Vector2.ZERO, size), Color(0.02, 0.016, 0.047, minf(1, Run.fade)))
	if Run.quiet: return
	if z.get("hazard") == "gust" and Run.gust.warn > 0:
		# A gust is coming: show which way it will blow.
		var gc := Vector2(VW / 2, 120)
		var gd := Vector2(Run.gust.dx, Run.gust.dy)
		var col := Color("#dfe9ee", .6 + .4 * sin(Run.time * 12))
		draw_line(gc - gd * 50, gc + gd * 50, col, 5)
		draw_colored_polygon(PackedVector2Array([gc + gd * 62, gc + gd * 40 + gd.orthogonal() * 14, gc + gd * 40 - gd.orthogonal() * 14]), col)
		Ink.draw(self, Look.BODY_BOLD, 17, tr("Gust!"), gc + Vector2(0, 78), Color("#dfe9ee"))

	# --- bottom left: health and mana ---
	_anchor(Vector2(0, VH))
	var sphere: bool = Save.settings.get("health", "sphere") != "bars"
	if sphere: _sphere(Vector2(74, -92), 58)
	else: _bars(Vector2(12, -84))
	var left_edge := (170 if sphere else 284) * sc
	if Purse.any():
		_potions(Vector2(152 if sphere else 296, -92 if sphere else -72))
		left_edge += 74 * sc
	if Hired.here(): _hired(Vector2(12, -254 if sphere else -182))
	if Purse.shown > 0: _purse(Vector2(12, -186 if sphere else -116))
	if Save.d.rested > 0:
		var time := "%d:%02d" % [int(Save.d.rested / 60), int(fmod(Save.d.rested, 60))]
		var t := tr("Rested ×2 · {time} · paused while you're safe" if world.zone.def.get("safe", false) else "Rested ×2 · {time}").format({"time": time})
		draw_string(Look.BODY, Vector2(12, -164 if sphere else -94), t, HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color("#9fe6b8"))

	# --- bottom right: spell slots ---
	_anchor(Vector2(VW, VH))
	var SZ := 56.0
	var GAP := 8.0
	var sw := 4 * SZ + 3 * GAP
	var x0 := -14 - sw
	var y0 := -22 - SZ
	Look.frame(self, Rect2(x0 - 10, y0 - 20, sw + 20, SZ + 30))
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
			var cd := 0.0 if held else clampf(Run.cds[i] / maxf(Spells.cooldown_of(s.el, s.form), (ArmourData.BROKEN if Run.cds[i] > ArmourData.BREATH_CD else ArmourData.BREATH_CD) if s.form == "armour" and Run.cds[i] > ArmourData.OFF else 0.0), 0, 1)
			var low: bool = P.mana < _asks(s) * (.2 if held else 1.0)
			Icons.spell(self, s.el, s.form, box.get_center() - Vector2(0, 7 if held else 0), 40 if held else 48, (.35 if low else 1.0) * dim)
			if cd > 0: _sweep(box, cd)
			# (on you: how far it has come toward complete)
			if s.form == "armour":
				for w in Run.ARMS: if w.slot == i and w.off < 0 and not w.has("echo"):
					var full: bool = w.full >= 0
					Look.rrect_line(self, box.grow(3), 11, Color(Color.WHITE if full else c, (.65 + .35 * sin(Run.time * 4) if full else .8) * dim), 2)
					if not full: draw_line(Vector2(x + 8, y0 + SZ - 5), Vector2(x + 8 + (SZ - 16) * clampf(w.grown / Armours.whole(), 0, 1), y0 + SZ - 5), Color(Color.WHITE, dim), 3, true)
			# (how many are left round you)
			if s.form == "ring":
				for w in Run.RINGS: if w.slot == i:
					var n: int = w.ones.size()
					for k in n: if w.ones[k].on != "gone": draw_circle(Vector2(x + SZ / 2 + (k - (n - 1) / 2.0) * 11, y0 + SZ - 6), 3.4, Color(Color.WHITE if w.ones[k].on == "on" else c, dim), true, -1.0, true)
			if on:
				Look.rrect_line(self, box.grow(3), 11, Color(1, 1, 1, (.5 + .5 * sin(Run.time * 10)) * dim), 2)
			var inf = Rules.slot_infusion(i)
			if inf:
				var d := PackedVector2Array([Vector2(x + SZ - 9, y0 - 10), Vector2(x + SZ - 2, y0 - 3), Vector2(x + SZ - 9, y0 + 4), Vector2(x + SZ - 16, y0 - 3)])
				draw_colored_polygon(d, Color(MagicData.ELEMENTS[inf.inf].c, dim))
				draw_polyline(d + PackedVector2Array([d[0]]), Color("#0d0b1c"), 2, true)
			if held:
				# right-aligned by its own width, never clipped ("MANTENER" was cut to "MANTENE")
				var hw := Look.BODY_BOLD.get_string_size(tr("HOLD"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x
				draw_string(Look.BODY_BOLD, Vector2(x + SZ - 5 - hw, y0 + SZ - 5), tr("HOLD"), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1, 1, 1, .67 * dim))
			if box.has_point(mp) and Controls.device == Controls.Device.KEYBOARD:
				var mana := roundi(_asks(s))
				tip = Magic.spell_name(s.el, s.form)
				if inf: tip += " · " + tr("infused with {el}").format({"el": tr(MagicData.ELEMENTS[inf.inf].name)})
				tip += " · " + (tr("{n} mana/s") if held else tr("{n} mana")).format({"n": mana})
		else: Ink.draw(self, Look.TITLE, 20, "+", box.get_center(), Color("#5b5689", dim))
		# the button that casts it, on the device you are using: astride the top edge, so as to tread on no picture
		if i < 2 and Controls.device == Controls.Device.KEYBOARD and Controls.prompt("cast_%d" % (i + 1)) in ["LMB", "RMB"]:
			Look.rrect(self, Rect2(x + 2, y0 - 16, 20, 20), 4, Color("#0d0b1c", dim))
			Look.rrect_line(self, Rect2(x + 2, y0 - 16, 20, 20), 4, Color(c, dim), 1.5)
			draw_texture_rect(MOUSE[0 if Controls.prompt("cast_%d" % (i + 1)) == "LMB" else 1], Rect2(x + 3, y0 - 15, 18, 18), false, Color(1, 1, 1, dim))
		else:
			var key := Controls.prompt("cast_%d" % (i + 1))
			var w := maxf(16, 8 + Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 11).x)
			Look.rrect(self, Rect2(x + 3, y0 - 12, w, 16), 4, Color("#0d0b1c", dim))
			Look.rrect_line(self, Rect2(x + 3, y0 - 12, w, 16), 4, Color(c, dim), 1.5)
			Ink.draw(self, Look.BODY_BOLD, 11, key, Vector2(x + 3 + w / 2, y0 - 4), Color("#cfc9ef", dim))
	# the blessings running, above the spells: each element's rune with its time left
	var bx := x0 + sw
	for b in Conjure.active():
		var bc := Vector2(bx - 16, y0 - 52)
		var col := Color(MagicData.ELEMENTS[b.el].c)
		draw_circle(bc, 15, Color("#1a0f2c"))
		var left: float = (b.until - Save.d.played) / TroubleData.BLESS_TIME
		draw_arc(bc, 15, -PI / 2, -PI / 2 + TAU * left, 32, col, 2.5, true)
		Icons.draw(self, b.el, bc, 18, col)
		var secs: float = b.until - Save.d.played
		Ink.draw(self, Look.BODY_BOLD, 9, "%d:%02d" % [int(secs / 60), int(fmod(secs, 60))], bc + Vector2(0, 22), Color("#cfc9ef"), 3)
		if bc.distance_to(mp) < 16 and Controls.device == Controls.Device.KEYBOARD:
			var bl := Conjure.blessing(b.id)
			tip = "%s · %s" % [tr(bl.name), Conjure.describe(bl, b.el)]
		bx -= 40
	# what the last campfire gave you (v0.82), and the wisp's time and the lantern
	var glow := []
	for e in HearthData.GIFTS:
		if Hearth.gift(e): glow.append([e, Save.d.hearth.until - Save.d.played, HearthData.GIFT_SECS, "%s · %s" % [tr(HearthData.GIFTS[e].name), tr(HearthData.GIFTS[e].desc)]])
	if not Hearth.wisp.is_empty(): glow.append(["fire", Hearth.wisp.left, Hearth.wisp.total, tr("Will-o'-wisp")])
	if Hearth.lantern: glow.append(["lightning", 0.0, 1.0, tr("Spark lantern")])
	for g in glow:
		var gc := Vector2(bx - 16, y0 - 52)
		var gcol := Color(MagicData.ELEMENTS[g[0]].c)
		draw_circle(gc, 13, Color("#2a1c12"))
		draw_arc(gc, 13, -PI / 2, -PI / 2 + TAU * (g[1] / g[2] if g[1] > 0 else 1.0), 32, Color("#ffd9a8"), 2, true)
		Icons.draw(self, g[0], gc, 15, gcol)
		if g[1] > 0: Ink.draw(self, Look.BODY_BOLD, 9, "%d:%02d" % [int(g[1] / 60), int(fmod(g[1], 60))], gc + Vector2(0, 22), Color("#cfc9ef"), 3)
		if gc.distance_to(mp) < 16 and Controls.device == Controls.Device.KEYBOARD: tip = g[3]
		bx -= 40
	if tip != "":
		var w := Look.BODY.get_string_size(tip, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20
		var tx := x0 + sw - w
		Look.rrect(self, Rect2(tx, y0 - 46, w, 26), 6, Color("#0d0b1cf0"))
		Look.rrect_line(self, Rect2(tx, y0 - 46, w, 26), 6, Color("#3a335f"), 1)
		Ink.draw(self, Look.BODY, 13, tip, Vector2(tx + w / 2, y0 - 33), Look.INK)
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

	# --- top right: the quests icon (opens the journal) and up to three pinned quests ---
	_anchor(Vector2(VW, 0))
	var landing := {}  # where each flying quest card lands, in screen units
	var flying := {}  # finished quests still showing at the bottom, or on their way up
	for f in Run.flights: flying[f.quest] = true
	for t in Run.toasts:
		if t.get("quest", "") != "": flying[t.quest] = true
	var IS := 38.0
	var ib := Rect2(-50, 12, IS, IS)
	Look.rrect(self, ib, 8, Color("#0d0b1cd8"))
	Look.rrect_line(self, ib, 8, Look.BRASS, 1.5)
	_scroll_icon(ib.get_center() + Vector2(0, -2))
	_button(ib, "journal", Vector2(VW, 0), sc)
	var jk := Controls.prompt("book") if Controls.device == Controls.Device.PAD else "J"
	var jw := maxf(13, Look.BODY_BOLD.get_string_size(jk, HORIZONTAL_ALIGNMENT_LEFT, -1, 9).x + 5)
	Look.rrect(self, Rect2(ib.end.x - 2 - jw, ib.end.y - 14, jw, 13), 3, Color("#0d0b1c"))
	Ink.draw(self, Look.BODY_BOLD, 9, jk, Vector2(ib.end.x - 2 - jw / 2, ib.end.y - 7.5), Color("#cfc9ef"))
	var waiting := Quests.ready().filter(func(q): return not flying.has(q.id) and not Save.d.pinned.has(q.id)).size()
	if waiting:
		var pulse := 1 + .08 * sin(Run.time * 5)
		draw_circle(ib.position + Vector2(2, 2), 9 * pulse, Color("#ffd76a"))
		draw_arc(ib.position + Vector2(2, 2), 9 * pulse, 0, TAU, 20, Color("#0d0b1c"), 2, true)
		Ink.draw(self, Look.BODY_BOLD, 11, str(waiting), ib.position + Vector2(2, 2), Color("#1b1638"))
	var mq := (get_local_mouse_position() - Vector2(VW, 0)) / sc
	if ib.has_point(mq) and Controls.device == Controls.Device.KEYBOARD:
		var t := (tr("{n} quests completed: rewards waiting · Journal (J)") if waiting > 1 else tr("1 quest completed: reward waiting · Journal (J)")).format({"n": waiting}) if waiting else tr("Quests · Journal (J)")
		var w := Look.BODY.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x + 20
		Look.rrect(self, Rect2(ib.end.x - w, ib.end.y + 6, w, 26), 6, Color("#0d0b1cf0"))
		Ink.draw(self, Look.BODY, 13, t, Vector2(ib.end.x - w / 2, ib.end.y + 19), Color("#ecebf7"))
	landing[""] = Vector2(VW, 0) + ib.get_center() * sc
	var ry := 58.0
	var shown := 0
	for id in Save.d.pinned:
		var st = Save.d.quests.get(id)
		if st == null or not st.state in ["active", "ready"] or shown >= 3: continue
		shown += 1
		var q := Quests.def(id)
		# A finished quest's card changes once its notification has flown into it.
		var rd: bool = st.state == "ready" and not flying.has(id)
		var text := tr("Quest completed! Go to {giver} to get your reward.").format({"giver": tr(Quests.giver_name(Quests.payer(q)))}) if rd else tr(Quests.asks(q)).get_slice(".", 0) + "."
		var lines := _wrap(text, 236, 13).slice(0, 2)
		var h := 40.0 + lines.size() * 16
		Look.frame(self, Rect2(-272, ry, 260, h), Color("#ffd76a") if rd else Look.BRASS)
		draw_string(Look.TITLE, Vector2(-258, ry + 22), tr(q.name), HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffd76a"))
		draw_string(Look.BODY_BOLD, Vector2(-24 - 80, ry + 22), "✓" if rd else Quests.progress(id), HORIZONTAL_ALIGNMENT_RIGHT, 80, 13, Color.WHITE)
		for i in lines.size(): draw_string(Look.BODY, Vector2(-258, ry + 40 + i * 16), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#ffe7a3") if rd else Color("#cfc9ef"))
		landing[id] = Vector2(VW, 0) + Vector2(-142, ry + h / 2) * sc
		ry += h + 8

	# --- boss bar: bottom centre, in the gap between health and spells, just above the experience line ---
	var boss: Enemy = null
	for e: Enemy in Run.E:
		if e.tier == "boss" and e.hp > 0 and e.aggro and not Colossus.asleep(e):
			boss = e
			break
	if boss:
		var bw := minf(400 * sc, ex1 - ex0 - 20)
		if bw > 120:
			draw_set_transform(Vector2((ex0 + ex1) / 2, VH), 0, Vector2.ONE * bw / 400)
			var c := Color(MagicData.ELEMENTS[boss.def.attacks[0].el].c)
			Look.frame(self, Rect2(-200, -96, 400, 62), c)
			Ink.draw(self, Look.TITLE, 14, boss.shown_name(), Vector2(0, -80), Color.WHITE)
			# (the Colossus is not worn down: how far its crack is open, and the wedges in it)
			var cracked := Colossus.is_it(boss) and Colossus.together()
			if cracked: _meter(Rect2(-180, -67, 360, 11), Colossus.w.crack, Color("#8a4a14"), Color("#ff9a3a"))
			else: _meter(Rect2(-180, -67, 360, 11), boss.hp / boss.max, Color("#8a1f33"), Color("#ff5d73"))
			for k in range(1, 4): draw_line(Vector2(-180 + k * 90, -67), Vector2(-180 + k * 90, -56), Color("#0d0b1c"), 2)
			# how much it resists each kind of control right now: the fuller the bar, the less of that control lands
			for i in 0 if cracked else MagicData.CC_KINDS.size():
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
		if t.get("quest", "") != "": Look.rrect_line(self, Rect2(-TW / 2, ny, TW, h), 6, Color("#ffd76a", .53 * a), 1)
		for i in lines.size(): draw_string(Look.BODY, Vector2(-TW / 2 + 14, ny + 19 + i * 16), lines[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(t.c, a))
		if t.n > 1: draw_string(Look.BODY_BOLD, Vector2(TW / 2 - 8 - 40, ny + 19), "×%d" % t.n, HORIZONTAL_ALIGNMENT_RIGHT, 40, 12, Color(1, 1, 1, a))
		ny -= 6
	_slip(ny)
	# Quest cards flying from here to the top right: into their pinned card, or into the quests icon.
	var from := Vector2(VW / 2, VH) + Vector2(0, (-110.0 if boss else -26.0) - 30) * sc
	draw_set_transform(Vector2.ZERO)
	for f in Run.flights:
		var k := minf(1, f.age / Run.FLIGHT)
		var e := k * k * (3 - 2 * k)
		var to: Vector2 = landing.get(f.quest, landing[""])
		var p := from + (to - from) * e - Vector2(0, sin(PI * e) * 40)
		var fs := (1 - .6 * e) * sc
		draw_set_transform(p, 0, Vector2.ONE * fs)
		var al := 1 - .3 * e
		Look.rrect(self, Rect2(-110, -16, 220, 32), 6, Color("#1b1638f0", al))
		Look.rrect_line(self, Rect2(-110, -16, 220, 32), 6, Color("#ffd76a", al), 1.5)
		Ink.draw(self, Look.TITLE, 13, tr("Quest completed"), Vector2.ZERO, Color("#ffd76a", al))
	draw_set_transform(Vector2.ZERO)
	_anchor(Vector2(VW / 2, VH))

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
	_call()
	_beacon()
	_conjure_book()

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




## Conjuring (Conjure): the ring round you to choose where, with which element and what, or the two blessings on offer
## after absorbing. What is chosen shows on the ground under you (ConjureFX), and all this small, so the place stays in view.
## The potions you carry, a bottle of each with how many, its button, and the wait until the next drink closing over them.
func _potions(at: Vector2) -> void:
	for i in 2:
		var what: String = Purse.POTS[i]
		var n := Purse.carries(what)
		var box := Rect2(at + Vector2(i * 36, 22), Vector2(32, 44))
		Look.rrect(self, box, 7, Color("#0d0b1cc8"))
		Look.rrect_line(self, box, 7, Color(PurseData.TINT[what], .85 if n else .3), 1.2)
		var strong: float = clampf(PurseData.POTIONS[Purse.best(what)][what] / PurseData.POTIONS.herbal[what], .4, 1) if n else 0.0
		PurseArt.bottle(self, box.position + Vector2(16, 19), 29, Color(PurseData.TINT[what]).lerp(Color("#b9b2cc"), .45 * (1 - strong)), 1.0 if n else 0.0, 1.0 if n else .4)
		if Purse.wait > 0 and n: draw_rect(Rect2(box.position, Vector2(box.size.x, box.size.y * Purse.wait / PurseData.WAIT)), Color(.03, .02, .08, .62))
		var most := Purse.most()
		for k in most: draw_circle(box.position + Vector2(16 + (k - (most - 1) / 2.0) * minf(8, 24.0 / (most - 1)), 39), 2.4, Color(PurseData.TINT[what]) if k < n else Color("#3a3666"), true, -1, true)
		var key := Controls.prompt("drink_" + what).replace("D-pad ", "")
		var w := maxf(14, 6 + Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 10).x)
		Look.rrect(self, Rect2(box.position + Vector2(16 - w / 2, -9), Vector2(w, 14)), 4, Color("#0d0b1c"))
		Ink.draw(self, Look.BODY_BOLD, 10, key, box.position + Vector2(16, -2), Color("#cfc9ef"))


## Your purse, for a moment after something goes into it or out.
## Whoever you have hired: name, what they can still bear, their mana and how long they stay.
func _hired(at: Vector2) -> void:
	var m := Hired.m
	Look.rrect(self, Rect2(at, Vector2(168, 48)), 8, Color("#0d0b1cc8"))
	Look.rrect_line(self, Rect2(at, Vector2(168, 48)), 8, Color(Look.GOLD, .5), 1.2)
	draw_string(Look.BODY_BOLD, at + Vector2(10, 18), Hired.name_of(Hired.who()), HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color("#ffb09a") if m.mind == "down" else Color("#f1ecff"))
	draw_string(Look.BODY, at + Vector2(10, 17), Hired.time(), HORIZONTAL_ALIGNMENT_RIGHT, 148, 12, Color("#ffb09a") if float(Save.d.hired.get("left", 0.0)) < HiredData.LATE else Color("#b9b2cc"))
	_meter(Rect2(at + Vector2(10, 25), Vector2(148, 8)), maxf(0, m.hp / m.max), Color("#a3283e"), Color("#ff6b81"))
	_meter(Rect2(at + Vector2(10, 36), Vector2(148, 5)), Hired.mana() / HiredData.MANA, Color("#2c47c9"), Color("#7d9bff"))


func _purse(at: Vector2) -> void:
	var a := minf(1, minf(Purse.shown, (4.0 - Purse.shown) * 5 + .2))
	var n := str(Purse.coins())
	var w := Look.BODY_BOLD.get_string_size(n, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x
	var by := "%+d" % Purse.change
	Look.rrect(self, Rect2(at + Vector2(0, -16), Vector2(w + 56 + Look.BODY.get_string_size(by, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x, 30)), 8, Color("#0d0b1c", .85 * a))
	if a > .5: PurseArt.coin(self, at + Vector2(17, -1), 9)
	draw_string(Look.BODY_BOLD, at + Vector2(33, 5), n, HORIZONTAL_ALIGNMENT_LEFT, -1, 17, Color(PurseData.COIN, a))
	draw_string(Look.BODY, at + Vector2(43 + w, 4), by, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("#9fe6b8" if Purse.change > 0 else "#d8a0a0", a))


func offering_now() -> bool: return Conjure.offering()


## While a conjuring forms the ring draws in and fades, so you can watch the place answer (v0.62).
func _conjure_book() -> void:
	var X: Dictionary = Run.cfx
	var busy: bool = Run.conj.cast >= 0 or (offering_now() and float(X.get("busy_t", 9.0)) < 1.0)
	var dt := get_process_delta_time()
	_book_k = move_toward(_book_k, 0.0 if busy else 1.0, dt * (5.0 if busy else 4.0))
	_book_layer.scale = Vector2.ONE * lerpf(.6, 1.0, _book_k)
	_book_layer.modulate.a = _book_k
	_book_layer.visible = Run.mode != "dead"
	_book_layer.queue_redraw()


var _ring_step := -1             # the ring these are for (Run.conj.steps)
var _ring_from := Vector2.ZERO   # where the mouse was when it came up
var _ring_age := 0.0
var _ring_moved := false


func _conjure_book_draw() -> void:
	var ci := _book_layer
	var C: Dictionary = Run.conj
	if not C.open:
		_ring_step = -1
		return
	var c: Vector2 = get_viewport().get_canvas_transform() * world.player.global_position
	c = c.clamp(Vector2(190, 170), size - Vector2(190, 170))
	_book_layer.pivot_offset = c
	if C.cast < 0 and _book_k > .5: _point(ci.get_local_mouse_position(), c)
	if offering_now(): _blessings(ci, c)
	elif Conjure.step() == "spot":
		_ring_hint(ci, c + Vector2(0, 84), "cast_1" if Controls.device == Controls.Device.KEYBOARD else "conjure", tr("Put it there"))
		_ring_hint(ci, c + Vector2(0, 106), "conjure_back", tr("Back"))
	else: _ring(ci, c)


## What you point at. A ring that has just come up under the mouse waits a moment, so a double click never takes two steps.
func _point(m: Vector2, c: Vector2) -> void:
	var C: Dictionary = Run.conj
	if _ring_step != C.steps:
		_ring_step = C.steps
		_ring_from = m
		_ring_age = -1e9 if C.tabbed else 0.0
		_ring_moved = false
		C.tabbed = false
	_ring_age += get_process_delta_time()
	var ways := Conjure.angles()
	var i := -1
	if Controls.device == Controls.Device.PAD:
		# (let go, the stick keeps what it pointed at)
		var s := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
		if s.length() <= .5: return
		i = Conjure.toward(s.normalized() * 100, Vector2.ZERO, ways)
		if i < 0: return
	else:
		if m.distance_to(_ring_from) > 14: _ring_moved = true
		if not _ring_moved and _ring_age < .3: return
		i = Conjure.toward(m - c, m - _ring_from if _ring_moved else Vector2.ZERO, ways)
	if offering_now(): C.pick_id = str(i) if i >= 0 else ""
	else: C.pick_id = C.items[i].id if i >= 0 else ""


## Two blessings, one at each side of you.
func _blessings(ci: Control, c: Vector2) -> void:
	var offer: Dictionary = Save.d.bless_offer
	var S := Vector2(168, 122)
	for side in 2:
		var on: bool = Run.conj.pick_id == str(side)
		var card := Rect2(c + Vector2(-S.x - 52 if side == 0 else 52, -S.y / 2 - 8), S)
		var bl: Dictionary = TroubleData.BLESSINGS[int(offer.opts[side])]
		Look.rrect(ci, card, 8, Color("#150d24", .95 if on else .88))
		Look.rrect_line(ci, card, 8, Color(Look.GOLD, 1.0) if on else Color("#8a7a9a", .8), 2.5 if on else 1.0)
		var mid := card.position + Vector2(S.x / 2, 0)
		Icons.draw(ci, offer.el, mid + Vector2(0, 26), 28, Color(MagicData.ELEMENTS[offer.el].c, 1.0 if on else .85))
		Ink.draw(ci, Look.TITLE, 15, tr(bl.name), mid + Vector2(0, 56), Color("#fff0cc", 1.0 if on else .85))
		var lines := _wrap(Conjure.describe(bl, offer.el), S.x - 16, 12)
		for li in lines.size(): Ink.draw(ci, Look.BODY, 12, lines[li], mid + Vector2(0, 76 + li * 14), Color("#d8d0f0", 1.0 if on else .85))
	_ring_hint(ci, c + Vector2(0, 84), "cast_1" if Controls.device == Controls.Device.KEYBOARD else "conjure", tr("Take it"))


## A button and what it does, centred at a point.
func _ring_hint(ci: Control, at: Vector2, action: String, does: String) -> void:
	var key := Controls.prompt(action)
	var mouse := Controls.device == Controls.Device.KEYBOARD and key in ["LMB", "RMB"]
	var kw: float = 18.0 if mouse else Look.BODY_BOLD.get_string_size(key, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var dw: float = Look.BODY_BOLD.get_string_size(does, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x
	var x := at.x - (kw + 5 + dw) / 2
	if mouse: ci.draw_texture_rect(MOUSE[0 if key == "LMB" else 1], Rect2(x, at.y - 9, 18, 18), false)
	else: Ink.draw(ci, Look.BODY_BOLD, 12, key, Vector2(x + kw / 2, at.y), Color("#efeaff"), 3)
	Ink.draw(ci, Look.BODY_BOLD, 12, does, Vector2(x + kw + 5 + dw / 2, at.y), Color("#efeaff"), 3)


## The ring of this step: the places, the elements (each always in its own spot) or what the element can do. A line joins
## the one you point at. Places and conjurings say their names; of the elements, only the one you point at.
func _ring(ci: Control, c: Vector2) -> void:
	var C: Dictionary = Run.conj
	var kind := Conjure.step()
	var ways := Conjure.angles()
	var out := 122.0 if kind == "element" else 112.0
	var line := Color(MagicData.ELEMENTS[C.el].c) if C.el != "" else Color("#d8cdf0")
	for i in C.items.size():
		var o: Dictionary = C.items[i]
		var on: bool = o.id == C.pick_id
		var way := Vector2.from_angle(ways[i])
		var at := c + way * out
		var r := 27.0 if on else 23.0
		ci.draw_line(c + way * 60, at - way * r, Color(Look.GOLD, .95) if on else Color(line, .5), 3.0 if on else 1.5, true)
		ci.draw_circle(at, r, Color("#150d24", .95 if on else .88))
		var edge := Color("#a99cc0")
		if kind == "element": edge = Color(MagicData.ELEMENTS[o.id].c)
		ci.draw_arc(at, r, 0, TAU, 48, Look.GOLD if on else edge, 3.5 if on else 1.5, true)
		if kind == "element": Icons.draw(ci, o.id, at, 27, Color(MagicData.ELEMENTS[o.id].c))
		else: _option_look(ci, o.look, at, C.el)
		# what this will do there, you have yet to find out
		if o.get("new", false):
			var q := at + Vector2(r * .75, -r * .75)
			ci.draw_circle(q, 8, Color("#5a4888"))
			Ink.draw(ci, Look.BODY_BOLD, 12, "?", q, Color("#f0eaff"))
		if on or kind != "element":
			var words: String = tr(o.name)
			words = words.left(1).to_upper() + words.substr(1)
			var wide: float = Look.BODY_BOLD.get_string_size(words, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
			var by := Vector2(signf(way.x) * (r + 9 + wide / 2), 0) if absf(way.x) > .3 else Vector2(0, signf(way.y) * (r + 12))
			Ink.draw(ci, Look.BODY_BOLD, 14, words, at + by, Color("#fff0cc", 1.0 if on else .85), 4)
	if kind == "what": Ink.draw(ci, Look.TITLE, 17, tr(MagicData.ELEMENTS[C.el].name), c + Vector2(0, 80), line.lerp(Color.WHITE, .35), 4)
	_ring_hint(ci, c + Vector2(0, 182 if kind == "element" else 102), "conjure_back", tr("Back") if Conjure.can_go_back() else tr("Close"))


## A small picture of each thing you can conjure, on its dark disc.
func _option_look(ci: Control, look: String, c: Vector2, el: String) -> void:
	var fire := Color("#ff9a3a")
	var wood := Color("#8a5a30")
	match look:
		"try": Ink.draw(ci, Look.TITLE, 24, "?", c, Color("#e6deff"))
		"here":
			# you, and the ground about you
			ci.draw_arc(c, 14, 0, TAU, 32, Color("#ffd76a"), 2, true)
			ci.draw_circle(c, 6, Color("#ffd76a"))
		"absorb":
			# the element, and what is about drawn in to it
			Icons.draw(ci, el, c, 22, Color(MagicData.ELEMENTS[el].c))
			for q in 4:
				var d := Vector2.from_angle(q * PI / 2 + PI / 4)
				var tip := c + d * 12.5
				ci.draw_colored_polygon(PackedVector2Array([tip, tip + d * 8 + d.orthogonal() * 5, tip + d * 8 - d.orthogonal() * 5]), Color("#efeaff"))
		"campfire":
			ci.draw_line(c + Vector2(-13, 13), c + Vector2(13, 5), wood, 5, true)
			ci.draw_line(c + Vector2(-13, 5), c + Vector2(13, 13), wood, 5, true)
			Icons.draw(ci, "fire", c + Vector2(0, -4), 25, fire)
		"wisp", "stirred":
			for q in 3: ci.draw_circle(c, 15 - 4 * q, Color(fire.lerp(Color("#fff0c0"), q / 2.0), .3 + .3 * q))
			if look == "stirred": for q in 2: ci.draw_arc(c, 15 + 4 * q, q * PI + .3, q * PI + 2.3, 16, Color("#c8ffe4"), 2, true)
		"torch":
			ci.draw_line(c + Vector2(0, 0), c + Vector2(0, 17), wood, 6, true)
			Icons.draw(ci, "fire", c + Vector2(0, -7), 21, fire)
		"lantern", "lantern_off":
			ci.draw_circle(c, 15, Color("#ffe07a", .22))
			Icons.draw(ci, "lightning", c, 27, Color("#ffe07a"))
		"stalk":
			ci.draw_line(c + Vector2(0, 17), c + Vector2(0, -15), Color("#b09a52"), 4, true)
			for q in 4: ci.draw_line(c + Vector2(0, 9 - q * 6), c + Vector2(11 * (1 if q % 2 else -1), 1 - q * 6), Color("#a8b45a"), 3.5, true)
		"rock":
			for q in [[1.0, "#5a4c3e", Vector2.ZERO], [.78, "#85786a", Vector2(-2, -2)], [.42, "#a89a88", Vector2(-5, -6)]]:
				var pts := PackedVector2Array()
				for k in 9: pts.append(c + q[2] + Vector2.from_angle(k * TAU / 9 + .2) * 18 * q[0] * (.86 + .22 * Effects.hh(k * 3.3)))
				ci.draw_colored_polygon(pts, Color(q[1]))
		"shrooms":
			for q in [[Vector2(-6, 2), 10.0], [Vector2(9, 8), 6.5]]:
				var p: Vector2 = c + q[0]
				var r: float = q[1]
				ci.draw_line(p, p + Vector2(0, r), Color("#d8efe6"), r * .5, true)
				var cap := PackedVector2Array()
				for k in 13: cap.append(p + Vector2.from_angle(PI + k * PI / 12) * r)
				ci.draw_colored_polygon(cap, Color("#7fe6cf"))
		"river", "lava", "chasm":
			if look == "chasm":
				# a crack in the ground, its two edges
				for sd in [-1, 1]:
					var edge := PackedVector2Array()
					for k in 7: edge.append(c + Vector2((4 if k % 2 else -4) + sd * (2 + 5 * sin(PI * k / 6)), -16 + k * 5.4))
					ci.draw_polyline(edge, Color("#cfc6e6"), 2.5, true)
			else:
				# three waves
				for row in 3:
					var wave := PackedVector2Array()
					var half: float = 16.0 if row == 1 else 12.0
					for k in 17: wave.append(c + Vector2(lerpf(-half, half, k / 16.0), (row - 1) * 10 + 3 * sin(k / 16.0 * half * .55 + row)))
					ci.draw_polyline(wave, Color(CrossData.KIND_COLORS[look]).lightened(.25 * (1 - absf(row - 1))), 4, true)
		"break":
			for sd in [-1, 1]: ci.draw_line(c + Vector2(17 * sd, 0), c + Vector2(6 * sd, 0), Color("#a8a4ae"), 11)
			for q in 2: ci.draw_line(c + Vector2(-2 + 4 * q, -7), c + Vector2(1 + q, 7), fire, 2, true)
		"lamp":
			ci.draw_line(c + Vector2(0, 18), c + Vector2(0, -3), Color("#8a7a68"), 4, true)
			ci.draw_line(c + Vector2(-7, 18), c + Vector2(7, 18), Color("#8a7a68"), 4, true)
			ci.draw_circle(c + Vector2(0, -8), 10, Color("#ffc47a", .3))
			ci.draw_circle(c + Vector2(0, -8), 5.5, Color("#ffe0a8"))
		"mirror":
			ci.draw_rect(Rect2(c - Vector2(11, 16), Vector2(22, 32)), Color("#c9a45a"), false, 4)
			for q in 2: ci.draw_line(c + Vector2(-6 + 5 * q, 7), c + Vector2(1 + 5 * q, -8), Color("#dff4ff"), 2, true)
		"spout":
			ci.draw_circle(c + Vector2(0, 11), 8, Color("#4f8f92"))
			for q in 3: ci.draw_line(c + Vector2(0, 9), c + Vector2(-8 + 8 * q, -13 + 4 * absi(q - 1)), Color("#d8f2f2"), 3.5, true)
		"flow":
			for q in 3: ci.draw_arc(c + Vector2(-9 + 9 * q, 3), 6, PI, TAU, 12, Color("#ff8a3a") if q % 2 == 0 else Color("#ffc46a"), 4, true)
			ci.draw_line(c + Vector2(-16, 10), c + Vector2(16, 10), Color("#7a4a3a"), 5, true)
		"spill":
			ci.draw_circle(c, 13, Color("#8a2a10"))
			ci.draw_circle(c + Vector2(0, 2), 9, Color("#e8702a"))
			ci.draw_circle(c + Vector2(1, 4), 4.6, Color("#ffd070"))
		"favour":
			for q in [[-9, 6], [9, 6], [0, -7]]:
				ci.draw_rect(Rect2(c + Vector2(q[0] - 9, q[1] - 6), Vector2(17, 12)), Color("#3a2f26"))
				ci.draw_rect(Rect2(c + Vector2(q[0] - 7, q[1] - 4), Vector2(13, 8)), Color("#c9b48a"))
		"trouble": Ink.draw(ci, Look.TITLE, 28, "!", c, Color("#ffd76a"))
	if look == "lantern_off": ci.draw_line(c + Vector2(-15, 15), c + Vector2(15, -15), Color("#e8e2ff"), 3, true)


## Where a point in the world is on screen, and the same point pulled onto the screen's edge (inset) if it is off it,
## along the line from the screen's centre: [on screen?, screen point].
func _screen_or_edge(at: Vector2, inset: float) -> Array:
	var p: Vector2 = get_viewport().get_canvas_transform() * at
	var r := Rect2(Vector2.ZERO, size).grow(-inset)
	if r.has_point(p): return [true, p]
	var c := size / 2
	var d := p - c
	var k := 1e9
	if d.x != 0: k = minf(k, (r.size.x / 2) / absf(d.x))
	if d.y != 0: k = minf(k, (r.size.y / 2) / absf(d.y))
	return [false, c + d * k]


var _call_up := 0.0


## A call (Run.calls): it flies in from the side of whoever speaks, stays near the top to be read, then goes back
## to them, shrinking, so the last thing you see is the way to them. A small point on its frame shows where they are.
func _call() -> void:
	if Run.calls.is_empty() or Run.banner.t >= .5 or ChoiceView.up(): return
	var k: Dictionary = Run.calls[0]
	var src: Vector2 = _screen_or_edge(k.at, 40)[1]
	# (it makes room for the ring you conjure from)
	_call_up = move_toward(_call_up, 1.0 if Conjure.is_open() else 0.0, get_process_delta_time() * 5)
	var rest := Vector2(size.x / 2, VH * lerpf(.25, .165, _call_up))
	var t: float = k.t
	var u := 1.0  # 0 at the speaker, 1 at rest
	if t < Run.CALL_IN: u = 1 - pow(1 - t / Run.CALL_IN, 3)
	elif t > Run.CALL_IN + k.hold: u = 1 - pow((t - Run.CALL_IN - k.hold) / Run.CALL_OUT, 2)
	u = clampf(u, 0, 1)
	var at := src.lerp(rest, u)
	var s := sc * lerpf(.25, 1.0, u)
	var a := clampf(u * 1.6, 0, 1)
	var c: Color = k.c
	var lines := _wrap(k.text, 340, 16)
	var w := 40.0
	for l in lines: w = maxf(w, Look.BODY_BOLD.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x)
	w = maxf(w, Look.TITLE.get_string_size(k.who, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x) + 36
	var h := 38.0 + lines.size() * 20
	var box := Rect2(-w / 2, -h / 2, w, h)
	draw_set_transform(at, 0, Vector2.ONE * s)
	# the point toward the speaker, on the frame's edge
	var dir := (src - at).normalized() if src.distance_to(at) > 4 else (src - rest).normalized()
	if dir != Vector2.ZERO:
		var kx := (w / 2) / maxf(.001, absf(dir.x))
		var ky := (h / 2) / maxf(.001, absf(dir.y))
		var edge := dir * minf(kx, ky)
		_knock(edge, dir, 1.0, Color(c, a))
	var glass := Color(Look.GLASS, Look.GLASS.a * a)
	Look.rrect(self, box, 8, glass)
	Look.rrect_line(self, box, 8, Color(Look.RIM, Look.RIM.a * a), 1.5)
	Look.rrect_line(self, box.grow(-3.5), 5, Color(c, .45 * a), 1)
	Ink.draw(self, Look.TITLE, 13, k.who, Vector2(0, box.position.y + 16), Color(c, a))
	for i in lines.size():
		Ink.draw(self, Look.BODY_BOLD, 16, lines[i], Vector2(0, box.position.y + 38 + i * 20), Color(Color("#f4efe6"), a))
	draw_set_transform(Vector2.ZERO)


## While a trouble is under way and off screen, a small arrow at the screen's edge points to it (owner, 21 December).
## It waits while a call is showing, since the call points the way itself.
func _beacon() -> void:
	# (and to somebody of yours on the ground who won't get up alone)
	for m in OpenDoor.calls() + Surge.calls() + Spill.calls() + Storm.calls() + Adventurers.calls() + Escort.calls() + Hired.calls():
		var at := _screen_or_edge(m.position, 26)
		if at[0]: continue
		var u: Vector2 = (at[1] - size / 2).normalized()
		draw_circle(at[1] - u * 4 * sc, 15 * sc, Color(Look.GLASS, .6))
		_knock(at[1] - u * 10 * sc, u, sc, Color("#ff5a4a"))
	var t: Dictionary = Run.trouble
	if t.is_empty() or t.after >= 0 or not Run.calls.is_empty(): return
	var se := _screen_or_edge(Vector2(t.def.x, t.def.y), 26)
	if se[0]: return
	var p: Vector2 = se[1]
	var dir: Vector2 = (p - size / 2).normalized()
	draw_circle(p - dir * 4 * sc, 15 * sc, Color(Look.GLASS, .6))
	_knock(p - dir * 10 * sc, dir, sc, Color("#ff9a4a"))


## A pointer that knocks toward where it points (owner, 21 December): out quickly, back slowly, again and again,
## filled with its colour and outlined dark so it reads on any ground.
func _knock(base: Vector2, dir: Vector2, s: float, c: Color) -> void:
	var beat := fposmod(Run.time * 1.7, 1.0)
	var push := (1 - pow(beat, .35)) * 7  # a knock, then easing back
	var b := base + dir * push * s
	var side := dir.orthogonal() * 11 * s
	var pts := PackedVector2Array([b + dir * 17 * s, b + side - dir * 2 * s, b - dir * 2 * s * -1.5, b - side - dir * 2 * s])
	draw_colored_polygon(pts, c)
	pts.append(pts[0])
	draw_polyline(pts, Color(Look.OUTLINE, c.a * Look.OUTLINE.a), 2.0 * s, true)


## The quests icon: a small scroll.
func _scroll_icon(c: Vector2) -> void:
	var ink := Color("#7a5a2a")
	Look.rrect(self, Rect2(c + Vector2(-8, -10), Vector2(16, 20)), 2, Color("#e9d9ab"))
	Look.rrect_line(self, Rect2(c + Vector2(-8, -10), Vector2(16, 20)), 2, ink, 1.4)
	for yy in [-10, 10]:
		Look.rrect(self, Rect2(c + Vector2(-11, yy - 3), Vector2(22, 6)), 3, Color("#d3bd84"))
		Look.rrect_line(self, Rect2(c + Vector2(-11, yy - 3), Vector2(22, 6)), 3, ink, 1.4)
	for yy in [-4, 0, 4]: draw_line(c + Vector2(-5, yy), c + Vector2(5, yy), Color("#8a6a3a"), 1)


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


## Health and mana as a sphere: liquid that drains with your health, mana as an arc on its right side.
func _sphere(c: Vector2, R: float) -> void:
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
## Health and mana as bars, in a framed panel (the other choice in the options).
func _bars(p: Vector2) -> void:
	var P = world.player
	Look.frame(self, Rect2(p, Vector2(260, 62)))
	var lc := p + Vector2(32, 31)
	draw_circle(lc, 20, Color("#1b1638"))
	draw_arc(lc, 20, 0, TAU, 32, Color("#c9a65a"), 2, true)
	Ink.draw(self, Look.BODY_BOLD, 17, str(Save.d.lvl), lc, Color("#f1ecff"))
	var mh := Rules.max_hp()
	_meter(Rect2(p + Vector2(62, 13), Vector2(186, 17)), P.hp / mh, Color("#a3283e"), Color("#ff6b81"))
	_meter(Rect2(p + Vector2(62, 35), Vector2(186, 13)), P.mana / P.max_mana, Color("#2c47c9"), Color("#7d9bff"))
	for m in [[13, 17, "%d / %d" % [ceili(P.hp), mh]], [35, 13, "%d / %d" % [floori(P.mana), roundi(P.max_mana)]]]:
		draw_string(Look.BODY_BOLD, p + Vector2(62, m[0] + m[1] - 3.5), m[2], HORIZONTAL_ALIGNMENT_CENTER, 186, 11, Color.WHITE)


## The card that sums up a trouble: a title, what the person said, and one line per part of the reward, each line
## arriving a moment after the one above so the player can follow the sum (drawCard in render.ts).
func _card() -> void:
	var C: Dictionary = Run.card
	if C.is_empty(): return
	var big: bool = C.big
	var w := 520.0 if big else 440.0
	var row_h := 26.0 if big else 23.0
	var head := 92.0 if big else 74.0
	var h: float = head + C.rows.size() * row_h + 22
	var fade := 1.0
	var pop := 1 + .08 * maxf(0, 1 - C.t / .25)
	var ci := _card_layer
	ci.draw_set_transform(Vector2(size.x / 2, VH * .2), 0, Vector2.ONE * Save.hud_scale() * pop)
	var x := -w / 2
	var accent := Color("#ffd76a") if C.good else Color("#c07060")
	var r := Rect2(x, 0, w, h)
	Look.frame(ci, r, accent)
	_button(r, "card", Vector2(size.x / 2, VH * .2), Save.hud_scale() * pop)
	if C.good and big:
		for i in 6: ci.draw_circle(Vector2(0, 30), w * .55 * (1 - i / 6.0), Color(Color(C.c), .03 * fade))
	Ink.draw(ci, Look.TITLE, 26 if big else 21, C.title, Vector2(0, 34 if big else 28), Color("#ffd76a" if C.good else "#e8b0a0", fade), 3)
	Ink.draw(ci, Look.BODY_ITALIC, 15 if big else 14, C.sub, Vector2(0, 64 if big else 52), Color("#c9c2ec", fade), 3)
	ci.draw_line(Vector2(x + 24, head - 10), Vector2(x + w - 24, head - 10), Color("#c9a65a", .27 * fade), 1)
	var fs := 15 if big else 14
	for i in C.rows.size():
		var row: Array = C.rows[i]
		var a := clampf((C.t - .35 - i * .18) / .2, 0, 1) * fade
		if a <= 0: continue
		var ry: float = head + 6 + i * row_h + 10
		ci.draw_string(Look.BODY, Vector2(x + 26, ry), row[0], HORIZONTAL_ALIGNMENT_LEFT, -1, fs, Color("#dcd6ff", a))
		ci.draw_string(Look.BODY_BOLD, Vector2(x + 26, ry), row[1], HORIZONTAL_ALIGNMENT_RIGHT, w - 52, fs, Color(Color(row[2]), a))
	ci.draw_set_transform(Vector2.ZERO)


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


## The mana a spell of your bar asks for.
static func _asks(s: Dictionary) -> float:
	if s.form == "armour": return 0.0 if s.el == "dark" else Armours.costs(Rules.mods_for(s.el, s.form).mana)
	return MagicData.FORM_BASE[s.form].mana

class_name Chests
extends Node2D
## Rune chests (v0.69): one rune in each, placed by RuneData.CHESTS until the dungeons get their own secrets. Drawn in
## code until the Cartographer's rune chest arrives (asked in para-cartografo-cofre-runa.md). You open one with the
## talk key when you stand by it; it stays open.

const NEAR := 56.0

var id := ""
var rune := ""


static func lay(zone: Zone) -> void:
	for c in RuneData.CHESTS:
		if c.zone != zone.def.id or zone.has_node("Chest_" + c.id): continue
		var n := Chests.new()
		n.name = "Chest_" + c.id
		n.id = c.id
		n.rune = c.rune
		n.position = Vector2(c.x, c.y)
		n.z_index = 1
		# a low box: it stops your feet, not your magic
		var b := StaticBody2D.new()
		b.collision_layer = Zone.L_WALK
		b.collision_mask = 0
		var cs := CollisionShape2D.new()
		var r := RectangleShape2D.new()
		r.size = Vector2(34, 22)
		cs.shape = r
		b.add_child(cs)
		n.add_child(b)
		zone.add_child(n)


static func opened(chest_id: String) -> bool: return Runes._d().chests.has(chest_id)


## The closed chest you are standing by, if any.
static func near(zone: Zone, p: Vector2) -> String:
	for c in RuneData.CHESTS:
		if c.zone == zone.def.id and not opened(c.id) and p.distance_to(Vector2(c.x, c.y)) < NEAR: return c.id
	return ""


static func open(chest_id: String) -> void:
	if opened(chest_id): return
	var c: Dictionary = RuneData.CHESTS.filter(func(x): return x.id == chest_id)[0]
	Runes._d().chests.append(chest_id)
	Runes.give(c.rune)
	var T := func(s: String) -> String: return TranslationServer.translate(s)
	if Runes.can(): Run.toast(T.call(RuneData.FOUND).format({"name": T.call(RuneData.RUNES[c.rune].name)}), Color("#b9a8ff"))
	else: Run.toast(T.call(RuneData.FOUND_UNREAD), Color("#b9a8ff"))
	Run.ring(c.x, c.y, 40, "#b9a8ff", .5)
	Save.save()


func _process(_dt: float) -> void: queue_redraw()


func _draw() -> void:
	var open := opened(id)
	var wood := Color("#6b4a2c")
	var band := Color("#c9a24a")
	draw_rect(Rect2(-17, -9, 34, 20), Color(0, 0, 0, .35))  # shadow
	draw_rect(Rect2(-17, -12, 34, 22), wood)
	draw_rect(Rect2(-17, -12, 34, 22), band, false, 2)
	draw_rect(Rect2(-6, -12, 4, 22), band)
	draw_rect(Rect2(2, -12, 4, 22), band)
	if open:
		draw_rect(Rect2(-17, -24, 34, 10), wood.darkened(.2))
		draw_rect(Rect2(-14, -10, 28, 8), Color("#1a1410"))
	else:
		# a dim rune on the lid, glowing a little
		var g := .5 + .3 * sin(Run.time * 2.5)
		draw_arc(Vector2(0, -2), 6, 0, TAU, 16, Color("#b9a8ff", g), 1.6, true)
		draw_line(Vector2(0, -8), Vector2(0, 4), Color("#b9a8ff", g), 1.6, true)
	if Run.talk_to == "chest:" + id:
		Look.wtext(self, Look.BODY, 13, tr(RuneData.OPEN).format({"key": Controls.prompt("interact")}), Vector2(0, 34), Color("#ffd76a"))

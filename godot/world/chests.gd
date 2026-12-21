class_name Chests
extends Node2D
## Rune chests (v0.69): one rune in each, placed by RuneData.CHESTS until the dungeons get their own secrets. The
## Cartographer's 'runeChest' (v963, `node tools/carto/runes.cjs <carto>`): a stone reliquary, closed or open and empty.
## You open one with the talk key when you stand by it; it stays open.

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
		r.size = Vector2(.8, .6) * TroubleArt.TILE
		cs.shape = r
		b.add_child(cs)
		n.add_child(b)
		# the piece is one square with half a square of margin around it
		var s := Sprite2D.new()
		s.name = "Pic"
		s.centered = true
		s.scale = Vector2.ONE * TroubleArt.SCALE
		n.add_child(s)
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
	Sound.play("chest", Vector2(c.x, c.y))
	Runes.give(c.rune)
	var T := func(s: String) -> String: return TranslationServer.translate(s)
	if Runes.can(): Run.toast(T.call(RuneData.FOUND).format({"name": T.call(RuneData.RUNES[c.rune].name)}), Color("#b9a8ff"))
	else: Run.toast(T.call(RuneData.FOUND_UNREAD), Color("#b9a8ff"))
	Run.ring(c.x, c.y, 40, "#b9a8ff", .5)
	Save.save()


func _process(_dt: float) -> void:
	var pic: Sprite2D = get_node("Pic")
	var want := "res://assets/runes/chest-%s.png" % ("open" if opened(id) else "closed")
	if pic.texture == null or pic.texture.resource_path != want: pic.texture = load(want)
	queue_redraw()


func _draw() -> void:
	if Run.talk_to == "chest:" + id:
		Look.wtext(self, Look.BODY, 13, tr(RuneData.OPEN).format({"key": Controls.prompt("interact")}), Vector2(0, -30), Color("#ffd76a"))

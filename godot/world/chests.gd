class_name Chests
extends Node2D
## Rune chests (v0.69): one rune in each, placed by RuneData.CHESTS until the dungeons get their own secrets. The
## Cartographer's 'runeChest' (v963, `node tools/carto/runes.cjs <carto>`): a stone reliquary, closed or open and empty.
## You open one with the talk key when you stand by it; it stays open.

const NEAR := 56.0

var id := ""
var rune := ""
## Money (PurseData.CHESTS): how much, and what it looks like ("chest", "bag", "nest"); "" for a rune's chest.
var coins := 0
var look := ""


static func all() -> Array: return RuneData.CHESTS + PurseData.CHESTS
static func def(chest_id: String) -> Dictionary:
	for c in all(): if c.id == chest_id: return c
	return {}


## Where it stands: some are placed by the camp they belong to.
static func at(c: Dictionary) -> Vector2:
	if not c.get("camp", false): return Vector2(c.x, c.y)
	return Bandits.spot(Bandits.camp_at(c.zone), Bandits.scene(c.zone), {"x": c.at[0], "y": c.at[1]})


## Is it there now? What a camp kept is for whoever breaks it, and what a master kept, for whoever beats them.
static func there(c: Dictionary) -> bool:
	if c.get("camp", false) and not Bandits.broken(c.zone): return false
	return Rumours.holds(c.get("when", ""))


static func lay(zone: Zone) -> void:
	for c in all():
		if c.zone != zone.def.id or zone.has_node("Chest_" + c.id) or not there(c): continue
		var n := Chests.new()
		n.name = "Chest_" + c.id
		n.id = c.id
		n.rune = c.get("rune", "")
		n.coins = c.get("coins", 0)
		n.look = c.get("look", "")
		n.position = at(c)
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
	for c in all():
		if c.zone != zone.def.id or opened(c.id): continue
		var n := zone.get_node_or_null("Chest_" + c.id)
		if n != null and p.distance_to(n.position) < NEAR: return c.id
	return ""


static func open(chest_id: String) -> void:
	if opened(chest_id): return
	var c := def(chest_id)
	var p := at(c)
	Runes._d().chests.append(chest_id)
	if c.get("look", "chest") == "chest": Sound.play("chest", p)
	if c.has("coins"):
		Purse.gain(c.coins)
		Run.ring(p.x, p.y, 40, PurseData.COIN, .5)
		Save.save()
		return
	Runes.give(c.rune)
	var T := func(s: String) -> String: return TranslationServer.translate(s)
	if Runes.can(): Run.toast(T.call(RuneData.FOUND).format({"name": T.call(RuneData.RUNES[c.rune].name)}), Color("#b9a8ff"))
	else: Run.toast(T.call(RuneData.FOUND_UNREAD), Color("#b9a8ff"))
	Run.ring(c.x, c.y, 40, "#b9a8ff", .5)
	Save.save()


func _process(_dt: float) -> void:
	var pic: Sprite2D = get_node("Pic")
	if coins > 0:
		queue_redraw()
		return
	var want := "res://assets/runes/chest-%s.png" % ("open" if opened(id) else "closed")
	if pic.texture == null or pic.texture.resource_path != want: pic.texture = load(want)
	queue_redraw()


func _draw() -> void:
	var got := opened(id)
	match look:
		"chest": QuarrySecrets._pic(self, "chest-open" if got else "chest", Vector2.ZERO, .1, 1.0, Color.WHITE, Vector2(3, 5))
		"bag": PurseArt.bag(self, Vector2.ZERO, 34, got)
		"nest": PurseArt.nest(self, Vector2.ZERO, 62, got)
	if Run.talk_to == "chest:" + id:
		Look.wtext(self, Look.BODY, 13, tr(PurseData.OPEN.get(look, RuneData.OPEN)).format({"key": Controls.prompt("interact")}), Vector2(0, -30), Color("#ffd76a"))

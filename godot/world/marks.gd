class_name ZoneMarks
extends Node2D
## What stands on a zone's ground above its picture (drawWorld in render.ts, after the ground): the exits with
## where they lead (greyed while sealed), the signs over buildings, and the villagers, who turn to face you when you
## come near, with their name, their role, "press to talk", and a gold "!" when a reward waits with them.

var zone: Zone
var _people := {}


func _ready() -> void:
	z_index = 2  # with the creatures, under the air layer and you
	for n in zone.def.get("npcs", []):
		var s := Sprite2D.new()
		var path := "res://assets/people/%s.png" % n.id
		if ResourceLoader.exists(path):
			s.texture = load(path)
			s.centered = false
			s.offset = Vector2(-71, -72)
			s.scale = Vector2.ONE * Player.SPR
			s.position = Vector2(n.x, n.y)
			# with the creatures (z 2), over the troubles' scenes (z 1, which hid Pell below his farmhouse), and drawn
			# before this node, so under the names drawn here
			s.show_behind_parent = true
			add_child(s)
			_people[n.id] = s


func _process(_dt: float) -> void:
	var P := Run.P
	for n in zone.def.get("npcs", []):
		if not _people.has(n.id): continue
		var near := P != null and P.position.distance_to(Vector2(n.x, n.y)) < 260
		var face := (P.position - Vector2(n.x, n.y)).angle() if near else PI / 2
		_people[n.id].rotation = face + PI / 2
	queue_redraw()


func _draw() -> void:
	if Run.quiet: return
	var f := Look.BODY
	for s in zone.def.get("signs", []):
		# A small plaque over the building.
		var t := tr(s[2])
		var w := Look.TITLE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / 2 + 10
		var r := Rect2(s[0] - w, s[1] - 12, w * 2, 24)
		Look.rrect(self, r, 4, Color("#0d0b1cd0"))
		Look.rrect_line(self, r, 4, Look.BRASS, 1.2)
		Ink.draw(self, Look.TITLE, 13, t, Vector2(s[0], s[1]), Color("#f1e6c8"))
	for ex in zone.def.exits:
		var shut: bool = ex.get("sealed", false) and not Run.E.is_empty()
		var r := Rect2(ex.x, ex.y, ex.w, ex.h)
		draw_rect(r, Color("#55505033") if shut else Color("#b9a8ff22"))
		draw_rect(r, Color("#6a6460") if shut else Color("#b9a8ff"), false, 2)
		var label := tr(ex.label)
		if ex.w > ex.h:
			var top: bool = ex.y < 50
			var t := tr("{label} · sealed").format({"label": label}) if shut else label
			t = ("↑ " if top else "↓ ") + t
			Look.wtext(self, f, 14, t, Vector2(ex.x + ex.w / 2, ex.y + ex.h + 78 if top else ex.y - 8), Color("#9a948c") if shut else Color("#e8e2ff"))
			continue
		var w := f.get_string_size(label + " →", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		if ex.x < 50: Look.wtext(self, f, 14, "← " + label, Vector2(ex.x + ex.w + 8 + w / 2, ex.y + ex.h / 2 + 4), Color("#e8e2ff"))
		else: Look.wtext(self, f, 14, label + " →", Vector2(ex.x - 8 - w / 2, ex.y + ex.h / 2 + 4), Color("#e8e2ff"))
	for n in zone.def.get("npcs", []):
		var at := Vector2(n.x, n.y)
		if not _people.has(n.id):
			draw_circle(at + Vector2(3, 4), 14, Color(0, 0, 0, .4))
			draw_circle(at, 14, Color(n.c))
		Look.wtext(self, Look.BODY_BOLD, 14, tr(n.name), at + Vector2(0, -30), Color.WHITE)
		Look.wtext(self, f, 13, tr(n.role), at + Vector2(0, 36), Color("#cfc9ef"))
		if Run.talk_to == n.id:
			Look.wtext(self, f, 13, tr("Press {key} to talk").format({"key": Controls.prompt("interact")}), at + Vector2(0, 52), Color("#ffd76a"))
		# A reward waiting with this person: a gold "!" bobbing over their name.
		if not Quests.ready(n.id).is_empty():
			var by := at + Vector2(0, -60 + sin(Run.time * 4) * 3)
			draw_circle(by, 11, Color("#1b1638"))
			draw_arc(by, 11, 0, TAU, 24, Color("#ffd76a"), 2, true)
			Ink.draw(self, Look.TITLE, 15, "!", by, Color("#ffd76a"))

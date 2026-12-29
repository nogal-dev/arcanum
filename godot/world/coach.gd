class_name Coach
extends Node2D
## Rusk's coaches (v0.169; places, prices and words in CoachData): at the capital's yard, in Hollowmere and in the travellers' fields. For money they
## take you to any other stop in a zone where you have been. Whoever drives says no with a fight behind you, in the middle of something that can't
## be left, with a parcel on your back or with somebody of yours on the ground.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func stop(zone_id: String) -> Dictionary: return CoachData.STOPS.get(zone_id, {})


static func lay(zone: Zone) -> void:
	var s := stop(zone.id)
	if not s.has("coach"): return
	var v := Coach.new()
	v.name = "Coach"
	v.z_index = 1
	v.position = Vector2(s.coach[0], s.coach[1])
	v.rotation_degrees = s.turn
	var pic := Sprite2D.new()
	pic.texture = load("res://assets/road/coach.webp")
	pic.scale = Vector2.ONE * 48.0 / 64.0
	v.add_child(pic)
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	var cs := CollisionShape2D.new()
	var r := RectangleShape2D.new()
	r.size = Vector2(CoachData.SIZE[0], CoachData.SIZE[1])
	cs.shape = r
	b.add_child(cs)
	v.add_child(b)
	zone.add_child(v)


func _draw() -> void:
	var t: Texture2D = load("res://assets/road/coach.webp")
	var size := t.get_size() * 48.0 / 64.0
	var off := Vector2(6, 10).rotated(-rotation)
	if not Shade.tex(self, t, Transform2D(0, off), Rect2(-size / 2, size)): draw_texture_rect(t, Rect2(off - size / 2, size), false, Color(0, 0, 0, Shade.TONE))


## Where they can take you from here: [zone, price], the nearest first.
static func trips() -> Array:
	var from: String = Run.zone.id
	var out := []
	for z in CoachData.STOPS:
		if z == from or not Save.d.get("went", []).has(z) or Karma.barred(z): continue
		var far: int = Karma.roads(from, z)
		out.append([z, CoachData.PRICE[clampi(far, 0, CoachData.PRICE.size() - 1)]])
	out.sort_custom(func(a, b): return a[1] < b[1])
	return out


## Why not now, or "".
static func bars() -> String:
	if Run.fight > 0: return CoachData.FIGHT
	if not Hired.calls().is_empty(): return CoachData.DOWN
	if Adventurers.loaded(): return CoachData.PARCEL
	if Escort.going() or Hired.alone() or Hunts.w.get("lead", false) or Missing.on() and Missing.state() in ["race", "push", "home"] or Seek.leading() or Adventurers.mine("corwen").get("led", false): return CoachData.BUSY
	return ""


static func go(zone_id: String) -> void:
	var s := stop(zone_id)
	Sound.play("creak", Run.P.position, 0, .8)
	Run.P.get_parent().enter_zone(zone_id, Vector2(s.at[0], s.at[1]) + Vector2(0, 46))
	Run.toast(T(CoachData.ARRIVED).format({"name": T(WorldData.ZONES[zone_id].name)}), Color("#cfc9ef"))


# ---------------------------------------------------------------- talk

## Whoever drives says it; Rusk, after what else he has to say (the dialogue window asks).
static func talk(npc: String, d: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if Run.zone == null or stop(Run.zone.id).get("who", "") != npc or d.is_empty() or not d.has("options") or Karma.hostile(Run.zone.id) or d.get("coach", false): return d
	var out := d.duplicate()
	out.options = d.options.duplicate()
	out.options.insert(maxi(0, out.options.size() - 1), {"label": T(CoachData.ASK), "fn": func():
		Run.dialog_next = _where(npc, "", close, reopen)
		reopen.call()})
	return out


static func driver(id: String, close: Callable) -> Dictionary:
	if not id.begins_with("driver_"): return {}
	var a: Array = CoachData.SAY[""]
	return Quests._say(Quests._npc(id), T(a[floori(Run.rand() * a.size()) % a.size()]), [{"label": T("Farewell"), "fn": close}])


static func _where(npc: String, said: String, close: Callable, reopen: Callable) -> Dictionary:
	var n := Quests._npc(npc)
	var no := bars()
	var all := trips()
	var text := T(said if said != "" else no if no != "" else CoachData.NOWHERE if all.is_empty() else CoachData.WHERE).format({"c": Purse.say(Purse.coins())})
	if npc == "carter" and said == "" and no == "" and not all.is_empty(): text = T(CoachData.SAY.carter) + "\n" + text
	var opts := []
	if no == "": for t in all:
		opts.append({"label": T(CoachData.LINE).format({"name": T(WorldData.ZONES[t[0]].name), "c": Purse.say(t[1])}), "fn": func():
			if not Purse.spend(t[1]):
				Run.dialog_next = _where(npc, CoachData.NO_MONEY, close, reopen)
				return reopen.call()
			close.call()
			go(t[0])})
	var box := Quests._say(n, text, opts + [{"label": T(CoachData.NOT_NOW), "fn": close}])
	box.coach = true
	return box

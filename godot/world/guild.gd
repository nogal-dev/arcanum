class_name Guild
## The guild of light (v0.66): its tower standing on the Sunward Rise, who may climb it, and what its people say.
## Numbers and lines in GuildData. Your place in it is Save.d.guild = {"id": "sun", "rank": 0} (rank 0 is the first).

static func T(s: String) -> String: return TranslationServer.translate(s)


## In the Order?
static func member() -> bool: return Save.d.get("guild", {}).get("id", "") == GuildData.ID


## Your rank in it (0 the first), or -1 outside it.
static func rank() -> int: return int(Save.d.guild.get("rank", 0)) if member() else -1


static func rank_name() -> String: return T(GuildData.RANKS[maxi(0, rank())].name)


## Why you may not go up to this floor, or "" if you may.
static func stairs_shut(floor: int) -> String:
	if floor <= 0: return ""
	if not member(): return T(GuildData.STAIRS_SHUT)
	if floor > int(GuildData.RANKS[rank()].floor): return T(GuildData.STAIRS_RANK)
	return ""


static func join() -> void:
	Save.d.guild = {"id": GuildData.ID, "rank": 0, "since": Save.d.played}
	Run.toast(T(GuildData.JOINED), Color("#ffe08a"))
	Save.save()


## The tower, from outside: its picture standing on its site, solid where it should be. Its door is an exit of the zone.
static func lay_tower(zone: Zone) -> void:
	if zone.def.id != GuildData.ZONE or zone.has_node("Tower"): return
	var site: Array = zone.map.layout.sites[GuildData.SITE]
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tower/outside.json"))
	var at := Vector2(site[0], site[1])
	var corner := at - Vector2(data.w, data.h) / 2.0 * TroubleArt.TILE
	var node := Node2D.new()
	node.name = "Tower"
	node.z_index = 1  # over the zone picture, under the people
	var s := Sprite2D.new()
	s.texture = load("res://assets/tower/tower-outside.png")
	s.centered = false
	s.scale = Vector2.ONE * TroubleArt.SCALE
	s.position = corner
	node.add_child(s)
	for k in ["tall", "low"]:
		var b := StaticBody2D.new()
		b.name = k.capitalize()
		b.collision_layer = Zone.L_WALK | (Zone.L_MAGIC if k == "tall" else 0)
		b.collision_mask = 0
		for o in data.solids.tower:
			if o.kind != k: continue
			var cs := CollisionShape2D.new()
			if o.get("shape", "") == "circle":
				var c := CircleShape2D.new()
				c.radius = o.r * TroubleArt.TILE
				cs.shape = c
				cs.position = corner + Vector2(o.cx, o.cy) * TroubleArt.TILE
			else:
				var r := RectangleShape2D.new()
				r.size = Vector2(o.w, o.h) * TroubleArt.TILE
				cs.shape = r
				cs.position = corner + Vector2(o.x + o.w / 2.0, o.y + o.h / 2.0) * TroubleArt.TILE
			b.add_child(cs)
		node.add_child(b)
	zone.add_child(node)


## What the tower's people say (Quests.talk hands them here).
static func talk(npc_id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var bye := [{"label": T("Farewell"), "fn": close}]
	if npc_id == "porter":
		if member(): return Quests._say(n, T(GuildData.PORTER_BACK).format({"rank": rank_name()}), bye)
		if Karma.value() <= GuildData.COLD_AT: return Quests._say(n, T(GuildData.PORTER_COLD), [{"label": T("Leave"), "fn": close}])
		if Karma.value() >= GuildData.JOIN_AT:
			return Quests._say(n, T(GuildData.PORTER_ASK), [
				{"label": T(GuildData.JOIN), "fn": func():
					join()
					reopen.call()},
				{"label": T(GuildData.NOT_YET), "fn": close}])
		return Quests._say(n, T(GuildData.PORTER_OPEN), bye)
	return Quests._say(n, T(GuildData.LINES.get(npc_id, "")), bye, "%s, %s" % [T(n.name), T(n.role).to_lower()])


## Old Maren tells you where the tower is, once, when your karma is bright enough and you are not in the Order.
static func maren_hint(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if member() or Save.d.get("guild_told", false) or Karma.value() < GuildData.JOIN_AT: return {}
	return Quests._say(n, T(GuildData.MAREN_HINT), [{"label": T(GuildData.MAREN_THANKS), "fn": func():
		Save.d.guild_told = true
		Save.save()
		reopen.call()}])

class_name Guild
## The guild of light (v0.66): its tower standing on the Sunward Rise, who may climb it, and what its people say.
## Numbers and lines in GuildData. Your place in it is Save.d.guild = {"id": "sun", "rank": 0} (rank 0 is the first).

static func T(s: String) -> String: return TranslationServer.translate(s)


## In the Order?
static func member() -> bool: return Save.d.get("guild", {}).get("id", "") == GuildData.ID


## Your rank in it (0 the first), or -1 outside it.
static func rank() -> int: return int(Save.d.guild.get("rank", 0)) if member() else -1


static func rank_name() -> String: return T(GuildData.RANKS[maxi(0, rank())].name)


## The Order's cloak on your mage, as a sprite name's ending ("-order1" to "-order3" by rank), or "" when you are not
## in the Order, it keeps your cloak, or you chose not to wear it (the Mirror page).
static func cloak() -> String:
	if not member() or not standing() or not Save.d.guild.get("wear", true): return ""
	return "-order%d" % (rank() + 1)


## Your look changed (joined, rose in rank, the cloak taken or given back).
static func _relook() -> void:
	if Run.P: Run.P.refresh_look()


## Is your karma still the Order's? Below it the Order keeps your cloak and shuts its stairs (v0.66.1).
static func standing() -> bool: return Karma.value() >= GuildData.JOIN_AT


## Why you may not go up to this floor, or "" if you may.
static func stairs_shut(floor: int) -> String:
	if floor <= 0: return ""
	if not member(): return T(GuildData.STAIRS_SHUT)
	if not standing(): return T(GuildData.CLOAK_TAKEN)
	if floor > int(GuildData.RANKS[rank()].floor): return T(GuildData.STAIRS_RANK)
	return ""


## The Order's contracts, as quests given by Master Edric.
static func contracts() -> Array: return WorldData.QUESTS.filter(func(q): return q.get("contract", false))


static func contract_state(id: String) -> String: return Save.d.quests.get(id, {}).get("state", "")


static func contract_on(id: String) -> bool: return contract_state(id) == "active"


static func contracts_done() -> int: return contracts().filter(func(q): return contract_state(q.id) == "done").size()


## A contract's goal met: its reward waits with Edric (as any quest's with its giver).
static func complete(id: String) -> void:
	if not contract_on(id): return
	Save.d.quests[id].state = "ready"
	var q := Quests.def(id)
	Run.toast(T("Quest completed: {name}. Go to {giver} to get your reward.").format({"name": T(q.name), "giver": T(Quests.giver_name(q.giver))}), Color("#ffd76a"), id)
	Save.save()


## The rank your contracts and karma have earned, if higher than yours: the text that tells you, or "".
static func promote() -> String:
	if not member() or not standing(): return ""
	var r := rank()
	while r + 1 < GuildData.RANKS.size():
		var next: Dictionary = GuildData.RANKS[r + 1]
		if contracts_done() < int(next.contracts) or Karma.value() < float(next.karma): break
		r += 1
	if r == rank(): return ""
	Save.d.guild.rank = r
	Save.save()
	_relook()
	Run.toast(T(GuildData.RANKS[r].name), Color("#ffe08a"))
	if r == GuildData.RANKS.size() - 1: return T(GuildData.RANK_MASTER)
	return T(GuildData.RANK_UP).format({"rank": T(GuildData.RANKS[r].name)})


## The cloak: taken when your karma falls below the Order's, given back when it rises (said by the doorkeeper).
static func cloak_word() -> String:
	if not member(): return ""
	var off: bool = Save.d.guild.get("cloak_off", false)
	if not standing() and not off:
		Save.d.guild.cloak_off = true
		Save.save()
		_relook()
		return T(GuildData.CLOAK_TAKEN)
	if not standing(): return T(GuildData.CLOAK_TAKEN)
	if off:
		Save.d.guild.cloak_off = false
		Save.save()
		_relook()
		Run.toast(T(GuildData.CLOAK_BACK), Color("#ffe08a"))
	return ""


## Contract c_rope: is this the chief the Order wants alive? A blow that would kill them leaves them at 1 health, and
## they yield there and then, whatever happened before: the player never has to hold back.
static func spare_chief(e: Enemy) -> bool:
	if e.def.id != "chief" or e.camp == "" or e.yielded != "" or not contract_on("c_rope"): return false
	e.yield_rolled = false
	return true


static func _rope() -> Dictionary: return Save.d.quests.get("c_rope", {})


static func on_bound(e: Enemy) -> void:
	if e.def.id == "chief" and contract_on("c_rope"): _rope().chief = true


## Finishing one who yielded spoils this camp for the contract (another camp, or this one when it comes back, will do).
static func rope_fail() -> void:
	if not contract_on("c_rope") or _rope().get("failed", false): return
	_rope().failed = true
	Run.toast(T(GuildData.WORK_FAIL), Color("#c97060"))


static func on_camp_broken() -> void:
	if not contract_on("c_rope"): return
	var st := _rope()
	if st.get("chief", false) and not st.get("failed", false): complete("c_rope")
	st.chief = false
	st.failed = false


static func on_death(e: Enemy) -> void:
	if e.def.id == "chief" and e.camp != "" and e.yielded != "tied" and contract_on("c_rope"): rope_fail()
	if e.contract != "" and contract_on(e.contract):
		if not Run.E.any(func(o): return o != e and o.contract == e.contract and o.hp > 0): complete(e.contract)


## What a contract sets out in the world when you enter its zone: the great beast's pack on the Rise, the lost page.
static func populate(world: GameWorld, zone_id: String) -> void:
	if zone_id == "rise" and contract_on("c_pack"):
		var at: Array = world.zone.map.layout.clearings[GuildData.PACK_AT]
		var lvl: int = Rules.zone_levels(zone_id)[1] + GuildData.PACK_LVL
		for k in GuildData.PACK.size():
			var a := k * TAU / GuildData.PACK.size()
			var e := Enemy.make(GuildData.PACK[k], Vector2(at[0], at[1]) + Vector2(cos(a), sin(a)) * (0.0 if k == 0 else 70.0), lvl, "elite" if k == 0 else "normal")
			e.contract = "c_pack"
			world.add_creature(e)
	if zone_id == WorldData.QUESTS.filter(func(q): return q.id == "c_page")[0].goal.zone and contract_on("c_page"):
		var p := GuildPage.new()
		p.name = "Page"
		p.position = Vector2(GuildData.PAGE_AT[0], GuildData.PAGE_AT[1])
		world.zone.add_child(p)


static func join() -> void:
	Save.d.guild = {"id": GuildData.ID, "rank": 0, "since": Save.d.played}
	Run.toast(T(GuildData.JOINED), Color("#ffe08a"))
	Save.save()
	_relook()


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
		var cloak := cloak_word()
		if cloak != "": return Quests._say(n, cloak, bye)
		var up := promote()
		if up != "": return Quests._say(n, up, bye)
		if member(): return Quests._say(n, T(GuildData.PORTER_BACK).format({"rank": rank_name()}), bye)
		if Karma.value() <= GuildData.COLD_AT: return Quests._say(n, T(GuildData.PORTER_COLD), [{"label": T("Leave"), "fn": close}])
		if Karma.value() >= GuildData.JOIN_AT:
			return Quests._say(n, T(GuildData.PORTER_ASK), [
				{"label": T(GuildData.JOIN), "fn": func():
					join()
					reopen.call()},
				{"label": T(GuildData.NOT_YET), "fn": close}])
		return Quests._say(n, T(GuildData.PORTER_OPEN), bye)
	if npc_id == GuildData.GIVER: return _edric(n, close, reopen)
	if npc_id == "grandmaster" and rank() == GuildData.RANKS.size() - 1 and not Save.d.guild.get("met_gm", false):
		Save.d.guild.met_gm = true
		Save.save()
		return Quests._say(n, T(GuildData.GM_FIRST), bye)
	return Quests._say(n, T(GuildData.LINES.get(npc_id, "")), bye, "%s, %s" % [T(n.name), T(n.role).to_lower()])


## Master Edric: rewards for contracts done, the one you are on, or the choice of the next.
static func _edric(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Save.d
	if not member(): return Quests._say(n, T(GuildData.NOT_MEMBER), [{"label": T("Farewell"), "fn": close}])
	var rd := Quests.ready(GuildData.GIVER)
	if not rd.is_empty():
		var q: Dictionary = rd[0]
		return Quests._say(n, T(GuildData.WORK_DONE), [{"label": T("Take the reward (+{xp} experience)").format({"xp": q.xp}), "fn": func():
			d.quests[q.id].state = "done"
			d.pinned = d.pinned.filter(func(x): return x != q.id)
			Rules.gain_char_xp(q.xp)
			Karma.shift(GuildData.CONTRACT_KARMA)
			Run.toast(T("Reward: +{xp} experience.").format({"xp": q.xp}), Color("#ffd76a"))
			Save.save()
			var up := promote()
			if up != "":
				Run.dialog_next = Quests._say(n, up, [{"label": T("Farewell"), "fn": close}])
			reopen.call()}])
	var up := promote()
	if up != "": return Quests._say(n, up, [{"label": T("Farewell"), "fn": close}])
	var on := contracts().filter(func(q): return contract_on(q.id))
	if not on.is_empty():
		var q: Dictionary = on[0]
		return Quests._say(n, T(q.desc), [{"label": T("On my way"), "fn": close}])
	var free := contracts().filter(func(q): return contract_state(q.id) == "")
	if free.is_empty(): return Quests._say(n, T(GuildData.WORK_NONE), [{"label": T("Farewell"), "fn": close}])
	var opts := []
	for q in free:
		opts.append({"label": T(q.name), "fn": func():
			Run.dialog_next = Quests._say(n, T(q.desc), [
				{"label": T("Accept"), "fn": func():
					d.quests[q.id] = {"state": "active", "n": 0}
					d.pinned = d.pinned.filter(func(x): return d.quests.has(x) and d.quests[x].state in ["active", "ready"])
					if d.pinned.size() < 3 and not d.pinned.has(q.id): d.pinned.append(q.id)
					Run.toast(T("New quest: {name}.").format({"name": T(q.name)}), Color("#ffd76a"))
					Save.save()
					close.call()},
				{"label": T("Not now"), "fn": close}])
			reopen.call()})
	opts.append({"label": T("Not now"), "fn": close})
	return Quests._say(n, T(GuildData.WORK), opts)


## Old Maren tells you where the tower is, once, when your karma is bright enough and you are not in the Order.
static func maren_hint(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if member() or Save.d.get("guild_told", false) or Karma.value() < GuildData.JOIN_AT: return {}
	return Quests._say(n, T(GuildData.MAREN_HINT), [{"label": T(GuildData.MAREN_THANKS), "fn": func():
		Save.d.guild_told = true
		Save.save()
		reopen.call()}])

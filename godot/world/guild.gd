class_name Guild
## The guilds (v0.66 the Sunward Order, v0.67 the Circle of Ash): who is in which, ranks, cloaks, stairs, contracts and
## what their people say. Each guild's numbers and lines are in its data script (GuildData, AshData), with the same
## names. You are in one at most: Save.d.guild = {"id": "sun" or "ash", "rank": 0, ...} (rank 0 is the first).

static func T(s: String) -> String: return TranslationServer.translate(s)


const IDS := ["sun", "ash"]


static func _data(id: String):
	return AshData if id == "ash" else GuildData


## A guild's data: the one named, or yours (the Order when you are in none).
static func D(id := ""):
	if id == "": id = gid()
	return _data(id)


## The guild you are in, or "".
static func gid() -> String: return Save.d.get("guild", {}).get("id", "")


## In this guild (or in any, with no id)?
static func member(id := "") -> bool: return gid() != "" if id == "" else gid() == id


## Whose people is this? "" for nobody's.
static func of(npc_id: String) -> String:
	for id in IDS:
		if _data(id).PEOPLE.has(npc_id): return id
	return ""


## Your rank in your guild (0 the first), or -1 outside it.
static func rank() -> int: return int(Save.d.guild.get("rank", 0)) if member() else -1


static func rank_name() -> String: return T(D().RANKS[maxi(0, rank())].name)


## How far your karma leans the guild's way (light for the Order, dark for the Circle).
static func lean(id := "") -> float: return Karma.value() * D(id).SIGN


## Is your karma still the guild's? Otherwise it keeps your cloak and shuts its stairs (v0.66.1).
static func standing(id := "") -> bool: return lean(id) >= D(id).JOIN_AT * D(id).SIGN - (RuneData.PROVEN_KARMA if D(id) == GuildData and Runes.proven() else 0.0)


## Your guild's cloak on your mage, as a sprite name's ending ("-order1", "-ash2"...), or "" when you are in no guild,
## it keeps your cloak, you chose not to wear it (the Mirror page), or its art has not come yet.
static func cloak() -> String:
	if not member() or not standing() or not Save.d.guild.get("wear", true): return ""
	return "-%s%d" % [D().CLOAK_ID, rank() + 1] if cloak_art() else ""


## Has the Cartographer drawn your guild's cloaks yet?
static func cloak_art() -> bool: return member() and ResourceLoader.exists("res://assets/people/mage-purple-%s1.png" % D().CLOAK_ID)


## Your look changed (joined, rose in rank, the cloak taken or given back).
static func _relook() -> void:
	if Run.P: Run.P.refresh_look()


## Why you may not go on to this floor of a guild's house, or "" if you may.
static func stairs_shut(floor: int, id := "sun") -> String:
	if floor <= 0: return ""
	var d = D(id)
	if not member(id): return T(d.STAIRS_SHUT)
	if not standing(id): return T(d.CLOAK_TAKEN)
	if floor > int(d.RANKS[rank()].floor): return T(d.STAIRS_RANK)
	return ""


## A guild's contracts, as quests given by its giver.
static func contracts(id := "") -> Array:
	var giver: String = D(id).GIVER
	return WorldData.QUESTS.filter(func(q): return q.get("contract", false) and q.giver == giver)


static func contract_state(id: String) -> String: return Save.d.quests.get(id, {}).get("state", "")


static func contract_on(id: String) -> bool: return contract_state(id) == "active"


static func contracts_done(id := "") -> int: return contracts(id).filter(func(q): return contract_state(q.id) == "done").size()


## A contract's goal met: its reward waits with its giver (as any quest's with its giver).
static func complete(id: String) -> void:
	if not contract_on(id): return
	Save.d.quests[id].state = "ready"
	var q := Quests.def(id)
	Run.toast(T("Quest completed: {name}. Go to {giver} to get your reward.").format({"name": T(q.name), "giver": T(Quests.giver_name(q.giver))}), Color("#ffd76a"), id)
	Save.save()


## The rank your contracts and karma have earned, if higher than yours: the text that tells you, or "".
static func promote() -> String:
	if not member() or not standing(): return ""
	var d = D()
	var r := rank()
	while r + 1 < d.RANKS.size():
		var next: Dictionary = d.RANKS[r + 1]
		if contracts_done() < int(next.contracts) or lean() < float(next.karma) * d.SIGN: break
		r += 1
	if r == rank(): return ""
	Save.d.guild.rank = r
	Save.save()
	_relook()
	Run.toast(T(d.RANKS[r].name), Color("#ffe08a"))
	if r == d.RANKS.size() - 1: return T(d.RANK_MASTER)
	return T(d.RANK_UP).format({"rank": T(d.RANKS[r].name)})


## The cloak: taken when your karma turns from the guild's, given back when it turns again (said by the doorkeeper).
static func cloak_word() -> String:
	if not member(): return ""
	var off: bool = Save.d.guild.get("cloak_off", false)
	if not standing() and not off:
		Save.d.guild.cloak_off = true
		Save.save()
		_relook()
		return T(D().CLOAK_TAKEN)
	if not standing(): return T(D().CLOAK_TAKEN)
	if off:
		Save.d.guild.cloak_off = false
		Save.save()
		_relook()
		Run.toast(T(D().CLOAK_BACK), Color("#ffe08a"))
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
	_unpaid(e)


## The Circle wants this chief dead by your hand: tied up or let go, the camp has to wait until it comes back.
static func _unpaid(e: Enemy) -> void:
	if e.def.id == "chief" and e.camp == AshData.DEBT_CAMP and contract_on("a_debt"): Run.toast(T(AshData.DEBT_FAIL), Color("#c97060"))


## The night in the reeds begins, or is over with the camp still standing: nothing done there counts for c_rope.
static func rope_clear() -> void:
	if contract_on("c_rope"): _rope().merge({"chief": false, "failed": false}, true)


## Finishing one who yielded spoils this camp for the contract (another camp, or this one when it comes back, will do).
static func rope_fail() -> void:
	if not contract_on("c_rope") or _rope().get("failed", false): return
	_rope().failed = true
	Run.toast(T(GuildData.WORK_FAIL), Color("#c97060"))


static func on_camp_broken(camp := "") -> void:
	# the Circle's debt (a_debt): its rival camp broken, with its chief finished by your hand
	if camp == AshData.DEBT_CAMP and contract_on("a_debt") and Save.d.quests.a_debt.get("chief", false): complete("a_debt")
	if contract_on("a_debt"): Save.d.quests.a_debt.chief = false
	if not contract_on("c_rope"): return
	var st := _rope()
	if st.get("chief", false) and not st.get("failed", false): complete("c_rope")
	st.chief = false
	st.failed = false


static func on_death(e: Enemy) -> void:
	if e.def.id == "chief" and e.camp == AshData.DEBT_CAMP and e.yielded != "tied" and contract_on("a_debt"): Save.d.quests.a_debt.chief = true
	if e.def.id == "chief" and e.camp != "" and e.yielded != "tied" and contract_on("c_rope"): rope_fail()
	if e.contract != "" and contract_on(e.contract):
		if not Run.E.any(func(o): return o != e and o.contract == e.contract and o.hp > 0): complete(e.contract)


## What a contract sets out in the world when you enter its zone: the great beast's pack on the Rise, the lost page.
static func populate(world: GameWorld, zone_id: String) -> void:
	fear_check()
	contact_check(world.zone)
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
		p.visibility_layer = GameWorld.LABELS
		p.position = Vector2(GuildData.PAGE_AT[0], GuildData.PAGE_AT[1])
		world.zone.add_child(p)


static func join(id := "sun") -> void:
	Save.d.guild = {"id": id, "rank": 0, "since": Save.d.played}
	Run.toast(T(D(id).JOINED), Color("#ffe08a"))
	Save.save()
	_relook()


## Leave your guild for good: rank and cloak go, contracts already done stay done.
static func leave() -> void:
	var d = D()
	Save.d.guild = {}
	Run.toast(T(d.LEFT), Color("#c9b6a0"))
	Save.save()
	_relook()


## A trouble lost on purpose (razed): the Circle's ashes (a_ashes).
static func on_trouble_razed() -> void: complete("a_ashes")


## What you razed before being asked counts too. (With all six saved it can't be done: docs/torres.md has the contract that
## takes its place, a trouble you start yourself.)
static func ashes_check() -> void:
	if int(Save.d.get("razed", 0)) > 0: complete("a_ashes")


## A place that fears you (a_fear): checked as you go from place to place and when you speak to the Warlock.
static func fear_check() -> void:
	if not contract_on("a_fear"): return
	for z in WorldData.ZONES:
		if Karma.stage(z)[1] in AshData.FEAR:
			complete("a_fear")
			return


## A spared cultist tells you of the hidden way (once).
static func on_spared(e: Enemy) -> void:
	_unpaid(e)
	if e.def.id != "cultist" or way_known(): return
	e.say(T(AshData.CULTIST_HINT))
	know_way()


static func way_known() -> bool: return Save.d.get("ways", {}).has(AshData.WAY)


static func know_way() -> void:
	if not Save.d.has("ways"): Save.d.ways = {}
	Save.d.ways[AshData.WAY] = Save.d.played
	Run.toast(T(AshData.WAY_FOUND), Color("#b9a0d8"))
	Save.save()
	if Run.zone != null and Run.zone.def.id == AshData.REEDS_ZONE: lay_reeds(Run.zone, true)


## The Contact finds you out in the world (not in a safe place) once your karma is dark enough and you are in no guild,
## a few seconds after you arrive. Run.talk_now opens the talk when nothing else is going on.
static func contact_check(zone: Zone) -> void:
	if member() or way_known() or zone.def.get("safe", false) or lean("ash") < AshData.JOIN_AT * AshData.SIGN: return
	Run.talk_now = {"npc": AshData.PORTER, "at": Run.time + 3.0}


## An exit hidden until you know it (the way to Gallows Crag): WorldData exits with "hidden": the way's key.
static func exit_open(ex: Dictionary) -> bool: return not ex.has("hidden") or Save.d.get("ways", {}).has(ex.hidden)


## The guilds' houses seen from outside: the tower on the Sunward Rise (v0.66), the ruined keep on Gallows Crag (v0.67,
## Cartographer v940), each standing on its site and solid where it should be; and the reeds that hide the way south of
## Saltmarsh. Their doors and stairs are exits of the zone.
static func lay_tower(zone: Zone) -> void:
	if zone.def.id == GuildData.ZONE and not zone.has_node("Tower"):
		var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://assets/tower/outside.json"))
		var site: Array = zone.map.layout.sites[GuildData.SITE]
		_scene(zone, "Tower", "res://assets/tower/tower-outside.png", Vector2(site[0], site[1]) - Vector2(data.w, data.h) / 2.0 * TroubleArt.TILE, data.solids.tower)
	if zone.def.id == AshData.ZONE and not zone.has_node("Keep"):
		var keep: Dictionary = _ash().keep
		var site: Array = zone.map.layout.sites[AshData.SITE]
		_scene(zone, "Keep", "res://assets/ash/keep.png", Vector2(site[0], site[1]) - Vector2(keep.w, keep.h) / 2.0 * TroubleArt.TILE, keep.solids.ruin)
	if zone.def.id == AshData.REEDS_ZONE: lay_reeds(zone)


static func _ash() -> Dictionary: return JSON.parse_string(FileAccess.get_file_as_string("res://assets/ash/ash.json"))


## The reeds on the hidden way: closed (and solid) until you know the way, parted after. Shown parting a moment when you
## learn it while there.
static func lay_reeds(zone: Zone, parting := false) -> void:
	if zone.has_node("Reeds"): zone.get_node("Reeds").free()
	var stage := "closed" if not way_known() else ("parting" if parting else "open")
	var r: Dictionary = _ash().reeds[stage]
	var at := Vector2(AshData.REEDS_AT[0], AshData.REEDS_AT[1])
	_scene(zone, "Reeds", "res://assets/ash/reeds-%s.png" % stage, at - Vector2(r.w, r.h) / 2.0 * TroubleArt.TILE, r.solids[stage])
	if parting:
		var ref: WeakRef = weakref(zone)
		zone.get_tree().create_timer(.5).timeout.connect(func():
			var z = ref.get_ref()
			if z != null and z.is_inside_tree(): lay_reeds(z))


## A picture laid on the zone at corner, with its solids (in squares from the corner; tall ones stop magic too).
static func _scene(zone: Zone, node_name: String, tex: String, corner: Vector2, solids: Array) -> void:
	var node := Node2D.new()
	node.name = node_name
	node.z_index = 1  # over the zone picture, under the people
	var s := Sprite2D.new()
	s.texture = load(tex)
	s.centered = false
	s.scale = Vector2.ONE * TroubleArt.SCALE
	# the Cartographer's stamps leave half a square of margin around the scene; its solids count from the scene itself
	s.position = corner - Vector2.ONE * TroubleArt.TILE / 2.0
	node.add_child(s)
	for k in ["tall", "low"]:
		var b := StaticBody2D.new()
		b.name = k.capitalize()
		b.collision_layer = Zone.L_WALK | (Zone.L_MAGIC if k == "tall" else 0)
		b.collision_mask = 0
		for o in solids:
			if o.kind != k: continue
			var cs := CollisionShape2D.new()
			if o.get("shape", "") == "circle" or o.has("r"):
				var c := CircleShape2D.new()
				c.radius = o.r * TroubleArt.TILE
				cs.shape = c
				cs.position = corner + Vector2(o.get("cx", o.get("x", 0)), o.get("cy", o.get("y", 0))) * TroubleArt.TILE
			else:
				var r := RectangleShape2D.new()
				r.size = Vector2(o.w, o.h) * TroubleArt.TILE
				cs.shape = r
				cs.position = corner + Vector2(o.x + o.w / 2.0, o.y + o.h / 2.0) * TroubleArt.TILE
			b.add_child(cs)
		node.add_child(b)
	zone.add_child(node)


## What a guild's people say (Quests.talk hands them here).
static func talk(npc_id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var rt := Runes.talk(npc_id, n, close, reopen)  # a rune you can't read yet (v0.69)
	if not rt.is_empty(): return rt
	var id := of(npc_id)
	var d = D(id)
	var bye := [{"label": T("Farewell"), "fn": close}]
	if npc_id == AshData.PORTER and not member() and not way_known():
		return Quests._say(n, T(AshData.LETTER), [{"label": T(AshData.LETTER_TAKE), "fn": func():
			People.add(AshData.PORTER, "letter")
			know_way()
			close.call()}])
	if npc_id == d.PORTER:
		if member() and not member(id): return Quests._say(n, T(d.OTHER), [{"label": T("Leave"), "fn": close}])
		var cloak := cloak_word()
		if cloak != "": return Quests._say(n, cloak, _leave_opt(n, close, reopen) + bye)
		var up := promote()
		if up != "": return Quests._say(n, up, bye)
		if member(): return Quests._say(n, T(d.PORTER_BACK).format({"rank": rank_name()}), _leave_opt(n, close, reopen) + bye)
		if lean(id) <= d.COLD_AT * d.SIGN: return Quests._say(n, T(d.PORTER_COLD), [{"label": T("Leave"), "fn": close}])
		if standing(id):
			return Quests._say(n, T(d.PORTER_ASK), [
				{"label": T(d.JOIN), "fn": func():
					join(id)
					reopen.call()},
				{"label": T(d.NOT_YET), "fn": close}])
		return Quests._say(n, T(d.PORTER_OPEN), bye)
	if npc_id == d.GIVER: return _giver(id, n, close, reopen)
	if npc_id == d.GM and member(id) and rank() == d.RANKS.size() - 1 and not Save.d.guild.get("met_gm", false):
		Save.d.guild.met_gm = true
		Save.save()
		return Quests._say(n, T(d.GM_FIRST), bye)
	return Quests._say(n, T(d.LINES.get(npc_id, "")), bye, "%s, %s" % [T(n.name), T(n.role).to_lower()])


## The doorkeeper lets you leave your guild, after asking once more.
static func _leave_opt(n: Dictionary, close: Callable, reopen: Callable) -> Array:
	var d = D()
	return [{"label": T(d.LEAVE), "fn": func():
		Run.dialog_next = Quests._say(n, T(d.LEAVE_ASK), [
			{"label": T(d.LEAVE_YES), "fn": func():
				leave()
				close.call()},
			{"label": T("Not now"), "fn": close}])
		reopen.call()}]


## A guild's giver (Master Edric, the Warlock): rewards for contracts done, the one you are on, or the choice of the next.
static func _giver(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Save.d
	var g = D(id)
	if not member(id): return Quests._say(n, T(g.NOT_MEMBER), [{"label": T("Farewell"), "fn": close}])
	if id == "ash":
		fear_check()
		ashes_check()
	var rd := Quests.ready(g.GIVER)
	if not rd.is_empty():
		var q: Dictionary = rd[0]
		return Quests._say(n, T(g.WORK_DONE), [{"label": T("Take the reward (+{xp} experience)").format({"xp": q.xp}), "fn": func():
			d.quests[q.id].state = "done"
			d.pinned = d.pinned.filter(func(x): return x != q.id)
			Rules.gain_char_xp(q.xp)
			Karma.shift(g.CONTRACT_KARMA)
			Run.toast(T("Reward: +{xp} experience.").format({"xp": q.xp}), Color("#ffd76a"))
			Save.save()
			var up := promote()
			if up != "":
				Run.dialog_next = Quests._say(n, up, [{"label": T("Farewell"), "fn": close}])
			reopen.call()}])
	var up := promote()
	if up != "": return Quests._say(n, up, [{"label": T("Farewell"), "fn": close}])
	var on := contracts(id).filter(func(q): return contract_on(q.id))
	if not on.is_empty():
		var q: Dictionary = on[0]
		return Quests._say(n, T(q.desc), [{"label": T("On my way"), "fn": close}])
	var free := contracts(id).filter(func(q): return contract_state(q.id) == "")
	if free.is_empty(): return Quests._say(n, T(g.WORK_NONE), [{"label": T("Farewell"), "fn": close}])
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
					if id == "ash":
						fear_check()
						ashes_check()
					close.call()},
				{"label": T("Not now"), "fn": close}])
			reopen.call()})
	opts.append({"label": T("Not now"), "fn": close})
	return Quests._say(n, T(g.WORK), opts)


## Old Maren tells you where the tower is, once, when your karma is bright enough and you are not in the Order.
static func maren_hint(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if member() or Save.d.get("guild_told", false) or not standing("sun"): return {}
	return Quests._say(n, T(GuildData.MAREN_HINT), [{"label": T(GuildData.MAREN_THANKS), "fn": func():
		Save.d.guild_told = true
		Save.save()
		reopen.call()}])

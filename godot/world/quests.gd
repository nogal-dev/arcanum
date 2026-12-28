class_name Quests
## Quests and what people say (quests.ts in the browser): kills counted toward quests, rewards handed in to their
## giver, Warden Tobin's quests, Old Maren's lessons, and the villagers' lines. A dialogue is a dictionary:
## {name, role, c, text, options: [{label, fn}]}; the dialogue window (ui/dialog.gd) shows it.

static func T(s: String) -> String: return TranslationServer.translate(s)


## A creature fell: count it toward active quests (questKill).
static func kill(e: Enemy) -> void:
	for q in WorldData.QUESTS:
		var st = Save.d.quests.get(q.id)
		if st == null or st.state != "active" or q.goal.kind not in ["kills", "boss"]: continue
		var has := func(v, x: String) -> bool: return v.has(x) if v is Array else v == x
		if q.goal.kind == "kills" and has.call(q.goal.zone, Save.d.zone): st.n += 1
		# A boss goal can name several bosses: any one of them, or n different ones.
		if q.goal.kind == "boss":
			count(q, e.def.id)
			continue
		var target: int = q.goal.n
		if st.n >= target:
			_finished(q)


## One of the guardians a quest asks for has fallen.
static func count(q: Dictionary, boss: String) -> void:
	var st: Dictionary = Save.d.quests[q.id]
	if q.goal.kind != "boss" or not (q.goal.enemy.has(boss) if q.goal.enemy is Array else q.goal.enemy == boss): return
	var got: Array = st.get("got", [])
	if not got.has(boss): got.append(boss)
	st.got = got
	st.n = got.size()
	if st.n >= int(q.goal.get("n", 1)): _finished(q)


## Finished: the reward waits with whoever gave the quest.
static func _finished(q: Dictionary) -> void:
	Save.d.quests[q.id].state = "ready"
	Run.toast(T("Quest completed: {name}. Go to {giver} to get your reward.").format({"name": T(q.name), "giver": T(giver_name(q.giver))}), Color("#ffd76a"), q.id)
	Save.save()


static func def(id: String) -> Dictionary:
	for q in WorldData.QUESTS:
		if q.id == id: return q
	return {}


## The name of the person who gives a quest (a villager in Hollowmere).
## Who has something for you at the end: not always who asked (the drowned bell, v0.128).
static func payer(q: Dictionary) -> String: return "marshal" if q.id == AdventurerData.QUEST and Adventurers.mine(AdventurerData.RISE).get("state", "") == "back" else "wystan" if q.id == KnellData.QUEST and Knell.end() == "village" else Spill.payer() if q.id == SpillData.QUEST else q.giver


static func giver_name(id: String) -> String:
	var n := _npc(id)
	return n.name if not n.is_empty() else id


## Finished quests whose reward is waiting, for one giver or for all.
static func ready(giver := "") -> Array:
	return WorldData.QUESTS.filter(func(q): return Save.d.quests.has(q.id) and Save.d.quests[q.id].state == "ready" and (giver == "" or payer(q) == giver))


## What a quest asks of you now: a quest with steps says the one you are on (v0.96).
static func asks(q: Dictionary) -> String:
	if q.goal.kind in ["work", "zone"] and Save.d.quests.get(q.id, {}).get("state", "") in ["active", "ready"]: return Commission.now(q.id)
	return Lamps.now() if q.goal.kind == "lamps" and Save.d.quests.get(q.id, {}).get("state", "") in ["active", "ready"] else q.desc


static func progress(id: String) -> String:
	var q := def(id)
	var st = Save.d.quests.get(id)
	if st == null: return ""
	if q.goal.kind == "kills": return "%d/%d" % [mini(st.n, q.goal.n), q.goal.n]
	if int(q.goal.get("n", 1)) > 1: return "%d/%d" % [mini(st.n, q.goal.n), q.goal.n]
	return T("done") if st.state == "done" else T("not yet")


static func _set_level(id: String, L: int) -> void:
	Save.d.xp[id] = maxf(Save.d.xp[id], Rules.xp_for_level(id, L) + .01)
	Rules.invalidate()


## Someone by id, in any zone (most live in Hollowmere; Corbin waits by his cart in the Saltmarsh).
static func _npc(id: String) -> Dictionary:
	# (some are in one place on some days and in another on others: here comes first)
	if Run.zone != null: for n in Run.zone.def.get("npcs", []): if n.id == id: return n
	for z in WorldData.ZONES.values():
		for n in z.get("npcs", []):
			if n.id == id: return n
	return Adventurers.npc(id)


static func _say(npc: Dictionary, text: String, options: Array, name := "") -> Dictionary:
	var said := {"name": name if name != "" else T(npc.name), "role": T(npc.role), "c": npc.c, "text": text, "options": options}
	if npc.has("portrait"): said.portrait = npc.portrait
	return said


## What a villager says, and what you can answer (talk). close() ends the talk, reopen() shows it again.
static func talk(npc_id: String, close: Callable, reopen: Callable) -> Dictionary:
	if not Run.dialog_next.is_empty():
		var next := Run.dialog_next
		Run.dialog_next = {}
		return next
	if npc_id == "foe" or npc_id == "night:rook":
		var rook := OpenDoorTalk.rook(npc_id, close, reopen)
		return rook if not rook.is_empty() else Bandits.talk(close)
	if npc_id == "lamps:grate": return Lamps.under(close)
	if npc_id == "hush:seal": return HushTalk.seal(close)
	if npc_id == "home:bell": return Homes.rope(close)
	if npc_id == "rime:den": return RimeSecrets.den(close, reopen)
	if npc_id == "missing:sled": return MissingTalk.sled(close, reopen)
	if npc_id == "hired:talk": return Hired.talk(close)
	var driver := Coach.driver(npc_id, close)
	if not driver.is_empty(): return driver
	var guild := AdventurerTalk.talk(npc_id, close, reopen)
	if not guild.is_empty(): return guild
	var n := _npc(npc_id)
	if npc_id == "gerda": return QuarrySecrets.talk(n, close, reopen)
	var storm := Storm.talk(npc_id, n, close, reopen)
	if not storm.is_empty(): return storm
	var race := Sled.talk(npc_id, n, close, reopen)
	if not race.is_empty(): return race
	var gale := GaleSecrets.talk(npc_id, n, close, reopen)
	if not gale.is_empty(): return gale
	var sky := Skies.talk(npc_id, n, close, reopen)
	if not sky.is_empty(): return sky
	var tower := BeaconTalk.talk(npc_id, n, close, reopen)
	if not tower.is_empty(): return tower
	var sea := SurgeTalk.talk(npc_id, n, close, reopen)
	if not sea.is_empty(): return sea
	var vale := AshSecrets.talk(npc_id, n, close, reopen)
	if not vale.is_empty(): return vale
	var porter := PorterTalk.talk(npc_id, n, close, reopen)
	if not porter.is_empty(): return porter
	var spill := SpillTalk.talk(npc_id, n, close, reopen)
	if not spill.is_empty(): return spill
	var favour := FavourTalk.talk(npc_id, n, close, reopen)
	if not favour.is_empty(): return favour
	var props := PropsTalk.talk(npc_id, n, close, reopen)
	if not props.is_empty(): return props
	var missing := MissingTalk.talk(npc_id, n, close, reopen)
	if not missing.is_empty(): return missing
	var thaw := ThawTalk.talk(npc_id, n, close, reopen)
	if not thaw.is_empty(): return thaw
	var drop := DropTalk.talk(npc_id, n, close, reopen)
	if not drop.is_empty(): return drop
	var smoke := SmokeTalk.talk(npc_id, n, close, reopen)
	if not smoke.is_empty(): return smoke
	var nest := Nest.talk(npc_id, n, close, reopen)
	if not nest.is_empty(): return nest
	var calma := Calma.talk(npc_id, n, close, reopen)
	if not calma.is_empty(): return calma
	var bird := Chick.talk(npc_id, n, close, reopen)
	if not bird.is_empty(): return bird
	var camp := CampTalk.talk(npc_id, n, close, reopen)
	if not camp.is_empty(): return camp
	var lava := FlowTalk.talk(npc_id, n, close, reopen)
	if not lava.is_empty(): return lava
	var crab := Hermit.talk(npc_id, n, close, reopen)
	if not crab.is_empty(): return crab
	var drowned := KnellTalk.talk(npc_id, n, close, reopen)
	if not drowned.is_empty(): return drowned
	var ice := WitchTalk.talk(npc_id, n, close, reopen)
	if not ice.is_empty(): return ice
	var reeds := ReedTalk.talk(npc_id, n, close, reopen)
	if not reeds.is_empty(): return reeds
	var road := SinkingTalk.talk(npc_id, n, close, reopen)
	if not road.is_empty(): return road
	var sill := SillTalk.talk(npc_id, n, close, reopen)
	if not sill.is_empty(): return sill
	var three := SigneTalk.talk(npc_id, n, close, reopen)
	if not three.is_empty(): return three
	var pile := ColossusTalk.talk(npc_id, n, close, reopen)
	if not pile.is_empty(): return pile
	var door := OpenDoorTalk.talk(npc_id, n, close, reopen)
	if not door.is_empty(): return door
	var quarry := QuarryTalk.talk(npc_id, n, close, reopen)
	if not quarry.is_empty(): return quarry
	var hush := HushTalk.talk(npc_id, n, close, reopen)
	if not hush.is_empty(): return hush
	var up := Homes.talk(npc_id, n, close)
	if not up.is_empty(): return up
	var lamp := Lamps.talk(npc_id, n, close, reopen)
	if not lamp.is_empty(): return lamp
	var work := Commission.talk(npc_id, n, close, reopen)
	if not work.is_empty(): return work
	if Guild.of(npc_id) != "": return Guild.talk(npc_id, n, close, reopen)
	var d := Save.d
	if npc_id == "tobin":
		var rd := ready("tobin")
		if not rd.is_empty():
			var q: Dictionary = rd[0]
			return _say(n, T("{name}: well done. The valley owes you. Here is what I promised.").format({"name": T(q.name)}),
				[{"label": T("Take the reward (+{xp} experience)").format({"xp": q.xp}), "fn": func():
					d.quests[q.id].state = "done"
					d.pinned = d.pinned.filter(func(x): return x != q.id)
					Rules.gain_char_xp(q.xp)
					Run.toast(T("Reward: +{xp} experience.").format({"xp": q.xp}) + (" " + T(q.reward) if q.has("reward") else ""), Color("#ffd76a"))
					Save.save()
					reopen.call()}])
		var active = null
		var next = null
		for q in WorldData.QUESTS:
			if q.giver != "tobin": continue
			var st = d.quests.get(q.id)
			if active == null and st != null and st.state == "active": active = q
			if next == null and st == null and (not q.has("requires") or (d.quests.has(q.requires) and d.quests[q.requires].state == "done")): next = q
		if active: return _say(n, T(active.desc) + " " + T("Progress: {p}.").format({"p": progress(active.id)}), [{"label": T("On my way"), "fn": close}])
		# once bad word has reached the village, no new work for you (what you already finished is still paid)
		if next and Karma.hostile(d.zone): return _say(n, T(KarmaData.TOBIN_COLD), [{"label": T("Leave"), "fn": close}])
		if next:
			# a village that knows both sides of you still gives you work, warily
			return _say(n, (T(KarmaData.TOBIN_WARY) + " " if Karma.wary(d.zone) else "") + T(next.name) + ". " + T(next.desc) + (" " + T(next.reward) if next.has("reward") else ""), [
				{"label": T("Accept"), "fn": func():
					d.quests[next.id] = {"state": "active", "n": 0}
					if Colossus.state() in ["over", "done"]: count(next, "colossus")      # (it won't get up again to be beaten)
					d.pinned = d.pinned.filter(func(x): return d.quests.has(x) and d.quests[x].state in ["active", "ready"])
					if d.pinned.size() < 3 and not d.pinned.has(next.id): d.pinned.append(next.id)
					Run.toast(T("New quest: {name}.").format({"name": T(next.name)}), Color("#ffd76a"))
					Save.save()
					close.call()},
				{"label": T("Not now"), "fn": close}])
		return _say(n, T("You have done more for this valley than I could ask. Out there, it all grows wilder with every dungeon that falls; take care."), [{"label": T("Farewell"), "fn": close}])
	# People remember the troubles you dealt with: thanks, a memory of how, or a door slammed in your face.
	# Old Maren sends a mage who leans toward the light to the Sunward Tower (once).
	if npc_id == "maren" and not Karma.hostile(d.zone):
		var rh := Runes.talk(npc_id, n, close, reopen)
		if not rh.is_empty(): return rh
		var hint := Guild.maren_hint(n, close, reopen)
		if not hint.is_empty(): return hint
	var mem := Troubles.talk(npc_id)
	if not mem.is_empty():
		var nm := T("{name}, shouting from the door").format({"name": T(n.name)}) if mem.refuse else "%s, %s" % [T(n.name), T(n.role).to_lower()]
		return _say(n, mem.text, [{"label": T("Leave") if mem.refuse else T("Farewell"), "fn": close}], nm)
	# What the village has heard of you: cold shoulders, the guard, the alarm; or a warm word.
	var said := Karma.remark(d.zone, npc_id)
	var hostile := Karma.hostile(d.zone)
	if npc_id == "maren" and hostile: return _say(n, T(KarmaData.MAREN_COLD), [{"label": T("Leave"), "fn": close}])
	# Those who remember you give you something for the road now and then (rest: double mastery and experience for a while).
	var gifts: Dictionary = d.get("gifts", {})
	if Karma.stage(d.zone)[1] in ["remembered", "famous"] and Run.rand() < KarmaData.GIFT_CHANCE and d.played - float(gifts.get(npc_id, -1e9)) > KarmaData.DAY:
		gifts[npc_id] = d.played
		d.gifts = gifts
		d.rested = minf(Rules.RESTED_CAP, d.rested + KarmaData.GIFT_REST)
		Run.toast(T("{name} gives you something for the road: double mastery and experience for {m} minutes.").format({"name": T(n.name), "m": roundi(d.rested / 60)}), Color("#ffe9a8"))
		var g: Array = KarmaData.GIFT_LINES
		return _say(n, T(g[floori(Run.rand() * g.size()) % g.size()]), [{"label": T("Thank you"), "fn": close}], "%s, %s" % [T(n.name), T(n.role).to_lower()])
	# news worth going to look at comes before small talk (docs/rumores.md)
	var news := "" if hostile else Rumours.line_from(npc_id)
	if news != "": return _say(n, T(news), [{"label": T("Farewell"), "fn": close}], "%s, %s" % [T(n.name), T(n.role).to_lower()])
	if said != "" and (hostile or Run.rand() < .5):
		return _say(n, said, [{"label": T("Leave") if hostile else T("Farewell"), "fn": close}], "%s, %s" % [T(n.name), T(n.role).to_lower()])
	if WorldData.VILLAGER_LINES.has(npc_id):
		var lines: Array = WorldData.VILLAGER_LINES[npc_id]
		return _say(n, T(lines[floori(Run.rand() * lines.size()) % lines.size()]), [{"label": T("Farewell"), "fn": close}], "%s, %s" % [T(n.name), T(n.role).to_lower()])
	# Old Maren teaches forms and, after any road guardian falls (quest 2), a second element.
	var opts := []
	for id in ["nova", "lance", "shield"]:
		if Rules.unlocked(id) or d.lessons.has(id) or Rules.level_of("orb") < 5: continue
		var fname: String = MagicData.FORMS[id].name
		opts.append({"label": T("Learn the {form} form").format({"form": T(fname).to_lower()}), "fn": func():
			_set_level(id, 3)
			d.lessons.append(id)
			Run.toast(T("Maren taught you {form}. Put it in a spell slot from the spellbook (T).").format({"form": T(fname)}), Color("#b9a8ff"))
			Save.save()
			reopen.call()})
	if not d.seals.is_empty() and not Rules.unlocked("channel") and not d.lessons.has("channel"):
		opts.append({"label": T("Learn to channel"), "fn": func():
			_set_level("channel", 3)
			d.lessons.append("channel")
			if not d.seen.has("channel"): d.seen.append("channel")
			Rules.invalidate()
			Run.toast(T("Maren taught you Channel: hold the button and the spell keeps flowing while your mana lasts."), Color("#b9a8ff"))
			Save.save()
			reopen.call()})
	if d.quests.has("q2") and d.quests.q2.state == "done" and not d.lessons.has("element"):
		for el in MagicData.BASE_ELS:
			if Rules.unlocked(el): continue
			var ename: String = MagicData.ELEMENTS[el].name
			opts.append({"label": T("Learn {el}").format({"el": T(ename)}), "fn": func():
				_set_level(el, 1)
				d.lessons.append("element")
				Run.toast(T("Maren taught you {el}.").format({"el": T(ename)}), Color(MagicData.ELEMENTS[el].c))
				Save.save()
				reopen.call()})
	var text: String
	if not opts.is_empty() and Karma.wary(d.zone): text = T(KarmaData.MAREN_WARY) + " " + T("What would you learn?")
	elif not opts.is_empty(): text = T("Magic is learned by using it and by facing it. But an old woman can save you some bruises. What would you learn?")
	elif Rules.level_of("orb") < 5 and d.lessons.is_empty(): text = T("Come back when your orb reaches mastery 5, and I will show you new shapes for your magic. Or learn them the hard way: let the creatures out there show you.")
	else: text = T("Go and use what you know. Enemies who use other magic will teach you more than I can.")
	# her own first lesson, if you ask: what your element does to a creature made of it (docs/naturalezas.md)
	if NatureData.TALES.has(d.get("first", "")): opts.append({"label": T(NatureData.ASK_MAREN), "fn": func():
		People.add("maren", "tale")
		Run.dialog_next = _say(n, T(NatureData.TALES[d.first]), [{"label": T("Farewell"), "fn": close}])
		reopen.call()})
	opts.append({"label": T("Farewell"), "fn": close})
	return _say(n, text, opts)

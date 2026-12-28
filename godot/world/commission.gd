class_name Commission
## What the workshops' commissions share (docs/capital-talleres.md): each is a quest of the kind "work", given by its
## master, and at the end the master teaches you one level of its form, once.

static func T(s: String) -> String: return TranslationServer.translate(s)


## What each asks of you now, for the Journal and the pinned card.
static func now(id: String) -> String:
	match id:
		GlassData.QUEST: return Glassworks.now()
		ProofData.QUEST: return Proving.now()
		WireData.QUEST: return Wireworks.now()
		KilnData.QUEST: return Kilns.now()
		HushData.QUEST: return Hush.now()
		QuarryData.QUEST: return Quarry.now()
		DoorData.QUEST: return OpenDoor.now()
		ColossusData.QUEST: return Colossus.now()
		SigneData.QUEST: return Signe.now()
		SillData.QUEST: return Sill.now()
		SinkingData.QUEST: return Sinking.now()
		ReedData.QUEST: return ReedNight.now()
		WitchData.QUEST: return Witch.now()
		BeaconData.QUEST: return Beacon.now()
		KnellData.QUEST: return Knell.now()
		SurgeData.QUEST: return Surge.now()
		HermitData.QUEST: return Hermit.now()
		FlowData.QUEST: return Flow.now()
		SpoutData.QUEST: return Spout.now()
		ChickData.QUEST: return Chick.now()
		KiteData.QUEST: return Kite.now()
		SledData.QUEST: return Sled.now()
		NestData.QUEST: return Nest.now()
		StormData.QUEST: return Storm.now()
		SmokeData.QUEST: return Smoke.now()
		"wallwork", "pasture": return Favour.now()
		SpillData.QUEST: return Spill.now()
		PorterData.QUEST: return Porter.now()
		HerdData.QUEST: return Herd.now()
		DropData.QUEST: return Drop.now()
		ThawData.QUEST: return Thaw.now()
		MissingData.QUEST: return Missing.now()
		PropsData.QUEST: return Props.now()
		AdventurerData.BADGE, AdventurerData.QUEST: return Adventurers.now(id)
	return Foundry.now()


## What you have found out about it, for its page (docs/notas-mision.md): [[text, settled], ...].
static func notes(id: String) -> Array: return Drop.notes() if id == DropData.QUEST else Thaw.notes() if id == ThawData.QUEST else Missing.notes() if id == MissingData.QUEST else Props.notes() if id == PropsData.QUEST else Adventurers.notes(id)


## Where someone stands while there is work, and which way they look at it; null when they are at their usual place.
static func home(id: String) -> Variant:
	var at = Hush.home(id)      # (the whole quarter's quest comes before anyone's work)
	if at == null: at = Foundry.home(id)
	if at == null: at = Glassworks.home(id)
	if at == null: at = Proving.home(id)
	if at == null: at = Wireworks.home(id)
	if at == null: at = Sill.home(id)
	return at if at != null else Kilns.home(id)
static func facing(id: String) -> Variant:
	var a = Hush.facing(id)
	if a == null: a = Foundry.facing(id)
	if a == null: a = Glassworks.facing(id)
	if a == null: a = Proving.facing(id)
	if a == null: a = Wireworks.facing(id)
	if a == null: a = Sill.facing(id)
	return a if a != null else Kilns.facing(id)
## Whether they are at it right now, and not on their way or talking to you.
static func busy(id: String) -> bool:
	var at = home(id)
	return at != null and Run.people.has(id) and Run.people[id].at.distance_to(at) < 6 and Run.talk_to != id


## Both arms of someone at work, out to what they have hold of (their pictures have none). Drawn by the place, under them.
## reach: how far in front of them it is; roll: how much further one hand is than the other.
static func arms(ci: CanvasItem, id: String, reach: float, sleeve: Color, roll := 0.0) -> void:
	if not busy(id): return
	var f := Vector2.from_angle(facing(id))
	for s in [-1, 1]:
		var n: Vector2 = f.orthogonal() * s
		var a: Vector2 = Run.people[id].at + n * 11 - f
		var b: Vector2 = Run.people[id].at + n * 8 + f * (reach + roll * s)
		ci.draw_line(a, b, Color("#15131a"), 9)
		ci.draw_circle(b, 4.7, Color("#15131a"))
		ci.draw_line(a, b - f * 4, sleeve, 5.6)
		ci.draw_circle(b, 3.1, Color("#efb98a"))


static func talk(npc: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var said := Foundry.talk(npc, n, close, reopen)
	if said.is_empty(): said = Glassworks.talk(npc, n, close, reopen)
	if said.is_empty(): said = Proving.talk(npc, n, close, reopen)
	if said.is_empty(): said = Wireworks.talk(npc, n, close, reopen)
	return said if not said.is_empty() else Kilns.talk(npc, n, close, reopen)


## What they say once the work is done: what came of it, or something of their own.
static func chat(npc: String, after: Array) -> String:
	var lines: Array = after + WorldData.VILLAGER_LINES.get(npc, []).filter(func(x): return not after.has(x))
	return T(lines[floori(Run.rand() * lines.size()) % lines.size()])


static func start(id: String) -> void:
	Save.d.quests[id] = {"state": "active", "n": 0}
	var pins: Array = Save.d.pinned.filter(func(x): return Save.d.quests.has(x) and Save.d.quests[x].state in ["active", "ready"])
	if pins.size() < 3 and not pins.has(id): pins.append(id)
	Save.d.pinned = pins
	Run.toast(T("New quest: {name}.").format({"name": T(Quests.def(id).name)}), Color("#ffd76a"))
	Save.save()


## The work is done: its reward waits with whoever asked for it.
static func ready(id: String) -> void:
	Save.d.quests[id].state = "ready"
	Run.toast(T("Quest completed: {name}. Go to {giver} to get your reward.").format({"name": T(Quests.def(id).name), "giver": T(Quests.giver_name(Quests.def(id).giver))}), Color("#ffd76a"), id)
	Save.save()


static func finish(id: String, form: String, said: String) -> void:
	var q := Quests.def(id)
	Save.d.quests[id].state = "done"
	Save.d.pinned = Save.d.pinned.filter(func(x): return x != id)
	Rules.gain_char_xp(q.xp)
	# one more level of the form, whatever level it has (a workshop teaches once)
	var lv := Rules.level_of(form)
	var top := Rules.cum_of(form).size() - 1
	if lv < top:
		Save.d.xp[form] = maxf(Save.d.xp[form], Rules.cum_of(form)[mini(lv + 1, top)] - .01)
		Rules.gain(form, .02, false)
	Karma.word("workshops", "good", LampData.WORD.done)
	Run.toast(T(said), Color("#ffd76a"))
	Run.toast(T("Reward: +{xp} experience.").format({"xp": q.xp}), Color("#ffd76a"))
	Save.save()


## Someone says a line where they stand.
static func say(id: String, line: String) -> void:
	if not Run.people.has(id): return
	Run.people[id].bark = Run.time
	Run.people[id].say = T(line)
	Run.people[id].say_t = KarmaData.BARK_SECS


## Nit, the boy of the lamps, works in the quarter afterwards: with Ilvo if you spoke up for him, sweeping for Ottar if you
## said it was him, and nowhere if you kept quiet. Is he away from this place?
static func absent(npc: String, zone: Zone) -> bool:
	var nit: String = Lamps._d().nit if Lamps.state() == "done" else ""
	if zone.id == "glass": return nit != "free" if npc == "urchin" else nit == "free" if npc == "glass_girl" else false
	return zone.id == "foundry" and npc == "urchin" and nit != "accused"

class_name Purse
## Your money and your potions (numbers, words and places in PurseData). Kept in Save.d.purse: coins; life and mana, the kinds of
## potion you carry; paid, the quests that have paid you; thanked, the troubles whose people have offered you something; stock,
## what each seller has sold you, and since when; drunk: you have had a potion.

const POTS := ["life", "mana"]

static var wait := 0.0         # until you can drink again
static var _heal := {}         # what the last health potion is still giving: {left, rate}
static var _look := 0.0
## The purse on the screen for a moment after it changes: how long, and how much came or went.
static var shown := 0.0
static var change := 0


static func T(s: String) -> String: return TranslationServer.translate(s)


static func _d() -> Dictionary:
	if not Save.d.get("purse") is Dictionary: Save.d.purse = {}
	var d: Dictionary = Save.d.purse
	if not d.has("coins"): d.merge({"coins": 0, "life": [], "mana": [], "paid": [], "thanked": [], "stock": {}, "drunk": false})
	return d


static func coins() -> int: return int(_d().coins)
## An amount in words.
static func say(n: int) -> String: return T(PurseData.ONE) if n == 1 else T(PurseData.MANY).format({"n": n})
## Have you ever had a potion? (Until then there is nothing of them on the screen.)
static func any() -> bool: return Save.d.get("purse") is Dictionary and _d().drunk


static func gain(n: int, text := PurseData.FOUND) -> void:
	if n <= 0: return
	_d().coins = coins() + n
	_show(n)
	Sound.play("coins")
	Run.toast(T(text).format({"c": say(n)}), Color(PurseData.COIN))


static func spend(n: int) -> bool:
	if n > coins(): return false
	_d().coins = coins() - n
	_show(-n)
	Sound.play("coins")
	return true


static func _show(n: int) -> void:
	change = change + n if shown > 0 else n
	shown = 4.0


# ---------------------------------------------------------------- each frame (GameWorld)

static func reset() -> void:
	wait = 0.0
	_heal = {}
	_look = 0.0
	shown = 0.0


static func update(dt: float) -> void:
	wait = maxf(0, wait - dt)
	shown = maxf(0, shown - dt)
	var P := Run.P
	if not _heal.is_empty():
		var k := minf(dt, _heal.left)
		if P.hp > 0: P.hp = minf(P.max, P.hp + _heal.rate * k)
		_heal.left -= k
		if _heal.left <= 0 or P.hp <= 0: _heal = {}
	_look -= dt
	if _look > 0: return
	_look = .5
	_settle()
	Chests.lay(Run.zone)      # (some are only there once something has happened)


## What a quest pays, as it ended.
static func pays(id: String) -> int:
	var v = PurseData.PAY.get(id, 0)
	return int(v.get(_end(id), v[""])) if v is Dictionary else int(v)
static func _end(id: String) -> String: return OpenDoor.end() if id == DoorData.QUEST else Beacon.end() if id == BeaconData.QUEST else ("razed" if Flow._d().razed else "") if id == FlowData.QUEST else Herd.end() if id == HerdData.QUEST else ("gone" if Spill.deal() else "") if id == SpillData.QUEST else Nest.end() if id == NestData.QUEST else Storm.end() if id == StormData.QUEST else Drop.end() if id == DropData.QUEST else Thaw.end() if id == ThawData.QUEST else Missing.end() if id == MissingData.QUEST else Props.end() if id == PropsData.QUEST else ""


## Every quest that is done pays, once, whoever closed it and however.
static func _settle() -> void:
	var n := 0
	for id in Save.d.quests:
		if Save.d.quests[id].get("state", "") != "done" or pays(id) <= 0 or _d().paid.has(id): continue
		_d().paid.append(id)
		n += pays(id)
	if n == 0: return
	gain(n, PurseData.PAID)
	Save.save()


# ---------------------------------------------------------------- potions

## How many of each you can carry: one more with the flask.
static func most() -> int: return PurseData.CARRY + int(_d().get("flask", false))
static func carries(what: String) -> int: return _d()[what].size()
## The best you carry of these: the one that goes first.
static func best(what: String) -> String:
	var out := ""
	for k in _d()[what]:
		if out == "" or PurseData.POTIONS[k][what] > PurseData.POTIONS[out][what]: out = k
	return out


static func add(what: String, kind: String) -> bool:
	if carries(what) >= most(): return false
	_d()[what].append(kind)
	_d().drunk = true
	return true


static func drink(what: String) -> void:
	var P := Run.P
	if P.hp <= 0 or wait > 0: return
	var k := best(what)
	var no := ""
	if k == "": no = PurseData.NONE[what]
	elif (P.hp >= P.max if what == "life" else P.mana >= P.max_mana - .5): no = PurseData.NO_NEED[what]
	if no != "":
		Run.txt(P.x, P.y - 40, T(no), "#b9b2cc")
		return
	var p: Dictionary = PurseData.POTIONS[k]
	_d()[what].erase(k)
	wait = PurseData.WAIT
	if what == "life": _heal = {"left": p.secs, "rate": p.life / p.secs}
	else: P.mana = minf(P.max_mana, P.mana + p.mana)
	Sound.play("drink")
	var by := "%+d" % roundi(p[what])
	Run.txt(P.x, P.y - 40, by, PurseData.TINT[what], true)
	Run.ring(P.x, P.y, 34, PurseData.TINT[what], .5)


# ---------------------------------------------------------------- talk

## What someone says, with what they sell added; or first, what they want to give you. (Asked by the dialogue window.)
static func talk(npc: String, d: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if d.is_empty() or not d.has("options"): return d
	var thanks := _thanks(npc, d, reopen)
	if not thanks.is_empty(): return thanks
	if not PurseData.SELLERS.has(npc) or Karma.hostile(Save.d.zone) or Karma.stage(Save.d.zone)[1] in PurseData.SHUT: return d
	var opts: Array = d.options.duplicate()
	opts.insert(maxi(0, opts.size() - 1), {"label": T(PurseData.ASK), "fn": func():
		Run.dialog_next = _counter(npc, d, "", close, reopen)
		reopen.call()})
	return _said(d, d.text, opts)


static func _thanks(npc: String, d: Dictionary, reopen: Callable) -> Dictionary:
	if Spill.on() and (Spill.w.ph != "" or Spill.has_had({"zone": SpillData.ZONE, "x": Run.P.position.x, "y": Run.P.position.y}) or Spill.lost("farm")): return {}      # (not then, or with nothing left)
	for t in TroubleData.TROUBLES:
		if t.who != npc or not PurseData.THANKS.has(t.id) or _d().thanked.has(t.id): continue
		if Save.d.troubles.get(t.id, {}).get("state", "") != "done" or Karma.hostile(Save.d.zone): continue
		var q: Array = PurseData.THANKS[t.id]
		return _said(d, T(q[1]), [
			{"label": T(PurseData.TAKE).format({"c": say(q[0])}), "fn": func():
				_d().thanked.append(t.id)
				gain(q[0], PurseData.PAID)
				Save.save()
				reopen.call()},
			{"label": T(PurseData.REFUSE), "fn": func():
				_d().thanked.append(t.id)
				Karma.shift(PurseData.REFUSE_KARMA)
				Karma.word(Save.d.zone, "good", PurseData.REFUSE_WORD)
				Run.toast(T(PurseData.REFUSED), Color("#ffe9a8"))
				Save.save()
				reopen.call()}])
	return {}


## The same person, saying something else.
static func _said(d: Dictionary, text: String, options: Array) -> Dictionary:
	var out := d.duplicate()
	out.text = text
	out.options = options
	return out


static func _odo() -> String: return Save.d.troubles.get(PurseData.ODO, {}).get("state", "")
static func _stock_of(npc: String) -> int:
	if npc == "ysolde" and _odo() == "done": return PurseData.ODO_SAVED.stock
	if npc == "ysolde" and _odo() == "lost": return PurseData.ODO_LOST.stock
	return PurseData.SELLERS[npc].get("stock", 0)


## How many they have left; -1 when there is no end to them.
static func left(npc: String) -> int:
	var most := _stock_of(npc)
	if most == 0: return -1
	var s: Dictionary = _d().stock.get(npc, {})
	if s.is_empty() or Save.d.played - float(s.at) >= KarmaData.DAY: return most
	return maxi(0, most - int(s.sold))


static func price(npc: String, base: int) -> int:
	var k: float = PurseData.SELLERS[npc].get("price", 1.0)
	if Karma.stage(Save.d.zone)[1] in ["remembered", "famous"]: k *= PurseData.LIKED
	if npc == "ysolde" and _odo() == "done": k *= PurseData.ODO_SAVED.price
	return maxi(1, roundi(base * k))


static func _counter(npc: String, d: Dictionary, line: String, close: Callable, reopen: Callable) -> Dictionary:
	var s: Dictionary = PurseData.SELLERS[npc]
	var n := left(npc)
	var things: Array = s.get("things", {}).keys().filter(func(id): return not Artifacts.has(id))
	var empty: bool = n == 0 or (s.goods.is_empty() and things.is_empty())
	var text: String = line
	if text == "":
		text = T(s.say)
		if npc == "ysolde" and _odo() == "done": text = T(PurseData.ODO_SAVED.say)
		if npc == "ysolde" and _odo() == "lost": text = T(PurseData.ODO_LOST.say)
	if empty: text = T(s.out)
	elif n > 0: text += " " + T(PurseData.LEFT).format({"n": n})
	text += "\n" + T(PurseData.NOW).format({"c": say(coins())})
	var opts := []
	var again := func(said: String) -> void:
		Run.dialog_next = _counter(npc, d, said, close, reopen)
		reopen.call()
	if not empty:
		for k in s.goods:
			for what in POTS:
				var p: Dictionary = PurseData.POTIONS[k]
				var c := price(npc, p.price)
				opts.append({"label": T(PurseData.LINE).format({"name": T(p.names[what]), "c": say(c)}), "fn": func():
					if carries(what) >= most(): return again.call(T(PurseData.FULL[what]))
					if not spend(c): return again.call(T(PurseData.NO_MONEY))
					add(what, k)
					_sold(npc)
					Save.save()
					again.call(T(PurseData.BOUGHT))})
		if s.has("flask") and not _d().get("flask", false):
			var c := price(npc, s.flask)
			opts.append({"label": T(PurseData.LINE).format({"name": T(PurseData.FLASK), "c": say(c)}), "fn": func():
				if not spend(c): return again.call(T(PurseData.NO_MONEY))
				_d().flask = true
				Sound.play("learn")
				Save.save()
				again.call(T(PurseData.FLASK_SAID))})
		for id in things:
			var c := price(npc, s.things[id])
			opts.append({"label": T(PurseData.LINE).format({"name": T(ArtifactData.ITEMS[id].name), "c": say(c)}), "fn": func():
				if not spend(c): return again.call(T(PurseData.NO_MONEY))
				Artifacts.give(id)
				again.call("")})
	opts.append({"label": T(PurseData.DONE), "fn": close})
	return _said(d, text, opts)


static func _sold(npc: String) -> void:
	var most := _stock_of(npc)
	if most == 0: return
	if left(npc) == most: _d().stock[npc] = {"at": Save.d.played, "sold": 0}
	_d().stock[npc].sold = int(_d().stock[npc].sold) + 1

class_name Treasures
## What you have found and kept (v0.167; what each is, in TreasureData). Save.d.treasures: have, in the order you found them; gone: {id: {"to": who, "at": when,
## "sold": for how much, or 0 if it was given}}.

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _d() -> Dictionary:
	if not Save.d.get("treasures") is Dictionary: Save.d.treasures = {"have": [], "gone": {}}
	return Save.d.treasures
static func any() -> bool: return Save.d.get("treasures") is Dictionary and not (Save.d.treasures.have.is_empty() and Save.d.treasures.gone.is_empty())
static func has(id: String) -> bool: return Save.d.get("treasures") is Dictionary and Save.d.treasures.have.has(id)
static func found(id: String) -> bool: return has(id) or Save.d.get("treasures") is Dictionary and Save.d.treasures.gone.has(id)


static func give(id: String) -> void:
	if found(id): return
	_d().have.append(id)
	Sound.play("learn")
	Run.toast(T(TreasureData.FOUND).format({"name": T(TreasureData.ITEMS[id].name)}), Color(TreasureData.ITEMS[id].c))
	Save.save()


## It is somebody else's now: given, or sold for so much.
static func part(id: String, to: String, sold := 0) -> void:
	if not has(id): return
	_d().have.erase(id)
	_d().gone[id] = {"to": to, "at": float(Save.d.played), "sold": sold}
	Save.save()


## What you have learnt of it since.
static func learnt(id: String) -> Array: return TreasureData.ITEMS[id].later.filter(func(q): return Rumours.holds(q[0])).map(func(q): return T(q[1]))


# ---------------------------------------------------------------- whoever buys

static func _shelf(npc: String) -> Array:
	if not Save.d.get("treasures") is Dictionary: return []
	return Save.d.treasures.gone.keys().filter(func(id):
		var g: Dictionary = Save.d.treasures.gone[id]
		return g.to == npc and int(g.sold) > 0 and float(Save.d.played) - float(g.at) < TreasureData.STAYS * KarmaData.DAY)
static func price_back(id: String) -> int: return ceili(int(_d().gone[id].sold) * TreasureData.BACK)


## (Dialog) What they say, with this added if they buy and you have something, or if they still have something of yours.
static func talk(npc: String, d: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var W := TreasureData
	if not W.BUYS.has(npc) or d.is_empty() or not d.has("options") or Karma.hostile(Save.d.zone): return d
	var opts: Array = d.options.duplicate()
	var add := []
	if Save.d.get("treasures") is Dictionary and not _d().have.is_empty(): add.append(_to(W.BUYS[npc], func(): return _choose(npc, d, T(W.WHICH[npc]), close, reopen), reopen))
	for id in _shelf(npc):
		var c := price_back(id)
		add.append({"label": T(W.WANT).format({"name": T(W.ITEMS[id].name), "c": Purse.say(c)}), "fn": func():
			var ok := Purse.spend(c)
			if ok:
				_d().gone.erase(id)
				_d().have.append(id)
				Save.save()
			Run.dialog_next = _said(d, T(W.HERE[npc] if ok else W.POOR), [d.options[-1]])
			reopen.call()})
	if add.is_empty(): return d
	for a in add: opts.insert(maxi(0, opts.size() - 1), a)
	return _said(d, d.text, opts)


static func _to(label: String, box: Callable, reopen: Callable) -> Dictionary: return {"label": T(label), "fn": func():
	Run.dialog_next = box.call()
	reopen.call()}


static func _said(d: Dictionary, text: String, options: Array) -> Dictionary:
	var out := d.duplicate()
	out.text = text
	out.options = options
	return out


static func _choose(npc: String, d: Dictionary, text: String, close: Callable, reopen: Callable) -> Dictionary:
	var W := TreasureData
	var list := []
	for id in _d().have:
		list.append({"label": T(W.ITEMS[id].name), "fn": func():
			var buy: Dictionary = W.ITEMS[id].buy
			var again := func() -> Dictionary: return _choose(npc, d, T(W.WHICH[npc]), close, reopen)
			if not buy.has(npc): Run.dialog_next = _said(d, T(W.NO[npc]), [_to(W.KEEP, again, reopen)])
			else: Run.dialog_next = _said(d, T(buy[npc][1]), [{"label": T(W.SELL).format({"c": Purse.say(buy[npc][0])}), "fn": func():
				part(id, npc, buy[npc][0])
				Purse.gain(buy[npc][0], PurseData.PAID)
				Run.dialog_next = _said(d, T(W.SOLD[npc]), [d.options[-1]])
				reopen.call()}, _to(W.KEEP, again, reopen)])
			reopen.call()})
	return _said(d, text, list + [d.options[-1]])

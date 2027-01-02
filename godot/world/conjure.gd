class_name Conjure
extends RefCounted
## Conjuring (v0.60): using an element without a spell. A key raises the grimoire: the element's circle opens at your
## feet, and round you stand the things it can do here (v0.85): what it can create, each apart, and absorbing it, if
## there is any of it to take. You point at one; Q/E or the mouse wheel turn through the elements you know (after the
## last comes the first). The key again, or a click, conjures: a circle forms at your feet, and when it is whole the
## element answers. Moving away or being hit breaks the circle. No pause, no screen of its own: the world goes on.
## Nothing is ever labelled as helping or harming: the player reasons it out.
## Absorbing an element from a trouble offers two blessings; you pick one on the book's pages (Q/E, then the key).

static func T(s: String) -> String: return TranslationServer.translate(s)


## The elements on the wheel: the ones you have, in the wheel's order.
static func wheel() -> Array:
	return TroubleData.WHEEL.filter(func(e): return Rules.unlocked(e))


static func element() -> String: return Run.conj.el
## Every element in what you have chosen: the campfire takes each base one you have.
static func blend() -> Array: return [element()] + (Rest.parts() if Run.conj.get("act", "") == "campfire" and element() == "fire" else [])


static func is_open() -> bool: return Run.conj.open


## Conjuring goes by steps, each a ring round you: where (what is near, or right here), with which element, and what to
## do with it. Where and with what are skipped when there is a single answer; what never is, so you always see what you
## are about to conjure (the owner's rule). Choosing it conjures; but what stays where you put it (HearthData.PLACED) asks
## for its spot first (v0.87.1): the ring goes, and its shape follows the pointer, as far as HearthData.PLACE_REACH.
static func open() -> void:
	var C: Dictionary = Run.conj
	if wheel().is_empty() or not Run.cfx.get("stream", {}).is_empty(): return
	C.open = true
	C.cast = -1.0
	for i in 4: Spells.release(i)
	C.place = ""
	C.el = ""
	if offering():
		_stay()
		return
	_enter()


## The button that ended this casts nothing until it is let go.
static func eat() -> void:
	for i in 4: Run.eat_slots[i] = Input.is_action_pressed("cast_%d" % (i + 1))


## The ring again at the trouble you were at, to follow one conjuring with another (v0.206).
static func again() -> void:
	close()
	open()
	if not is_open() or offering(): return
	if not "trouble" in Run.conj.places:
		close()
		return
	Run.conj.place = "trouble"
	_enter()


static func close() -> void:
	var C: Dictionary = Run.conj
	if C.open:
		eat()
	C.open = false
	C.act = ""
	C.cast = -1.0


## A blessing waits to be picked: its two cards show instead of the ring.
static func offering() -> bool: return not Save.d.get("bless_offer", {}).is_empty()


## The step you are on: "where", "element", "what" or, for what is put somewhere, "spot".
static func step() -> String:
	if Run.conj.act in HearthData.PLACED and Run.conj.cast < 0: return "spot"
	return "where" if Run.conj.place == "" else ("element" if Run.conj.el == "" else "what")


## Go into the step, past a place or an element with no other to choose from.
static func _enter() -> void:
	var C: Dictionary = Run.conj
	C.act = ""
	C.pick_id = ""
	C.steps += 1
	refresh()
	if C.place == "" and C.places.size() == 1: C.place = C.places[0]
	if C.place != "" and C.el == "" and wheel().size() == 1: C.el = wheel()[0]
	refresh()


## The circle starts to form at your feet.
static func _begin() -> void:
	var C: Dictionary = Run.conj
	var P := Run.P
	if P.mana < TroubleData.CONJURE.mana:
		Run.toast(T("Not enough mana to conjure."), Color("#a29dc8"))
		close()
		return
	C.cast = 0.0
	C.at = P.position
	C.hp = P.hp


## Choose one of the ring (by its id), or one of the two blessings.
static func choose(id: String) -> void:
	var C: Dictionary = Run.conj
	if not C.open or C.cast >= 0: return
	if offering():
		if id != "": _bless(int(id))
		return
	if not C.items.any(func(o): return o.id == id): return
	match step():
		"where": C.place = id
		"element": C.el = id
		"what":
			C.act = id
			if id not in HearthData.PLACED:
				_begin()
				return
			C.stick = Vector2.ZERO
			_stay()
			_aim()
			return
	_enter()


## The spot you point at: the pointer, brought within reach, and never onto yourself. keep.stick holds the stick's.
static func pointed(least: float, reach: float, keep: Dictionary) -> Vector2:
	var P := Run.P
	var d := P.aim - P.position
	if Controls.device == Controls.Device.PAD:
		# the stick's tilt is how far; let go, it stays where it was
		var s := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
		if s.length() > Controls.DEADZONE: keep.stick = s.limit_length() * reach
		elif keep.stick == Vector2.ZERO: keep.stick = Controls.last_dir * minf(reach, HearthData.AHEAD * 1.6)
		d = keep.stick
	if d.length() < least: d = (d.normalized() if d.length() > 1 else Vector2.DOWN) * least
	return P.position + d.limit_length(reach)


static func _aim() -> void:
	var C: Dictionary = Run.conj
	C.spot = pointed(HearthData.PLACED[C.act] + Run.P.r + 4, HearthData.PLACE_REACH, C)
	C.spot_no = Hearth.no_spot(C.act, C.spot)


## Put it there. at: a spot of its own (tests); otherwise, where its shape is.
static func put(at = null) -> void:
	var C: Dictionary = Run.conj
	if at != null:
		C.spot = at
		C.spot_no = Hearth.no_spot(C.act, at)
	if C.spot_no != "": Run.txt(C.spot.x, C.spot.y - 44, T(C.spot_no), "#ff9a8a")
	else: _begin()


## Back one step (the right button, B): the circle breaks, the element goes back to its ring, the places come back; from
## the first step, it closes.
static func back() -> void:
	var C: Dictionary = Run.conj
	if not C.open: return
	if offering() or C.cast >= 0: close()
	elif step() == "spot":
		C.act = ""
		_stay()
	elif C.el != "" and wheel().size() > 1:
		C.el = ""
		_stay()
	elif C.place != "" and C.places.size() > 1:
		C.el = ""
		C.place = ""
		_stay()
	else: close()


static func can_go_back() -> bool:
	var C: Dictionary = Run.conj
	return step() == "spot" or (C.el != "" and wheel().size() > 1) or (C.place != "" and C.places.size() > 1)


static func _stay() -> void:
	Run.conj.pick_id = ""
	Run.conj.steps += 1
	refresh()


## The key: opens it, takes what you point at, or closes it if you point at nothing.
static func press() -> void:
	var C: Dictionary = Run.conj
	if not C.open: open()
	elif C.cast >= 0: return
	elif step() == "spot": put()
	elif C.pick_id != "": choose(C.pick_id)
	else: close()


## The click: takes what you point at.
static func click() -> void:
	if step() == "spot": put()
	elif Run.conj.pick_id != "": choose(Run.conj.pick_id)


## Tab: point at the next one, for whoever would rather not use the mouse.
static func next() -> void:
	var C: Dictionary = Run.conj
	if not C.open or C.cast >= 0: return
	var ids: Array = ["0", "1"] if offering() else C.items.map(func(o): return o.id)
	if ids.is_empty(): return
	C.pick_id = ids[(ids.find(C.pick_id) + 1) % ids.size()]
	C.steps += 1  # (the mouse has to move again to have its say)
	C.tabbed = true


## What the ring shows now. The world goes on while you choose: a place you walk away from leaves, and what was chosen with it.
static func refresh() -> void:
	var C: Dictionary = Run.conj
	C.look_t = .2
	C.all = {}
	for el in wheel(): C.all[el] = options(el)
	var seen := {}
	for el in C.all:
		for o in C.all[el]: seen[o.place] = o
	C.places = PLACES.filter(func(q): return seen.has(q))
	if C.places.is_empty(): C.places = ["here"]
	if C.place != "" and C.place != "here" and not seen.has(C.place):
		C.place = ""
		C.el = ""
	C.items = []
	match step():
		"where":
			for q in C.places:
				C.items.append({"id": q, "name": "Right here", "look": "here"} if q == "here" else {"id": q, "name": seen[q].where, "look": seen[q].look_at})
		"element":
			# every element in its own place, always the same, and none marked as useless here: finding out is the player's
			for el in wheel():
				var os := here_with(el)
				C.items.append({"id": el, "name": MagicData.ELEMENTS[el].name, "look": "element",
					"new": C.place != "here" and os.any(func(o): return not o.known)})
		"what":
			for o in here_with(C.el): C.items.append({"id": o.id, "name": o.name, "look": o.look, "new": C.place != "here" and not o.known})
			# nothing you know of; but you can always try, and that is how a secret is found
			if C.items.is_empty(): C.items = [{"id": "try", "name": "Try anyway", "look": "try"}]
	if not offering() and not C.items.any(func(o): return o.id == C.pick_id): C.pick_id = ""


## What an element can do in the place chosen.
static func here_with(el: String) -> Array:
	return Run.conj.all.get(el, []).filter(func(o): return o.place == Run.conj.place)


## Where each one of the ring stands, as angles: an element always in its own place, fire at the top.
static func angles() -> Array:
	var C: Dictionary = Run.conj
	if offering(): return [PI, 0.0]
	var n: int = C.items.size()
	match step():
		"where":
			var near: int = C.places.size() - (1 if C.places.has("here") else 0)
			var out := []
			for q in C.places: out.append(PI if q == "here" else ((out.size() - (C.places.size() - near)) - (near - 1) / 2.0) * PI / 3.5)
			return out
		"element": return C.items.map(func(o): return -PI / 2 + TroubleData.WHEEL.find(o.id) * TAU / TroubleData.WHEEL.size())
	var gap: float = minf(PI / 3, PI * 1.12 / maxf(1, n - 1))
	return range(n).map(func(i): return -PI / 2 + (i - (n - 1) / 2.0) * gap)


## Which of them the pointer is towards (-1: none). at: the pointer from you; moved: how far it has gone since the ring
## came up. On the ring, where it is counts; far from it, which way you moved it, so a flick up is always fire.
static func toward(at: Vector2, moved: Vector2, ways: Array) -> int:
	var d := at
	if at.length() > RING:
		if moved.length() < FLICK: return -1
		d = moved
	elif at.length() < 34: return -1
	var best := -1
	for i in ways.size():
		var a := absf(angle_difference(d.angle(), ways[i]))
		if a < PI / 4 and (best < 0 or a < absf(angle_difference(d.angle(), ways[best]))): best = i
	return best


## The things that can be conjured at, in the order they are looked at: a trouble, a broken channel you have found, a
## river, or simply where you stand (your own fires and stalks count as that).
const PLACES := ["here", "trouble", "break", "crossing", "flood", "mirror", "lamp", "flow", "spout", "favour", "spill"]
const RING := 230.0
const FLICK := 26.0


## Everything an element can do where you stand: [{id, place, where, look_at, verb, name, known, look, p, run}], what is
## near first. Each place has at most one absorbing, its last. A secret is not among them until you have conjured at it once.
static func options(el: String) -> Array:
	if el == "" or Run.zone == null or Run.P == null: return []
	var out := _doing(el, "create")
	var had := {}
	for o in _doing(el, "absorb"):
		if had.has(o.place): continue
		had[o.place] = true
		o.merge({"id": "absorb", "name": "Absorb", "look": "absorb"}, true)
		out.append(o)
	return out


static func _doing(el: String, verb: String) -> Array:
	var out := []
	var kin := func(id: String, name: String, known: bool, look: String, p: Vector2, run: Callable) -> void:
		var near: bool = id in PLACES
		out.append({"id": id, "place": id if near else "here", "where": name, "look_at": look, "verb": verb, "name": "Create" if near else name, "known": known, "look": look, "p": p, "run": run})
	if not Troubles.answers(el, verb).is_empty():
		var t: Dictionary = Run.trouble
		var k := Troubles.kind_of(t.def)
		kin.call("trouble", t.def.name, Save.d.notes.has("%s:%s:%s" % [k.id, verb, el]), "trouble", Vector2(t.def.x, t.def.y), func(): Troubles.conjure(el, verb))
	var br := Forge.answers(el, verb)
	if br >= 0 and Forge.found(br):
		kin.call("break", ForgeData.BROKEN, Forge.tried(br, el), "break", _break_at(br), func(): Forge.conjure(el, br))
	var own := Hearth.offers(el, verb)
	for a in own: if a["do"] not in HearthData.FREE: _hearth(kin, a)
	var cr := Crossing.answers(el, verb)
	if not cr.is_empty():
		var kind: String = Crossing.live.site.kind
		var note: String = "%s:%s:%s" % [kind, verb, el] if cr.mix.is_empty() else "mix:%s+%s" % [cr.mix["as"], el]
		kin.call("crossing", CrossData.HERE[kind], Save.d.notes.has(note), kind, cr.p, func(): Crossing.conjure(el, verb, cr))
	# a room of the Drowned Archive, by its water (v0.91)
	var fl := Archive.answers(el, verb)
	if not fl.is_empty(): kin.call("flood", ArchiveData.ROOM, Save.d.notes.has("archive:" + fl["do"]), "river", fl.p, func(): Archive.conjure(el, fl))
	if ArchiveBaths.answers(verb) and ArchiveBaths.found():
		kin.call("mirror", ArchiveData.MIRROR_NAME, ArchiveBaths.tried(el), "mirror", ArchiveBaths.glass(), func(): ArchiveBaths.told(ArchiveBaths.conjure(el), el))
	# a street lamp of the capital (v0.96)
	var la := Lamps.answers(el, verb)
	if not la.is_empty(): kin.call("lamp", LampData.LAMP, Save.d.notes.has("lamp:" + el), "lamp", la.p, func(): Lamps.conjure(el, verb, la.i))
	# the lava coming down to the farm (v0.133)
	var fw := Flow.answers(el, verb)
	var sp := Spout.answers(el, verb)
	if sp >= 0: kin.call("spout", SpoutWords.HERE, Save.d.notes.has("spout:%s:%s" % [verb, el]), "spout", Spout.mouth(sp), func(): Spout.conjure(el, verb, sp))
	var gr := Spill.answers(el, verb)
	if not gr.is_empty(): kin.call("spill", gr.name, Save.d.notes.has("spill:%s:%s" % [verb, el]), "spill", gr.p, func(): Spill.conjure(el, verb, gr.what))
	var va := AshSecrets.answers(el, verb)
	if not va.is_empty(): kin.call("vale", va.name, Save.d.notes.has("vale:%s:%s" % [verb, el]), "spill", va.p, func(): AshSecrets.conjure(el, verb, va.what))
	var pu := Pulse.answers(el, verb)
	if not pu.is_empty(): kin.call("pulse", pu.name, Save.d.notes.has("pulse:%s:%s" % [verb, el]), "river", pu.p, func(): Pulse.conjure(el, verb))
	var pr := Props.answers(el, verb)
	if not pr.is_empty(): kin.call("props", pr.name, Save.d.notes.has("props:%s:%s" % [verb, el]), "river", pr.p, func(): Props.conjure(el, verb, pr.id))
	var ri := RimeSecrets.answers(el, verb)
	if not ri.is_empty(): kin.call("rime", ri.name, Save.d.notes.has("rime:%s:%s" % [verb, el]), "river", ri.p, func(): RimeSecrets.conjure(el, verb, ri.i))
	var se := Seek.answers(el, verb)
	if not se.is_empty(): kin.call("seek", se.name, Save.d.notes.has("seek:%s:%s" % [verb, el]), "chasm", se.p, func(): Seek.conjure(el, verb))
	var fa := Favour.answers(el, verb)
	if fa >= 0: kin.call("favour", Favour.answer_name(), Save.d.notes.has("favour:%s:%s" % [verb, el]), "favour", Favour.answer_at(fa), func(): Favour.conjure(el, verb, fa))
	if not fw.is_empty(): kin.call("flow", FlowWords.HERE_BED if el in FlowData.DAM + ["steel"] else FlowWords.HERE, Save.d.notes.has("flow:%s:%s" % [verb, el]), "flow", fw.p, func(): Flow.conjure(el, verb, fw))
	for a in own: if a["do"] in HearthData.FREE: _hearth(kin, a)
	return out


static func _hearth(kin: Callable, a: Dictionary) -> void:
	var what: String = a["do"]
	kin.call(what, HearthData.NAMES.get(what, ""), what in ["lantern_off", "torch_out"] or Save.d.notes.has("hearth:" + what), what, a.p, func(): Hearth.conjure(a))


static func _break_at(i: int) -> Vector2: return Forge.at(Forge.F(Forge.num(Run.zone)).breaks[i].at)


## Every frame: the circle forms; moving away or a hit breaks it.
static func update(dt: float) -> void:
	var C: Dictionary = Run.conj
	C.fizzle = maxf(0, float(C.fizzle) - dt)
	if C.open and C.cast < 0:
		C.look_t -= dt
		if C.look_t <= 0:
			refresh()
		if step() == "spot": _aim()
	if not C.open or C.cast < 0: return
	var P := Run.P
	if P.position.distance_to(C.at) > TroubleData.CONJURE.move or P.hp < C.hp - .01:
		ConjureFX.broken(blend(), C.at, clampf(C.cast / TroubleData.CONJURE.cast, 0, 1))
		C.fizzle = .6
		close()
		return
	C.cast += dt
	if C.cast >= TroubleData.CONJURE.cast:
		var el := element()
		var els := blend()
		var o: Array = options(el).filter(func(x): return x.id == C.act and x.place == C.place)
		# it is done: the ring goes, and your hands are free for spells
		close()
		var br := Forge.answers(el, "create")
		if br >= 0 and not Forge.found(br) and (o.is_empty() or o[0].verb == "create"):
			# a secret takes the first thing created at it, whatever you meant
			P.mana -= TroubleData.CONJURE.mana
			ConjureFX.release(el, "create", C.at, _break_at(br), func(): Forge.conjure(el, br))
			return
		if ArchiveBaths.answers("create") and not ArchiveBaths.found() and (o.is_empty() or o[0].verb == "create"):
			P.mana -= TroubleData.CONJURE.mana
			ConjureFX.release(el, "create", C.at, ArchiveBaths.glass(), func(): ArchiveBaths.told(ArchiveBaths.conjure(el), el))
			return
		if o.is_empty():
			# nothing here answers: the circle cracks and crumbles, and takes no mana
			C.fizzle = .8
			ConjureFX.fizzle(el, C.at)
			var why := Hearth.why_not(el, "create")
			Run.txt(P.position.x, P.position.y - 70, why if why != "" else "Nothing here answers.", "#b9b3dc")
		else:
			P.mana -= TroubleData.CONJURE.mana
			# the circle flashes and a stream runs to it (or from it, absorbing); it takes hold where it arrives
			var falls: Array[Vector2] = []
			if o[0].id == "trouble": falls = LandData.of(Run.trouble, el)
			var sky := false
			if o[0].id == "crossing" and o[0].verb == "create":
				var cr := Crossing.answers(el, "create")
				sky = Crossing.from_sky(cr, el)
				if not sky: falls = [Crossing.falls(cr, el, C.at)] as Array[Vector2]
			ConjureFX.release(el, o[0].verb, C.at, o[0].p, o[0].run, els, falls, sky or o[0].id == "trouble" and o[0].verb == "create" and falls.is_empty())


## Offer two blessings for an element, from a source (a trouble): two different ones, drawn from the pool.
static func offer(el: String, src: String) -> void:
	# a blessing told per element (Lingering) is only offered where that element has a status to lengthen
	var pool: Array = range(TroubleData.BLESSINGS.size()).filter(func(i): return not TroubleData.BLESSINGS[i].has("per") or TroubleData.BLESSINGS[i].per.has(el))
	var a: int = pool.pop_at(floori(Run.rand() * pool.size()) % pool.size())
	var b: int = pool.pop_at(floori(Run.rand() * pool.size()) % pool.size())
	Save.d.bless_offer = {"el": el, "src": src, "opts": [a, b]}
	Run.conj.pick_id = ""
	Run.conj.steps += 1
	Run.conj.open = true


static func _bless(n: int) -> void:
	var o: Dictionary = Save.d.bless_offer
	var bl: Dictionary = TroubleData.BLESSINGS[int(o.opts[n])]
	var list: Array = Save.d.get("blessings", []).filter(func(x): return x.until > Save.d.played)
	# the same blessing on the same element only starts its time again; a different one joins it
	list = list.filter(func(x): return not (x.el == o.el and x.id == bl.id))
	list.append({"el": o.el, "id": bl.id, "stat": bl.stat, "v": bl.v, "src": o.src, "until": Save.d.played + TroubleData.BLESS_TIME})
	Save.d.blessings = list
	Save.d.bless_offer = {}
	Run.toast(T("{name}: {desc}, for {m} minutes.").format({"name": T(bl.name), "desc": describe(bl, o.el), "m": roundi(TroubleData.BLESS_TIME / 60)}), Color(MagicData.ELEMENTS[o.el].c))
	close()
	Save.save()


## The blessings still running, for the HUD.
static func active() -> Array:
	return Save.d.get("blessings", []).filter(func(x): return x.until > Save.d.played)


static func blessing(id: String) -> Dictionary:
	for b in TroubleData.BLESSINGS:
		if b.id == id: return b
	return {}


## What a blessing does, in plain words, for an element ("Fire spells deal 40% more damage").
static func describe(bl: Dictionary, el: String) -> String:
	if bl.has("per"): return T(bl.per[el])
	return T(bl.desc).format({"el": T(MagicData.ELEMENTS[el].name).to_lower()})

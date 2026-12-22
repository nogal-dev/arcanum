class_name Conjure
extends RefCounted
## Conjuring (v0.60): using an element without a spell. A key raises the floating grimoire, open on two pages,
## Create and Absorb, each showing the big rune of one element; Q/E or the mouse wheel turn the wheel of the
## elements you know (after the last comes the first), and Tab the verb. The key again, or a click, conjures: a
## circle forms at your feet, and when it is whole the element answers, if anything here answers it. Moving away or
## being hit breaks the circle. No pause, no screen of its own: the world goes on round you.
## The verbs are never explained or labelled as helping or harming: the player reasons it out from the words.
## Absorbing an element from a trouble offers two blessings; you pick one on the book's pages (Q/E, then the key).

static func T(s: String) -> String: return TranslationServer.translate(s)


## The elements on the wheel: the ones you have, in the wheel's order.
static func wheel() -> Array:
	return TroubleData.WHEEL.filter(func(e): return Rules.unlocked(e))


static func element() -> String:
	var w := wheel()
	if w.is_empty(): return ""
	return w[posmod(int(Run.conj.i), w.size())]


static func is_open() -> bool: return Run.conj.open


static func open() -> void:
	var C: Dictionary = Run.conj
	if wheel().is_empty(): return
	C.open = true
	C.cast = -1.0
	if C.i == 0 and not C.has("started"):
		# start on the element you began with
		C.started = true
		C.i = maxi(0, wheel().find(RuneCircle.first_element()))
	for i in 4: Spells.release(i)


static func close() -> void:
	Run.conj.open = false
	Run.conj.cast = -1.0


## A blessing waits to be picked: the book shows it instead of the wheel.
static func offering() -> bool: return not Save.d.get("bless_offer", {}).is_empty()


## Q/E: turn the wheel (or move between the two blessings on offer).
static func turn(dir: int) -> void:
	var C: Dictionary = Run.conj
	if not C.open: return
	if offering():
		C.pick = posmod(int(C.pick) + dir, 2)
		return
	if C.cast >= 0: return
	C.i = posmod(int(C.i) + dir, maxi(1, wheel().size()))
	C.turn = float(dir)


## Tab: the other page.
static func flip() -> void:
	var C: Dictionary = Run.conj
	if not C.open or C.cast >= 0 or offering(): return
	C.verb = "absorb" if C.verb == "create" else "create"


## The key (or a click): raise the book, or conjure, or take the blessing chosen.
static func press() -> void:
	var C: Dictionary = Run.conj
	if not C.open:
		open()
		return
	if offering():
		_bless(int(C.pick))
		return
	if C.cast >= 0 or not Run.cfx.get("stream", {}).is_empty(): return
	var P := Run.P
	if P.mana < TroubleData.CONJURE.mana:
		Run.toast(T("Not enough mana to conjure."), Color("#a29dc8"))
		return
	C.cast = 0.0
	C.at = P.position
	C.hp = P.hp


## Every frame: the circle forms; moving away or a hit breaks it.
static func update(dt: float) -> void:
	var C: Dictionary = Run.conj
	C.turn = move_toward(float(C.turn), 0.0, dt * 6)
	C.fizzle = maxf(0, float(C.fizzle) - dt)
	if not C.open or C.cast < 0: return
	var P := Run.P
	if P.position.distance_to(C.at) > TroubleData.CONJURE.move or P.hp < C.hp - .01:
		ConjureFX.broken(element(), C.at, clampf(C.cast / TroubleData.CONJURE.cast, 0, 1))
		C.cast = -1.0
		C.fizzle = .6
		return
	C.cast += dt
	if C.cast >= TroubleData.CONJURE.cast:
		C.cast = -1.0
		P.mana -= TroubleData.CONJURE.mana
		var el := element()
		var verb: String = C.verb
		var br := Forge.answers(el, verb)
		if Troubles.answers(el, verb).is_empty() and br >= 0:
			# a broken channel in the Ember Forge
			ConjureFX.release(el, verb, C.at, Forge.at(Forge.F(Forge.num(Run.zone)).breaks[br].at), func(): Forge.conjure(el, br))
		elif Troubles.answers(el, verb).is_empty() and not Hearth.answers_first(el, verb).is_empty():
			# a stalk or a fire of yours (v0.82)
			var ha := Hearth.answers_first(el, verb)
			ConjureFX.release(el, verb, C.at, ha.p, func(): Hearth.conjure(ha))
		elif Troubles.answers(el, verb).is_empty() and not Crossing.answers(el, verb).is_empty():
			# a river, a flow of lava or a chasm (v0.80)
			var cr := Crossing.answers(el, verb)
			ConjureFX.release(el, verb, C.at, cr.p, func(): Crossing.conjure(el, verb, cr))
		elif Troubles.answers(el, verb).is_empty() and Hearth.answers(el, verb).has("do"):
			# nothing about: a campfire or a light
			var ha := Hearth.answers(el, verb)
			ConjureFX.release(el, verb, C.at, ha.p, func(): Hearth.conjure(ha))
		elif Troubles.answers(el, verb).is_empty():
			# nothing here answers: the circle cracks and crumbles
			C.fizzle = .8
			ConjureFX.fizzle(el, C.at)
			Run.txt(P.position.x, P.position.y - 70, Hearth.answers(el, verb).get("no", "Nothing here answers."), "#b9b3dc")
		else:
			# the circle flashes and a stream runs to the scene (or from it, absorbing); it takes hold where it arrives
			var t: Dictionary = Run.trouble
			ConjureFX.release(el, verb, C.at, Vector2(t.def.x, t.def.y), func(): Troubles.conjure(el, verb))


## Offer two blessings for an element, from a source (a trouble): two different ones, drawn from the pool.
static func offer(el: String, src: String) -> void:
	# a blessing told per element (Lingering) is only offered where that element has a status to lengthen
	var pool: Array = range(TroubleData.BLESSINGS.size()).filter(func(i): return not TroubleData.BLESSINGS[i].has("per") or TroubleData.BLESSINGS[i].per.has(el))
	var a: int = pool.pop_at(floori(Run.rand() * pool.size()) % pool.size())
	var b: int = pool.pop_at(floori(Run.rand() * pool.size()) % pool.size())
	Save.d.bless_offer = {"el": el, "src": src, "opts": [a, b]}
	Run.conj.pick = 0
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

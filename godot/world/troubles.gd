class_name Troubles
## Troubles in the world, solved with magic (troubles.ts; the tables are in data/troubles_data.gd). While one is
## active it has a stand-in creature in Run.E, so every spell form reaches it the way it reaches creatures; hit_enemy
## hands those hits to hit() instead. Its state lives in Run.trouble (a dictionary, empty when there is none).

static func T(s: String) -> String: return TranslationServer.translate(s)
static func cap(s: String) -> String: return s.left(1).to_upper() + s.substr(1) if s != "" else s
static func el_name(e: String) -> String: return T(MagicData.ELEMENTS[e].name)
static func form_name(f: String) -> String: return T(MagicData.FORMS[f].name)

## Troubles whose person has already remarked on it during this visit.
static var said := {}


## How much an element must do to a trouble for its marks to be complete (in units of the bar: two thirds of a fire).
const MARK_FULL := 45.0
## Seconds the first-harm warning stays up: longer than a reaction line, it is meant to be read.
const WARN_TIME := 3.5

static func kind_of(d: Dictionary) -> Dictionary: return TroubleData.KINDS[d.kind]


static func def(id: String) -> Dictionary:
	for d in TroubleData.TROUBLES:
		if d.id == id: return d
	return {}


## A trouble waits until you know a couple of elements, one of which can actually help.
static func can_help(d: Dictionary) -> bool:
	var known := MagicData.ELS.filter(func(e): return Rules.unlocked(e))
	return known.size() >= TroubleData.MIN_ELEMENTS and known.any(func(e): return TroubleData.GOOD_FITS.has(kind_of(d).fit[e]))


static func who_of(d: Dictionary) -> Dictionary:
	for n in WorldData.ZONES[d.zone].get("npcs", []):
		if n.id == d.who: return n
	return {}


static func who_name(d: Dictionary) -> String:
	var n := who_of(d)
	return T(n.name) if n else T("Someone")


static func state(id: String) -> Variant: return Save.d.get("troubles", {}).get(id)


## A lost one shows its ruins for a while, until it can happen again.
static func ruined(d: Dictionary) -> bool:
	var st = state(d.id)
	return st != null and st.state == "lost" and Save.d.played - st.at < d.again


static func pick(a: Array) -> String: return T(a[floori(Run.rand() * a.size()) % a.size()])


## The person in trouble says something (a speech bubble over them).
static func say(t: Dictionary, text: String) -> void:
	Run.bubble = {"who": t.def.who, "text": text, "t": 3.0}
	t.say_t = 3.2


## Every frame: start a trouble when you come near one that is waiting, and run the active one.
static func update(dt: float) -> void:
	if not Run.bubble.is_empty():
		Run.bubble.t -= dt
		if Run.bubble.t <= 0: Run.bubble = {}
	if not Run.card.is_empty():
		Run.card.t += dt
		if Run.card.t > Run.card.life: Run.card = {}
	if not Run.snap_after.is_empty():
		Run.snap_after.t -= dt
		if _playing(Run.snap_after.trouble):      # (neither the picture nor the book before it is over)
			Run.snap_after.t = maxf(Run.snap_after.t, .5)
			if not Run.open_deed.is_empty(): Run.open_deed.t = maxf(Run.open_deed.t, 2.6)      # (they thank you first)
		if Run.snap_after.t <= 0 and not Run.snap_busy and Run.snap_req.is_empty(): _snap_aftermath()
	if not Run.open_deed.is_empty() and CartScene.going(): Run.open_deed.t = maxf(Run.open_deed.t, .5)      # (you see them off)
	var P := Run.P
	var t: Dictionary = Run.trouble
	if t.is_empty():
		# People remember: walk past them while the aftermath is still there (or if you burned their home) and they say so.
		for d in TroubleData.TROUBLES:
			var st = state(d.id)
			if d.zone != Save.d.zone or st == null or said.has(d.id) or Spill.has_had(d) or Spill.on() and Spill.w.ph != "": continue
			var who := who_of(d)
			if who.is_empty() or P.position.distance_to(Vector2(who.x, who.y)) > 260: continue
			var recent: bool = Save.d.played - st.at < TroubleData.AFTERMATH
			if st.get("razed", false): Run.bubble = {"who": d.who, "text": pick(d.memory.razed), "t": 4.0}
			elif recent: Run.bubble = {"who": d.who, "text": _told(d, st) if st.state == "done" else T(d.memory.soon.lost), "t": 5.0}
			else: continue
			said[d.id] = true
		for d in TroubleData.TROUBLES:
			if d.zone != Save.d.zone: continue
			var st = state(d.id)
			if (st != null and st.state == "done") or ruined(d) or not can_help(d) or Flow.waits(d.id) or Drop.waits(d.id) or Spill.has_had(d): continue
			if P.position.distance_to(Vector2(d.x, d.y)) > 900: continue
			_begin(d)
			break
		return
	if t.after >= 0:
		t.after += dt
		if t.has("thank"):
			# (not before there is something to thank you for: the scene plays to its end)
			if t.after < .3: return
			t.thank += dt
			if _playing(t.def.id) and t.thank < 15: t.after = .3
			else: _thanked(t)
		if t.after > 4: Run.trouble = {}
		return
	var k := kind_of(t.def)
	if not t.chain.is_empty() and _chained(t, dt): return
	if Run.trouble != t or t.after >= 0: return
	t.age += dt
	t.v = minf(100, t.v + k.grow * dt)
	t.peak = maxf(t.peak, t.v)
	if t.v >= 100: t.full_t += dt
	if t.v >= 100:
		t.down += dt
		if t.down >= k.grace:
			_lose(t)
			return
	else: t.down = maxf(0, t.down - dt * 2)
	# The person reacts to what you are doing: cheering you on, urging you to hurry, or begging you to stop.
	t.recent *= exp(-dt / 1.2)
	t.say_t -= dt
	var mood := "worse" if t.recent < -1.5 else "help" if t.recent > 1.5 else "danger" if t.v >= 100 else ""
	# speak every few seconds, or at once when what you are doing changes from helping to hurting (or back)
	if mood != "" and (t.say_t <= 0 or (mood != t.mood and t.say_t < 2.6)):
		var fit = k.fit[t.last_el] if t.last_el != "" else null
		if mood == "worse":
			t.bad += 1
			say(t, pick(k.say.angry if t.bad >= 3 else k.say.worse))
		elif mood == "help": say(t, pick(k.say.slow if fit == "works" else k.say.help))
		else: say(t, pick(k.say.danger))
		t.mood = mood
	# a picture for your book, taken once it is well alight
	if t.snap == "" and t.age > 2 and not Run.snap_busy and Run.snap_req.is_empty():
		Run.snap_req = {"area": t.def.area, "with_you": false, "fn": func(s: String):
			if not Run.trouble.is_empty() and s != "": Run.trouble.snap = s}


static func _begin(d: Dictionary) -> void:
	var k := kind_of(d)
	var e := Enemy.new()
	e.team = "enemy"
	e.position = Vector2(d.x, d.y)
	e.r = d.r
	e.hp = 1e9
	e.max = 1e9
	e.sp = 0
	e.def = {"id": "trouble", "name": d.name, "c": "#000", "r": d.r, "sp": 0, "hp": 1e9, "dmg": 0, "xp": 0, "attacks": []}
	e.lvl = 0
	e.cd = 1e9
	e.aggro = true
	e.hx = d.x
	e.hy = d.y
	e.ename = d.name
	e.trouble = d.id
	e.visible = false
	Run.P.get_parent().add_creature(e)
	Run.trouble = {"def": d, "v": float(k.start), "down": 0.0, "ent": e, "did": {}, "forms": {}, "touched": [], "found": [], "recent": 0.0,
		"last_el": "", "bad": 0, "marks": {}, "state": "", "overdone": "", "via": {}, "cdid": {}, "cvia": {}, "first": "", "pair": {}, "chain": {}, "tried": false, "blessed": false, "knowing": {}, "dark_xp": {}, "say_t": 0.0, "mood": "", "after": -1.0, "age": 0.0, "snap": "", "peak": 0.0, "full_t": 0.0}
	# the cry comes from where the person is, not from the notifications (owner, 21 December)
	var who := who_of(d)
	Run.call_out(who_name(d), T(d.cry), Vector2(who.x, who.y) if who else Vector2(d.x, d.y))
	Run.bubble = {"who": d.who, "text": T(d.cry), "t": 4.0}


## A spell reached the trouble.
static func hit(e: Enemy, dmg: float, el: String, form) -> void:
	var t: Dictionary = Run.trouble
	if t.is_empty() or t.ent != e or t.after >= 0: return
	# (a spell answers for you: no more waiting)
	t.chain = {}
	var k := kind_of(t.def)
	# a state (frozen mud...) changes how some elements react, and some of them undo it
	var st_def: Dictionary = k.get("states", {}).get(t.state, {})
	var dv: float = st_def.get("react", {}).get(el, k.react[el]) * dmg / 25
	# (help that came through a state is remembered: fire that thawed the frost into water is not fire that burned)
	if st_def.get("react", {}).has(el) and dv < 0: t.via[el] = t.state
	if st_def.get("clear", []).has(el): t.state = ""
	t.v = clampf(t.v + dv, 0, 100)
	t.did[el] = t.did.get(el, 0.0) - dv
	# what each element leaves on it grows with every hit, helping or not (steel's blades change nothing but stay)
	t.marks[el] = minf(1.0, t.marks.get(el, 0.0) + maxf(absf(k.react[el]), 4.0) * dmg / 25 / MARK_FULL)
	# an element that has done enough, helping or harming, leaves the scene in its state (frost freezes the mud,
	# frosts the field; plant gets caught in the well's ice)
	for s in k.get("states", {}):
		var sd: Dictionary = k.states[s]
		if t.state == "" and sd.by == el and absf(t.did.get(el, 0.0)) >= sd.at and not sd.clear.has(el):
			t.state = s
			Run.txt(t.def.x, t.def.area[1] - 70, T(sd.line), MagicData.ELEMENTS[el].c, true)
	# and one used too hard ruins it outright (lightning burns the cart to ash)
	# (or a single blow too strong: earth or lightning that bursts the stones of the well apart)
	if (k.get("overdone", {}).has(el) and t.marks[el] >= k.overdone[el]) or (k.get("burst", {}).has(el) and dmg >= k.burst[el]):
		t.overdone = el
		_lose(t)
		return
	if form != null and dv < 0: t.forms[form] = t.forms.get(form, 0.0) - dv
	# switching from hurting to helping (or back) counts from the switch, so the reaction is immediate
	if (dv < 0 and t.recent < 0) or (dv > 0 and t.recent > 0): t.recent = 0.0
	t.recent -= dv
	t.last_el = el
	# Karma weighs intent: harm done when your field notes already say what this element does is a choice.
	# The first time it costs nothing, and a warning says it will from now on.
	if dv > 0 and not knows(k, el): warn(k, el)
	elif dv > 0:
		t.knowing[el] = t.knowing.get(el, 0.0) + dv
		# and darkness teaches from it
		if Karma.dark() > 0:
			var n := dv * KarmaData.DARK_HARM * Karma.dark()
			Rules.gain(el, n, false)
			t.dark_xp[el] = t.dark_xp.get(el, 0.0) + n
	var a: Array = t.def.area
	var at := Vector2(t.def.x + (Run.rand() - .5) * a[2] * .6, t.def.y + (Run.rand() - .5) * a[3] * .6)
	Run.ring(at.x, at.y, 26, MagicData.ELEMENTS[el].c if dv < 0 else "#ff7a3d", .3)
	if not t.touched.has(el):
		# The first time each element touches it, say what it does: that is how the player learns the world.
		t.touched.append(el)
		Run.txt(t.def.x, a[1] - 96, T(k.line[el]), MagicData.ELEMENTS[el].c if dv < 0 else "#ff9a7a", true)
		var note := "%s:%s" % [k.id, el]
		# Finding out what an element does to it teaches a little, once, even when it makes things worse.
		if not Save.d.notes.has(note):
			var n := roundi(TroubleData.BASE.mastery * TroubleData.FOUND_OUT)
			Save.d.notes.append(note)
			Rules.gain(el, n, false)
			t.found.append({"el": el, "n": n})
			Save.save()
	if t.v <= 0: _solve(t)


static func _found_rows(t: Dictionary) -> Array:
	return t.found.map(func(f): return [T("Found out: {line}").format({"line": T(f.get("line", kind_of(t.def).line[f.el]))}), "+%d %s" % [f.n, el_name(f.el)], MagicData.ELEMENTS[f.el].c])


## What a trouble within reach does when this element is created or absorbed here ({} if nothing answers).
static func answers(el: String, verb: String) -> Dictionary:
	var t: Dictionary = Run.trouble
	if t.is_empty() or t.after >= 0: return {}
	if Run.P.position.distance_to(Vector2(t.def.x, t.def.y)) > t.def.r + TroubleData.CONJURE.reach: return {}
	var k := kind_of(t.def)
	var two := PairData.of(k.id, t.first, el) if verb == "create" else {}
	if not two.is_empty(): return two
	# (what was done to it before can change what an element does: fire on a field that is white with frost)
	var then: Dictionary = k.get("states", {}).get(t.state, {}).get("conjure", {}).get(verb, {}).get(el, {})
	return then if not then.is_empty() else k.get("conjure", {}).get(verb, {}).get(el, {})


## Whether you already know that this element (or "absorb:<el>") harms this kind of trouble: your field notes say
## so, or you have been warned. Creating with an element and casting it share one warning.
static func knows(k: Dictionary, wk: String) -> bool:
	return Save.d.warned.has("%s:%s" % [k.id, wk]) or (not wk.contains(":") and Save.d.notes.has("%s:%s" % [k.id, wk]))


## The first harm with an element: no karma, but a warning over the reaction line (under it is the bar), in the colour of lost karma,
## that people will remember. Once per trouble kind and element; the field notes keep a cracked seal for it.
static func warn(k: Dictionary, wk: String, asked := false) -> void:
	var id := "%s:%s" % [k.id, wk]
	if Save.d.warned.has(id): return
	Save.d.warned.append(id)
	var t: Dictionary = Run.trouble
	# (unless they are about to say it to your face)
	if not asked: Run.txt(t.def.x, t.def.area[1] - 126, TroubleData.WARN.get(k.id, {}).get(wk, TroubleData.WARN_ANY), "#c07060", true, WARN_TIME)
	Save.save()


## A conjuring reached the trouble (Conjure): what that element does here when created or absorbed, if anything.
## Returns whether anything answered. A conjuring weighs as much as many spells; a malign one always counts as harm
## done knowingly (conjuring is deliberate). What it did is kept apart from the spells' work, so the fit and the
## words at the end can be the conjuring's.
static func conjure(el: String, verb: String) -> bool:
	var cj := answers(el, verb)
	if cj.is_empty(): return false
	var t: Dictionary = Run.trouble
	var k := kind_of(t.def)
	t.chain = {}
	if cj.has("fit") and not cj.has("v"):
		_paired(t, cj, el)
		return true
	var dv: float = cj.v
	t.v = clampf(t.v + dv, 0, 100)
	var key := "%s:%s" % [verb, el]
	t.cdid[key] = t.cdid.get(key, 0.0) - dv
	var then: bool = k.get("states", {}).get(t.state, {}).get("conjure", {}).get(verb, {}).has(el)
	if then: t.cvia[key] = t.state
	else: t.cvia.erase(key)
	t.did[el] = t.did.get(el, 0.0) - dv
	# what a creation leaves shows on the scene (an absorbing takes something away and leaves nothing of its own)
	if verb == "create": t.marks[el] = minf(1.0, t.marks.get(el, 0.0) + maxf(absf(dv), 15.0) / MARK_FULL)
	if (dv < 0 and t.recent < 0) or (dv > 0 and t.recent > 0): t.recent = 0.0
	t.recent -= dv
	t.last_el = el
	# some conjurings leave the scene in a state, as the spell would (the bog frozen hard, the slope bound by roots)
	if cj.has("state"): t.state = cj.state
	# (a malign one counts from the first time, double: it is sabotage, never a mistake)
	var wk := el if verb == "create" else key
	if dv > 0 and not cj.get("malign", false) and not Save.d.notes.has("%s:%s" % [k.id, key]) and not knows(k, wk): warn(k, wk, verb == "create" and PairData.mends(k.id, el))
	elif dv > 0:
		t.knowing[el] = t.knowing.get(el, 0.0) + dv * (2.0 if cj.get("malign", false) else 1.0)
	var a: Array = t.def.area
	Run.txt(t.def.x, a[1] - 96, T(cj.line), MagicData.ELEMENTS[el].c if dv < 0 else "#ff9a7a", true)
	var note := "%s:%s" % [k.id, key]
	if not then and not Save.d.notes.has(note):
		var n := roundi(TroubleData.BASE.mastery * TroubleData.FOUND_OUT)
		Save.d.notes.append(note)
		Rules.gain(el, n, false)
		t.found.append({"el": el, "n": n, "line": cj.line})
	# absorbing from a trouble blesses that element (once per trouble: one place never gives two)
	if verb == "absorb" and not t.blessed:
		t.blessed = true
		Conjure.offer(el, t.def.id)
	Save.save()
	if verb == "create":
		t.first = el
		if dv > 0 and PairData.mends(k.id, el): t.chain = {"side": "harm", "el": el, "wait": PairData.WAIT.harm, "cried": false, "save": Save.d}
		elif dv < 0 and t.v > 0: t.chain = {"side": "help", "wait": PairData.WAIT.help}
		elif t.v <= 0 and not t.tried and _ending(t).fit != "perfect":
			t.chain = {"side": "settled", "wait": PairData.WAIT.settled, "save": Save.d}
			return true
	if t.v <= 0: _solve(t)
	return true


## Two that go together: it is over, and what the first one harmed is put right.
static func _paired(t: Dictionary, two: Dictionary, el: String) -> void:
	var k := kind_of(t.def)
	if two.get("mend", false): t.knowing.erase(t.first)
	t.did[el] = maxf(0.0, t.did.get(el, 0.0)) + t.v
	t.marks[el] = 1.0
	t.v = 0.0
	t.recent = 0.0
	t.last_el = el
	t.pair = {"el": el, "fit": two.fit, "did": two.did, "look": two.get("look", ""), "before": two.get("before", "")}
	if not k.get("states", {}).get(t.state, {}).get("react", {}).has(el): t.state = ""
	else: t.via[el] = t.state
	Run.txt(t.def.x, t.def.area[1] - 96, T(two.line), MagicData.ELEMENTS[el].c, true)
	var note := "%s:pair:%s+%s" % [k.id, t.first, el]
	if not Save.d.notes.has(note):
		var n := roundi(TroubleData.BASE.mastery * TroubleData.FOUND_OUT)
		Save.d.notes.append(note)
		Rules.gain(el, n, false)
		t.found.append({"el": el, "n": n, "line": two.line})
	_solve(t)


## Between one conjuring and the next (v0.206) the trouble stands still. Returns whether it does.
static func _chained(t: Dictionary, dt: float) -> bool:
	var c: Dictionary = t.chain
	if Run.P.hp <= 0:
		t.chain = {}
		if t.v <= 0: _solve(t)
		return false
	var busy: bool = Conjure.is_open() or not Run.cfx.get("stream", {}).is_empty()
	if c.wait > 0:
		c.wait -= dt
		if c.wait > 0: return true
		# (first you see all that it did)
		if c.side == "harm" and _showing(t) and c.get("late", 0.0) < 5.0:
			c["late"] = c.get("late", 0.0) + dt
			c.wait = .001
			return true
		match c.side:
			"harm":
				var ask: String = T(PairData.ASK[kind_of(t.def).id][c.el])
				# (already at it: they say it all the same)
				if busy: say(t, ask)
				else: ChoiceView.me.ask(who_name(t.def), ask, PairData.MEND.map(T), func(i: int): _answer(t, i == 0))
			"settled":
				if not busy: ChoiceView.me.ask(who_name(t.def), T(PairData.BETTER), PairData.SETTLE.map(T), func(i: int): _answer(t, i == 1))
			# (in the middle of a fight your hands stay free)
			"help": if not busy and Run.fight <= 0: Conjure.again()
		return true
	if c.side == "harm":
		var far: float = Run.P.position.distance_to(Vector2(t.def.x, t.def.y)) - t.def.r - TroubleData.CONJURE.reach
		if far > PairData.GONE: _left(t)
		elif far > PairData.CRY and not c.cried:
			c.cried = true
			say(t, T(PairData.DONT_GO))
		return true
	if busy: return true
	t.chain = {}
	if c.side == "settled": _solve(t)
	return false


## Did making this element with the book harm it in a way that can be put right? Then it is done whole, whatever the bar says.
static func whole(t: Dictionary, el: String) -> bool:
	return t.get("cdid", {}).get("create:" + el, 0.0) < -1 and PairData.mends(kind_of(t.def).id, el)


## Is the scene still on its way to what it has to show?
static func _showing(t: Dictionary) -> bool:
	for g in ["endings", "marked"]:
		for s in Run.zone.get_tree().get_nodes_in_group(g):
			if s.has_method("on_its_way") and s.def.id == t.def.id: return s.on_its_way()
	return false


static func _answer(t: Dictionary, more: bool) -> void:
	if Run.trouble != t or t.chain.is_empty(): return
	if more:
		t.tried = true
		Conjure.again()
	elif t.chain.side == "harm": _left(t)
	else:
		t.chain = {}
		_solve(t)


## You made it worse, it could be put right, and you went: that is having wanted it.
static func _left(t: Dictionary) -> void:
	t.chain = {}
	t["left"] = true
	_lose(t)
	Run.bubble = {"who": t.def.who, "text": T(PairData.LEFT), "t": 5.0}
	said[t.def.id] = true


## The conjuring of an element that did most of what that element did here (helping or harming), or {}.
static func _conjured(t: Dictionary, el: String) -> Dictionary:
	var top := ""
	for key in t.get("cdid", {}):
		if key.ends_with(":" + el) and absf(t.cdid[key]) > absf(t.cdid.get(top, 0.0)): top = key
	if top == "" or absf(t.cdid[top]) * 2 <= absf(t.did.get(el, 0.0)): return {}
	var k := kind_of(t.def)
	return (k.states[t.cvia[top]] if t.cvia.has(top) else k).conjure[top.get_slice(":", 0)][el]


## What an element did here, in words: the conjuring's, if a conjuring did most of it.
static func _did(t: Dictionary, el: String) -> Array:
	var cj := _conjured(t, el)
	return cj.did if not cj.is_empty() else kind_of(t.def).did[el]


## The harm you did knowingly, and the element that did most of it.
static func _knowing(t: Dictionary) -> Array:
	var sum := 0.0
	var top := ""
	for el in t.knowing:
		sum += t.knowing[el]
		if top == "" or t.knowing[el] > t.knowing[top]: top = el
	return [sum, top]


## Karma for how it ended: shift it, leave word of it where it happened, and the reward rows that say so.
static func _karma(t: Dictionary, good: float, razed: bool) -> Array:
	var rows := []
	var kn := _knowing(t)
	var lost := minf(KarmaData.KNOWING_CAP, kn[0] * KarmaData.KNOWING_HARM) + (KarmaData.RAZED if razed else 0.0)
	var z: String = t.def.zone
	if good > 0:
		Karma.shift(good)
		Karma.word(z, "good", KarmaData.WORD_SOLVE.get(Save.d.troubles[t.def.id].get("fit", "works"), 10.0))
		rows.append([T("Karma"), "+%d" % roundi(good), "#ffe9a8"])
	if lost > 0:
		Karma.shift(-lost)
		Karma.word(z, "bad", KarmaData.WORD_RAZED if razed else lost * KarmaData.WORD_PER_KARMA)
		var why := T("you ruined it on purpose") if razed else T("you knew what {el} would do").format({"el": el_name(kn[1]).to_lower()})
		rows.append([T("Karma: {why}").format({"why": why}), "-%d" % roundi(lost), "#c07060"])
	for el in t.dark_xp:
		rows.append([T("Darkness taught you"), T("+{n} {el} mastery").format({"n": roundi(t.dark_xp[el]), "el": el_name(el)}), "#9a6aa8"])
	return rows


static func _worst(t: Dictionary) -> String:
	var w := ""
	for el in t.did:
		if t.did[el] < 0 and (w == "" or t.did[el] < t.did[w]): w = el
	return w


## How it would end as it is now: {el, fit, did}. Two conjurings that go together decide it; otherwise, the element that did most of the work.
static func _ending(t: Dictionary) -> Dictionary:
	if not t.pair.is_empty(): return t.pair
	var k := kind_of(t.def)
	var best := "water"
	var top := 0.0
	for el in t.did:
		if t.did[el] > top:
			top = t.did[el]
			best = el
	var via: Dictionary = k.get("states", {}).get(t.via.get(best, ""), {})
	# (if a conjuring of that element did most of its work, the conjuring's fit and words are the ones that count)
	var cj := _conjured(t, best)
	if not cj.is_empty(): via = {"fit": {best: cj.fit}, "did": {best: cj.did}}
	var fit: String = via.get("fit", {}).get(best, k.fit[best])
	return {"el": best, "fit": fit if TroubleData.GOOD_FITS.has(fit) else "works", "did": via.get("did", {}).get(best, k.did[best])}


static func _solve(t: Dictionary) -> void:
	# (nobody goes on calling for help: the call flies back to them)
	for c in Run.calls: if c.at.distance_to(Vector2(t.def.x, t.def.y)) < t.def.r + 500: c.t = maxf(c.t, Run.CALL_IN + c.hold)
	var k := kind_of(t.def)
	var end := _ending(t)
	var best: String = end.el
	var fit: String = end.fit
	var key := "%s:%s" % [k.id, best]
	var first: bool = not Save.d.solved.has(key)
	var base: int = TroubleData.BASE.mastery
	var bonus := roundi(base * TroubleData.FIT_BONUS[fit])
	var first_b := base if first else 0
	var form_b := roundi(base / 2.0)
	var xp: int = TroubleData.BASE.xp
	var xp_b := roundi(xp * TroubleData.FIT_BONUS[fit])
	# light teaches the helping
	var light_b := roundi((base + bonus) * KarmaData.LIGHT_SOLVE * Karma.light())
	Rules.gain(best, base + bonus + first_b + light_b, false)
	var form := ""
	var ftop := 0.0
	for f in t.forms:
		if t.forms[f] > ftop:
			ftop = t.forms[f]
			form = f
	if form != "": Rules.gain(form, form_b, false)
	Rules.gain_char_xp(xp + xp_b)
	if first: Save.d.solved.append(key)
	Save.d.troubles[t.def.id] = {"state": "done", "at": Save.d.played, "el": best, "fit": fit, "look": t.via.get(best, t.state), "out": SlideScene.drawn_out(t, best), "worse": t.get("worse", ""), "pair": t.pair.get("look", "")}
	Save.d.thanks = int(Save.d.get("thanks", 0)) + 1
	# The breakdown, one part per line, so the player sees what a better fit earned.
	var c: String = MagicData.ELEMENTS[best].c
	var en := el_name(best)
	var fitn := T(TroubleData.FIT_NAME[fit])
	var rows := [[T("Saved {name}").format({"name": T(t.def.name)}), T("+{n} {el} mastery").format({"n": base, "el": en}), c],
		[T("{fit} fit ({el})").format({"fit": fitn, "el": en}), T("+0 · a better fit earns more") if fit == "works" else "+%d" % bonus, "#a29dc8" if fit == "works" else "#ffd76a"]]
	if first: rows.append([T("First time with {el}").format({"el": en}), "+%d" % first_b, "#ffd76a"])
	if light_b > 0: rows.append([T("Your light"), "+%d" % light_b, "#ffe9a8"])
	if form != "": rows.append([T("Form: {form}").format({"form": form_name(form)}), T("+{n} {form} mastery").format({"n": form_b, "form": form_name(form)}), "#b9a8ff"])
	rows.append_array(_found_rows(t))
	rows.append([T("Experience"), "+%d" % xp + (", " + T("{fit} fit +{n}").format({"fit": fitn.to_lower(), "n": xp_b}) if xp_b else ""), "#dcd6ff"])
	# the sum, per element and form, so the book can close the ledger with a total
	rows.append_array(_karma(t, KarmaData.SOLVE[fit], false))
	var tot := {en: base + bonus + first_b + light_b}
	if form != "": tot[form_name(form)] = tot.get(form_name(form), 0) + form_b
	for f in t.found: tot[el_name(f.el)] = tot.get(el_name(f.el), 0) + f.n
	for el in t.dark_xp: tot[el_name(el)] = tot.get(el_name(el), 0) + roundi(t.dark_xp[el])
	var parts := []
	for n in tot: parts.append("+%d %s" % [tot[n], n])
	parts.append(T("+{n} experience").format({"n": xp + xp_b}))
	var total := [T("Total"), " · ".join(parts), "#ffd76a"]
	# The first time a scripted trouble ends, it is written into your book (which opens on it); later endings get a card.
	var kd := kind_of(t.def)
	var worst := _worst(t)
	if deed_of(t.def.id).is_empty():
		var how := T("A perfect fit.") if fit == "perfect" else T("A good fit.") if fit == "good" else T("It worked, though slowly.")
		var did_b: Array = end.did
		var after := cap(T("You {did}.").format({"did": T(did_b[0])})) + " " + how
		if worst != "": after += " " + cap(T("Before that, you {did}.").format({"did": T(t.pair.before if t.pair.get("before", "") != "" else _did(t, worst)[0])}))
		var rows2 := rows.duplicate()
		rows2.append(total)
		_record(t, "saved", after, cap(T("You {helped} by {doing}.").format({"helped": T(t.def.helped), "doing": T(did_b[1])})), rows2)
	else:
		t.card = {"title": cap(T("{name} saved!").format({"name": T(t.def.name)})), "sub": "%s: %s" % [who_name(t.def), T(t.def.thanks)], "rows": rows, "c": c, "good": true, "big": false, "t": 0.0, "life": 5.0}
	# (no rings round it: what the scene does, and their thanks, already say it)
	Run.bubble = {}
	t.thank = 0.0
	_end(t)
	t.after = 0.0
	Save.save()


## Is its scene still on its way to how it ends?
static func _playing(id: String) -> bool:
	return id == "rockslide" and SlideScene.moving() or id == "cartmud" and CartScene.moving() or EndingScene.moving(id)


## It is all there to be seen: now they thank you.
static func _thanked(t: Dictionary) -> void:
	t.erase("thank")
	if t.has("card"): Run.card = t.card
	say(t, T(t.def.thanks))


static func _lose(t: Dictionary) -> void:
	# A trouble you made worse on purpose (more harm than help) counts as razed, not just lost: the heaviest karma.
	var harm := 0.0
	var help := 0.0
	for el in t.did:
		if t.did[el] < 0: harm -= t.did[el]
		else: help += t.did[el]
	var razed: bool = (harm > 20 and harm > help) or t.overdone != "" or t.get("left", false)
	if razed:
		Save.d.razed = int(Save.d.get("razed", 0)) + 1
		Guild.on_trouble_razed()
	var worst: String = t.overdone if t.overdone != "" else _worst(t)
	var kd := kind_of(t.def)
	Save.d.troubles[t.def.id] = {"state": "lost", "at": Save.d.played, "razed": razed, "by": worst,
		"look": "overdone" if t.overdone != "" else t.state, "out": EndingScene._out(t, worst), "worse": t.get("worse", "")}
	var rows := [[T("Saving it"), T("nothing: it was lost"), "#a29dc8"]]
	if worst != "": rows.append([T("Bad choice: {el}").format({"el": el_name(worst)}), T(TroubleData.FIT_NAME[kd.fit[worst]]).to_lower(), "#ff9a7a"])
	rows.append_array(_found_rows(t))
	rows.append_array(_karma(t, 0.0, razed))
	var name := T(t.def.name)
	if deed_of(t.def.id).is_empty():
		var after: String
		var line: String
		if razed:
			after = cap(T("You {did} until nothing was left.").format({"did": T(_did(t, worst)[0])}))
			line = cap(T(kd.razed_line).format({"name": name, "doing": T(_did(t, worst)[1])}))
		else:
			after = T(kd.lost_after) + (" " + cap(T("You {did}.").format({"did": T(_did(t, worst)[0])})) if worst != "" else "")
			line = cap(T(kd.lost_line).format({"name": name}))
		_record(t, "razed" if razed else "lost", after, line, rows)
	else:
		Run.card = {"title": cap(T(kd.razed_title).format({"name": name}) if razed else T(kd.lost_title).format({"name": name})),
			"sub": "%s: %s" % [who_name(t.def), T(t.def.lost)], "rows": rows, "c": "#c07060", "good": false, "big": true, "t": 0.0, "life": 7.0}
	Run.bubble = {"who": t.def.who, "text": T(t.def.lost), "t": 4.0}
	_end(t)
	Run.trouble = {}
	Save.save()


static func deed_of(id: String) -> Dictionary:
	for d in Save.d.deeds:
		if d.trouble == id: return d
	return {}


## Write the deed into your book, and open the book on it a moment later (after the celebration).
static func _record(t: Dictionary, outcome: String, after: String, line: String, rows: Array) -> void:
	var d := {"id": "%s-%d" % [t.def.id, roundi(Save.d.played)], "trouble": t.def.id, "name": cap(T(t.def.name)), "outcome": outcome, "line": line,
		"before": T(t.def.before), "after": after, "rows": rows, "snap": t.snap, "snap2": "", "at": Save.d.played}
	Save.d.deeds.append(d)
	# a second picture once the aftermath has settled, then the book opens on the deed
	Run.snap_after = {"id": d.id, "trouble": t.def.id, "t": 2.2 if outcome == "saved" else .9, "tries": 0}
	Run.open_deed = {"id": d.id, "t": 2.9 if outcome == "saved" else 1.7}


static func _snap_aftermath() -> void:
	var A: Dictionary = Run.snap_after
	var d := def(A.trouble)
	var deed := {}
	for x in Save.d.deeds:
		if x.id == A.id: deed = x
	if d.is_empty() or deed.is_empty():
		Run.snap_after = {}
		return
	Run.snap_req = {"area": d.area, "with_you": true, "fn": func(s: String):
		A.tries += 1
		if s != "" or A.tries > 60:
			if s != "": deed.snap2 = s
			Run.snap_after = {}}


static func _end(t: Dictionary) -> void:
	var e: Enemy = t.ent
	Run.E.erase(e)
	if is_instance_valid(e): e.queue_free()


## Leaving the place: the trouble waits for you to come back (no one is punished for not noticing it).
static func leave() -> void:
	# (by another road is going off too; not if you died, nor if it is another game)
	var c: Dictionary = Run.trouble.get("chain", {})
	if c.get("side", "") in ["harm", "settled"] and is_same(c.save, Save.d):
		if c.side == "harm": _left(Run.trouble)
		else: _solve(Run.trouble)
		# (there is nothing here to take a picture of)
		Run.snap_after = {}
	if Run.trouble.has("card") and Run.trouble.has("thank"): Run.card = Run.trouble.card
	Run.trouble = {}
	Run.bubble = {}
	said.clear()


## What they say of how you saved it, by the element or by the two that did it together.
static func _told(d: Dictionary, st: Dictionary, soon := true) -> String:
	var two := PairData.left(st.get("pair", ""))
	if not two.is_empty(): return T(two.soon if soon else two.later)
	return T(d.memory.soon.get(st.el, d.memory.later.saved)) if soon else T(d.memory.later.by.get(st.el, ""))


## Talking to someone a trouble touched: they remember what you did (or refuse to talk to you). Empty when nothing to say.
static func talk(npc: String) -> Dictionary:
	for d in TroubleData.TROUBLES:
		var st = state(d.id)
		if d.who != npc or st == null: continue
		if st.get("razed", false): return {"text": pick(d.memory.razed), "refuse": true}
		var recent: bool = Save.d.played - st.at < TroubleData.AFTERMATH
		if st.state == "lost": return {"text": T(d.memory.soon.lost if recent else d.memory.later.lost), "refuse": false}
		if recent: return {"text": _told(d, st), "refuse": false}
		# long after: half the time they bring it up, with a memory of the element you used
		if Run.rand() < .5: return {"text": (T(d.memory.later.saved) + " " + _told(d, st, false)).strip_edges(), "refuse": false}
	return {}


## How much of a trouble's aftermath is still there: 1 at first, fading over the last third, 0 once cleared.
static func aftermath_left(id: String) -> float:
	var st = state(id)
	if st == null: return 0.0
	var age: float = Save.d.played - st.at
	if age >= TroubleData.AFTERMATH: return 0.0
	return minf(1, (TroubleData.AFTERMATH - age) / (TroubleData.AFTERMATH / 3.0))

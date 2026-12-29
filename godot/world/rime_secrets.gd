class_name RimeSecrets
extends Node2D
## Rimewater's secrets (v0.167; places and numbers in RimeSecretData, words in RimeSecretWords, what is drawn in RimeSecretArt).
##
## Yrsa's joke: five of the glass trees ring, each its own note, and Ilse hums a tune that lacks its end. Rung in its order, the ice falls off the big tree.
## The glove thief: a white fox. Her prints are only seen for a moment, as the beat goes over them, and they lead to her den.
## The giant's pick: three steps up the stopped waterfall, made of water that the beat freezes.
## Halvard's savings: the old chest, under the foot of the wall now. The ice closes a little with each beat.
## (The frozen flame is inside the flood, and waits for the dungeon.)
##
## Save.d.rime: sung; hum "" / "asked" / "told"; bark; joke "" / "wait" / "lost" / "laugh"; y "" / "told" / "seen"; glove "" / "seen" / "left" / "taken"; cash; wages;
## told, the village knows of the fox; asked and after, whom you have asked and who has said the last of it; steps, those that stand; pick; ice, it is open; halla, father.

static var w := {}
static var _full = null
var words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * RimeSecretData.T
static func _is() -> bool: return Save.d.get("rime") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("rime")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.rime = {}
	Save.d.rime.merge({"sung": false, "hum": "", "bark": false, "joke": "", "y": "", "glove": "", "cash": false, "wages": false, "told": false, "asked": [], "after": [], "steps": [], "pick": false, "ice": false, "halla": "", "father": false})
	_full = Save.d.rime
	return _full
static func _of(k: String, no = null) -> Variant: return Save.d.rime.get(k, no) if _is() else no
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)


## (The shell) Something here you could still find.
static func hidden() -> bool: return not _of("sung", false) or _of("glove", "") == "" or not Treasures.found("whistle") or not Chests.opened("river")
static func holds(x: String) -> bool:
	match x:
		"ice": return _of("ice", false)
		"sung": return _of("sung", false)
		"fox": return _of("glove", "") != ""
		"pick": return _of("pick", false)
		"knife": return _of("joke", "") != ""
		"halla": return Witch.named()
	return false


# ---------------------------------------------------------------- laying it out

## The stopped waterfall's solids are taken away: what you can stand on there is laid by hand (LEDGES).
static func on_map(m: Dictionary) -> void:
	if String(m.get("name", "")) != RimeSecretData.ZONE: return
	m.tris = m.tris.filter(func(t: Array) -> bool:
		var c := (Vector2(t[0], t[1]) + Vector2(t[2], t[3]) + Vector2(t[4], t[5])) / 3.0 / RimeSecretData.T
		return not (c.x < 15.2 and c.y > 47 and c.y < 73.5))


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	if zone.id != RimeSecretData.ZONE or not zone.map.has("pulse"): return
	var D := RimeSecretData
	var n := D.TREES.size()
	w = {"world": world, "zone": zone, "t": 0.0, "pr": -1.0, "pt": 0.0, "say": "", "say_t": 0.0, "ring": [], "melt": [], "at": [], "song": 0, "fall": 99.0, "hum": 6.0, "wet": [0.0, 0.0, 0.0], "grow": [1.0, 1.0, 1.0], "trees": [], "faces": [], "ent": null,
		"ice": 1.0, "hit": 0.0, "no": -9.0, "fox": {"p": sq(D.FOX), "turn": 2.4, "in": 0.0}, "prints": _prints(), "far": false}
	for i in n:
		w.ring.append(-99.0)
		w.at.append(-99.0)
		w.melt.append(false)
		w.trees.append(Spire._stand_in(world, sq(D.TREES[i]), D.TREE_R, "rimetree-%d" % i))
	for i in 3: w.faces.append(null if _of("steps", []).has(i) else Spire._stand_in(world, _face(i), D.FACE_R, "rimestep-%d" % i))
	# the ledges: what is round each of them holds you
	var x0 := -6.0
	for q in [[x0, 47.0, 15.2, 66.2], [x0, 72.9, 15.0, 73.5], [14.3, 66.2, 15.2, 73.5], [x0, 66.2, 1.9, 72.9], [5.8, 66.2, 6.2, 72.9], [10.0, 66.2, 10.5, 72.9]]: _wall(zone, Rect2(q[0], q[1], q[2] - q[0], q[3] - q[1]))
	_wall(zone, Rect2(D.HEAD[0] - .6, D.HEAD[1] - 1.1, .8, 2.2))
	if not _of("ice", false): w.ent = Spire._stand_in(world, sq(D.HOARD), D.HOARD_R, "rimehoard")
	Deep._disc(zone, sq(D.DEN) + Vector2(-4, -20), 22, Zone.L_WALK)
	var v := RimeSecrets.new()
	v.name = "RimeSecrets"
	v.z_index = 1
	zone.add_child(v)


func _ready() -> void:
	words = Node2D.new()
	words.z_index = 9
	words.visibility_layer = GameWorld.LABELS
	words.draw.connect(func(): RimeSecretArt.words(words))
	add_child(words)


func _process(_dt: float) -> void:
	if not on(): return
	queue_redraw()
	words.queue_redraw()


func _draw() -> void: if on(): RimeSecretArt.draw(self)


static func _wall(zone: Zone, r: Rect2) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	var c := CollisionShape2D.new()
	var s := RectangleShape2D.new()
	s.size = r.size * RimeSecretData.T
	c.shape = s
	c.position = r.get_center() * RimeSecretData.T
	b.add_child(c)
	zone.add_child(b)


static func _gone(e) -> void:
	if e == null: return
	Run.E.erase(e)
	if is_instance_valid(e): e.queue_free()


static func say(s: String) -> void:
	if not on(): return
	w.say = s
	w.say_t = 0.0


static func _no(s: String, p: Vector2) -> void:
	if Run.time - float(w.no) < 4: return
	w.no = Run.time
	Run.txt(p.x, p.y - 34, T(s), "#cfe6f2", true, 2.2)


# ---------------------------------------------------------------- what your spells do here

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("rimetree-") or e.trouble.begins_with("rimestep-") or e.trouble == "rimehoard"
static func hit(e: Enemy, el: String, form: String) -> void:
	if not on(): return
	var held: bool = form in SpireData.HELD_FORMS
	if e.trouble == "rimehoard":
		if RimeSecretData.OPENS.has(el): _open(RimeSecretData.OPENS_HELD if held else float(RimeSecretData.OPENS[el]))
		else: _no(RimeSecretWords.NO, e.position)
		return
	var i := int(e.trouble.get_slice("-", 1))
	if e.trouble.begins_with("rimestep-"): return pour(i, el, held)
	if Run.time - float(w.at[i]) < (RimeSecretData.HELD_GAP if held else .12): return
	w.at[i] = Run.time
	if RimeSecretData.MELTS.has(el):
		w.melt[i] = true
		w.ring[i] = -99.0
		Sound.play("hit_water", e.position, -6, 1.2)
		return
	if el == "wind":
		# all of them at once, one behind another: that is not playing
		for k in w.trees.size():
			w.at[k] = Run.time
			if not w.melt[k]: _note(k, -6.0)
		w.song = 0
		return
	strike(i)


static func _note(i: int, db := 0.0) -> void:
	w.ring[i] = Run.time
	Sound.play("bell", sq(RimeSecretData.TREES[i]), db - 5, RimeSecretData.GLASS * RimeSecretData.PITCH[RimeSecretData.NOTES[i]])


## One of them is struck. In the song's order they go on ringing; out of it, the others stop.
static func strike(i: int) -> void:
	var D := RimeSecretData
	if w.melt[i]: return _no(RimeSecretWords.DRIPS, sq(D.TREES[i]))
	_note(i)
	if _of("sung", false): return
	if D.SONG[w.song] == i:
		w.song += 1
		if w.song == D.SONG.size(): _sung()
		return
	if w.song > 1: _no(RimeSecretWords.HUSH, Run.P.position)
	w.song = 1 if D.SONG[0] == i else 0


## Those that are still ringing.
static func rings(i: int) -> bool: return w.song > RimeSecretData.SONG.find(i) or w.fall < 3.0


static func _sung() -> void:
	_d().sung = true
	w.fall = 0.0
	w.song = 0
	for i in RimeSecretData.SONG.size(): Sound.play("bell", sq(RimeSecretData.BIG), -10, RimeSecretData.GLASS * RimeSecretData.PITCH[i])
	Run.shake = maxf(Run.shake, 3.0)
	Sound.play("hit_frost", sq(RimeSecretData.BIG), 3, .6)
	Run.toast(T(RimeSecretWords.FALLS), Color("#cfeaff"))
	Save.save()


# ---------------------------------------------------------------- the waterfall

static func _face(i: int) -> Vector2: return (sq(RimeSecretData.STEPS[i][0]) + sq(RimeSecretData.STEPS[i][1])) / 2
static func stands(i: int) -> bool: return _of("steps", []).has(i)
## Can you reach that one from where you are, or has the one below still to be made?
static func pour(i: int, el: String, held: bool) -> void:
	var D := RimeSecretData
	if stands(i): return
	if D.POURS.has(el):
		if w.wet[i] >= 1: return
		w.wet[i] = minf(1, w.wet[i] + (D.POUR_HELD if held else float(D.POURS[el])))
		if w.wet[i] >= 1:
			Sound.play("hit_water", _face(i), -3, .9)
			_no(RimeSecretWords.WET, _face(i))
	elif el == "frost" and w.wet[i] > 0: _freeze(i)
	else: _no(RimeSecretWords.DRY, _face(i))


static func _freeze(i: int) -> void:
	_d().steps.append(i)
	w.wet[i] = 0.0
	w.grow[i] = 0.0
	_gone(w.faces[i])
	w.faces[i] = null
	Sound.play("hit_frost", _face(i), 0, .8)
	Run.txt(_face(i).x, _face(i).y - 34, T(RimeSecretWords.STANDS), "#cfeaff", true, 2.0)
	Save.save()


## (the book) Water made there, or frost on what is wet.
static func answers(el: String, verb: String) -> Dictionary:
	if not on() or verb != "create" or el not in ["water", "steam", "frost"]: return {}
	for i in 3:
		if stands(i) or Run.P.position.distance_to(_face(i)) > TroubleData.CONJURE.reach + 60: continue
		if el == "frost" and w.wet[i] > 0 or el != "frost" and w.wet[i] < 1: return {"p": _face(i), "name": RimeSecretWords.FACE, "i": i}
	return {}
static func conjure(el: String, verb: String, i: int) -> void:
	var note := "rime:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	if el == "frost": return _freeze(i)
	w.wet[i] = .99
	pour(i, "water", false)


# ---------------------------------------------------------------- the savings

static func _open(by: float) -> void:
	if w.ent == null: return
	w.ice = maxf(0, w.ice - by)
	Sound.play("hit_frost", sq(RimeSecretData.HOARD), -8, 1.3)
	if w.ice > 0: return
	_gone(w.ent)
	w.ent = null
	_d().ice = true
	Sound.play("hit_frost", sq(RimeSecretData.HOARD), 0, .8)
	Run.toast(T(RimeSecretWords.OPEN), Color("#cfeaff"))
	Chests.lay(w.zone)
	Save.save()


# ---------------------------------------------------------------- her prints

## Where each one falls: [place, which way].
static func _prints() -> Array:
	var c := Curve2D.new()
	var q: Array = RimeSecretData.TRAIL
	for i in q.size():
		var a := sq(q[maxi(0, i - 1)])
		var b := sq(q[mini(q.size() - 1, i + 1)])
		c.add_point(sq(q[i]), (a - b) / 6, (b - a) / 6)
	var out := []
	var far := c.get_baked_length()
	var i := 0
	while i * RimeSecretData.STEP < far:
		var t := c.sample_baked_with_rotation(i * RimeSecretData.STEP)
		out.append([t.origin + t.y * (5.5 if i % 2 else -5.5), t.x.angle()])
		i += 1
	return out


## How much of what is at p the last beat still shows: 1 as it goes over it, 0 when it has gone.
static func shown(p: Vector2) -> float:
	var ago: float = Pulse.w.t - p.distance_to(Pulse.w.heart) / PulseData.SPEED
	return 0.0 if ago < 0 or w.t < Pulse.w.t - .01 and w.t < ago else clampf((RimeSecretData.SHOWS - ago) / RimeSecretData.FADES, 0, 1)


# ---------------------------------------------------------------- what you can do

static func near(p: Vector2) -> String:
	if not on() or Grip.busy() or Run.fight > 0 or not Run.P.hop.is_empty(): return ""
	var D := RimeSecretData
	if _of("sung", false) and w.fall > D.FALLS_FOR and p.distance_to(sq(D.BIG)) < D.BY_BIG: return "rime:bark"
	for i in D.TREES.size(): if p.distance_to(sq(D.TREES[i])) < D.BY_TREE: return "rime:tree-%d" % i
	if p.distance_to(sq(D.DEN)) < D.BY_DEN: return "rime:gone" if _of("glove", "") == "taken" else "rime:den"
	if _peg() and p.distance_to(sq(D.PEG)) < 52: return "rime:peg"
	if ledge(p) == 2 and p.distance_to((sq(D.HEAD) + sq(D.HAFT)) / 2) < D.BY_PICK and p.x < 4.4 * D.T: return "rime:pick"
	for i in 3: if stands(i):
		if p.distance_to(sq(D.STEPS[i][0])) < D.BY_STEP: return "rime:climb-%d" % i
		if p.distance_to(sq(D.STEPS[i][1])) < D.BY_STEP: return "rime:down-%d" % i
	if w.ent != null and p.distance_to(sq(D.HOARD)) < 92: return "rime:hoard"
	if Chests.opened("river") and not Treasures.found("letter") and p.distance_to(sq(D.HOARD)) < 92: return "rime:letter"
	return ""


## Which of the ledges that is, or -1.
static func ledge(p: Vector2) -> int:
	var q := p / RimeSecretData.T
	for i in 3:
		var l: Array = RimeSecretData.LEDGES[i]
		if q.x > l[0] - .3 and q.x < l[1] + .3 and q.y > l[2] - .3 and q.y < l[3] + .3: return i
	return -1


static func _peg() -> bool: return _of("told", false) and _of("glove", "") == "left"


## "" or what the talk window has to open with.
static func use(what: String) -> String:
	if not on(): return ""
	var D := RimeSecretData
	var k := what.get_slice(":", 1).get_slice("-", 0)
	var i := int(what.get_slice("-", 1)) if what.contains("-") else 0
	match k:
		"tree": if Run.time - float(w.at[i]) > .25:
			w.at[i] = Run.time
			strike(i)
		"bark": Run.front_now = "bark"
		"pick":
			_d().pick = true
			Run.front_now = "pick"
		"den": return "rime:den"
		"gone": say(RimeSecretWords.GONE)
		"peg": say(RimeSecretWords.PEG)
		"climb", "down":
			var up: bool = k == "climb"
			Run.P.hop = {"from": Run.P.position, "to": sq(D.STEPS[i][1 if up else 0]), "t": 0.0, "h": 6.0, "long": D.CLIMBS}
			Sound.play("step", Run.P.position, 2, .8)
		"hoard": if w.hit <= 0:
			w.hit = D.CHIP_EVERY
			_open(D.CHIP)
		"letter": Treasures.give("letter")
	return ""


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	var D := RimeSecretData
	var P := Run.P
	w.t += dt
	w.say_t += dt
	w.hit = maxf(0, w.hit - dt)
	w.fall += dt
	for i in 3: w.grow[i] = minf(1, w.grow[i] + dt * 2.5)
	var ring: float = Pulse.w.ring
	if ring >= 0:
		var was: float = w.pr if w.pr <= ring else -1.0
		var over := func(p: Vector2) -> bool:
			var f: float = p.distance_to(Pulse.w.heart)
			return f > was and f <= ring
		for i in D.TREES.size(): if w.melt[i] and over.call(sq(D.TREES[i])): w.melt[i] = false
		for i in 3: if w.wet[i] > 0 and over.call(_face(i)):
			if P.hop.is_empty() and P.position.distance_to(sq(D.STEPS[i][0])) < D.PUDDLE:
				Combat.freeze_e(P, D.HOLDS)
				_no(RimeSecretWords.CAUGHT, P.position)
			if w.wet[i] >= 1: _freeze(i)
			else: w.wet[i] = 0.0
		if w.ent != null and w.ice < 1 and over.call(sq(D.HOARD)):
			w.ice = minf(1, w.ice + D.CLOSES)
			if P.position.distance_to(sq(D.HOARD)) < 300: say(RimeSecretWords.SHUT)
	w.pr = ring
	if Chests.opened("river") and not Treasures.found("letter") and P.position.distance_to(sq(D.HOARD)) < 110 and Run.mode == "play": Treasures.give("letter")
	if not w.far and not _of("pick", false) and P.position.distance_to(sq([9, 75.4])) < 260:
		w.far = true
		say(RimeSecretWords.FAR_UP)
	if not w.has("under") and w.ent != null and P.position.distance_to(sq(D.HOARD)) < 150:
		w.under = true
		say(RimeSecretWords.UNDER)
	_hum(dt)
	_fox(dt)


## Where Ilse is, if she is about.
static func ilse() -> Vector2: return Run.people.ilse.at if Run.people.has("ilse") and not ZoneMarks.gone("ilse") else Vector2.INF
## Which of its notes she is on: -1, she isn't humming. She stops before the last until she has been told it.
static func humming() -> float: return w.hum if w.hum >= 0 and w.hum < _notes() * RimeSecretData.HUM_NOTE + RimeSecretData.HUM_HOLDS else -1.0
## Ilse has nothing else on her mind: neither the wall, nor who comes out of it first, nor the well.
static func _easy() -> bool: return Drop.state() == "done" and (Thaw.state() == "done" or Drop.told() == "dead") and Save.d.get("troubles") is Dictionary and Save.d.troubles.has("frozenwell")
static func _notes() -> int: return RimeSecretData.SONG.size() - (0 if _of("hum", "") == "told" else 1)
static func _hum(dt: float) -> void:
	var D := RimeSecretData
	var p := ilse()
	if w.hum < 0 and (p == Vector2.INF or p.distance_to(Run.P.position) > D.HUM_NEAR or Run.fight > 0 or not _easy()): return
	var was: float = w.hum
	w.hum += dt
	for i in _notes(): if was < i * D.HUM_NOTE + .001 and w.hum >= i * D.HUM_NOTE + .001: Sound.play("organ", p if p != Vector2.INF else Run.P.position, -9, 1.0 * D.PITCH[D.NOTES[D.SONG[i]]])
	if w.hum > D.HUMS: w.hum = -.01


static func _fox(dt: float) -> void:
	var D := RimeSecretData
	var f: Dictionary = w.fox
	var far := Run.P.position.distance_to(sq(D.DEN))
	var shy: float = D.FOX_SHY if _of("glove", "") != "left" else 60.0
	if far < shy: f.go = true
	elif far > (D.FOX_BACK if shy > 100 else 110.0): f.go = false
	var was: float = f.in
	f.in = move_toward(f.in, 1.0 if f.get("go", false) else 0.0, dt * 2.4)
	f.p = sq(D.FOX).lerp(sq(D.DEN) + Vector2(8, 6), smoothstep(0, 1, f.in))
	var want: float = (sq(D.DEN) - sq(D.FOX)).angle() if f.in > was else (sq(D.FOX) - sq(D.DEN)).angle() if f.in < was else (Run.P.position - f.p).angle() if far < 900 else 2.4
	f.turn = lerp_angle(f.turn, want, 1 - exp(-9 * dt))


# ---------------------------------------------------------------- who says what

## (Dialog) What they say when there is nothing else between you, with what you can tell them or ask them of all this.
static func more(id: String, d: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if d.is_empty() or not d.has("options") or d.options.is_empty(): return d
	var last: String = d.options[-1].label
	if last not in [T("Goodbye."), T("Farewell"), T("Leave")]: return d
	if id == "halla": return _halla(d, reopen) if Witch.end() == "trust" and Witch.mode() == "" else d
	if not on() or not RimeSecretWords.GLOVE.has(id) and id != "yrsa" or Karma.hostile(RimeSecretData.ZONE): return d
	var text: String = d.text
	var add := []
	var bye: Dictionary = d.options[-1]
	var to := func(q: String, f: Callable) -> void: add.append({"label": T(q), "fn": func():
		Run.dialog_next = f.call()
		reopen.call()})
	var box := func(s: String, opts := []) -> Dictionary: return Treasures._said(d, T(s), opts if not opts.is_empty() else [bye])
	var s := _d()
	var W := RimeSecretWords
	# the last of it, once each
	if s.told and s.told_to != id and not s.after.has(id) and W.AFTER_FOX.has(id) and d.options.size() == 1:
		s.after.append(id)
		text = T((W.AFTER_FOX if s.glove == "left" else W.AFTER_BACK)[id])
	elif id == "eskil" and s.y == "told" and d.options.size() == 1:
		s.y = "seen"
		text = T(W.E_AFTER)
	elif id == "yrsa" and s.joke == "laugh" and s.y == "":
		s.y = "told"
		People.add("yrsa", "rime_began")
		text = T(W.Y_AFTER)
	if id == "ilse":
		if s.sung and s.hum != "told": to.call(W.Q_HUMMED, func():
			s.hum = "told"
			Save.save()
			return box.call(W.I_HUMMED))
		elif s.hum == "" and not s.sung and _easy(): to.call(W.Q_HUM, func():
			s.hum = "asked"
			return box.call(W.I_HUM))
	if id == "eskil" and s.bark and s.joke == "": _joke(to, box, bye, reopen)
	elif id == "eskil" and s.joke == "wait" and _knows_end(): to.call(RimeSecretWords.Q_WHOLE, func(): return _whole(box, bye, reopen))
	elif id == "eskil" and s.joke != "" and Treasures.has("knife"): to.call(W.Q_GIVE, func(): return _give_knife(box))
	if id == "yrsa" and s.bark and s.joke != "laugh" and not s.get("asked_y", false): to.call(W.Q_BEGIN, func():
		s.asked_y = true
		return box.call(W.Y_BEGIN))
	if W.PICK_SAID.has(id) and s.pick and not s.asked.has("pick_" + id): to.call(W.Q_PICK, func():
		s.asked.append("pick_" + id)
		return box.call(W.PICK_SAID[id]))
	if W.GLOVE.has(id) and not s.told:
		if s.glove in ["left", "taken"]: to.call(W.Q_FOX if s.glove == "left" else W.Q_BACK, func():
			s.told = true
			s.told_to = id
			if s.glove == "left": Karma.shift(2)
			Karma.word(RimeSecretData.ZONE, "good", 6.0)
			Save.save()
			return box.call((W.SAID_FOX if s.glove == "left" else W.SAID_BACK)[id]))
		elif not s.asked.has(id): to.call(W.Q_GLOVE, func():
			s.asked.append(id)
			return box.call(W.GLOVE[id]))
	if id == "anders" and s.cash and not s.wages and Purse.coins() >= RimeSecretData.CASH: add.append({"label": T(W.Q_WAGES).format({"c": Purse.say(RimeSecretData.CASH)}), "fn": func():
		if Purse.spend(RimeSecretData.CASH):
			s.wages = true
			Karma.shift(2)
			Save.save()
			Run.dialog_next = box.call(W.A_WAGES)
		reopen.call()})
	if add.is_empty() and text == d.text: return d
	return Treasures._said(d, text, d.options.slice(0, -1) + add + [bye])


static func _knows_end() -> bool: return Thaw.who() == "yrsa" and Thaw.state() == "done" and Thaw.end() == "alive"
static func _joke(to: Callable, box: Callable, bye: Dictionary, reopen: Callable) -> void:
	var W := RimeSecretWords
	var s := _d()
	var then := func(q: String, f: Callable) -> Dictionary: return {"label": T(q), "fn": func():
		Run.dialog_next = f.call()
		reopen.call()}
	var tell := func() -> Dictionary:
		if _knows_end(): return then.call(W.Q_WHOLE, func(): return _whole(box, bye, reopen))
		var dead: bool = Thaw.who() == "yrsa" and Thaw.end() == "dead"
		return then.call(W.Q_START, func(): return box.call(W.E_LOST if dead else W.E_WAITS, _told("lost" if dead else "wait", box, bye, reopen)))
	if Treasures.has("knife"): to.call(W.Q_KNIFE, func(): return box.call(W.E_KNIFE, [then.call(W.Q_WHERE, func(): return box.call(W.E_TREE, [tell.call()]))]))
	else: to.call(W.Q_TREE, func(): return box.call(W.E_TREE, [tell.call()]))


## He has heard it, all of it or half: what you can do next.
static func _told(how: String, box: Callable, bye: Dictionary, reopen: Callable) -> Array:
	_d().joke = how
	People.add("eskil", "rime_joke_" + how)
	if how == "laugh": Karma.shift(1)
	Save.save()
	return ([{"label": T(RimeSecretWords.Q_GIVE), "fn": func():
		Run.dialog_next = _give_knife(box)
		reopen.call()}] if Treasures.has("knife") else []) + [{"label": T(RimeSecretWords.Q_KEEP), "fn": bye.fn}]
static func _whole(box: Callable, bye: Dictionary, reopen: Callable) -> Dictionary:
	return box.call(RimeSecretWords.E_LAUGH, [{"label": T(RimeSecretWords.Q_ON), "fn": func():
		Run.dialog_next = box.call(RimeSecretWords.E_LAUGH2, _told("laugh", box, bye, reopen))
		reopen.call()}])


static func _give_knife(box: Callable) -> Dictionary:
	Treasures.part("knife", "eskil")
	People.add("eskil", "rime_knife")
	Karma.shift(1)
	return box.call(RimeSecretWords.E_GIVE)


## The one on the ice, at home: her father's letter, and that he is alive.
static func _halla(d: Dictionary, reopen: Callable) -> Dictionary:
	var W := RimeSecretWords
	var s := _d()
	var bye: Dictionary = d.options[-1]
	var then := func(q: String, f: Callable) -> Dictionary: return {"label": T(q), "fn": func():
		Run.dialog_next = f.call()
		reopen.call()}
	var alive := func() -> Array:
		if s.father or Drop.told() not in ["all", "some", "late"]: return [bye]
		return [then.call(W.Q_ALIVE, func():
			s.father = true
			People.add("halla", "rime_father")
			Save.save()
			return Treasures._said(d, T(W.H_ALIVE), [then.call(W.Q_ON, func(): return Treasures._said(d, T(W.H_ALIVE2), [bye]))])), {"label": T(W.Q_LET), "fn": bye.fn}]
	if s.halla == "":
		if not Treasures.has("letter"): return d
		return Treasures._said(d, d.text, d.options.slice(0, -1) + [then.call(W.Q_LETTER, func():
			s.halla = "read"
			Treasures.part("letter", "halla")
			People.add("halla", "rime_letter")
			Karma.shift(1)
			return Treasures._said(d, W.H_READS, [then.call(W.Q_ON, func():
				var opts: Array = alive.call()
				if Purse.coins() >= RimeSecretData.SAVED: opts = [{"label": T(W.Q_MONEY).format({"c": Purse.say(RimeSecretData.SAVED)}), "fn": func():
					if Purse.spend(RimeSecretData.SAVED):
						s.halla = "money"
						People.add("halla", "rime_money")
						Karma.shift(2)
						Save.save()
						Run.dialog_next = Treasures._said(d, T(W.H_MONEY), alive.call())
					reopen.call()}] + opts
				return Treasures._said(d, T(W.H_LETTER), opts))])), bye])
	var more_: Array = alive.call()
	var text: String = d.text
	if not s.get("h_after", false) and s.father == (more_.size() == 1):
		s.h_after = true
		text = T(W.H_AFTER)
	return Treasures._said(d, text, d.options.slice(0, -1) + (more_ if more_.size() == 1 else [more_[0], bye]))


## Under the fallen pine.
static func den(close: Callable, reopen: Callable) -> Dictionary:
	var W := RimeSecretWords
	var s := _d()
	var n := {"id": "den", "name": T(W.DEN), "role": "", "c": "#dfe8f2"}
	var fresh: bool = s.glove in ["", "seen"]
	if s.glove == "":
		s.glove = "seen"
		Save.save()
	var opts := []
	if not s.cash: opts.append({"label": T(W.Q_CASH), "fn": func():
		s.cash = true
		Purse.gain(RimeSecretData.CASH)
		Save.save()
		Run.dialog_next = Quests._say(n, T(W.D_CASH), [{"label": T(W.Q_ON), "fn": func(): reopen.call()}])
		reopen.call()})
	if fresh:
		opts.append({"label": T(W.Q_TAKE), "fn": func():
			s.glove = "taken"
			Save.save()
			Run.dialog_next = Quests._say(n, T(W.D_TAKE), [{"label": T("Leave"), "fn": close}])
			reopen.call()})
		opts.append({"label": T(W.Q_LEAVE), "fn": func():
			s.glove = "left"
			Save.save()
			close.call()})
	else: opts.append({"label": T("Leave"), "fn": close})
	return Quests._say(n, T(W.D_LOOK if fresh else W.D_AWAKE), opts)


# ---------------------------------------------------------------- the panel

static func rehearse(world: GameWorld, what: String) -> void:
	var D := RimeSecretData
	Save.d.rime = {}
	_full = null
	var d := _d()
	Save.d.pulse = {"cleft": true, "felt": true}
	Save.d.treasures = {"have": [], "gone": {}}
	Runes._d().chests.erase("river")
	var at := {"hum": [106.4, 57.4], "trees": [106, 31.4], "bark": [108.4, 30.6], "trail": [113.4, 60.6], "den": [159, 117.4], "found": [108, 60], "climb": [12.3, 76], "pick": [4.4, 71.4], "hoard": [87.6, 81.2]}
	Drop._d().merge({"state": "done", "told": "all"}, true)
	Save.d.quests[DropData.QUEST] = {"state": "done", "n": 0}
	Thaw._d().merge({"state": "done", "who": "yrsa", "end": "alive"}, true)
	Save.d.quests[ThawData.QUEST] = {"state": "done", "n": 0}
	if not Save.d.get("troubles") is Dictionary: Save.d.troubles = {}
	Save.d.troubles.frozenwell = {"state": "done", "at": Save.d.played, "el": "steam", "fit": "perfect", "look": "", "by": "you"}
	match what:
		"bark": d.sung = true
		"pick": d.steps = [0, 1, 2]
		"found":
			d.merge({"glove": "left", "cash": true, "bark": true, "sung": true, "pick": true}, true)
			Purse._d().coins = maxi(Purse.coins(), 100)
			Treasures.give("knife")
		"halla":
			d.ice = true
			Treasures.give("letter")
			Purse._d().coins = maxi(Purse.coins(), 100)
			return Witch.rehearse(world, "truth")
	world.enter_zone(D.ZONE, sq(at[what]))
	if what in ["trail", "hoard", "climb"]: Pulse.w.t = PulseData.EVERY - 5.0


class_name Armours
## Your armours (v0.224, docs/armaduras.md; numbers in ArmourData, drawn by ArmourFX): you dress in your element with a key and take it off with the same one.
## While you wear it blows take your mana instead of your health, and your mana doesn't come back by itself. After six seconds it is complete.
## Run.ARMS holds the one you wear and those on their way out: {el, t, grown (how long toward complete), full (complete since, or -1), of (who wears it, if not you), c (where they are),
## off (since it was taken off, or -1), why ("off", "broke", "time"), base, mods, tier, slot, storey, seed, s (each element's own), fx (what is only seen), later ([when, what])}.

static var _was := [false, false, false, false]
static var _eaten := [false, false, false, false]
static var _kept := {}        # (Quick change: {el, t, grown})
static var spared := 0.0      # (what the last blow took of your mana instead: Combat.deal)
static var _by = null         # (who is striking you now: for the one that breaks it)


static func K(el: String) -> Dictionary: return ArmourData.KINDS[el]
static func M(n: String) -> bool: return Rules.mile("armour", n)
static func rune(w: Dictionary, id: String) -> bool: return w.mods.get("runes", []).has(id)
static func haste(w: Dictionary) -> float: return clampf(1 + w.mods.get("speed", 0.0), .3, 3.0)
static func wider(w: Dictionary) -> float: return ArmourData.WIDER if rune(w, "seeking") else 1.0
static func whole() -> float: return ArmourData.SOON if M("Well fitted") else ArmourData.WHOLE
static func _here(e) -> bool: return is_instance_valid(e) and e is Enemy and e.hp > 0 and e.yielded == "" and e.trouble == "" and not e.sunk
static func _dir(a: float) -> Vector2: return Vector2.from_angle(a)


## The one that is on, if there is one; and the one that is on you.
static func worn() -> Dictionary:
	for w in Run.ARMS: if w.off < 0: return w
	return {}
static func yours(el := "") -> Dictionary:
	for w in Run.ARMS: if w.off < 0 and w.of == null and (el == "" or w.el == el): return w
	return {}
static func complete(el: String) -> Dictionary:
	var w := yours(el)
	return w if not w.is_empty() and w.full >= 0 else {}
static func dry() -> bool: return Run.ARMS.any(func(w): return w.off < 0 and not w.has("echo") and w.el != "dark")      # (your mana doesn't come back by itself)
static func firm() -> bool: return not yours("earth").is_empty()
static func floats() -> bool: return not yours("wind").is_empty()
static func drain(w: Dictionary) -> float: return 0.0 if w.has("echo") or w.el == "dark" else costs(w.mods.get("mana", 0.0))
## What a second in it costs, with this much off (mods.mana).
static func costs(less: float) -> float: return Rules.max_mana() * ArmourData.COST * maxf(ArmourData.DEAR, (1 + less) * (1 - ArmourData.THRIFT if M("Light load") else 1.0))


static func wipe() -> void:
	_was = [false, false, false, false]
	_eaten = [false, false, false, false]
	_kept = {}
	if Run != null: for w in Run.ARMS: _bare(w)


static func _bare(w: Dictionary) -> void:
	if w.s.has("body") and is_instance_valid(w.s.body): w.s.body.free()
	w.s.erase("body")


# ---------- on and off

static func cast(el: String, base: float, mods: Dictionary, aim: Vector2) -> void:
	for w in Run.ARMS: if w.off < 0: off(w, "off", false)
	var who = null
	if mods.get("runes", []).has("distance"):
		for m in Mates.list:
			if m.standing() and m.position.distance_to(aim) < ArmourData.AIM and m.position.distance_to(Run.P.position) < RuneData.FAR * (1 + mods.get("range", 0.0)) and (who == null or m.position.distance_to(aim) < who.position.distance_to(aim)): who = m
	if mods.get("runes", []).has("step"):
		var to = null
		for e in Run.E:
			if _here(e) and Storeys.reaches(Storeys.yours_now(), e) and e.position.distance_to(Run.P.position) < ArmourData.STEP + e.r and (to == null or e.position.distance_to(aim) < to.position.distance_to(aim)): to = e
		Spells.step_by(mods, to)
	put_on(el, base, mods, {"of": who})


static func put_on(el: String, base: float, mods: Dictionary, more := {}) -> Dictionary:
	var w := {"el": el, "of": null, "c": Run.P.position, "t": 0.0, "grown": 0.0, "full": -1.0, "off": -1.0, "why": "", "base": base, "mods": mods, "tier": int(mods.get("tier", 0)), "slot": int(mods.get("slot", -1)),
		"storey": Storeys.yours_now() if Storeys.on() else -1, "seed": randi() % 1000, "s": {}, "fx": [], "later": [], "k": 1.0, "trail": -9.0, "struck": -9.0, "next": 0.0, "face": (Run.P.aim - Run.P.position).angle()}
	w.merge(more, true)
	if w.of != null: w.c = w.of.position
	match el:
		"steel": w.s.merge({"plates": K(el).plates, "forged": 0.0, "made": 0.0, "suit": null})
		"plant": w.s.merge({"path": [], "tick": 0.0})
		"frost": w.s.merge({"path": []})
		"wind": w.s.merge({"n": 0})
		"dark": w.s.merge({"cup": 0.0})
	if not w.has("echo"):
		if M("Quick change") and _kept.get("el", "") == el and Run.time - _kept.t < ArmourData.KEEPS: w.grown = _kept.grown * .5
		if M("Ready-made") and mods.get("brim", false): w.grown = whole()
	_kept = {}
	Run.ARMS.append(w)
	Sound.play("hit_" + el, w.c, -6, .8)
	return w


static func off(w: Dictionary, why: String, cool := true) -> void:
	if w.off >= 0: return
	w.off = 0.0
	w.why = why
	w.was = w.t
	_bare(w)
	Sound.play("hit_" + w.el, w.c, -8 if why != "broke" else 0, .7 if why != "broke" else .6)
	if w.has("echo"): return
	var quick := why == "off" and M("Quick change")
	if quick: _kept = {"el": w.el, "t": Run.time, "grown": w.grown}
	if why == "broke":
		Run.shake = maxf(Run.shake, .3)
		if M("Last breath"):
			_fx(w, "burst", w.c, 0, .6, {"R": ArmourData.BREATH_R})
			for e in _near(w, w.c, ArmourData.BREATH_R):
				_hit(w, e, ArmourData.BREATH, {}, false)
				if _here(e): Combat.shove(e, w.c.direction_to(e.position).x * 420, w.c.direction_to(e.position).y * 420)
	if w.slot >= 0 and cool:
		var s: Dictionary = Save.d.slots[w.slot]
		if s.form == "armour" and s.el == w.el:
			Run.cds[w.slot] = (ArmourData.BREATH_CD if M("Last breath") else ArmourData.BROKEN) if why == "broke" else 0.0 if quick else ArmourData.OFF
	if cool and rune(w, "resonance"):
		var el: String = w.el
		var base: float = w.base
		var mods: Dictionary = w.mods
		var of = w.of
		var grown: float = whole() if w.full >= 0 else 0.0
		Run.after(RuneData.ECHO_T, func():
			if worn().is_empty(): put_on(el, base, mods, {"echo": true, "k": RuneData.ECHO_K, "grown": grown, "of": of if is_instance_valid(of) else null}))


## (GameWorld) The key that put it on, pressed again.
static func button(i: int, down: bool) -> bool:
	var pressed: bool = down and not _was[i]
	_was[i] = down
	if not down: _eaten[i] = false
	if _eaten[i]: return true
	for w in Run.ARMS:
		if w.slot != i or w.off >= 0 or w.has("echo"): continue
		if pressed and w.t >= ArmourData.LEAST:
			off(w, "off")
			_eaten[i] = true
		return down
	return false


# ---------- what strikes you

static func _owner(from: Dictionary):
	var by = from.get("by", from.get("owner"))
	return by if is_instance_valid(by) and by is Enemy else null


## (Combat.hit_player) Does any of this get to your mana, or your life? It answers whoever did it.
static func takes(dmg: float, from: Dictionary) -> float:
	_by = null
	var w := yours()
	if w.is_empty() or from.get("hazard", false): return 1.0
	var by = _owner(from)
	if by == null and from.get("who", "") == "" and not from.has("kind") and not from.has("vx"): return 1.0
	if by != null and by.has_meta("masked"): return 0.0
	_by = by
	return _struck(w, dmg, by, from)


static func _struck(w: Dictionary, _dmg: float, by, from: Dictionary) -> float:
	var shot: bool = from.has("vx") or from.has("arrow")
	var near: bool = by != null and not shot and by.position.distance_to(w.c) < ArmourData.NEAR + by.r
	var a: float = (Vector2(from.x, from.y) - Vector2(from.vx, from.vy) * .1 - w.c).angle() if from.has("vx") else (by.position - w.c).angle() if by != null else (Vector2(from.get("x", w.c.x), from.get("y", w.c.y - 1)) - w.c).angle()
	w.struck = w.t
	w.from = a
	if from.has("arrow") and w.el in ["water", "steel"]: MarshArt.snap(from)
	var share := 1.0
	if w.el == "water" and shot:
		_gulps(w, w.c + _dir(a) * 30, a)
		share = 0.0
	elif w.el == "steel" and w.s.plates > 0:
		w.s.plates -= 1
		w.s.forged = 0.0
		_fx(w, "plate", w.c, a, .9, {"n": w.s.plates})
		Sound.play("hit_steel", w.c, 0, 1.1)
		share = 0.0
	if by != null and (near or (rune(w, "seeking") and by.position.distance_to(w.c) < ArmourData.FAR + by.r)): _answers(w, by, a, near)
	if rune(w, "trail") and w.t - w.trail >= ArmourData.TRAIL_EVERY:
		w.trail = w.t
		var p: Vector2 = by.position if near else w.c + _dir(a) * 26
		Spells.trail(w.el, w.mods, p.x, p.y)
	return share


static func _answers(w: Dictionary, by: Enemy, a: float, near: bool) -> void:
	var d := K(w.el)
	var v := _dir(a)
	match w.el:
		"fire":
			_fx(w, "lick", w.c, a, .5, {"who": by})
			_hit(w, by, d.stop, {}, true)
		"sand":
			_fx(w, "stuck", w.c + v * 20, a, d.holds + .25, {"who": by})
			if by.tier != "boss": Novas.cut(by)
			Combat.stun_e(by, d.holds * w.k)
		"steam":
			_fx(w, "jet", w.c + v * 14, a, .55, {"who": by})
			_hit(w, by, d.stop, {}, true)
			if _here(by): Combat.shove(by, v.x * d.push * 7 * w.k, v.y * d.push * 7 * w.k)
		"light":
			_fx(w, "flash", w.c, a, .4)
			Shields.lose(by, d.blinds * w.k, true)
		"dark":
			if near and not rune(w, "seeking"): return
			_fx(w, "hand", w.c, a, .6, {"who": by})
			Umbra.darken(by, w.base, w.mods)


## (Combat.deal) What it costs you in mana, and so what is left of it for your life.
static func pays(v: float) -> float:
	spared = 0.0
	var w := yours()
	return v if w.is_empty() else v * (1 - _pay(w, v / maxf(1, Run.P.max)))


## The share of it your mana covers; with none left, it breaks.
static func _pay(w: Dictionary, part: float) -> float:
	var P := Run.P
	var need: float = part * P.max_mana * (K("earth").costs if w.el == "earth" else 1.0) * (1 - ArmourData.TOUGH if M("Tempered") else 1.0) * (1 - ArmourData.SKIN if w.full >= 0 and M("Second skin") else 1.0)
	if need <= 0: return 1.0
	var took := minf(P.mana, need)
	P.mana -= took
	spared = took
	if took > 0: Run.txt(w.c.x + Run.rand() * 14 - 7, w.c.y - 20, str(roundi(took)), Color("#8fb8ff"))
	Run.shake = maxf(Run.shake, .07)
	if took < need: off(w, "broke")
	return took / need


## (Mates.hurt) The one you have dressed: what gets to them.
static func covers(m: Mate, dmg: float, from: Vector2) -> float:
	for w in Run.ARMS:
		if w.off >= 0 or not is_same(w.of, m): continue
		var by = null
		for e in Run.E: if _here(e) and e.position.distance_to(from) < e.r + 16: by = e
		if _struck(w, dmg, by, {"x": from.x, "y": from.y}) <= 0: return 0.0
		return dmg * (1 - _pay(w, dmg / maxf(1, m.max)))
	return dmg


static func _gulps(w: Dictionary, p: Vector2, a: float) -> void:
	_fx(w, "gulp", p, a, .5)
	w.s.gulp = w.t
	w.s.gulp_a = a
	Sound.play("hit_water", p, -4, 1.2)


## (Spells.update_spells) One of their bolts on its way to you: water swallows it, and wind turns aside one in two. True if it gets no farther.
static func meets(p: Dictionary) -> bool:
	var P := Run.P
	if p.hit.has(P) or p.has("dud") or p.team != "enemy": return false
	var q := Vector2(p.x, p.y)
	for w in Run.ARMS:
		if w.off >= 0: continue
		if w.s.get("suit") != null and w.s.suit.up and q.distance_to(w.s.suit.p) < 18 + p.r:
			_suit_hit(w, p.dmg)
			p.life = 0.0
			p.hit.append(P)
			return true
		if not w.el in ["water", "wind"] or w.of != null and not is_instance_valid(w.of) or p.has("aside") or w.of == null and P.iframes > 0: continue
		if w.storey >= 0 and int(p.get("storey", w.storey)) != w.storey: continue
		var v := Vector2(p.vx, p.vy)
		var far := q.distance_to(w.c)
		if v.dot(w.c - q) <= 0 or absf((w.c - q).cross(v.normalized())) > 20 + p.r: continue
		if w.el == "water":
			if far > 34 + p.r: continue
			if Run.shield.t > 0 and Run.shield_faces(p.x, p.y): continue
			_gulps(w, q, (q - w.c).angle())
			if rune(w, "trail"): _struck(w, 0, _owner(p), p)
			p.life = 0.0
			p.hit.append(P)
			return true
		if w.full < 0 or far > K("wind").turns + p.r: continue
		p.aside = true
		w.s.n += 1
		if w.s.n % 2 == 0: continue
		var by = _owner(p)
		var side := 1.0 if (w.c - q).cross(v) < 0 else -1.0
		var to = by if rune(w, "seeking") and by != null else null
		if to == null:
			for e in Run.E:
				if _here(e) and not is_same(e, by) and absf(wrapf((e.position - q).angle() - v.angle(), -PI, PI)) < 2.2 and e.position.distance_to(q) < 7 * ArmourData.SQ and (to == null or e.position.distance_to(q) < to.position.distance_to(q)): to = e
		var out: Vector2 = v.rotated(side * .9).normalized() * maxf(K("wind").v, v.length())
		if to != null: side = signf(wrapf((to.position - q).angle() - v.angle(), -PI, PI))
		_fx(w, "aside", q, v.angle(), .5, {"side": side})
		p.merge({"team": "player", "vx": out.x, "vy": out.y, "hit": [P], "mods": w.mods, "child": true, "wall": 0, "by": null, "life": 1.1, "homing": to != null, "mark": to, "turn": 7.0}, true)
		Sound.play("hit_wind", q, -6, 1.3)
		return true
	return false


# ---------- what it does to them

static func _near(w: Dictionary, p: Vector2, far: float) -> Array: return Run.E.filter(func(e): return _here(e) and e.position.distance_to(p) < far + e.r and (w.storey < 0 or e.storey == w.storey))
static func _first(w: Dictionary, p: Vector2, far: float):
	var best = null
	for e in _near(w, p, far):
		if (best == null or e.position.distance_to(p) < best.position.distance_to(p)) and Channels._seen(p, e, w.storey): best = e
	return best


static func _fx(w: Dictionary, k: String, p: Vector2, a: float, life: float, more := {}) -> Dictionary:
	var f := {"k": k, "p": p, "a": a, "t": 0.0, "life": life, "seed": randi() % 1000}
	f.merge(more, true)
	w.fx.append(f)
	return f


static func _later(w: Dictionary, secs: float, what: Callable) -> void: w.later.append([w.t + secs, what])


static func _hit(w: Dictionary, e, share: float, opts := {}, twice := true) -> void:
	if not is_instance_valid(e) or e.hp <= 0: return
	var o := {"form": "armour"}
	o.merge(opts, true)
	var both := twice and rune(w, "gemini")
	var dmg: float = w.base * ArmourData.HIT * share * w.k * (1 + ArmourData.SPITE if M("Spiteful") else 1.0) * (RuneData.TWIN_K if both else 1.0) / (1.3 if w.el == "earth" else 1.0)
	var had := Run.fx_ctx
	Run.fx_ctx = {"tier": w.tier, "el": w.el} if w.tier > 0 else {}
	Combat.hit_enemy(e, dmg, w.el, w.mods, o)
	Run.fx_ctx = had
	if not both: return
	var again := o.duplicate()
	again.again = true
	_later(w, .14, func(): if _here(e): Combat.hit_enemy(e, dmg, w.el, w.mods, again))


## (Spells.cast_slot, hold_slot) You have cast something else.
static func spells(aim: Vector2, form: String) -> void:
	if form in ["armour", "shield"]: return
	for w in Run.ARMS:
		if w.off >= 0 or w.full < 0 or not w.el in ["sand", "light"] or w.t < w.next: continue
		var d := K(w.el)
		w.next = w.t + d.every / haste(w)
		if w.el == "sand":
			var a: float = (aim - w.c).angle()
			_fx(w, "claw", w.c, a, .75)
			_later(w, d.at, func():
				var far: float = d.reach * wider(w)
				Run.shake = maxf(Run.shake, .1)
				Sound.play("hit_sand", w.c + _dir(a) * 70)
				for e in _near(w, w.c, far):
					if Hits.along(e, w.c.x, w.c.y, w.c.x + cos(a) * far, w.c.y + sin(a) * far, d.wide * (1 + w.mods.get("area", 0.0))) >= 0 and Channels._seen(w.c, e, w.storey): _hit(w, e, d.does))
		else:
			var e = _first(w, w.c, d.reach * wider(w))
			if e == null: continue
			_fx(w, "feather", w.c, (e.position - w.c).angle(), d.flies + .25, {"who": e, "to": e.position})
			_later(w, d.flies, func(): if _here(e): _hit(w, e, d.does))      # (its light leaves the flame: Combat)


## (Spells.cast_slot) Steam: the next one comes out with all the pressure.
static func presses(mods: Dictionary, form: String) -> void:
	var w := yours("steam")
	if w.is_empty() or not w.s.get("ready", false) or form in ["armour", "shield", "barrier", "ring"]: return
	w.s.ready = false
	w.next = w.t + K("steam").every / haste(w)
	mods.dmg += K("steam").more * w.k
	mods.area += K("steam").more * w.k
	_fx(w, "blast", w.c, (Run.P.aim - w.c).angle(), .6)
	Sound.play("hit_steam", w.c, 0, 1.1)


## (Combat.deal) Darkness drinks from what you do to them.
static func drinks(v: float) -> void:
	var w := yours("dark")
	if w.is_empty() or w.full < 0 or v <= 0: return
	var P := Run.P
	var got: float = minf(minf(v * K("dark").drinks * w.k, w.s.cup), P.max - P.hp)
	if got <= 0: return
	w.s.cup -= got
	P.hp += got
	w.s.sip = w.t


## (Combat.enemy_died)
static func fell(e: Enemy) -> void:
	var w := worn()
	if not w.is_empty() and M("Trophies") and e.position.distance_to(w.c) < ArmourData.TROPHY_FAR: Run.P.mana = minf(Run.P.max_mana, Run.P.mana + ArmourData.TROPHY)


# ---------- how you move

static func pace() -> float:
	var w := yours()
	if w.is_empty(): return 1.0
	if w.el == "frost": return K("frost").pace if w.full >= 0 else 1.0
	return K(w.el).get("pace", 1.0)


static func quick() -> float: return K("lightning").dash if not yours("lightning").is_empty() else 1.0
static func rhythm() -> float: return 1 + ArmourData.QUICK if not worn().is_empty() and worn().full >= 0 and M("Full dress") else 1.0


## (Player.step) Your dash, when it is something else: true if it has taken you already.
static func dashes(dir: Vector2) -> bool:
	var P := Run.P
	var w := complete("earth")
	if not w.is_empty():
		w.s.charge = {"t": 0.0, "dir": dir, "had": []}
		Sound.play("hit_earth", P.position, -2, .8)
		return false
	w = complete("lightning")
	if w.is_empty(): return false
	var from := P.position
	var to := _leap(from, dir, K("lightning").leaps * wider(w))
	if to.distance_to(from) < 40: return false
	P.position = to
	P.kx = 0
	P.ky = 0
	P._own = Vector2.ZERO
	w.c = to
	_fx(w, "bolt", from, dir.angle(), .5, {"to": to, "pic": P.posed(P.pose + P.pose_var), "face": P._look.rotation})
	Run.shake = maxf(Run.shake, .12)
	Sound.play("hit_lightning", to)
	for e in Run.E:
		if _here(e) and Storeys.reaches(Storeys.yours_now(), e) and Hits.along(e, from.x, from.y, to.x, to.y, K("lightning").wide) >= 0: _hit(w, e, K("lightning").does)
	return true


## How far you can get that way: over what is small, through them, but not over a wall, an edge nor water.
static func _leap(from: Vector2, dir: Vector2, far: float) -> Vector2:
	var P := Run.P
	var z := Run.zone
	var best := from
	var at := 6.0
	while at <= far:
		var p := from + dir * at
		var was := from + dir * (at - 6)
		if p.x < P.r or p.y < P.r or p.x > z.size.x - P.r or p.y > z.size.y - P.r or z.blocks_magic(p, 4, Storeys.yours_now() if Storeys.on() else -1): break
		if Heights.step(z, was, p) != 0 or Heights.in_void(z, p) or _edge(was, dir): break
		if not z.bad_step(p, P.r): best = p
		elif p.distance_to(best) > K("lightning").gap: break
		at += 6
	return best


static func _edge(p: Vector2, dir: Vector2) -> bool:
	var z := Run.zone
	var v := dir * 200
	var q := Tide.gate(z, p, Archive.gate(z, p, Deep.gate(z, p, Spire.gate(z, p, v, .03, Run.P.r, false), .03, Run.P.r), .03, Run.P.r, false), .03, Run.P.r, false)
	return q.distance_to(v) > 20


# ---------- what the ground is like where you have been

static func icy() -> bool: return Run.ARMS.any(func(w): return w.el == "frost" and not w.s.path.is_empty())
static func slips(e: Enemy) -> bool:
	for w in Run.ARMS:
		if w.el != "frost" or w.storey >= 0 and w.storey != e.storey: continue
		for q in w.s.path: if q.p.distance_to(e.position) < K("frost").wide: return true
	return false


static func _path(w: Dictionary, d: Dictionary, dt: float) -> void:
	var l: Array = w.s.path
	for q in l: q.t += dt
	while not l.is_empty() and l[0].t > d.stays: l.pop_front()
	if w.full < 0 or w.off >= 0: return
	if l.is_empty() or l[-1].p.distance_to(w.c) > d.step: l.append({"p": w.c, "t": 0.0, "seed": randi() % 1000})
	else: l[-1].t = minf(l[-1].t, .5)      # (under your feet it doesn't go)


# ---------- the empty suit

static func _suit(w: Dictionary, dt: float) -> void:
	var d := K("steel")
	var s = w.s.suit
	if s == null:
		if w.t < w.next: return
		var side := _dir(w.face + 1.9) * 50
		var at: Vector2 = w.c + side if not Run.zone.bad_step(w.c + side, 12) else w.c - side
		var b := Body.new()
		b.team = "ally"
		b.position = at
		b.storey = Run.P.storey
		w.s.suit = {"p": at, "look": w.face, "t": 0.0, "up": false, "hp": Run.P.max, "foe": null, "punch": -9.0, "hand": 1, "n": 0, "walk": 0.0, "hit": -9.0}
		w.s.body = b
		Sound.play("hit_steel", at, -4, .7)
		return
	s.t += dt
	s.up = s.t >= d.rise
	if not s.up: return
	if not _here(s.foe) or s.foe.position.distance_to(w.c) > d.near * 1.4: s.foe = _first(w, s.p, d.near) if _first(w, s.p, d.near) != null else _first(w, w.c, d.near)
	var to: Vector2 = w.c + _dir(w.face + 2.2) * 54
	var stop := 6.0
	if s.foe != null:
		to = s.foe.position
		stop = s.foe.r + 25
	var v: Vector2 = to - s.p
	if v.length() > stop:
		var go: Vector2 = v.normalized() * minf(d.walks * wider(w) * dt, v.length() - stop)
		for turn: float in [0.0, .8, -.8, 1.5, -1.5]:
			if Run.zone.bad_step(s.p + go.rotated(turn) * 2, 10): continue
			s.p += go.rotated(turn)
			s.walk += go.length()
			break
		if s.p.distance_to(w.c) > 9 * ArmourData.SQ: s.p = w.c
	if v.length() > 3: s.look = lerp_angle(s.look, v.angle() if s.foe != null or v.length() > stop else w.face, minf(1, dt * 9))
	w.s.body.position = s.p
	if s.foe != null and v.length() <= stop + 8 and w.t - s.punch >= d.every / haste(w):
		s.punch = w.t
		s.hand = -s.hand
		var e: Enemy = s.foe
		_later(w, .12, func(): if _here(e): _hit(w, e, d.does, {"no_proc": true}))


static func _suit_hit(w: Dictionary, dmg: float) -> void:
	var s = w.s.suit
	if s == null or not s.up: return
	s.hp -= dmg
	s.hit = w.t
	Sound.play("hit_steel", s.p, -6, .9)
	if s.hp > 0: return
	_fx(w, "falls", s.p, s.look, 1.0)
	w.s.suit = null
	_bare(w)
	w.next = w.t + K("steel").back / haste(w)


## (Creatures.update) Whom it goes for: the empty suit, if it is nearer, or is the one hitting it.
static func bait(e: Enemy, q: Body) -> Body:
	if e.tier == "boss" or q != Run.P: return q
	for w in Run.ARMS:
		if w.el != "steel" or w.s.suit == null or not w.s.suit.up or not w.s.has("body"): continue
		if (is_same(w.s.suit.foe, e) or w.s.suit.p.distance_to(e.position) < q.position.distance_to(e.position)) and Storeys.together(e, w.s.body): return w.s.body
	return q


## (Creatures.update) It strikes at it: this is when it lands. `shot`: it has thrown something, which will tell by itself.
static func fooled(e: Enemy, q: Body, secs: float, shot: bool) -> void:
	for w in Run.ARMS:
		if w.el != "steel" or not w.s.has("body") or not is_same(w.s.body, q) or shot: continue
		Run.after(secs, func(): if w.s.suit != null and is_instance_valid(e) and e.hp > 0 and e.stun <= 0 and e.position.distance_to(w.s.suit.p) < 260: _suit_hit(w, e.dmg))


# ---------- while you wear it

static func update(dt: float) -> void:
	for q in Save.d.slots: if q.get("form") == "armour" and q.get("el"): ArmourFX.ready(q.el)
	if Run.ARMS.is_empty(): return
	var P := Run.P
	for w in Run.ARMS:
		Storeys.acting = w.storey
		w.t += dt
		if w.of != null and (not is_instance_valid(w.of) or not w.of.standing()):
			w.of = null
			if w.off < 0: off(w, "off")
		if w.off < 0:
			w.c = w.of.position if w.of != null else P.position
			if w.storey >= 0: w.storey = Storeys.yours_now()
			if w.of == null: w.face = P._look.rotation - PI / 2
			elif w.of.going.length() > 20: w.face = lerp_angle(w.face, w.of.going.angle(), minf(1, dt * 8))
			_on(w, dt)
		else: w.off += dt
		if w.el in ["plant", "frost"]: _path(w, K(w.el), dt)
		if w.el == "plant": _brambles(w, dt)
		for f in w.later.duplicate():
			if w.t >= f[0]:
				w.later.erase(f)
				f[1].call()
		for f in w.fx: f.t += dt
		w.fx = w.fx.filter(func(f): return f.t < f.life)
	Storeys.acting = -1
	Run.ARMS = Run.ARMS.filter(func(w): return w.off < 0 or w.off < ArmourData.UNDRESS or not w.fx.is_empty() or not w.later.is_empty() or not w.s.get("path", []).is_empty())


static func _on(w: Dictionary, dt: float) -> void:
	var P := Run.P
	var d := K(w.el)
	if w.slot >= 0 and not w.has("echo"): Run.cds[w.slot] = 0.0
	if P.hp <= 0: return off(w, "off")
	if w.has("echo") and w.t >= ArmourData.ECHO: return off(w, "time")
	if w.el == "dark" and not w.has("echo"):
		P.hp -= P.max * d.life * dt
		if P.hp <= P.max * d.least: return off(w, "off")
	var asks := drain(w) * dt
	if asks > 0 and w.t > 1:      # (the first second is what it cost to put on)
		if P.mana <= asks:
			P.mana = 0.0
			return off(w, "broke")
		P.mana -= asks
	if Run.fight > 0 and not Run.safe():
		Rules.gain(w.el, ArmourData.TEACHES * dt)
		Rules.gain("armour", ArmourData.TEACHES * dt)
	w.grown += dt * haste(w)
	if w.full < 0 and w.grown >= whole():
		w.full = w.t
		w.next = w.t + (.3 if w.el != "steam" else .6)
		_fx(w, "whole", w.c, w.face, .7)
		Sound.play("hit_" + w.el, w.c, -2, 1.25)
	match w.el:
		"fire":
			if w.full >= 0:
				var n := mini(d.most, _near(w, w.c, d.near * wider(w)).filter(func(e): return e.st.fire > 0).size())
				w.s.feeds = n
				P.mana = minf(P.max_mana, P.mana + n * d.gives * P.max_mana * w.k * dt)
		"water": _coils(w, d)
		"earth": _charge(w, d, dt)
		"steel":
			if w.s.plates < d.plates:
				w.s.forged += dt * haste(w)
				if w.s.forged >= d.forge:
					w.s.forged = 0.0
					w.s.plates += 1
					w.s.made = w.t
					Sound.play("hit_steel", w.c, -12, 1.5)
			if w.full >= 0: _suit(w, dt)
		"plant":
			if w.of != null: w.of.hp = minf(w.of.max, w.of.hp + w.of.max * d.heal * w.k * dt)
			else: P.hp = minf(P.max, P.hp + P.max * d.heal * w.k * dt)
		"frost":
			for e in _near(w, w.c, d.near * wider(w)): Channels._slow(e, "armour", lerpf(1, d.slow, Combat.control(e, "move", dt)))
		"steam":
			if w.full >= 0 and not w.s.get("ready", false) and w.t >= w.next:
				w.s.ready = true
				w.s.since = w.t
				_fx(w, "whistle", w.c, w.face, .6)
				Sound.play("hit_steam", w.c, -4, 1.5)
		"dark": w.s.cup = minf(P.max * d.cap, w.s.cup + P.max * d.cap * dt)


static func _coils(w: Dictionary, d: Dictionary) -> void:
	if w.full < 0 or w.t < w.next: return
	var e = _first(w, w.c, d.near * wider(w))
	if e == null: return
	w.next = w.t + d.every / haste(w)
	w.s.coil = {"who": e, "at": w.t, "p": e.position, "r": e.r}
	_later(w, d.takes * .6, func():
		if not _here(e): return
		_hit(w, e, d.does)
		if _here(e):
			if e.tier != "boss": Novas.cut(e)
			Combat.stun_e(e, d.holds * w.k))


static func _charge(w: Dictionary, d: Dictionary, dt: float) -> void:
	if not w.s.has("charge"): return
	var g: Dictionary = w.s.charge
	g.t += dt
	if g.t > d.long * wider(w):
		w.s.erase("charge")
		return
	var at: Vector2 = Run.P.position + g.dir * 12
	for e in _near(w, at, d.wide):
		if g.had.has(e): continue
		g.had.append(e)
		_fx(w, "crash", e.position - g.dir * e.r, g.dir.angle(), .5)
		Run.shake = maxf(Run.shake, .18)
		_hit(w, e, d.does)
		if not _here(e): continue
		var v: Vector2 = (g.dir + Run.P.position.direction_to(e.position) * .5).normalized() * d.push * 7 * w.k
		Combat.shove(e, v.x, v.y)
		Crash.fling(e, Crash.HARD, w)


static func _brambles(w: Dictionary, dt: float) -> void:
	var d := K("plant")
	w.s.tick -= dt
	if w.s.path.is_empty() or w.s.tick > 0: return
	w.s.tick = d.every
	var wide: float = d.wide * wider(w)
	for e in Run.E:
		if not _here(e) or w.storey >= 0 and e.storey != w.storey: continue
		if not w.s.path.any(func(q): return q.t > .2 and q.p.distance_to(e.position) < wide + e.r * .6): continue
		Channels._slow(e, "armour", lerpf(1, d.slow, Combat.control(e, "move", d.every)), d.every + .05)
		_hit(w, e, d.does * d.every, {"no_proc": true, "again": w.s.get("bit", false), "no_status": true})
		w.s.bit = true

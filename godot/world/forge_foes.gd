class_name ForgeFoes
## The Ember Forge's five common creatures, in the Cartographer's art, movement by movement (v0.164, docs/criaturas-nuevas.md): the ember
## salamander, that swells its throat and spits; the drop of slag, that crawls and splits its crust; the pressure pot, that shuts its lid,
## turns red and blows; the poker mantis, that throws her two spikes and has to grow them again; and the anvil golem (ForgeGolem).
## The sheets are in assets/foes/forge (tools/carto/forge_foes.cjs and .py), looking north. Steam, fire and what flies are the game's.
## `e.act`: what it is in the middle of, and how long it has been at it.

const T := 48.0
const INK := Color("#1c1016")

## Off for the tests that compare the fights with the browser's.
static var on := true
static var _book := {}
static var _cells := {}
static var _pics := {}


static func is_it(e: Enemy) -> bool: return on and ForgeFoeData.OUT.has(e.def.id)


static func _grown(e: Enemy) -> float: return 1.0 if e.tier != "elite" else (ForgeFoeData.ELITE_GOLEM if e.def.id == "forgegolem" else ForgeFoeData.ELITE)
static func big(e: Enemy) -> float: return ForgeFoeData.SCALE.get(e.def.id, 1.0) * _grown(e)
## What it stands on, for walls and for the others.
static func feet(e: Enemy) -> float: return ForgeFoeData.FEET.get(e.def.id, float(e.def.r)) * _grown(e)


## How many pixels a square its pictures have; and the loose ones, by the name of whose they are.
static func px(id: String) -> float: return book(id).get("px", 128.0)


static func book(id: String) -> Dictionary:
	if _book.is_empty(): 
		for q in ["forge", "water", "night"]: _book.merge(JSON.parse_string(FileAccess.get_file_as_string("res://assets/foes/%s/foes.json" % q)))
	return _book[id]
static func has(id: String) -> bool:
	if _book.is_empty(): book("imp")
	return _book.has(id)


static func pic(n: String) -> Texture2D:
	if not _pics.has(n):
		var of := n.trim_suffix("_b")
		_pics[n] = load("res://assets/foes/%s/%s.webp" % ["water" if WaterFoeData.OUT.has(of) or of in WaterFoes.INKS else "night" if of in NightFoes.SHEETS else "forge", n])
	return _pics[n]


## One picture out of its sheet.
static func cell(id: String, n: int) -> Rect2:
	var b := book(id)
	return Rect2(n % int(b.wide) * b.cell, n / int(b.wide) * b.cell, b.cell, b.cell)


## Which picture that is, so far into a movement; those that don't go round stay at the last.
static func at(id: String, clip: String, t: float) -> int:
	var c: Dictionary = book(id).clips[clip]
	var i := maxi(0, int(t * 1000 / c.ms))
	return int(c.at) + (i % int(c.n) if c.loop else mini(i, int(c.n) - 1))


static func length(id: String, clip: String) -> float: return book(id).clips[clip].n * book(id).clips[clip].ms / 1000.0


## The picture it shows now.
static func now(e: Enemy) -> int:
	var id: String = e.def.id
	var t: float = e.act.get("t", 0.0)
	match e.act.get("do", ""):
		"boil":
			var shut := length(id, "shut")
			return at(id, "shut", t) if t < shut else at(id, "heat", t - shut)
		"blow": return at(id, "burst", t)
		"cool": return at(id, "cool", t)
		"aim": return at(id, "aim", t / maxf(.1, ForgeFoeData.AIM - e.cast_lead - .079) * length(id, "aim")) if t < ForgeFoeData.AIM - e.cast_lead - .079 else at(id, "throw", 0)
		"threw": return at(id, "throw", t + .079)
		"grow": return at(id, "grow", t)
	if ForgeFoeData.LEAD.has(id) and not StoneArt.dazed(e):
		var c: Dictionary = book(id).clips.spit
		var ago := Run.time - e.cast_at
		if ago < (c.n - c.strike) * c.ms / 1000.0: return at(id, "spit", ago + (c.strike + .01) * c.ms / 1000.0)
		if StoneArt.winding(e): return at(id, "spit", ForgeFoeData.LEAD[id] - e.cd)
	return stands(e)


## Standing, breathing, or walking at the pace it goes.
static func stands(e: Enemy) -> int:
	if StoneArt.dazed(e): return at(e.def.id, "idle", 0)
	if e.velocity.length() < 8: return at(e.def.id, "idle", Run.time + e.hx)
	return at(e.def.id, "walk", e.act.get("ph", 0.0))


## Rooted while it does something that takes all of it.
static func still(e: Enemy) -> bool: return is_it(e) and e.act.get("do", "") != ""


# ---------------------------------------------------------------- what they do

## Its attack begins (or, for those that gathered it first, leaves). True: that was all; nothing more to cast here.
static func attack(e: Enemy, a: Dictionary, dmg: float, ang: float, whom: Body) -> bool:
	match e.def.id:
		"flarecaller":
			Run.TE.append({"kind": "ring", "x": e.x, "y": e.y, "x2": 0.0, "y2": 0.0, "r": a.range, "w": 0.0, "t": ForgeFoeData.BOIL, "total": ForgeFoeData.BOIL, "el": a.el, "form": "nova", "dmg": dmg * 1.3})
			e.act.merge({"do": "boil", "t": 0.0, "tele": Run.TE[-1]}, true)
			e.cast_len = ForgeFoeData.BOIL
			return true
		"emberlancer":
			var len: float = a.range + 40
			var d := Vector2.from_angle(ang) * len
			Run.TE.append({"kind": "line", "x": e.x, "y": e.y, "x2": e.x + d.x, "y2": e.y + d.y, "r": 0.0, "w": 16.0, "t": ForgeFoeData.AIM, "total": ForgeFoeData.AIM, "el": a.el, "form": "lance", "dmg": dmg * 1.4})
			e.act.merge({"do": "aim", "t": 0.0, "tele": Run.TE[-1], "len": len, "whom": whom}, true)
			e.cast_len = ForgeFoeData.AIM
			MarshArt.nock(e, Run.TE[-1], whom)
			return true
		"forgegolem":
			ForgeGolem.begin(e, "spin" if a.form == "nova" else "throw", a, dmg, whom)
			return true
	return false


## The ball leaves its mouth, not its middle.
static func spat(e: Enemy, p: Dictionary, ang: float, whom: Body, sp: float) -> void:
	var from: Vector2 = e.position + Vector2.from_angle(ang) * ForgeFoeData.MOUTH[e.def.id] * StoneArt.big(e)
	var to: Vector2 = (whom.position - from).normalized() if whom.position.distance_to(from) > 24 else Vector2.from_angle(ang)
	p.merge({"x": from.x, "y": from.y, "vx": to.x * sp, "vy": to.y * sp}, true)


## Not before it has done with this one.
static func rest(e: Enemy) -> void:
	match e.def.id:
		"flarecaller": e.cd = maxf(e.cd, ForgeFoeData.BOIL + 1.4)
		"emberlancer": e.cd = ForgeFoeData.AIM + ForgeFoeData.GROWS + .3
		"forgegolem": e.cd = ForgeGolem.lasts(e) + .35


## Cut short (Natures): the pot goes off the boil; the others just lose what they had gathered.
static func cut(e: Enemy) -> void:
	if e.def.id == "flarecaller": e.act.merge({"do": "cool", "t": 0.0}, true)
	else: e.act.do = ""


## A frame of it.
static func step(e: Enemy, dt: float) -> void:
	if e.def.id == "forgegolem": return ForgeGolem.step(e, dt)
	e.act.ph = e.act.get("ph", 0.0) + dt * clampf(e.velocity.length() / maxf(e.sp, 1) / big(e), .4, 1.6)
	if e.act.get("do", "") == "": 
		if e.def.id == "cinderling": _drips(e, dt)
		return
	e.act.t += dt
	var t: float = e.act.t
	match e.act.do:
		"boil":
			# (pushed about, its ring goes with it)
			e.act.tele.merge({"x": e.x, "y": e.y}, true)
			if t >= ForgeFoeData.BOIL:
				e.act.merge({"do": "blow", "t": 0.0}, true)
				blast(e.position, e.act.tele.r)
		"blow": if t >= length("flarecaller", "burst"): e.act.do = ""
		"cool": if t >= length("flarecaller", "cool"): e.act.do = ""
		"aim":
			var s: Dictionary = e.act.tele
			if s.t > ForgeFoeData.FIXED and is_instance_valid(e.act.whom) and not StoneArt.dazed(e): e.cast_ang = lerp_angle(e.cast_ang, (e.act.whom.position - e.position).angle(), 1 - exp(-dt * 9))
			var to: Vector2 = e.position + Vector2.from_angle(e.cast_ang) * e.act.len
			if not s.get("snapped", false) and s.t > e.cast_lead: s.merge({"x": e.x, "y": e.y, "x2": to.x, "y2": to.y}, true)
			if t >= ForgeFoeData.AIM - e.cast_lead: e.act.merge({"do": "threw", "t": 0.0}, true)
		"threw": if t >= length("emberlancer", "throw") - .079: e.act.merge({"do": "grow", "t": 0.0}, true)
		"grow": if t >= length("emberlancer", "grow"): e.act.do = ""


## It stops in the middle of it (the bell, the wing of the bird).
static func drop(e: Enemy) -> void:
	if e.def.id == "forgegolem": ForgeGolem.stop(e)
	else: died(e)


## Killed before it could: what it was about to do goes with it.
static func died(e: Enemy) -> void:
	if e.act.get("do", "") in ["boil", "aim", "spin"] and e.act.get("tele") != null:
		if e.act.do == "aim": Run.FX = Run.FX.filter(func(f): return not (f.type == "arrow" and is_same(f.tr, e.act.tele)))
		Run.TE = Run.TE.filter(func(q): return not is_same(q, e.act.tele))
	e.act.do = ""


## Fire all round, as far as it reaches.
static func blast(p: Vector2, r: float) -> void:
	OrbFX.burst("fire", p, 0, 2.2, r)
	Sound.play("boom", p)


# ---------------------------------------------------------------- the slag's drops

const DRIP := 3.2
const RED := 1.5      # it glows this long, and burns

## Now and then, as it crawls, it leaves a drop that goes cold.
static func _drips(e: Enemy, dt: float) -> void:
	if e.velocity.length() < 12: return
	e.act.drip = e.act.get("drip", .6) - dt
	if e.act.drip > 0: return
	e.act.drip = .8 + randf() * .9
	var p := e.position - e.velocity.normalized() * 13 * StoneArt.big(e) + Vector2(randf_range(-4, 4), randf_range(-4, 4))
	Run.FX.append({"type": "drip", "x": p.x, "y": p.y, "t": DRIP, "life": DRIP, "c": Color.WHITE, "turn": randf() * TAU, "k": StoneArt.big(e) * randf_range(.8, 1.15), "burns": e.dmg * ForgeFoeData.DROP, "by": e, "who": e.def.id, "tr": {"x": p.x, "y": p.y, "storey": e.storey}})


## Trodden on while it glows, a drop burns you, once.
static func tread() -> void:
	for f in Run.FX:
		if f.type != "drip" or f.burns <= 0 or f.life - f.t >= RED: continue
		if Run.P.position.distance_to(Vector2(f.x, f.y)) > Run.P.r + 4 * f.k or not Storeys.reaches(f.tr.storey, Run.P) or not Traps.treads(): continue
		Traps.scald(f.burns, {"who": f.who, "by": f.by})
		f.burns = 0.0


static func drip(ci: CanvasItem, f: Dictionary) -> void:
	var age: float = f.life - f.t
	var t := pic("fresh" if age < .7 else ("warm" if age < RED else "cold"))
	ci.draw_set_transform(Vector2(f.x, f.y), f.turn, Vector2.ONE * T / px("cinderling") * f.k * minf(1, .4 + age * 4))
	ci.draw_texture(t, -t.get_size() / 2, Color(1, 1, 1, clampf(f.t / .7, 0, 1)))
	ci.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- the mantis's spikes

## Two side by side, white hot; where they end they stick in the ground and go cold.
static func spikes(ci: CanvasItem, f: Dictionary) -> void:
	var s: Dictionary = f.tr
	var a := Vector2(s.x, s.y)
	var b := Vector2(s.x2, s.y2)
	var on_: float = f.life - f.t - f.from
	if on_ < 0: return
	var d := (b - a).normalized()
	var n := d.orthogonal()
	var start: float = 28.0 * f.k
	var whole := a.distance_to(b)
	var gone := minf(start + on_ * MarshArt.ARROW_SPEED, whole)
	var stuck := on_ - (whole - start) / MarshArt.ARROW_SPEED
	if stuck > 0 and s.get("snapped", false): return
	var fade := 1.0 if stuck <= 0 else 1 - smoothstep(MarshArt.STUCK * .55, MarshArt.STUCK, stuck)
	var tail := maxf(start, start + (on_ - .13) * MarshArt.ARROW_SPEED)
	var t := pic("file" if f.get("dress", "") == "_b" else "blade")
	for side: float in [-1.0, 1.0]:
		var tip: Vector2 = a + d * (gone - (6.0 if side > 0 else 0.0)) + n * side * 5 * f.k
		if stuck <= 0:
			ci.draw_line(tip + Vector2(4, 9), tip + Vector2(4, 9) - d * 12 * f.k, Color(0, 0, 0, .25), 3)
			var back: Vector2 = a + d * tail + n * side * 5 * f.k
			if (tip - back).dot(d) > 16:
				ci.draw_colored_polygon(PackedVector2Array([back, tip - d * 8 + n * 4.2 * f.k, tip - d * 8 - n * 4.2 * f.k]), Color("#e8622a", .7))
				ci.draw_colored_polygon(PackedVector2Array([back.lerp(tip, .35), tip - d * 8 + n * 2 * f.k, tip - d * 8 - n * 2 * f.k]), Color("#ffc45a", .9))
		var shake := sin(stuck * 70 + side) * .14 * maxf(0, 1 - stuck * 5) if stuck > 0 else 0.0
		var c := Color.WHITE.lerp(Color(.42, .3, .28), smoothstep(.1, .45, stuck)) if stuck > 0 else Color.WHITE
		ci.draw_set_transform(tip - d * 8 * f.k, d.angle() + PI / 2 + shake + side * .02, Vector2.ONE * T / px("emberlancer") * f.k * 1.15)
		ci.draw_texture(t, -t.get_size() / 2, Color(c, fade))
		ci.draw_set_transform(Vector2.ZERO)


# ---------------------------------------------------------------- how they look

static func draw_it(e: Enemy) -> void:
	var id: String = e.def.id
	if id == "forgegolem": return ForgeGolem.draw_it(e)
	_face(e)
	var up := Vector2(-4, -26) * Artifacts.lift(e)
	var size := Vector2.ONE * StoneArt.big(e)
	var doing: String = e.act.get("do", "")
	if doing == "boil":
		# it trembles more and more
		var k := pow(clampf(e.act.t / ForgeFoeData.BOIL, 0, 1), 2)
		up += Vector2(sin(Run.time * 91), cos(Run.time * 77)) * (.2 + 2.0 * k)
		size *= 1 + .05 * k
	elif doing == "blow": size *= 1 + .16 * maxf(0, 1 - e.act.t / .18)
	paint(e, id, now(e), up, e.rotation_face + Traps.spin(e) + PI / 2, size)
	if doing in ["boil", "blow", "cool"]: _steam(e, up, doing)


## One of its pictures, with its shadow and where it can be hit.
static func paint(e: Enemy, id: String, n: int, up: Vector2, turn: float, size: Vector2, sheet := "", base := Vector2.ZERO) -> void:
	var what := sheet if sheet != "" else id + e.dress
	var b := what if has(what) else id      # (a sheet with nothing of its own but the drawing goes by its first one)
	var t := pic(what)
	var from := cell(b, n)
	var k := size * T / px(b)
	var box := Rect2(-from.size / 2, from.size)
	Shade.drag(e, t, turn, k, Vector2(3, 4) * absf(size.y) + (up if up.length() < 10 else Vector2.ZERO) + base, box, from, up.length() >= 10 or base != Vector2.ZERO)
	up += base
	e.draw_set_transform(up, turn, k)
	e.draw_texture_rect_region(t, box, from, StoneArt.COLD if e.frozen > 0 else (StoneArt.DAZED if e.stun > 0 else Color.WHITE))
	e.draw_set_transform(Vector2.ZERO)
	for h in book(b).frames[n].hit: Hits.round_(up + (Vector2(h[0], h[1]) * size).rotated(turn), h[2] * absf(size.y))


static func _face(e: Enemy) -> void:
	if StoneArt.dazed(e): return
	var doing: String = e.act.get("do", "")
	if doing in ["boil", "blow", "cool", "grow", "threw"]: return
	var to := e.rotation_face
	if doing == "aim": to = e.cast_ang
	elif e.aggro and Run.P != null: to = (StoneArt._whom(e).position - e.position).angle()
	elif e.velocity.length() > 5: to = e.velocity.angle()
	e.rotation_face = lerp_angle(e.rotation_face, to, 1 - exp(-e.get_process_delta_time() * 9))


## Steam out of the lid's edge: a thread at first, jets at the end; and what is left of it once it is over.
static func _steam(e: Enemy, up: Vector2, doing: String) -> void:
	var big := StoneArt.big(e)
	var t: float = e.act.t
	var k := smoothstep(.3, ForgeFoeData.BOIL, t) if doing == "boil" else maxf(0, 1 - t / .7)
	if k <= 0: return
	var n := 4 + int(12 * k) if doing == "boil" else 12
	for back in 2:
		for i in n:
			var q := fposmod(t * (1.1 + 1.3 * k) + OrbFX.rnd(i * 7 + 3), 1.0)
			var a := i * TAU / n + OrbFX.rnd(i) * .5
			var p := up + (Vector2.from_angle(a) * (12 + q * (10 + 20 * k)) + Vector2(1, -2) * q * 6) * big
			var r := (1.4 + 4.6 * sin(q * PI * .8)) * (.55 + .6 * k) * big
			if back == 0: e.draw_circle(p, r + 1.2, Color(.42, .40, .44, .5 * (1 - q)), true, -1, true)
			else: e.draw_circle(p, r, Color(.95, .93, .92, .85 * (1 - q * q)), true, -1, true)

class_name AshSecrets
extends Node2D
## The Cinder Road's last three secrets (v0.139; places and numbers in AshSecretData, words in AshSecretWords; the drawing at the end).
##
## The valley as it was: while there is lava in the river's old bed (the first flow, or the great night), break the bank of old crust by the
## ravine and an arm of it fills it; cold, it is a way across. Or, once the river has gone out, up by a crack in the empty tunnel. There, a
## chest with a rune and the last apples; one for Wenna, who plants its pips.
## The stubborn tree: its dry roots, one after another toward the west, drink water, steam or plant magic, or the farm's bucket; by the last
## one the spring they went to comes up, and the farm's well never dries again.
## The spout that won't have you near blows for as long as you are by it, because of what lies at its bottom: the warm stone, an artifact.
##
## Save.d.vale: mesa: the ravine is filled; crack: the tunnel's way up is open; been: you have stood there; apple "" / "got" / "given", at: when it
## was planted and where; roots: how many are awake; spring; thanked; stone "" / "out" (it lies there) / "taken"; heard: who has spoken of what.

static var w := {}
static var live: AshSecrets
static var _full = null
static var _pane: ColorRect
static var _soft: Texture2D
static var _cut := []

var _say := {}
var _over: Node2D
var _words: Node2D

static func T(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * AshSecretData.T
static func _is() -> bool: return Save.d.get("vale") is Dictionary
static func _d() -> Dictionary:
	var d = Save.d.get("vale")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.vale = {}
	Save.d.vale.merge({"mesa": false, "crack": false, "been": false, "apple": "", "at": 0.0, "where": "farm", "roots": 0, "spring": false, "thanked": false, "stone": "", "heard": []})
	_full = Save.d.vale
	return Save.d.vale
static func _of(k: String, no = null) -> Variant: return Save.d.vale.get(k, no) if _is() else no
static func on() -> bool: return not w.is_empty() and Run.zone != null and is_same(w.zone, Run.zone)
static func above() -> bool: return on() and w.zone.id == AshSecretData.ZONE
static func below() -> bool: return on() and w.zone.id == PorterData.TUBE
static func spring() -> bool: return _of("spring", false)
static func apple() -> String: return _of("apple", "")
static func stone() -> String: return _of("stone", "")
## (The shell) Something here you could still find.
static func hidden() -> bool: return int(_of("roots", 0)) < AshSecretData.ROOTS.size() or stone() != "taken"


# ---------------------------------------------------------------- laying it out

## Before the zone is built: the stretch of the ravine's edge that can be bridged is ours to put there, or not.
static func on_map(m: Dictionary) -> void:
	if String(m.get("name", "")) != AshSecretData.ZONE: return
	var c := sq(AshSecretData.ARM[3])
	var near_ := func(t: Array) -> bool: return int(t[6]) != Zone.LAVA and ((Vector2(t[0], t[1]) + Vector2(t[2], t[3]) + Vector2(t[4], t[5])) / 3.0).distance_to(c) < AshSecretData.CUT * AshSecretData.T
	_cut = m.get("tris", []).filter(near_)
	m.tris = m.get("tris", []).filter(func(t: Array) -> bool: return not near_.call(t))


static func lay(world: GameWorld, zone: Zone) -> void:
	w = {}
	live = null
	if not zone.id in [AshSecretData.ZONE, PorterData.TUBE] or (zone.id == AshSecretData.ZONE and not zone.map.has("ash")): return
	w = {"world": world, "zone": zone, "bank": null, "bank_k": 0.0, "arm": {}, "edge": null, "root": null, "root_k": 0.0, "grown": [], "spring": 1.0 if spring() else 0.0, "after": -1.0, "bucket": {}, "shy": null, "shy_k": {}, "shy_el": "", "jet": -1.0,
		"hush": 0.0, "ice": 0.0, "again": 0.0, "toss": -1.0, "from": "", "crack": null, "crack_k": 0.0, "hand": 0.0, "told": {}, "wet": false}
	live = AshSecrets.new()
	live.name = "AshSecrets"
	zone.add_child(live)
	if below():
		if not _of("crack", false): w.crack = Spire._stand_in(world, sq(PorterData.LOOKS.leaf), 1.4, "vale-crack")
		return
	if _of("mesa", false): w.arm = {"s": _long(), "fill": AshSecretData.POOL, "cold": 1.0, "ph": ""}
	else:
		_edge(zone)
		w.bank = Spire._stand_in(world, sq(AshSecretData.BANK), 1.2, "vale-bank")
	for i in AshSecretData.ROOTS.size(): w.grown.append(1.0 if i < int(_of("roots", 0)) else 0.0)
	_next_root()
	_bucket()
	if stone() == "": w.shy = Spire._stand_in(world, Spout.vent(SpoutData.SHY), 1.0, "vale-shy")


## The piece of the ravine's edge that the lava can fill.
static func _edge(zone: Zone) -> void:
	var b := StaticBody2D.new()
	b.collision_layer = Zone.L_WALK
	b.collision_mask = 0
	for t in _cut:
		var c := CollisionShape2D.new()
		var s := ConvexPolygonShape2D.new()
		s.points = PackedVector2Array([Vector2(t[0], t[1]), Vector2(t[2], t[3]), Vector2(t[4], t[5])])
		c.shape = s
		b.add_child(c)
	zone.add_child(b)
	w.edge = b


static func _gone(k: String) -> void:
	if w.get(k) == null: return
	if w[k] is Enemy: Run.E.erase(w[k])
	if is_instance_valid(w[k]): w[k].queue_free()
	w[k] = null


static func _long() -> float:
	var l := 0.0
	for i in 3: l += (sq(AshSecretData.ARM[i + 1]) - sq(AshSecretData.ARM[i])).length()
	return l / AshSecretData.T


# ---------------------------------------------------------------- the ravine

## Is there lava going by, on the other side of the bank?
static func hot() -> bool:
	if not above(): return false
	if Flow.on() and Flow.w.head > AshSecretData.PASSES and Flow.w.cold < .4 and Flow.end() == "": return true
	return Spill.on() and Spill.w.head > AshSecretData.PASSES + 2 and Spill.w.cold < .4


static func breaks() -> void:
	if not above() or w.bank == null or not hot(): return
	_gone("bank")
	var p := sq(AshSecretData.BANK)
	w.arm = {"s": 1.2, "fill": 0.0, "cold": 0.0, "ph": "runs"}
	_d().mesa = true
	Run.toast(T(AshSecretWords.BANK_GOES), Color("#ff9a6a"))
	Run.toast(T(AshSecretWords.BANK_LESS), Color("#cfe8b0"))
	Run.shake = maxf(Run.shake, 5.0)
	Sound.play("groan", p, 2, .8)
	Sound.play("hit_earth", p, 2, .6)
	if Flow.runs(): Flow.w.hold = maxf(Flow.w.hold, AshSecretData.RELIEF)
	if Spill.on() and Spill.w.head > 0:
		Spill.w.hold = maxf(Spill.w.hold, AshSecretData.RELIEF)
		Spill.w.held_for = Spill.w.hold
	Save.save()


static func burns(zone: Zone, p: Vector2) -> bool:
	if not above() or w.zone != zone or w.arm.is_empty() or w.arm.cold >= .6: return false
	if w.arm.fill > 0 and p.distance_to(sq(AshSecretData.ARM[3])) < (w.arm.fill - .3) * AshSecretData.T: return true
	var left: float = w.arm.s * AshSecretData.T
	for i in 3:
		var a := sq(AshSecretData.ARM[i])
		var b := sq(AshSecretData.ARM[i + 1])
		if left <= 0: return false
		var e := a.move_toward(b, left)
		if Geometry2D.get_closest_point_to_segment(p, a, e).distance_to(p) < (AshSecretData.ARM_WIDE / 2 - .25) * AshSecretData.T: return true
		left -= a.distance_to(b)
	return false


static func _arm(dt: float) -> void:
	var a: Dictionary = w.arm
	if a.is_empty() or a.ph == "": return
	if a.ph == "runs":
		a.s = minf(_long(), a.s + AshSecretData.RUNS * dt)
		if a.s < _long(): return
		a.fill = minf(AshSecretData.POOL, a.fill + AshSecretData.POOL / AshSecretData.FILLS * dt)
		if a.fill < AshSecretData.POOL: return
		a.ph = "cools"
		a.t = 0.0
		Run.toast(T(AshSecretWords.FILLED), Color("#ffcf8a"))
		return
	a.t += dt
	a.cold = clampf(a.t / AshSecretData.COOLS, 0, 1)
	if a.cold < 1: return
	a.ph = ""
	_gone("edge")
	Sound.play("hit_earth", sq(AshSecretData.ARM[3]), -4, .7)


static func _there() -> void:
	var d := _d()
	if d.been or Run.P.position.distance_to(sq([152, 27])) > 6.2 * AshSecretData.T: return
	d.been = true
	Run.banner = {"name": T(AshSecretWords.MESA_TITLE), "sub": T(AshSecretWords.MESA), "t": 4.0}
	Rules.gain_char_xp(AshSecretData.XP_MESA)
	Sound.play("learn")
	Save.save()


# ---------------------------------------------------------------- the roots, the bucket and the spring

static func _next_root() -> void:
	_gone("root")
	w.root_k = 0.0
	var n: int = int(_of("roots", 0))
	if n < AshSecretData.ROOTS.size(): w.root = Spire._stand_in(w.world, sq(AshSecretData.ROOTS[n]), AshSecretData.ROOT_R, "vale-root")


static func drink(by: float, p: Vector2) -> void:
	if not above() or w.root == null: return
	w.root_k = minf(1, w.root_k + by)
	Run.ring(p.x, p.y, 44, Color("#7fc4d8"), .4)
	Sound.play("hit_water", p, -6, 1.2)
	if w.root_k < 1: return
	var d := _d()
	var n: int = d.roots
	d.roots = n + 1
	Sound.play("creak", p, 0, .8)
	Run.toast(T(AshSecretWords.ROOT_LAST if d.roots == AshSecretData.ROOTS.size() else AshSecretWords.ROOT_WAKES[n]), Color("#b8dc8a"))
	_next_root()
	if d.roots == AshSecretData.ROOTS.size(): w.after = 0.0
	Save.save()


static func _spring_up() -> void:
	_d().spring = true
	var p := sq(AshSecretData.SPRING)
	Run.toast(T(AshSecretWords.SPRING_UP), Color("#9ad8e8"))
	Run.ring(p.x, p.y, 130, Color("#9ad8e8"), .8)
	Run.shake = maxf(Run.shake, 3.0)
	Sound.play("hit_water", p, 4, .6)
	Sound.play("learn")
	Rules.gain_char_xp(AshSecretData.XP_ROOTS)
	Karma.word(AshSecretData.ZONE, "good", 4.0)
	People.add("wenna", "spring")
	Save.save()


static func _bucket() -> void:
	var k := Grip.add_rock(sq(AshSecretData.BUCKET_CAMP if Spill.lost("farm") else AshSecretData.BUCKET), AshSecretData.BUCKET_R, 0)
	k.bucket = true
	k.full = false
	k.draw = func(ci: CanvasItem, at: Vector2, size: float) -> void: pail(ci, at, size, k.full)
	w.bucket = k


## Water to dip a bucket in: "" / "wet" / "dry" (the well, the morning after the flow).
static func water(p: Vector2) -> String:
	var by := AshSecretData.FILL_BY
	if not Spill.lost("farm") and p.distance_to(sq(AshSecretData.WELL)) < by: return "dry" if Flow.state() == "dry" and not spring() else "wet"
	for q in w.zone.map.ash.pools: if p.distance_to(Vector2(q[0], q[1])) < q[2] * AshSecretData.T + 46: return "wet"
	if spring() and p.distance_to(sq(AshSecretData.SPRING)) < AshSecretData.SPRING_R * AshSecretData.T + 40: return "wet"
	# (where a root has drunk, water stands in the hollow)
	for i in int(_of("roots", 0)): if p.distance_to(sq(AshSecretData.ROOTS[i])) < by: return "wet"
	return ""


static func _carried() -> void:
	if not Grip.carrying() or not Grip.held.rock.has("bucket"): return
	var r: Dictionary = Grip.held.rock
	var p := Run.P.position
	var root: bool = w.root != null and p.distance_to(w.root.position) < AshSecretData.ROOT_BY
	var well := water(p)
	if r.full and root:
		r.prompt = func() -> String: return AshSecretWords.P_BUCKET_POUR
		r.place = func() -> void:
			r.full = false
			drink(1.0, w.root.position)
	elif not r.full and well != "":
		r.prompt = func() -> String: return AshSecretWords.P_BUCKET_FILL
		r.place = func() -> void:
			if well == "dry": return live.say(AshSecretWords.WELL_DRY)
			r.full = true
			Sound.play("hit_water", p, -2, 1.1)
	else:
		r.erase("prompt")
		r.erase("place")


## (Spill) What the great night's lava loses over ground with water under it.
static func slows(way: String, at: Vector2) -> float:
	if not spring() or way != "farm" or at.x > 62 * AshSecretData.T: return 1.0
	if on() and not w.wet:
		w.wet = true
		Run.toast(T(AshSecretWords.WET), Color("#9ad8e8"))
	return AshSecretData.SLOWS


# ---------------------------------------------------------------- the spout that won't have you near

## (Spout) Where it is in its round, while it still has what it has at its bottom.
static func shy() -> bool: return above() and stone() == ""
static func jet() -> float: return 2.0 if w.hush > 0 or w.ice > 0 or w.jet < 0 else w.jet


static func _shy(dt: float) -> void:
	if not shy(): return
	var v := Spout.vent(SpoutData.SHY)
	var near_: float = AshSecretData.SHY_NEAR * AshSecretData.T
	var by := Run.P.position.distance_to(v) < near_
	w.hush = maxf(0, w.hush - dt)
	w.ice = maxf(0, w.ice - dt)
	if w.hush > 0 or w.ice > 0:
		w.jet = -1.0
		if by: _tell("seen", v, "fire")
		return
	if by:
		if w.jet < 0: Sound.play("hit_water", v, -2, .7)
		w.jet = minf(.42, maxf(w.jet, 0) + dt * .9)
		_tell("seen", v, "fire")
	elif w.jet >= 0:
		w.jet += dt * .8
		if w.jet > 1: w.jet = -1.0
	w.again += dt
	if w.again > AshSecretData.AGAIN:
		w.again = 0.0
		Spout.w.hit.erase(SpoutData.SHY)


static func _push(el: String, by: float) -> void:
	var v := Spout.vent(SpoutData.SHY)
	if not el in AshSecretData.PUSHES and el != "frost": return _tell(el, v, el)
	w.shy_k[el] = minf(1, w.shy_k.get(el, 0.0) + by)
	w.shy_el = el
	Run.ring(v.x, v.y, 46, Color(MagicData.ELEMENTS[el].c), .35)
	if w.shy_k[el] < 1: return
	w.shy_k = {}
	_tell(el, v, el)
	if el == "frost":
		w.ice = AshSecretData.ICE
		return
	w.from = el
	w.toss = 0.0
	_d().stone = "out"
	_gone("shy")
	Sound.play("hit_earth", v, 2, .7)
	Run.shake = maxf(Run.shake, 3.0)
	Save.save()


static func _take() -> void:
	_d().stone = "taken"
	w.hush = 0.0
	w.ice = 0.0
	_gone("shy")
	Artifacts.give("warmstone")
	Rules.gain_char_xp(AshSecretData.XP_STONE)
	Run.toast(T(AshSecretWords.STONE), Color("#ffb878"))
	People.add("odger", "warm")
	Spout.w.clock[SpoutData.SHY] = -SpoutData.SHY * 2.7 + 7.0      # (and gives you time to step away)
	Save.save()


static func _tell(what: String, p: Vector2, el: String) -> void:
	if Run.time - float(w.told.get(what, -99.0)) < (90 if what == "seen" else 7): return
	w.told[what] = Run.time
	Run.txt(p.x, p.y + (74 if what == "seen" else -66), T(AshSecretWords.SHY_TELL[what]), Color(MagicData.ELEMENTS[el].c) if el in MagicData.ELEMENTS else Color.WHITE, true, 3.4)


# ---------------------------------------------------------------- your magic

static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("vale-")


static func hit(e: Enemy, el: String, form: String) -> void:
	if not on(): return
	var held: bool = form in SpireData.HELD_FORMS
	var key := "at:" + e.trouble
	if Run.time - float(w.told.get(key, -9.0)) < (.18 if held else .1): return
	w.told[key] = Run.time
	var soft: float = AshSecretData.HELD / AshSecretData.SHY_HIT if held else 1.0
	Run.ring(e.x, e.y, 40, Color(MagicData.ELEMENTS[el].c), .35)
	match e.trouble:
		"vale-bank":
			if not hot(): return live.say(AshSecretWords.BANK_COLD)
			_bank(AshSecretData.BANK_HIT * soft * (2.0 if el in AshSecretData.BREAKS else 1.0))
		"vale-crack": _crack(AshSecretData.CRACK_HIT * soft * (2.0 if el in AshSecretData.BREAKS + ["plant"] else 1.0))
		"vale-shy": _push(el, AshSecretData.SHY_HIT * soft)
		"vale-root": _water(el, AshSecretData.ROOT_HIT * soft, e.position)


static func _water(el: String, by: float, p: Vector2) -> void:
	if el in AshSecretData.WAKES: return drink(by, p)
	live.say(AshSecretWords.ROOT_TELL.get(el, AshSecretWords.ROOT_TELL.other))


static func _bank(by: float) -> void:
	w.bank_k += by
	Sound.play("hit_earth", sq(AshSecretData.BANK), -4, 1.1)
	if w.bank_k >= 1: breaks()


static func _crack(by: float) -> void:
	w.crack_k += by
	Sound.play("hit_earth", sq(PorterData.LOOKS.leaf), -4, 1.2)
	if w.crack_k < 1 or w.crack == null: return
	_gone("crack")
	_d().crack = true
	live.say(AshSecretWords.CRACK_OPEN)
	Run.shake = maxf(Run.shake, 2.0)
	Save.save()


## (Conjure) What answers this element from here: {} or {what, p, name}.
static func answers(el: String, verb: String) -> Dictionary:
	if not on(): return {}
	var P := Run.P.position
	var reach: float = TroubleData.CONJURE.reach
	if below(): return {}
	if shy() and P.distance_to(Spout.vent(SpoutData.SHY)) < reach and w.hush <= 0 and (verb == "absorb" and el == "steam" or verb == "create" and el in AshSecretData.PUSHES + ["frost"]):
		return {"what": "shy", "p": Spout.vent(SpoutData.SHY), "name": AshSecretWords.SHY_NAME}
	if w.root != null and verb == "create" and el in AshSecretData.WAKES and P.distance_to(w.root.position) < reach: return {"what": "root", "p": w.root.position, "name": AshSecretWords.ROOT_NAME}
	if w.bank != null and hot() and verb == "create" and el in ["earth", "steel", "plant"] and P.distance_to(sq(AshSecretData.BANK)) < reach: return {"what": "bank", "p": sq(AshSecretData.BANK), "name": AshSecretWords.BANK_NAME}
	return {}


static func conjure(el: String, verb: String, what: String) -> void:
	var note := "vale:%s:%s" % [verb, el]
	if not Save.d.notes.has(note): Save.d.notes.append(note)
	match what:
		"root": if w.root != null: drink(1.0, w.root.position)
		"bank": breaks()
		"shy":
			if verb != "absorb": return _push(el, 1.0)
			w.hush = AshSecretData.HUSH
			_tell("absorb", Spout.vent(SpoutData.SHY), "steam")


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Grip.busy() or Run.fight > 0: return ""
	var D := AshSecretData
	if below():
		if p.distance_to(sq(PorterData.LOOKS.leaf)) > D.CRACK_BY: return ""
		return "vale:up" if _of("crack", false) else "vale:crack"
	if stone() == "out" and w.toss < 0 and p.distance_to(sq(D.FALLS)) < D.PICK: return "vale:stone"
	if shy() and (w.hush > 0 or w.ice > 0) and p.distance_to(Spout.vent(SpoutData.SHY)) < D.REACH: return "vale:reach"
	if w.bank != null and p.distance_to(sq(D.BANK)) < D.BANK_BY: return "vale:bank" if hot() else "vale:see:bank"
	if p.distance_to(sq(D.TREE)) < D.TREE_BY: return "vale:apple"
	if p.distance_to(sq(D.BENCH)) < 60: return "vale:see:bench"
	if _of("crack", false) and p.distance_to(sq(D.COMES_UP)) < 60: return "vale:down"
	if p.distance_to(sq(D.STUBBORN)) < D.STUBBORN_BY and p.distance_to(sq(D.ROOTS[0])) > D.ROOT_BY: return "vale:see:tree"
	for i in range(int(_of("roots", 0)), D.ROOTS.size()): if p.distance_to(sq(D.ROOTS[i])) < D.ROOT_BY: return "vale:root:%d" % i
	if spring() and w.spring >= 1 and p.distance_to(sq(D.SPRING)) < D.SPRING_R * D.T + 40: return "vale:see:spring"
	return ""


static func prompt(what: String) -> String:
	match what:
		"vale:up": return AshSecretWords.P_UP
		"vale:down": return AshSecretWords.P_DOWN
		"vale:crack": return AshSecretWords.P_CRACK
		"vale:stone": return AshSecretWords.P_STONE
		"vale:reach": return AshSecretWords.P_REACH
		"vale:bank": return AshSecretWords.P_BANK
		"vale:apple": return AshSecretWords.P_APPLE
	return AshSecretWords.P_ROOT if what.begins_with("vale:root") else AshSecretWords.P_LOOK


static func use(what: String) -> void:
	if not on(): return
	var d := _d()
	var W := AshSecretWords
	match what:
		"vale:up": w.world.enter_zone(AshSecretData.ZONE, sq(AshSecretData.COMES_UP) + Vector2(20, 44))
		"vale:down": w.world.enter_zone(PorterData.TUBE, sq(PorterData.LOOKS.leaf) + Vector2(0, 56))
		"vale:crack", "vale:bank":
			if w.hand > 0: return
			w.hand = AshSecretData.HAND
			if what == "vale:bank": _bank(AshSecretData.PULLS)
			else:
				if w.crack_k == 0: live.say(PorterWords.LOOKS.leaf)
				_crack(AshSecretData.PULLS)
		"vale:stone", "vale:reach": _take()
		"vale:apple":
			if d.apple == "got": return live.say(W.APPLE_HAVE)
			if d.apple == "given": return live.say(W.APPLE_MORE)
			d.apple = "got"
			live.say(W.APPLE)
			Sound.play("latch", Run.P.position)
			Save.save()
		"vale:see:bank": live.say(W.BANK_LOOK)
		"vale:see:bench": live.say(W.BENCH)
		"vale:see:spring": live.say(W.SPRING_LOOK)
		"vale:see:tree": live.say(W.TREE_DONE if d.roots == AshSecretData.ROOTS.size() else W.TREE_LOOK)
		_: live.say(W.ROOT_LOOK if int(what.get_slice(":", 2)) == int(d.roots) else W.ROOT_FAR)


func say(s: String) -> void: _say = {"text": T(s), "t": 0.0}


# ---------------------------------------------------------------- what they say

static var _asking := false
static func talk(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	if _asking or not above() or Flow.runs() or Flow._d().razed: return {}
	var W := AshSecretWords
	var d := _d()
	var bye := [{"label": T(W.BYE), "fn": close}]
	var next := func(box: Dictionary) -> void:
		Run.dialog_next = box
		reopen.call()
	if id == "wenna" and spring() and not d.thanked:
		return Quests._say(n, T(W.W_SPRING), [{"label": T(W.Q_ON), "fn": func(): next.call(Quests._say(n, T(W.W_SPRING2), [{"label": T(W.Q_TAKE), "fn": func():
			close.call()
			d.thanked = true
			Purse.gain(AshSecretData.COINS)
			Save.save()}]))}])
	if d.apple == "got" and (id == "wenna" or W.HOLD.has(id)):
		_asking = true
		var box: Dictionary = Quests.talk(id, close, reopen)
		_asking = false
		if box.is_empty() or box.options.size() > 3: return box
		var give := func() -> void:
			if id != "wenna": return next.call(Quests._say(n, T(W.HOLD[id]), bye))
			next.call(Quests._say(n, T(W.W_APPLE), [{"label": T(W.Q_ON), "fn": func(): next.call(Quests._say(n, T(W.W_APPLE2), [{"label": T(W.Q_EAT), "fn": func():
				_plant()
				next.call(Quests._say(n, T(W.W_APPLE3), bye))}]))}]))
		box.options.insert(box.options.size() - 1, {"label": T(W.Q_APPLE), "fn": give})
		return box
	# now and then, one thing more after what they had to say
	if Run.rand() > .35 or not Flow.over() or Spill.state() == "tell": return {}
	var lines := []
	if d.apple == "given": lines += W.AFTER_APPLE.get(id, [])
	if spring(): lines += W.AFTER_SPRING.get(id, [])
	if id == "odger": lines += W.O_AFTER if d.stone == "taken" else [W.O_SHY]
	if not d.been and W.HINTS.has(id): lines.append(W.HINTS[id])
	if lines.is_empty(): return {}
	_asking = true
	var said: Dictionary = Quests.talk(id, close, reopen)
	_asking = false
	if said.is_empty() or said.options.size() != 1: return said
	var more: String = lines[floori(Run.rand() * lines.size()) % lines.size()]
	said.options.insert(0, {"label": T(W.Q_ON), "fn": func(): next.call(Quests._say(n, T(more), bye))})
	return said


static func _plant() -> void:
	var d := _d()
	d.apple = "given"
	d.at = Save.d.played
	d.where = "camp" if Spill.lost("farm") else "farm"
	Rules.gain_char_xp(AshSecretData.XP_APPLE)
	Karma.word(AshSecretData.ZONE, "good", 3.0)
	People.add("wenna", "apple")
	Save.save()


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on(): return
	w.hand = maxf(0, w.hand - dt)
	if below(): return
	_arm(dt)
	_there()
	_carried()
	_shy(dt)
	if w.toss >= 0:
		w.toss += dt / .8
		if w.toss > 1:
			w.toss = -1.0
			Sound.play("hit_steel", sq(AshSecretData.FALLS), -8, .6)
	for i in int(_of("roots", 0)): w.grown[i] = minf(1, w.grown[i] + dt / AshSecretData.GROWS)
	if w.after >= 0:
		w.after += dt
		if w.after > AshSecretData.SPRING_AFTER:
			w.after = -1.0
			_spring_up()
	if spring(): w.spring = minf(1, w.spring + dt / 5.0)


static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.vale = {}
	var d := _d()
	if Save.d.get("artifacts") is Dictionary:
		Save.d.artifacts.have.erase("warmstone")
		Save.d.artifacts.worn.erase("warmstone")
	if what == "bank":
		Flow.rehearse(world, "bend0")
		Run.P.position = sq([156.4, 38.4])
		return
	if what in ["crack", "down"]:
		Porter.rehearse(world, "cold")
		Save.d.vale = {}
		return world.enter_zone(PorterData.TUBE, sq(PorterData.LOOKS.leaf) + Vector2(-30, 90))
	d.mesa = what == "filled"
	if what == "apple": d.apple = "got"
	if what == "last": d.roots = 4
	if what == "spring": d.merge({"roots": 5, "spring": true}, true)
	if what == "apple": return Flow.rehearse(world, "after")
	world.enter_zone(AshSecretData.ZONE, sq({"filled": [157.4, 38.6], "tree": [66, 79.6], "last": [44.6, 89.4], "spring": [33.4, 85.4], "shy": [90.0, 83.6]}[what]))


# ---------------------------------------------------------------- drawing

func _ready() -> void:
	z_index = 1
	_over = _layer(7, _draw_over)
	_words = _layer(8, _draw_words)
	_words.visibility_layer = GameWorld.LABELS
	_pane = null
	if _soft == null:
		var g := GradientTexture2D.new()
		g.gradient = Gradient.new()
		g.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, .8), Color(1, 1, 1, 0)])
		g.gradient.offsets = PackedFloat32Array([0, .45, 1])
		g.fill = GradientTexture2D.FILL_RADIAL
		g.fill_from = Vector2(.5, .5)
		g.fill_to = Vector2(1, .5)
		_soft = g
	if not above(): return
	_pane = ColorRect.new()
	_pane.position = Vector2(152, 28) * 48
	_pane.size = Vector2(14, 16) * 48
	_pane.z_as_relative = false
	_pane.z_index = -10      # (over the ground, and under the lava it comes from)
	_pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var m := ShaderMaterial.new()
	m.shader = preload("res://world/breach.gdshader")
	m.set_shader_parameter("squares", Vector2(14, 16))
	m.set_shader_parameter("wide", AshSecretData.ARM_WIDE)
	m.set_shader_parameter("pts", PackedVector2Array(AshSecretData.ARM.map(func(q): return Vector2(q[0] - 152, q[1] - 28))))
	_pane.material = m
	add_child(_pane)


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return get_parent() == Run.zone and on() and Run.P != null
func _seen(p: Vector2, r := 1300.0) -> bool: return Run.P.position.distance_to(p) < r


func _process(dt: float) -> void:
	if not _here(): return
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 2.6 + _say.text.length() * .05: _say = {}
	for n in [self, _over, _words]: n.queue_redraw()
	if _pane == null: return
	var a: Dictionary = w.arm
	_pane.visible = not a.is_empty()
	if a.is_empty(): return
	for k in [["head", a.s], ["pool", a.fill], ["cold", a.cold]]: _pane.material.set_shader_parameter(k[0], k[1])


const YOUNG := preload("res://assets/cinder/young.webp")


func _draw() -> void:
	if not _here() or below(): return
	if w.arm.is_empty() and _seen(sq(AshSecretData.BANK)): _draw_bank(self, sq(AshSecretData.BANK))
	_draw_roots()
	_draw_spring()
	if stone() == "out" and w.toss < 0: _draw_stone(self, sq(AshSecretData.FALLS), 1.0)
	if apple() == "given": _draw_pips()
	if _of("crack", false) and _seen(sq(AshSecretData.COMES_UP)): _draw_hole(self, sq(AshSecretData.COMES_UP), 1.0)


## A low ridge of old crust across a notch in the bed's edge.
func _draw_bank(ci: CanvasItem, p: Vector2) -> void:
	var k: float = clampf(w.bank_k, 0, 1)
	var hot_ := hot()
	for i in 13:
		var u := i / 12.0 * 2 - 1
		var at := p + Vector2(u * 62, 5 * u * u + sin(i * 2.7) * 4)
		var r := (17 + 6 * sin(i * 4.1)) * (1 - .35 * u * u)
		if absf(u) < k * .7: continue
		var poly := PackedVector2Array()
		for b in 9: poly.append(at + Vector2.from_angle(TAU * b / 9 + i) * r * (.82 + .2 * sin(b * 2.3 + i * 3)))
		ci.draw_colored_polygon(Transform2D(0, Vector2(4, 6)) * poly, Color(0, 0, 0, .28))
		ci.draw_colored_polygon(poly, Color("#181416"))
		var top := PackedVector2Array()
		for q in poly: top.append(at + (q - at) * .84 + Vector2(-1, -1.5))
		ci.draw_colored_polygon(top, Color("#4a4245").lerp(Color("#5b5255"), fmod(i * .37, 1.0)))
	if hot_: for i in 5: ci.draw_circle(p + Vector2(-44 + 22 * i, 3 + sin(i * 3.0) * 4), 3.0 + sin(Run.time * 4 + i) * 1.0, Color(1, .5, .12, .8))


## Where each root has drunk: dark wet ground along it, new grass, and a young tree beside.
func _draw_roots() -> void:
	var D := AshSecretData
	for i in D.ROOTS.size():
		var k: float = w.grown[i]
		if i == int(_of("roots", 0)): k = w.root_k * .25
		if k <= 0 or not _seen(sq(D.ROOTS[i]), 1500): continue
		var p := sq(D.ROOTS[i])
		draw_texture_rect(_soft, Rect2(p - Vector2(105, 88) * k, Vector2(210, 176) * k), false, Color(.20, .15, .10, .62))
		for b in 26:
			var a := b * 2.399 + i
			var r := 12 + 74 * sqrt((b + .5) / 26.0) * minf(1, k * 1.5)
			var q := p + Vector2(cos(a), sin(a) * .8) * r
			if k > .3:
				for s in 3: draw_line(q + Vector2(s * 4 - 4, 0), q + Vector2(s * 5 - 5 + sin(Run.time + b) * 1.2, -9 * minf(1, k * 1.2)), Color("#5f8f3c") if (b + s) % 2 else Color("#7fae4c"), 2.0)
		if k > .4:      # water stands in the hollow
			for q in [[23.0, Color("#4a3a2a")], [19.0, Color("#4f8f96")], [12.0, Color("#6bb0b4")]]:
				var pool := PackedVector2Array()
				for b in 26:
					var a := TAU * b / 26
					pool.append(p + Vector2(4, 5) + Vector2(cos(a) * 1.25, sin(a) * .8).rotated(i * .7) * q[0] * k * (1 + .14 * sin(a * 3 + i) + .07 * sin(a * 5)))
				draw_colored_polygon(pool, q[1])
			draw_arc(p + Vector2(4, 5), 5 + 8 * fmod(Run.time * .5 + i * .3, 1), 0, TAU, 18, Color(1, 1, 1, .35 * (1 - fmod(Run.time * .5 + i * .3, 1))), 1.4, true)
		_young(sq(D.SPROUTS[i]), smoothstep(.3, 1.0, k) * (.82 + .1 * sin(i * 2.6)), i)


func _young(p: Vector2, k: float, i: int) -> void:
	if k <= .02: return
	var s: Vector2 = YOUNG.get_size() * k
	draw_set_transform(p, sin(Run.time * .8 + i) * .012)
	draw_texture_rect(YOUNG, Rect2(-s / 2, s), false)
	draw_set_transform(Vector2.ZERO)


func _draw_spring() -> void:
	var p := sq(AshSecretData.SPRING)
	var k: float = w.spring
	if k <= 0 or not _seen(p): return
	var edge := func(r: float) -> PackedVector2Array:
		var out := PackedVector2Array()
		for b in 40:
			var a := TAU * b / 40
			out.append(p + Vector2(cos(a), sin(a) * .9) * r * (1 + .07 * sin(a * 3 + 1) + .04 * sin(a * 7)))
		return out
	var R := AshSecretData.SPRING_R * 48.0 * k
	draw_colored_polygon(edge.call(R + 7), Color("#5a4632"))
	draw_colored_polygon(edge.call(R), Color("#4f8f96"))
	draw_colored_polygon(edge.call(R * .8), Color("#5fa7ac"))
	draw_colored_polygon(edge.call(R * .42), Color("#3c7580"))
	for b in 3:
		var h := fmod(Run.time * .35 + b / 3.0, 1.0)
		draw_polyline(edge.call(R * (.2 + .72 * h)), Color(1, 1, 1, .3 * (1 - h)), 1.6, true)
	for b in 8:
		var h := fmod(Run.time * .9 + b * .37, 1.0)
		draw_circle(p + Vector2.from_angle(b * 2.4) * R * .22 * sqrt(fmod(b * .618, 1.0)), 2 + 3 * h, Color(1, 1, 1, .5 * (1 - h)))
	for b in 30:      # and green all round
		var a := b * 2.399
		var q := p + Vector2(cos(a), sin(a) * .9) * (R + 10 + 26 * fmod(b * .618, 1.0))
		for s in 3: draw_line(q + Vector2(s * 4 - 4, 0), q + Vector2(s * 5 - 5, -11 * k), Color("#4f8a34") if (b + s) % 2 else Color("#78ac48"), 2.2)


func _draw_stone(ci: CanvasItem, p: Vector2, s: float) -> void:
	var g := .75 + .25 * sin(Run.time * 2.2)
	for i in 4: ci.draw_circle(p, (13 + 7 * i) * s, Color(1, .5, .18, .13 * g))
	ArtifactArt.draw(ci, "warmstone", p, 24.0 * s, Run.time, g)


func _draw_pips() -> void:
	var at := sq(AshSecretData.PIPS[_of("where", "farm")])
	if not _seen(at): return
	var k := clampf((Save.d.played - float(_of("at", 0.0))) / KarmaData.DAY, 0, 1)
	draw_rect(Rect2(at + Vector2(-58, -16), Vector2(116, 34)), Color("#2c1f14"))
	draw_rect(Rect2(at + Vector2(-55, -13), Vector2(110, 28)), Color("#5b4330"))
	for i in 5:
		var p := at + Vector2(-44 + 22 * i, 2 + sin(i * 2.0) * 3)
		draw_circle(p, 5, Color("#46321f"))
		if k > .15 and i in [1, 3]:
			var h := 6 + 16 * k
			draw_line(p, p + Vector2(1, -h), Color("#5c4a2a"), 2.5)
			for b in 2 + int(3 * k):
				var q := p + Vector2(0, -h * (.4 + .6 * b / 5.0))
				draw_circle(q + Vector2(5 if b % 2 else -5, -1), 3.6 * (.6 + .4 * k), Color("#7cae48"))


func _draw_hole(ci: CanvasItem, p: Vector2, s: float) -> void:
	for q in [[1.3, "#4a3b28"], [1.0, "#120d0b"]]:
		var poly := PackedVector2Array()
		for b in 18: poly.append(p + Vector2(cos(TAU * b / 18) * 30, sin(TAU * b / 18) * 15) * (float(q[0]) + .16 * sin(b * 2.7)) * s)
		ci.draw_colored_polygon(poly, Color(q[1]))


## A pail of staves with two hoops, from above.
static func pail(ci: CanvasItem, p: Vector2, s: float, full: bool) -> void:
	ci.draw_circle(p + Vector2(4, 5) * s, 14 * s, Color(0, 0, 0, .28))
	ci.draw_circle(p, 14.5 * s, Color("#1f1610"))
	ci.draw_circle(p, 13 * s, Color("#8a6440"))
	for b in 12: ci.draw_line(p + Vector2.from_angle(TAU * b / 12) * 9.5 * s, p + Vector2.from_angle(TAU * b / 12) * 13 * s, Color("#4e3622"), 1.3 * s)
	ci.draw_arc(p, 12.6 * s, 0, TAU, 28, Color("#5a6066"), 1.8 * s, true)
	ci.draw_circle(p, 9.6 * s, Color("#2a1d14"))
	if full:
		ci.draw_circle(p, 8.8 * s, Color("#4f94a2"))
		ci.draw_arc(p + Vector2(-1, -1) * s, 5 * s, 2.6, 4.6, 10, Color(1, 1, 1, .6), 1.6 * s, true)
	ci.draw_arc(p, 14 * s, -.5, PI + .5, 24, Color("#1f1610"), 3.4 * s, true)
	ci.draw_arc(p, 14 * s, -.5, PI + .5, 24, Color("#8d959b"), 1.6 * s, true)


## Over everything: the apples in their tree, the stone in the air, the ice in the spout's mouth.
func _draw_over() -> void:
	if not _here(): return
	if below():
		if not _of("crack", false): return
		var c := sq(PorterData.LOOKS.leaf) + Vector2(0, -30)
		for i in 5: _over.draw_circle(c, 18 + 14 * i, Color(.6, 1, .45, .07))
		_draw_hole(_over, c, .9)
		for b in 7: _over.draw_line(c + Vector2(-24 + 8 * b, -9), c + Vector2(-26 + 8.6 * b, -20 - 5 * (b % 3)), Color("#8cc65a"), 2.4)
		return
	var tree := sq(AshSecretData.TREE)
	if _seen(tree):
		var fewer: int = 0 if apple() == "" else 1
		var at := [[-26, -14], [-6, -34], [18, -22], [28, 6], [2, 4], [-34, 10], [-12, 24], [16, 26], [40, -4]]
		for i in at.size() - fewer:
			var q := tree + Vector2(at[i][0], at[i][1])
			_over.draw_circle(q + Vector2(1.5, 2), 6.2, Color(.1, .2, .05, .4))
			_over.draw_circle(q, 6.0, Color("#3a1410"))
			_over.draw_circle(q, 4.8, Color("#c8402e") if i % 3 else Color("#d8903a"))
			_over.draw_circle(q + Vector2(-1.4, -1.6), 1.5, Color(1, .9, .7, .8))
	if shy() and _seen(Spout.vent(SpoutData.SHY)):
		var v := Spout.vent(SpoutData.SHY)
		var g := .6 + .4 * sin(Run.time * 2.6)
		if w.ice > 0:
			for b in 12: _over.draw_line(v, v + Vector2.from_angle(b * .52) * (26 + 9 * sin(b * 3.0)), Color(.85, .96, 1, .75 * minf(1, w.ice)), 3, true)
			_over.draw_arc(v, 36, 0, TAU, 32, Color(.9, .98, 1, .7 * minf(1, w.ice)), 5, true)
		for i in 3: _over.draw_circle(v + Vector2(0, 3), 5 + 6 * i, Color(1, .55, .2, (.4 - .1 * i) * g))
	if w.toss >= 0:
		var v := Spout.vent(SpoutData.SHY)
		_draw_stone(_over, v.lerp(sq(AshSecretData.FALLS), w.toss) + Vector2(0, -90 * sin(w.toss * PI)), 1.0 + .4 * sin(w.toss * PI))
		var c := Color(MagicData.ELEMENTS[w.from].c)
		_over.draw_circle(v, 26 * (1 - w.toss), Color(c, .8))


func _draw_words() -> void:
	if not _here() or Run.quiet: return
	if Run.talk_to.begins_with("vale:"): Look.wtext(_words, Look.BODY, 14, T(prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))
	if not _say.is_empty(): TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), _say.text, minf(1, _say.t * 5))

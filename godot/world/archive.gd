class_name Archive
extends Node2D
## The Drowned Archive (v0.91): its rooms fill and empty with the tide, and a sluice shut in time keeps the water as it
## was. Places, numbers and words are in ArchiveData. The static part is the floor's working: the tide, each room's
## level, the rafts, the bell and the ways back; this node draws what stands on the floor, and Water the water.
## The third floor's own things (v0.93) are apart: ArchiveLocks (the canal), ArchiveShelves and ArchiveBaths; and so is its master's fight (v0.94), ArchiveMaster.
## Heights asks lv() for the level of a point: in deep water that is the surface, so what swims comes up with it.
## The drawings are stand-ins, until the Cartographer's come.

## What lives while you are in the Archive. The tide goes on from floor to floor.
static var w := {}
static var phase := 0.0


static func T(s: String) -> String: return TranslationServer.translate(s)
static func on(zone: Zone) -> bool: return zone != null and zone.def.has("flood")
static func num(zone: Zone) -> int: return int(zone.def.flood)
static func F() -> Dictionary: return ArchiveData.FLOORS[w.n]
static func at(v) -> Vector2: return Vector2(v[0], v[1]) * ArchiveData.T
static func box(r) -> Rect2: return Rect2(r[0] * ArchiveData.T, r[1] * ArchiveData.T, r[2] * ArchiveData.T, r[3] * ArchiveData.T)


## The Archive's part of the save: each room's sluice and water, the ways opened, the waystone.
static func _d() -> Dictionary:
	if not Save.d.get("archive") is Dictionary: Save.d.archive = {}
	var s: Dictionary = Save.d.archive
	for k in ["rooms", "bars", "way"]:
		if not s.has(k): s[k] = {}
	return s


# ---------------------------------------------------------------- building the floor

static func build(zone: Zone) -> void:
	w = {"n": num(zone), "zone": zone, "rooms": {}, "rafts": [], "bars": {}, "said": {}, "safe": Vector2.ZERO, "sink": 0.0, "moving": 0.0, "bell": 9.0, "rush": 1.0}
	var f := F()
	for id in f.rooms:
		var q: Dictionary = f.rooms[id]
		var kept: Dictionary = _d().rooms.get(id, {})
		var open: bool = kept.get("open", false) if q.has("wheels") else true
		w.rooms[id] = {"id": id, "box": box(q.box), "wheels": q.get("wheels", []), "open": open and not q.has("still"), "still": q.has("still"), "fixed": q.has("fixed"), "top": q.get("top", ArchiveData.HIGH), "held": q.get("held", ArchiveData.HELD_OFF),
			"level": tide() if open and not q.has("still") else float(kept.get("level", q.get("start", 0.0))), "flow": Vector2(q.flow[0], q.flow[1]), "run": 0.0, "to": -1.0, "off": 0.0, "ice": 0.0, "turn": 0.0}
	for q in f.rafts:
		var u := 1.0 if w.rooms[q.room].open else 0.0
		w.rafts.append({"room": w.rooms[q.room], "home": at(q.at), "size": Vector2(q.size[0], q.size[1]) * ArchiveData.T, "off": float(q.off), "u": u, "p": at(q.at) + Vector2(q.off * u, 0) * ArchiveData.T})
	for k in f.bars:
		w.bars[k] = null if _d().bars.has(k) else Forge._shut(zone, box(f.bars[k].box))
	zone.map.circles.append([f.waystone[0] * ArchiveData.T, f.waystone[1] * ArchiveData.T, 24.0, Zone.LOW])
	for k in ["bell", "bell2"]: if f.has(k): zone.map.circles.append([f[k][0] * ArchiveData.T, f[k][1] * ArchiveData.T, 20.0, Zone.LOW])
	for id in w.rooms:
		for q in w.rooms[id].wheels: zone.map.circles.append([q[0] * ArchiveData.T, q[1] * ArchiveData.T, 22.0, Zone.LOW])
	var h: Dictionary = zone.map.heights
	var im := Image.create(int(h.w), int(h.h), false, Image.FORMAT_R8)
	for y in int(h.h):
		for x in int(h.w): im.set_pixel(x, y, Color8(int(h.cells[y * int(h.w) + x]), 0, 0))
	# (the bookcases stand out of any water)
	for c in zone.map.get("dry", []):
		for y in range(roundi(c[1]), roundi(c[3])):
			for x in range(ceili(c[0]), floori(c[2])): im.set_pixel(x, y, Color8(5, 0, 0))
	var tex := ImageTexture.create_from_image(im)
	for id in w.rooms:
		var r: Dictionary = w.rooms[id]
		var pane := ColorRect.new()
		pane.position = r.box.position
		pane.size = r.box.size
		pane.z_index = -9
		pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var m := ShaderMaterial.new()
		m.shader = preload("res://world/archive_water.gdshader")
		m.set_shader_parameter("heights", tex)
		m.set_shader_parameter("at", r.box.position / ArchiveData.T)
		m.set_shader_parameter("box", r.box.size / ArchiveData.T)
		m.set_shader_parameter("whole", Vector2(h.w, h.h))
		m.set_shader_parameter("drop", F().rooms[id].get("drop", 0.0))
		pane.material = m
		r.pane = m
		zone.add_child(pane)
	var view := Archive.new()
	view.name = "Archive"
	view.z_index = -8
	zone.add_child(view)
	var words := Words.new()
	words.z_index = 7
	words.visibility_layer = GameWorld.LABELS
	zone.add_child(words)
	if w.n == 3:
		ArchiveLocks.build(zone)
		ArchiveShelves.build(zone)
		ArchiveBaths.build(zone)
	if w.n == 4: ArchiveMaster.build(zone)


## What your magic can move or mark, once the zone's creatures are in.
static func lay(world: GameWorld, zone: Zone) -> void:
	if not on(zone): return
	if w.n == 4: ArchiveMaster.lay()
	if w.n != 3: return
	ArchiveLocks.lay(world)
	ArchiveShelves.lay(world)
	ArchiveBaths.lay(world)


static func is_stand_in(e: Enemy) -> bool: return e.trouble.begins_with("ark-")


static func hit(e: Enemy, el: String, form: String) -> void:
	if w.get("n", 0) != 3: return
	match e.trouble:
		"ark-boat": ArchiveLocks.hit(el, form)
		"ark-mirror": ArchiveBaths.told(ArchiveBaths.mark(el), el)
		_: ArchiveShelves.hit(int(e.trouble.substr(9)), el, form)


# ---------------------------------------------------------------- the water

static func cycle() -> float: return ArchiveData.TIDE.low + ArchiveData.TIDE.rise + ArchiveData.TIDE.high + ArchiveData.TIDE.fall


## Where the tide stands now, 0 to 2.
static func tide() -> float:
	var q: Dictionary = ArchiveData.TIDE
	var t := phase - float(q.low)
	if t < 0: return 0.0
	if t < q.rise: return ArchiveData.HIGH * t / q.rise
	t -= q.rise
	if t < q.high: return ArchiveData.HIGH
	return ArchiveData.HIGH * (1 - (t - q.high) / q.fall)


static func room_at(p: Vector2) -> Dictionary:
	for id in w.get("rooms", {}):
		if w.rooms[id].box.has_point(p): return w.rooms[id]
	return {}


## The raft under a point, or {}.
static func raft_at(p: Vector2) -> Dictionary:
	for q in w.get("rafts", []):
		if Rect2(q.p - q.size / 2, q.size).has_point(p): return q
	return {}


## How much water stands over the floor here (0: dry, on a raft or on ice).
static func depth(zone: Zone, p: Vector2) -> float:
	if not on(zone) or w.get("zone") != zone: return 0.0
	var r := room_at(p)
	if r.is_empty() or r.ice > 0 or not raft_at(p).is_empty(): return 0.0
	if ArchiveShelves.under(p): return 0.0
	return maxf(0, r.level - Heights._lv(zone, Heights._cell(zone, p)))


## The level of a point: the floor's, a raft's, the ice's, or the surface where it is deep.
static func lv(zone: Zone, p: Vector2) -> int:
	var floor_ := Heights._lv(zone, Heights._cell(zone, p))
	if w.get("zone") != zone: return floor_
	var r := room_at(p)
	if r.is_empty(): return floor_
	if ArchiveShelves.under(p): return ArchiveData.SHELF_TOP
	var over: float = r.level - floor_
	if not raft_at(p).is_empty() or r.ice > 0 or over > ArchiveData.DEEP: return maxi(floor_, roundi(r.level))
	return floor_


static func deep(zone: Zone, p: Vector2) -> bool: return depth(zone, p) > ArchiveData.DEEP
static func wades(zone: Zone, p: Vector2) -> bool: return depth(zone, p) > ArchiveData.WADE
static func iced(zone: Zone, p: Vector2) -> bool:
	if not on(zone) or w.get("zone") != zone: return false
	var r := room_at(p)
	return not r.is_empty() and r.ice > 0 and r.level - Heights._lv(zone, Heights._cell(zone, p)) > ArchiveData.WADE and raft_at(p).is_empty()


## You don't walk into deep water (dashing or thrown, you go over it, or into it).
static func gate(zone: Zone, p: Vector2, v: Vector2, dt: float, r: float, thrown: bool) -> Vector2:
	if not on(zone) or thrown or v == Vector2.ZERO or deep(zone, p): return v
	var out := v
	for axis in 2:
		var d := Vector2.ZERO
		d[axis] = v[axis]
		if d != Vector2.ZERO and deep(zone, p + d * dt + d.normalized() * r * .6): out[axis] = 0
	return out


## How the water changes a creature's pace.
static func pace(zone: Zone, e: Enemy) -> float:
	if not on(zone) or e.def.id not in ArchiveData.SWIM or room_at(e.position).is_empty(): return 1.0
	return ArchiveData.SWIM_SPEED.wet if wades(zone, e.position) else ArchiveData.SWIM_SPEED.dry


# ---------------------------------------------------------------- each frame

static func update(world: GameWorld, dt: float) -> void:
	if not on(world.zone) or w.get("zone") != world.zone: return
	var P := world.player
	phase = fmod(phase + dt * w.rush, cycle())
	w.bell += dt
	var moving := false
	for id in w.rooms: moving = _run(w.rooms[id], dt) or moving
	if w.n == 3:
		moving = ArchiveLocks.update(P, dt) or moving
		ArchiveShelves.update(P, dt)
		ArchiveBaths.update(P, dt)
	if w.n == 4: ArchiveMaster.update(world, dt)
	w.moving = move_toward(w.moving, 1.0 if moving else 0.0, dt)
	for q in w.rafts: _raft(q, P, dt)
	_wet(world.zone, P, dt)
	var f := F()
	if P.position.distance_to(at(f.waystone)) < ArchiveData.NEAR * 1.8 and _d().way.get("zone", "") != world.zone.id:
		var q := at(f.wake)
		_d().way = {"zone": world.zone.id, "x": q.x, "y": q.y}
		Sound.play("waystone", at(f.waystone))
		Run.toast(T(ArchiveData.WAYSTONE_SAY), Color("#bfe4ff"))
		Save.save()
	if w.n == 1 and not w.said.has("far") and P.position.distance_to(at([59.6, 16])) < 130:
		w.said.far = true
		Run.toast(T(ArchiveData.FAR_SIDE), Color("#cfe0e8"))


## One room's water: to the tide through an open sluice, or where your magic sends it. True while it moves.
static func _run(r: Dictionary, dt: float) -> bool:
	r.turn = move_toward(r.turn, 1.0 if r.open else 0.0, dt * 1.6)
	if r.ice > 0:
		r.ice -= dt
		if r.ice <= 0:
			r.ice = 0.0
			Heights._flow_from = Vector2i(-1, -1)
			if r.box.grow(200).has_point(Run.P.position): Run.toast(T(ArchiveData.THAW), Color("#bfe9ff"))
		return false
	var was: float = r.level
	if r.to >= 0:
		r.level = move_toward(r.level, r.to, ArchiveData.FILL * dt)
		if r.level == r.to:
			r.to = -1.0
			r.off = r.held if r.open else 0.0
			_keep(r)
	elif r.still: pass
	elif r.off > 0: r.off -= dt
	elif r.open: r.level = move_toward(r.level, tide(), ArchiveData.RUN * w.rush * dt)
	r.run = (r.level - was) / dt
	# (creatures look for their way again when what they can cross has changed)
	for k in [ArchiveData.WADE, .5, ArchiveData.DEEP, 1.5]:
		if (was < k) != (r.level < k): Heights._flow_from = Vector2i(-1, -1)
	return absf(r.run) > .01


static func _keep(r: Dictionary) -> void:
	if r.wheels.is_empty(): return
	_d().rooms[r.id] = {"open": r.open, "level": r.level}
	Save.save()


## An open sluice pulls the rafts out of line; in still water they drift back. Whoever stands on one goes with it.
static func _raft(q: Dictionary, P: Player, dt: float) -> void:
	var r: Dictionary = q.room
	# (aground, or caught in the ice, they stay where they are)
	if r.level < .3 or r.ice > 0: return
	if q.has("ang"):
		# (the reading room's go round and round)
		if ArchiveMaster.up(): return
		q.ang += MasterData.DRIFT.turn * dt
		_carry(q, ArchiveMaster.drift(q.ang), P)
		return
	var pulled: bool = r.open and r.off <= 0 and r.to < 0
	q.u = move_toward(q.u, 1.0 if pulled else 0.0, ArchiveData.RAFT_SPEED / absf(q.off) * dt)
	var to: Vector2 = q.home + Vector2(q.off * smoothstep(0, 1, q.u), 0) * ArchiveData.T
	if to != q.p: _carry(q, to, P)


static func _carry(q: Dictionary, to: Vector2, P: Player) -> void:
	var by: Vector2 = to - q.p
	for e: Body in [P] + Run.E:
		if Rect2(q.p - q.size / 2, q.size).has_point(e.position): e.position += by
	q.p = to


## What the water does to you, and to whoever else is in it.
static func _wet(zone: Zone, P: Player, dt: float) -> void:
	var d := depth(zone, P.position)
	if d > ArchiveData.WADE:
		P.st.water = maxf(P.st.water, .5)
		Rules.gain("water", .3 * dt)
	for e: Body in [P] + Run.E:
		if e is Enemy and (e.trouble != "" or e.def.id in ArchiveData.SWIM or ArchiveMaster.is_it(e)): continue
		var r := room_at(e.position)
		if r.is_empty() or absf(r.run) < .05 or not wades(zone, e.position): continue
		var way: Vector2 = r.flow * signf(r.run) * ArchiveData.CURRENT * dt
		if not zone.bad_step(e.position + way, e.r): e.position += way
	# the last place you stood dry, where no tide comes
	if d == 0 and Heights._lv(zone, Heights._cell(zone, P.position)) >= 2 and raft_at(P.position).is_empty(): w.safe = P.position
	if d <= ArchiveData.DEEP or Vector2(P.kx, P.ky).length() > 250:
		w.sink = 0.0
		return
	w.sink += dt
	if w.sink < ArchiveData.SINK: return
	w.sink = 0.0
	P.hp = maxf(1, P.hp - P.max * ArchiveData.SWEPT)
	Run.ring(P.x, P.y, 60, Color("#9fd0ff"), .5)
	Sound.play("hit_water", P.position)
	Grip.let_go()
	P.position = w.safe if w.safe != Vector2.ZERO else at(F().wake)
	P.kx = 0
	P.ky = 0
	P.slide = Vector2.ZERO
	P.iframes = maxf(P.iframes, 1.0)
	Run.fade = maxf(Run.fade, .8)
	Run.toast(T(ArchiveData.SWEPT_SAY), Color("#9fd0ff"))


static func waystone_back(zone_id: String) -> Dictionary: return _d().way if zone_id.begins_with("archive") else {}


# ---------------------------------------------------------------- hands on it

static func near(zone: Zone, p: Vector2) -> String:
	if not on(zone): return ""
	for id in w.rooms:
		for q in w.rooms[id].wheels:
			if p.distance_to(at(q)) < ArchiveData.NEAR: return "archive:wheel:" + id
	var f := F()
	if w.n == 4: return ArchiveMaster.near(p)
	if p.distance_to(near_bell(p)) < ArchiveData.NEAR: return "archive:bell"
	if w.n == 3:
		for part in [ArchiveLocks.near(p), ArchiveShelves.near(p), ArchiveBaths.near(p)]: if part != "": return part
	for k in f.bars:
		if w.bars[k] != null and p.distance_to(at(f.bars[k].from)) < ArchiveData.NEAR and p.y < box(f.bars[k].box).position.y: return "archive:bar:" + k
	return ""


## The bell nearest to a point (the canal has one at each end).
static func near_bell(p: Vector2) -> Vector2:
	var f := F()
	var a := at(f.bell)
	if not f.has("bell2"): return a
	var b := at(f.bell2)
	return a if p.distance_to(a) < p.distance_to(b) else b


static func use(what: String) -> void:
	var a := what.split(":")
	match a[1]:
		"sluice": ArchiveMaster.use(int(a[2]))
		"gate": ArchiveLocks.use(int(a[2]))
		"reset": ArchiveShelves.reset()
		"wheel":
			var r: Dictionary = w.rooms[a[2]]
			r.open = not r.open
			r.to = -1.0
			r.off = 0.0
			Sound.play("creak", Run.P.position)
			Sound.play("latch", Run.P.position)
			Run.toast(T(ArchiveData.OPEN_SAY if r.open else ArchiveData.SHUT_SAY), Color("#bfe4ff"))
			_keep(r)
		"bell": _ring()
		"bar":
			_d().bars[a[2]] = true
			w.bars[a[2]].queue_free()
			w.bars[a[2]] = null
			Sound.play("grille", Run.P.position)
			Run.toast(T(ArchiveData.BAR_UP), Color("#e8d9c0"))
			Save.save()


## The monks' bell: the tide turns when it is rung.
static func _ring() -> void:
	var q: Dictionary = ArchiveData.TIDE
	Sound.play("bell", near_bell(Run.P.position), 0.0, .75)
	w.bell = 0.0
	if phase < q.low:
		phase = q.low
		Run.toast(T(ArchiveData.RISING), Color("#bfe4ff"))
	elif phase >= q.low + q.rise and phase < q.low + q.rise + q.high:
		phase = q.low + q.rise + q.high
		Run.toast(T(ArchiveData.FALLING), Color("#bfe4ff"))
	else: Run.toast(T(ArchiveData.TURNING), Color("#c99a66"))


# ---------------------------------------------------------------- conjuring

## What an element does to the water you stand by: {room, do, p}, or {}.
static func answers(el: String, verb: String) -> Dictionary:
	if not on(Run.zone) or w.get("zone") != Run.zone: return {}
	var P := Run.P.position
	var best := {}
	var bd: float = ArchiveData.REACH * ArchiveData.T
	for id in w.rooms:
		var r: Dictionary = w.rooms[id]
		# (the nave is out of anyone's hands)
		if r.flow == Vector2.ZERO: continue
		var q := P.clamp(r.box.position, r.box.end)
		var d := P.distance_to(q)
		if d <= bd:
			bd = d
			best = {"room": r, "p": q + (r.box.get_center() - q).limit_length(90)}
	if best.is_empty(): return {}
	match [el, verb]:
		["water", "create"]: best["do"] = "fill"
		["water", "absorb"]: best["do"] = "empty"
		["frost", "create"]: best["do"] = "freeze"
		_: return {}
	# nothing to take, or to freeze, from a dry room
	if best["do"] != "fill" and best.room.level < ArchiveData.WADE: return {}
	return best


static func conjure(el: String, a: Dictionary) -> void:
	var r: Dictionary = a.room
	if not Save.d.notes.has("archive:" + a["do"]): Save.d.notes.append("archive:" + a["do"])
	Run.ring(a.p.x, a.p.y, 90, Color(MagicData.ELEMENTS[el].c), .6)
	match a["do"]:
		"fill", "empty":
			r.ice = 0.0
			r.to = r.top if a["do"] == "fill" else 0.0
			Sound.play("hit_water", a.p)
			if a["do"] == "empty": Run.P.mana = minf(Run.P.max_mana, Run.P.mana + Run.P.max_mana * ArchiveData.DRINK)
		"freeze":
			r.to = -1.0
			r.ice = ArchiveData.ICE
			Heights._flow_from = Vector2i(-1, -1)
			Sound.play("hit_frost", a.p)
	Run.toast(T({"fill": ArchiveData.FILL_SAY, "empty": ArchiveData.EMPTY_SAY, "freeze": ArchiveData.FREEZE_SAY}[a["do"]]), Color(MagicData.ELEMENTS[el].c).lightened(.3))
	Save.save()


# ---------------------------------------------------------------- light

static func lights() -> Array:
	var P := Run.P.position
	var S := ArchiveData.T
	var out: Array = [[P, P, ArchiveData.YOUR_LIGHT, -1.0]]
	out.append_array(Hearth.lights())
	if _d().way.get("zone", "") == Run.zone.id: out.append([at(F().waystone), at(F().waystone), 4.0 * S, -.7])
	for l in F().lamps:
		var q := at(l)
		if q.distance_to(P) < 1500: out.append([q, q, ArchiveData.LAMP[0] * (1 + .03 * sin(Run.time * 6 + q.x)), ArchiveData.LAMP[1]])
	if w.n == 4: out.append_array(ArchiveMaster.lights())
	# (water holds a little light of its own: its edges are never quite lost)
	for id in w.rooms:
		var r: Dictionary = w.rooms[id]
		if r.level < ArchiveData.WADE: continue
		var c: Vector2 = r.box.get_center()
		var tall: bool = r.box.size.y > r.box.size.x
		var arm := (Vector2(0, r.box.size.y) if tall else Vector2(r.box.size.x, 0)) * .34
		out.append([c - arm, c + arm, minf(r.box.size.x, r.box.size.y) * .75, -.3 * minf(1, r.level)])
	for q in Run.PR:
		if q.el in ["fire", "lightning"] and out.size() < 36: out.append([Vector2(q.x, q.y), Vector2(q.x, q.y), 3.5 * S, .6])
	return out


# ---------------------------------------------------------------- drawing (stand-ins)

const WOOD := Color("#7d6040")
const WOOD_D := Color("#46321f")
const IRON := Color("#8d9490")
const IRON_D := Color("#363c3e")
const STONE := Color("#9a9080")
const BRASS := Color("#c9a45a")


func _process(_dt: float) -> void:
	queue_redraw()
	if get_parent() != Run.zone or Archive.w.get("zone") != get_parent(): return
	for id in w.rooms:
		var r: Dictionary = w.rooms[id]
		r.pane.set_shader_parameter("level", r.level)
		r.pane.set_shader_parameter("ice", minf(1, r.ice / .8))
		r.pane.set_shader_parameter("flow", r.flow * clampf(r.run, -1, 1) * .25)


func _draw() -> void:
	if get_parent() != Run.zone or w.get("zone") != get_parent(): return
	var f := F()
	for q in w.rafts:
		if q.has("ang"): _draw_fallen(q)
		else: _draw_raft(q)
	for l in f.lamps:
		var p := at(l)
		draw_circle(p + Vector2(3, 5), 10, Color(0, 0, 0, .4))
		draw_circle(p, 10, IRON_D)
		draw_circle(p, 7, Color("#ffc873"))
		draw_circle(p, 3.5, Color("#fff4d0"))
	var p := at(f.waystone)
	var awake: bool = _d().way.get("zone", "") == Run.zone.id
	draw_circle(p + Vector2(4, 6), 24, Color(0, 0, 0, .4))
	draw_circle(p, 24, STONE.darkened(.35))
	draw_circle(p, 18, STONE)
	draw_arc(p, 11, 0, TAU, 24, Color("#bfe4ff") if awake else IRON_D, 3, true)
	draw_circle(p, 4, Color("#e8f8ff") if awake else IRON_D)
	for id in w.rooms:
		for q in w.rooms[id].wheels: _draw_wheel(at(q), w.rooms[id])
	for k in ["bell", "bell2"]: if f.has(k): _draw_bell(at(f[k]))
	for k in f.bars: _draw_bar(box(f.bars[k].box), w.bars[k] == null)
	if f.has("page"): _draw_satchel(at(f.page) + Vector2(-52, 10))


## Bookshelves lashed together, floating face up.
func _draw_raft(q: Dictionary) -> void:
	var r: Dictionary = q.room
	var up: float = 1 + .02 * r.level
	var bob := Vector2(0, 2.0 * sin(Run.time * 1.5 + q.home.y)) if r.level > .3 and r.ice <= 0 else Vector2.ZERO
	var s: Vector2 = q.size * up
	var c: Vector2 = q.p + bob
	draw_rect(Rect2(c - s / 2 + Vector2(6, 9), s), Color(0, 0, 0, .35))
	draw_rect(Rect2(c - s / 2, s), WOOD_D)
	for i in 5:
		var b := Rect2(c - s / 2 + Vector2(4, 4 + i * (s.y - 4) / 5), Vector2(s.x - 8, (s.y - 4) / 5 - 4))
		draw_rect(b, WOOD.darkened(.1 * (i % 2) + .08 * Effects.hh(q.home.y + i)))
		for k in 3: draw_line(b.position + Vector2(8, 7 + k * 9), b.position + Vector2(b.size.x - 8, 7 + k * 9 + 2 * (Effects.hh(i * 3 + k) - .5)), WOOD_D.lightened(.1), 1.5, true)
	for x in [-.3, .3]:
		draw_line(c + Vector2(x * s.x, -s.y / 2), c + Vector2(x * s.x, s.y / 2), Color("#b8a274"), 7)
		draw_line(c + Vector2(x * s.x, -s.y / 2), c + Vector2(x * s.x, s.y / 2), Color("#8a764e"), 2)


## A tall bookcase of the reading room on its back (v0.94): its shelves, empty but for a few books that stuck.
func _draw_fallen(q: Dictionary) -> void:
	var r: Dictionary = q.room
	var wet: bool = r.level > .3 and r.ice <= 0
	var c: Vector2 = q.p + (Vector2(0, 2.0 * sin(Run.time * 1.5 + q.home.x)) if wet else Vector2.ZERO)
	var s: Vector2 = q.size
	var b := Rect2(c - s / 2, s)
	draw_rect(Rect2(b.position + Vector2(6, 10), s), Color(0, 0, 0, .35))
	draw_rect(b, WOOD_D)
	draw_rect(b.grow(-3), WOOD)
	draw_rect(b.grow(-11), WOOD_D.darkened(.25))
	var tall := (s.y - 22) / 3
	for i in 3:
		var y := b.position.y + 11 + i * tall
		var x := b.position.x + 14
		var n := 0
		while x < b.end.x - 28:
			var h := Effects.hh(n * 2.7 + i * 5 + q.home.x)
			if h > .52:
				var g := Rect2(x, y + tall * .24 + 3 * h, 6 + 7 * h, tall * .74 - 3 * h)
				draw_rect(g, [Color("#7a4038"), Color("#3f5f70"), Color("#80683c"), Color("#4a6646"), Color("#5e4668")][int(Effects.hh(n * 7 + i) * 4.99)])
				draw_line(g.position + Vector2(0, 5), g.position + Vector2(g.size.x, 5), Color(1, .95, .8, .3), 1.5)
			x += 14
			n += 1
		if i > 0:
			draw_rect(Rect2(b.position.x + 5, y - 5, s.x - 10, 9), WOOD_D)
			draw_rect(Rect2(b.position.x + 5, y - 5, s.x - 10, 6), WOOD.lightened(.1))
	draw_rect(Rect2(b.position.x + s.x / 2 - 4, b.position.y + 5, 8, s.y - 10), WOOD.lightened(.06))
	if wet: draw_rect(b.grow(3), Color(.75, .93, 1, .35), false, 2)


## The sluice's wheel, with its gauge: three marks, and how high its own room stands.
func _draw_wheel(p: Vector2, r: Dictionary) -> void: _draw_wheel_on(self, p, r)


static func _draw_wheel_on(ci: CanvasItem, p: Vector2, r: Dictionary) -> void:
	ci.draw_circle(p + Vector2(4, 7), 27, Color(0, 0, 0, .4))
	ci.draw_circle(p, 25, IRON_D)
	ci.draw_arc(p, 21, 0, TAU, 32, IRON, 6, true)
	for k in 4:
		var a: float = k * PI / 2 + smoothstep(0, 1, r.turn) * PI
		ci.draw_line(p, p + Vector2.from_angle(a) * 28, IRON, 5, true)
		ci.draw_circle(p + Vector2.from_angle(a) * 28, 5, BRASS)
	ci.draw_circle(p, 7, BRASS if r.open else IRON_D.lightened(.15))
	var g := Rect2(p + Vector2(38, -30), Vector2(18, 60))
	ci.draw_rect(g.grow(4), IRON_D)
	ci.draw_rect(g, Color("#10191d"))
	var h: float = g.size.y * clampf(r.level / ArchiveData.HIGH, 0, 1)
	ci.draw_rect(Rect2(g.position + Vector2(0, g.size.y - h), Vector2(g.size.x, h)), Color("#bfe4f4") if r.ice > 0 else Color("#4fb0d8"))
	for k in 3: ci.draw_line(g.position + Vector2(-4, g.size.y * k / 2.0), g.position + Vector2(9, g.size.y * k / 2.0), BRASS, 3)


func _draw_bell(p: Vector2) -> void:
	var sway: float = 5 * sin(w.bell * 9) * exp(-w.bell * 1.4)
	draw_line(p + Vector2(-30, 4), p + Vector2(30, 4), Color(0, 0, 0, .35), 12)
	draw_line(p + Vector2(-30, 0), p + Vector2(30, 0), WOOD_D, 11)
	for x in [-30, 30]: draw_circle(p + Vector2(x, 0), 9, WOOD)
	draw_circle(p + Vector2(sway + 3, 6), 19, Color(0, 0, 0, .3))
	draw_circle(p + Vector2(sway, 0), 19, BRASS.darkened(.45))
	draw_circle(p + Vector2(sway, 0), 14, BRASS)
	draw_circle(p + Vector2(sway * .5 - 3, -4), 6, BRASS.lightened(.35))
	if w.bell < 1.6: draw_arc(p, 24 + w.bell * 90, 0, TAU, 48, Color(BRASS.lightened(.4), .5 * (1 - w.bell / 1.6)), 2, true)


func _draw_bar(b: Rect2, up: bool) -> void:
	var n := int(b.size.x / 24)
	for i in n + 1:
		var p := b.position + Vector2(i * b.size.x / n, b.size.y / 2)
		draw_circle(p, 5 if up else 8, IRON_D)
		if not up: draw_circle(p, 4, IRON)
	if up: return
	draw_line(b.position + Vector2(0, b.size.y / 2 - 7), b.position + Vector2(b.size.x, b.size.y / 2 - 7), WOOD_D, 14)
	draw_line(b.position + Vector2(0, b.size.y / 2 - 7), b.position + Vector2(b.size.x, b.size.y / 2 - 7), WOOD, 8)


## What the scholar who never came back left on the high shelf.
func _draw_satchel(p: Vector2) -> void:
	draw_rect(Rect2(p + Vector2(-15, -9), Vector2(34, 26)), Color(0, 0, 0, .35))
	draw_rect(Rect2(p + Vector2(-18, -13), Vector2(34, 26)), Color("#5c3d26"))
	draw_rect(Rect2(p + Vector2(-18, -13), Vector2(34, 12)), Color("#7a5434"))
	draw_rect(Rect2(p + Vector2(-4, -4), Vector2(6, 8)), BRASS)
	for q in [[Vector2(30, -14), .4], [Vector2(26, 16), -.3], [Vector2(-34, 12), .9]]:
		draw_set_transform(p + q[0], q[1])
		draw_rect(Rect2(-8, -10, 16, 20), Color("#cfc6a8"))
		for k in 4: draw_line(Vector2(-5, -6 + k * 4), Vector2(5, -6 + k * 4), Color("#8a8272"), 1)
	draw_set_transform(Vector2.ZERO)


class Words extends Node2D:
	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		if get_parent() != Run.zone or Run.quiet or Run.P == null or Conjure.is_open() or not Run.talk_to.begins_with("archive:"): return
		var key := {"key": Controls.prompt("interact")}
		var a := Run.talk_to.split(":")
		match a[1]:
			"wheel":
				# (the wheel of the floor you just left, for a frame)
				if not Archive.w.rooms.has(a[2]): return
				var r: Dictionary = Archive.w.rooms[a[2]]
				for q in r.wheels:
					if Run.P.position.distance_to(Archive.at(q)) < ArchiveData.NEAR: _say(tr(ArchiveData.WHEEL_OPEN if r.open else ArchiveData.WHEEL_SHUT).format(key), Archive.at(q) + Vector2(0, -46))
			"bell": _say(tr(ArchiveData.BELL_SAY).format(key), Archive.near_bell(Run.P.position) + Vector2(0, -40))
			"sluice":
				var s: Dictionary = Archive.w.sluices[int(a[2])]
				_say(tr(MasterData.JAM_WORD) if s.jam > 0 else tr(ArchiveData.WHEEL_OPEN if s.open else ArchiveData.WHEEL_SHUT).format(key), ArchiveMaster.at(MasterData.SLUICES[int(a[2])].wheel) + Vector2(0, -46))
			"gate": _say(tr(ArchiveLocks.word(int(a[2]))).format(key), ArchiveLocks.windlass(int(a[2])) + Vector2(0, -46))
			"reset": _say(tr(ArchiveData.RESET_SAY).format(key), Archive.at(ArchiveData.BUTTON) + Vector2(0, -44))
			"look": _say(tr(ArchiveData.MIRROR_LOOK if a[2] == "mirror" else ArchiveData.BOOKS_LOOK).format(key), Vector2(Run.P.position.x, Archive.at(ArchiveData.MIRROR).y) + Vector2(0, -34))
			"bar": _say(tr(ArchiveData.BAR_SAY).format(key), Archive.at(Archive.F().bars[a[2]].from) + Vector2(0, -34))

	func _say(s: String, p: Vector2) -> void: Look.wtext(self, Look.BODY, 14, s, p, Color("#ffd76a"))

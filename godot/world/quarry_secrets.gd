class_name QuarrySecrets
extends Node2D
## What Greystone Quarry's hill keeps (v0.120; places and numbers in SecretData, words in SigneWords). None of it is marked, and no
## quest asks for it: a standing stone that follows you when you aren't looking, as far as the ring it is missing from, and what is
## under that ring; a sheep that knows the way to the covered gallery, and her shepherd; a chest on the flooded cut's islet; and a
## block with dry wedges in it that somebody meant to come back to.
##
## Save.d.hill: lone [x, y] (squares), woken, home; clover "" (up on the hill), "below", "seen", "home"; gerda "" , "met", "told";
## block: how wet its wedges are; split; chest.

const T := SecretData.T
static var live: QuarrySecrets = null
static var _world: GameWorld = null
static var _full = null
## The stone while you are there: {p, body, crumbs, looked, marks, back, sink}; the sheep: {p, to, dir, k, call}; and hers.
var stone := {}
var clover := {}
var flock: Array = []
var _split := -1.0
var _over: Node2D
var _words: Node2D
var _say := {}


static func tt(s: String) -> String: return TranslationServer.translate(s)
static func sq(q: Array) -> Vector2: return Vector2(q[0], q[1]) * T
static func _d() -> Dictionary:
	var d = Save.d.get("hill")
	if d is Dictionary and is_same(d, _full): return d
	if not d is Dictionary: Save.d.hill = {}
	Save.d.hill.merge({"lone": SecretData.LONE.duplicate(), "woken": false, "home": false, "clover": "", "gerda": "", "block": 0.0, "split": false, "chest": false})
	_full = Save.d.hill
	return Save.d.hill
static func on() -> bool: return live != null and is_instance_valid(live) and Run.zone != null and live.get_parent() == Run.zone
static func below() -> bool: return on() and Run.zone.id == SecretData.ROOM


static func lay(world: GameWorld, zone: Zone) -> void:
	live = null
	_world = world
	if not zone.id in [QuarryData.ZONE, SecretData.ROOM]: return
	live = QuarrySecrets.new()
	live.name = "QuarrySecrets"
	zone.add_child(live)
	if zone.id == QuarryData.ZONE: live._lay_hill(world, zone)
	else: live._lay_room(zone)


func _lay_hill(world: GameWorld, zone: Zone) -> void:
	var d := QuarrySecrets._d()
	var at := QuarrySecrets.sq(SecretData.GAP if d.home else d.lone)
	stone = {"p": at, "crumbs": [], "marks": [], "back": -1.0, "sink": 1.0 if d.home and not Sill.broken() else -1.0, "said": false, "stuck": 0.0, "body": Deep._disc(zone, at, 26, Zone.L_WALK | Zone.L_MAGIC)}
	if d.clover in ["seen", "home"]: d.clover = "home"
	var c: Vector2 = QuarrySecrets.sq({"": SecretData.CLOVER[0], "below": SecretData.SLIPS, "home": SecretData.CLOVER_HOME}[d.clover])
	clover = {"p": c, "i": 0, "dir": 1.0, "k": 1.0, "call": 3.0, "slip": -1.0, "walk": 0.0}
	for i in 5: flock.append({"p": QuarrySecrets.sq(SecretData.CLOVER_HOME) + Vector2.from_angle(i * 1.9) * (60 + 26 * i), "dir": i * 2.3, "t": 2.0 + i, "to": null, "walk": 0.0})
	Deep._disc(zone, QuarrySecrets.sq(SecretData.CHEST), 17, Zone.L_WALK)
	var turn := deg_to_rad(SecretData.BLOCK[2])
	Quarry._solid(zone, QuarrySecrets.sq(SecretData.BLOCK), turn, Vector2(1.9 * T, 1.2 * T))
	if not d.split: Spire._stand_in(world, QuarrySecrets.sq(SecretData.BLOCK), .8, "hill-block")


func _lay_room(zone: Zone) -> void:
	for i in 9: Deep._disc(zone, _stood(i), 17, Zone.L_WALK)
static func _stood(i: int) -> Vector2: return sq(SecretData.ROOM_WAY[0]) + Vector2.from_angle(PI / 2 + TAU * (i + .5) / 9) * 3.6 * T


# ---------------------------------------------------------------- the block with its wedges

static func is_stand_in(e: Enemy) -> bool: return e.trouble == "hill-block"
static func hit(e: Enemy, el: String, form: String) -> void:
	var d := _d()
	if not on() or d.split or not el in SecretData.SPLITS: return
	d.block += SecretData.TICK if form in ["channel", "beam", "orbit", "aura"] else 1.0
	Sound.play("creak", e.position, -2, .9 - .12 * d.block)
	Run.ring(e.position.x, e.position.y, 30, Color("#7ab8d8"), .3)
	if d.block < SecretData.WETS: return
	d.split = true
	e.no_death = true
	e.hp = 0
	live._split = 0.0
	Run.shake = maxf(Run.shake, .45)
	Sound.play("hit_earth", e.position, 6, .6)
	live.say(SigneWords.OPENS)
	Rules.gain("water", SecretData.MASTERY)
	Rules.gain_char_xp(SecretData.XP.block)
	Save.save()


# ---------------------------------------------------------------- the button

static func near(p: Vector2) -> String:
	if not on() or Run.P.storey != 0: return ""
	if below():
		if not Artifacts.has("plumb") and p.distance_to(sq(SecretData.HANGS)) < 56: return "secret:hang"
		return "secret:wall" if p.distance_to(sq(SecretData.WALL)) < 78 else ""
	var d := _d()
	if Sill.broken() and d.home and p.distance_to(sq(SecretData.RING)) < 62: return "secret:shut"
	if d.home and live.stone.sink >= 1 and p.distance_to(sq(SecretData.RING)) < 62: return "secret:down"
	if not d.home and p.distance_to(sq(SecretData.GAP)) < 60: return "secret:gap"
	if not d.home and live.stone.marks.is_empty() and p.distance_to(live.stone.p) < 74: return "secret:lone"
	if d.clover == "below" and p.distance_to(live.clover.p) < 58: return "secret:clover"
	if p.distance_to(sq(SecretData.CHEST)) < SecretData.NEAR: return "secret:chest"
	return "secret:block" if p.distance_to(sq(SecretData.BLOCK)) < SecretData.NEAR + 22 else ""


static func prompt(what: String) -> String: return {"secret:hang": SigneWords.HANG, "secret:down": SigneWords.DOWN, "secret:clover": SigneWords.CLOVER, "secret:chest": SigneWords.CHEST if not _d().chest else SigneWords.LOOK}.get(what, SigneWords.LOOK)


static func use(what: String) -> void:
	if not on(): return
	var d := _d()
	match what:
		"secret:hang":
			Artifacts.give("plumb")
			Rules.gain_char_xp(SecretData.XP.ring)
		"secret:wall": live.say(SigneWords.WALL)
		"secret:down": return _world.enter_zone(SecretData.ROOM, sq(SecretData.ROOM_SPAWN))
		"secret:shut": live.say(SillWords.RING_SHUT)
		"secret:gap": live.say(SillWords.GAP if Sill.broken() else SigneWords.GAP)
		"secret:lone":
			d.woken = true
			live.say(SillWords.LONE if Sill.broken() else SigneWords.LONE)
		"secret:clover":
			d.clover = "seen"
			live.say(SigneWords.FOUND)
			Rules.gain_char_xp(SecretData.XP.clover)
		"secret:chest":
			if not d.chest:
				d.chest = true
				Sound.play("chest", sq(SecretData.CHEST))
				Rules.gain_char_xp(SecretData.XP.chest)
		"secret:block": live.say(SigneWords.SHELL if d.split else SigneWords.BLOCK)
	Save.save()


# ---------------------------------------------------------------- Gerda

static func talk(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := _d()
	var bye := QuarryTalk._bye(close, SigneWords.G_BYE)
	if d.clover in ["seen", "home"] and d.gerda != "told":
		return Quests._say(n, tt(SigneWords.G_FIRST if d.gerda == "" else SigneWords.G_LINES[0]), [{"label": tt(SigneWords.Q_CLOVER), "fn": func():
			d.gerda = "told"
			Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + QuarryData.BOWL)
			Run.toast(tt(SigneWords.CHEESE).format({"m": roundi(Save.d.rested / 60)}), Color("#ffe9a8"))
			Save.save()
			Run.dialog_next = Quests._say(n, tt(SigneWords.G_CLOVER), QuarryTalk._bye(close))
			reopen.call()}] + QuarryTalk._bye(close))
	if d.gerda == "":
		d.gerda = "met"
		return Quests._say(n, tt(SigneWords.G_FIRST), bye)
	if Sill.broken() and Sill.state() in ["laid", "done"] and Run.rand() < .5: return Quests._say(n, QuarryTalk._one(SillWords.AFTER.quiet.gerda), bye)
	if d.gerda == "met" and Run.rand() < .6: return Quests._say(n, tt(SigneWords.G_FIRST), bye)
	return Quests._say(n, QuarryTalk._one(SigneWords.G_LINES), QuarryTalk._bye(close))


# ---------------------------------------------------------------- each frame

static func update(dt: float) -> void:
	if not on() or below(): return
	live._stone(dt)
	live._sheep(dt)
	if live._split >= 0: live._split += dt


## The stone. It moves only while you look elsewhere, along your own steps, and stops if you jump or get too far.
func _stone(dt: float) -> void:
	var d := QuarrySecrets._d()
	var P := Run.P
	if Sill.broken(): return
	if d.home:
		if stone.sink >= 0 and stone.sink < 1:
			var was: float = stone.sink
			stone.sink = minf(1, stone.sink + dt / 3.2)
			Run.shake = maxf(Run.shake, .12)
			if floorf(was * 6) != floorf(stone.sink * 6): Sound.play("hit_earth", QuarrySecrets.sq(SecretData.RING), -4, .5)
		return
	var p: Vector2 = stone.p
	var far := p.distance_to(P.position)
	var gap := QuarrySecrets.sq(SecretData.GAP)
	if stone.back >= 0:
		# (it goes back where it was found, while nobody can see it)
		stone.back += dt
		if stone.back > .5:
			stone.back = -1.0
			_put_stone(QuarrySecrets.sq(SecretData.LONE))
			stone.crumbs = []
			stone.marks = []
			Save.save()
		return
	if not d.woken:
		if far < 150: d.woken = true
		else: return
	# your steps, from when it was near you; a jump cuts them
	var trail: Array = stone.crumbs
	if not P.hop.is_empty(): stone.crumbs = []
	elif trail.is_empty():
		if far < SecretData.WAKES: trail.append(P.position)
	elif trail[-1].distance_to(P.position) > SecretData.CRUMB:
		for i in trail.size() - 8:
			if trail[i].distance_to(P.position) < SecretData.CRUMB:
				trail.resize(i + 1)
				break
		trail.append(P.position)
		if trail.size() > 900: stone.crumbs = []
	var to := p - P.position
	var looked := far < 1100 and absf(to.angle_to(P.aim - P.position)) < SecretData.LOOKED
	# close to its place it needs nobody any more
	if p.distance_to(gap) < SecretData.HOME_NEAR:
		_move_stone(p.move_toward(gap, SecretData.PACE * .6 * dt), dt)
		if stone.p.distance_to(gap) < 3: _comes_home(gap)
		return
	if looked:
		if stone.get("moved", 0.0) > 90 and far < 420 and not stone.said:
			stone.said = true
			say(SigneWords.NEARER)
		return
	if far > SecretData.LOSES or stone.crumbs.is_empty() or Run.fight > 0: return
	# (only once it has come after you: nobody is pushed for walking past it)
	if far < SecretData.TOUCH and P.iframes <= 0 and stone.get("moved", 0.0) > SecretData.CAUGHT:
		var u := (P.position - p).normalized()
		P.kx = u.x * SecretData.SHOVE
		P.ky = u.y * SecretData.SHOVE
		Run.shake = maxf(Run.shake, .3)
		Sound.play("hit_earth", p, 2, .7)
		say(SigneWords.PUSHED)
		stone.back = 0.0
		stone.moved = 0.0
		return
	# (it stays a little behind, unless you walk back into it)
	if far < SecretData.STOPS: return
	# (your steps round it don't count: it sets off from the last that was as near)
	while stone.crumbs.size() > 1 and p.distance_to(stone.crumbs[1]) <= p.distance_to(stone.crumbs[0]) + 1: stone.crumbs.pop_front()
	var next: Vector2 = stone.crumbs[0]
	if p.distance_to(next) < 6:
		stone.crumbs.pop_front()
		return
	_move_stone(p.move_toward(next, SecretData.PACE * dt), dt)


func _move_stone(to: Vector2, dt: float) -> void:
	stone.moved = stone.get("moved", 0.0) + stone.p.distance_to(to)
	stone.grind = stone.get("grind", 0.0) - dt
	if stone.grind <= 0:
		stone.grind = randf_range(1.3, 2.4)
		Sound.play("hit_earth", to, -15, .45)
	if stone.marks.is_empty() or stone.marks[-1].distance_to(to) > 20:
		stone.marks.append(to)
		if stone.marks.size() > 260: stone.marks.pop_front()
	_put_stone(to)


func _put_stone(to: Vector2) -> void:
	stone.p = to
	stone.body.position = to
	QuarrySecrets._d().lone = [to.x / T, to.y / T]


func _comes_home(gap: Vector2) -> void:
	QuarrySecrets._d().home = true
	stone.p = gap
	stone.body.position = gap
	stone.sink = 0.0
	Run.shake = maxf(Run.shake, .4)
	Sound.play("hit_earth", gap, 6, .5)
	Run.ring(gap.x, gap.y, 60, Color("#c8c0a8"), .5)
	say(SigneWords.CLOSED)
	Save.save()


## Clover keeps ahead of you along the rim, and goes in by a gap that only she fits through.
func _sheep(dt: float) -> void:
	var d := QuarrySecrets._d()
	var P := Run.P
	var far: float = clover.p.distance_to(P.position)
	clover.call -= dt
	if clover.call <= 0:
		clover.call = randf_range(5, 11)
		if far < 900: Sound.play("sheep", clover.p, -2, 1.08)
	if clover.slip >= 0:
		clover.slip += dt
		clover.k = clampf(1 - clover.slip / .5, 0, 1) if clover.slip < .9 else clampf((clover.slip - .9) / .5, 0, 1)
		if clover.slip >= .9 and d.clover == "":
			d.clover = "below"
			clover.p = QuarrySecrets.sq(SecretData.SLIPS)
			clover.dir = PI / 2
			Sound.play("sheep", clover.p, -3, 1.0)
			Save.save()
		if clover.slip >= 1.4: clover.slip = -1.0
	elif d.clover == "":
		var here: Vector2 = QuarrySecrets.sq(SecretData.CLOVER[clover.i])
		if clover.p.distance_to(here) > 4:
			clover.dir = lerp_angle(clover.dir, (here - clover.p).angle(), minf(1, dt * 8))
			clover.p = clover.p.move_toward(here, SecretData.TROT * dt)
			clover.walk += dt
		elif clover.i == SecretData.CLOVER.size() - 1: clover.slip = 0.0
		elif far < SecretData.SHY: clover.i += 1
	for s in flock:
		s.t -= dt
		if s.to != null:
			s.dir = lerp_angle(s.dir, (s.to - s.p).angle(), minf(1, dt * 5))
			s.p = s.p.move_toward(s.to, 26 * dt)
			s.walk += dt
			if s.p.distance_to(s.to) < 3: s.to = null
		elif s.t <= 0:
			s.t = randf_range(4, 9)
			var q: Vector2 = QuarrySecrets.sq(SecretData.CLOVER_HOME) + Vector2.from_angle(randf() * TAU) * randf_range(50, 190)
			if randf() < .6 and not Run.zone.bad_step(q, 16) and not Settle.in_house(Run.zone.id, q): s.to = q
			elif s.p.distance_to(P.position) < 700 and randf() < .5: Sound.play("sheep", s.p, -7, randf_range(.9, 1.1))


## [[a, b, reach, strength]] for the dark of the room (Forge.Dark): you, the way out, and what beats on the wall.
static func lights() -> Array:
	var P: Vector2 = Run.P.position
	var out := sq(SecretData.ROOM_WAY[-1])
	var wall := sq(SecretData.WALL)
	return [[P, P, 300.0, -1.0], [out, out, 330.0, -.85], [wall, wall, 210.0 + 30 * pulse(), .25 + .5 * pulse()]] + Hearth.lights()
## It beats as the ore does, every four seconds.
static func pulse() -> float: return pow(maxf(0, cos(fposmod(Run.time, ArtifactData.BEAT) / ArtifactData.BEAT * TAU)), 6)


static func rehearse(world: GameWorld, what: String) -> void:
	Save.d.hill = {}
	var d := _d()
	match what:
		"stone": world.enter_zone(QuarryData.ZONE, sq(SecretData.LONE) + Vector2(-20, 130))
		"ring":
			d.woken = true
			d.lone = [30.6, 27.2]
			world.enter_zone(QuarryData.ZONE, sq([28.4, 24.6]))
		"clover": world.enter_zone(QuarryData.ZONE, sq(SecretData.CLOVER[0]) + Vector2(-320, 20))
		"gerda": world.enter_zone(QuarryData.ZONE, sq(SecretData.GERDA) + Vector2(-20, 70))
		"islet": world.enter_zone(QuarryData.ZONE, sq([77.4, 77.0]))
		"block": world.enter_zone(QuarryData.ZONE, sq(SecretData.BLOCK) + Vector2(0, 120))


# ---------------------------------------------------------------- how it looks

func _ready() -> void:
	z_index = 1
	for spec in [["_over", 5], ["_words", 8]]:
		var n := Node2D.new()
		n.z_index = spec[1]
		n.z_as_relative = false
		add_child(n)
		set(spec[0], n)
	_words.visibility_layer = GameWorld.LABELS
	_words.draw.connect(_draw_words)


func say(s: String) -> void: _say = {"text": s, "t": 0.0}


func _process(dt: float) -> void:
	if not _say.is_empty():
		_say.t += dt
		if _say.t > 3.2 + _say.text.length() * .045 or (_say.t > 2.6 and Run.P.move != Vector2.ZERO): _say = {}
	queue_redraw()
	_words.queue_redraw()


## With its shadow, as long as the hill's own.
static func _pic(ci: CanvasItem, n: String, at: Vector2, a: float, k := 1.0, tone := Color.WHITE, shade := Vector2(5, 7)) -> void:
	var t := Quarry.pic(n)
	for low in ([true, false] if shade != Vector2.ZERO else [false]):
		if low and Shade.tex(ci, t, Transform2D(a, Vector2.ONE * k * T / 64.0, 0, at + shade), Rect2(-t.get_size() / 2, t.get_size()), tone.a): continue
		ci.draw_set_transform(at + (shade if low else Vector2.ZERO), a, Vector2.ONE * k * T / 64.0)
		ci.draw_texture(t, -t.get_size() / 2, Color(0, 0, 0, .3 * tone.a) if low else tone)
	ci.draw_set_transform(Vector2.ZERO)


func _draw() -> void:
	if get_parent() != Run.zone: return
	if QuarrySecrets.below(): _draw_room()
	else: _draw_hill()


func _draw_hill() -> void:
	if stone.is_empty(): return
	var d := QuarrySecrets._d()
	var gap := QuarrySecrets.sq(SecretData.GAP)
	# the hole it left, and the grass it tears up behind it
	if not d.home:
		QuarrySecrets._pic(self, "hollow", gap, deg_to_rad(SecretData.TURN), 1.0, Color.WHITE, Vector2.ZERO)
	for i in range(1, stone.marks.size()):
		var a: float = minf(1, i / 40.0) * .34
		draw_line(stone.marks[i - 1], stone.marks[i], Color(.2, .15, .09, a), 20)
		draw_line(stone.marks[i - 1], stone.marks[i], Color(.13, .1, .06, a), 9)
	# where it came from: a line that goes a long way north
	if stone.marks.is_empty() and not d.home:
		for i in 14: draw_line(stone.p + Vector2(sin(i * .7) * 5, -i * 20), stone.p + Vector2(sin((i + 1) * .7) * 5, -(i + 1) * 20), Color(.2, .15, .09, .3 * (1 - i / 14.0)), 17)
	_centre(QuarrySecrets.sq(SecretData.RING), stone.sink if d.home else -1.0)
	# (its shadow is as long as those of the other eight)
	var shade := PackedVector2Array()
	for i in 12: for by in [Vector2.ZERO, SecretData.SHADE]: shade.append(stone.p + by + Vector2.from_angle(TAU * i / 12) * Vector2(23, 15))
	Shade.shape(self, Geometry2D.convex_hull(shade))
	QuarrySecrets._pic(self, "walker-%d" % (1 + int(stone.get("moved", 0.0) / 34.0) % 4), stone.p, deg_to_rad(SecretData.TURN), 1.0, Color.WHITE, Vector2.ZERO)
	# the sheep
	for s in flock: _one_sheep(s, 1.0, .92)
	if clover.k > 0: _one_sheep(clover, clover.k, 1.0)
	QuarrySecrets._pic(self, "chest-open" if d.chest else "chest", QuarrySecrets.sq(SecretData.CHEST), -.12, 1.0, Color.WHITE, Vector2(3, 5))
	_block()


func _one_sheep(s: Dictionary, a: float, k: float) -> void:
	var goes: bool = s.walk != s.get("was", s.walk)
	s.was = s.walk
	QuarrySecrets._pic(self, "flock-walk" if goes and fmod(s.walk * 3, 1) > .5 else "flock-still", s.p, s.dir + PI / 2 + .06 * sin(s.walk * 11), k, Color(1, 1, 1, a), Vector2(3, 5))


func _blot(at: Vector2, r: float, c: Color, seed_: int) -> void:
	var pts := PackedVector2Array()
	for i in 18: pts.append(at + Vector2.from_angle(TAU * i / 18) * r * (.86 + .28 * Effects.hh(i * 1.7 + seed_)))
	draw_colored_polygon(pts, c)


## The middle of the ring: a round slab with the grass grown over it. With the ninth back, the grass tears, it goes down, and there is a
## stair in the shaft (k -1: shut; 0 to 1: going down).
func _centre(at: Vector2, k: float) -> void:
	if k < 0: return QuarrySecrets._pic(self, "centre-closed", at, 0, 1.0, Color.WHITE, Vector2.ZERO)
	var down := smoothstep(.25, 1, k)
	QuarrySecrets._pic(self, "centre-slab", at, .5 * down, 1 - .1 * down, Color.WHITE.lerp(Color(.5, .5, .5), down), Vector2.ZERO)
	if k > .25: QuarrySecrets._pic(self, "centre-pit", at, 0, 1.0, Color(1, 1, 1, smoothstep(.25, .6, k)), Vector2.ZERO)
	if k < .3: QuarrySecrets._pic(self, "centre-turf", at, 0, 1.0, Color(1, 1, 1, 1 - k / .3), Vector2.ZERO)


## Two halves, once it is open: a shell across them.
func _block() -> void:
	var c := QuarrySecrets.sq(SecretData.BLOCK)
	var turn := deg_to_rad(SecretData.BLOCK[2])
	var d := QuarrySecrets._d()
	if not d.split:
		QuarrySecrets._pic(self, "block-2-1", c, turn, 1.0, Color(.93, .91, .87))
		for i in 5:
			var p := c + Vector2.from_angle(turn) * (i - 2) * 17.0
			QuarrySecrets._pic(self, "wedge-wet" if d.block >= (i + 1) * .6 else "wedge-dry", p, turn + PI / 2, .62, Color.WHITE, Vector2.ZERO)
		return
	var k := smoothstep(0, .7, _split) if _split >= 0 else 1.0
	for s in [-1, 1]:
		draw_set_transform(c + Vector2.from_angle(turn + PI / 2) * s * (13 + 17 * k), turn + s * .1 * k)
		var top: float = -26.0
		draw_rect(Rect2(-44, top + 6, 92, 52), Color(0, 0, 0, .3))
		draw_rect(Rect2(-47, top, 94, 52), Color("#1f1c18"))
		draw_rect(Rect2(-45, top + 2, 90, 48), Color("#c9c2b0"))
		for i in 7: draw_line(Vector2(-43 + i * 13, top + 5), Vector2(-39 + i * 13, top + 46), Color("#b2aa96", .5), 1.4)
		# (half of it on each side, its ribs opening from the break)
		var y: float = 25.0 * -s
		var rim := PackedVector2Array()
		for i in 21: rim.append(Vector2(0, y) + Vector2(cos(PI * i / 20) * 35, sin(PI * i / 20) * 40 * s))
		draw_colored_polygon(rim, Color("#8f7f66"))
		for i in 9:
			var a := PI * (i + 1) / 10
			draw_line(Vector2(0, y), Vector2(0, y) + Vector2(cos(a) * 34, sin(a) * 39 * s), Color("#5e5140"), 2.0, true)
		for r in [.4, .65, .88]:
			var ring := PackedVector2Array()
			for i in 21: ring.append(Vector2(0, y) + Vector2(cos(PI * i / 20) * 35, sin(PI * i / 20) * 40 * s) * r)
			draw_polyline(ring, Color("#d8caa8", .75), 1.6, true)
		draw_polyline(rim, Color("#3f3528"), 2.4, true)
	draw_set_transform(Vector2.ZERO)


## Eight of the nine, with their backs to the wall and to what is on it... and the ninth.
func _draw_room() -> void:
	var mid := QuarrySecrets.sq(SecretData.ROOM_WAY[0])
	var beat := QuarrySecrets.pulse()
	for r in [168.0, 150.0]: draw_arc(mid, r, 0, TAU, 72, Color("#0e0b09", .5), 3, true)
	# on the wall: what beats, with its veins; and nine strokes leaning on it
	var c := QuarrySecrets.sq(SecretData.WALL)
	for i in 4: draw_circle(c, 26 + 14 * i, Color(1, .42, .12, .07 * beat))
	for i in 9:
		var a := -PI * .93 + PI * .86 * i / 8 + PI
		var p := c + Vector2(cos(a) * 58, sin(a) * 36 - 4)
		var u := (c - p).normalized()
		draw_line(p - u * 11, p + u * 9, Color("#d8cdb8", .8), 6, true)
		draw_line(p - u * 11, p + u * 9, Color("#8f8470", .9), 3, true)
	_blot(c, 19, Color("#5a2412").lerp(Color("#e8642a"), .25 + .7 * beat), 9)
	for i in 6:
		var u := Vector2.from_angle(i * 1.05 + .3)
		var n := u.orthogonal()
		draw_polyline(PackedVector2Array([c + u * 12, c + u * 24 + n * 5, c + u * 34 - n * 3]), Color("#e8642a", .35 + .6 * beat), 2.4, true)
	for i in 9: QuarrySecrets._pic(self, "walker-1" if i == 8 else "still-" + ["slab", "dome", "lean", "cleft", "broken"][i % 5], QuarrySecrets._stood(i), i * 1.3, .74, Color(.74, .72, .7), Vector2(3, 4))
	if not Artifacts.has("plumb"):
		# from the roof, over the very middle, dead still
		var p := QuarrySecrets.sq(SecretData.HANGS)
		Shade.disc(self, p + Vector2(5, 9), 9)
		ArtifactArt.draw(self, "plumb", p, 46.0, Run.time, 0.0)


func _draw_words() -> void:
	if Run.quiet: return
	if not _say.is_empty() and Run.P != null:
		TroubleLayer.bubble_on(_words, Run.P.position + Vector2(0, -40), tr(_say.text), minf(1, _say.t * 5))
		return
	if Run.talk_to.begins_with("secret:"): Look.wtext(_words, Look.BODY, 13, tr(QuarrySecrets.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 50), Color("#ffd76a"))

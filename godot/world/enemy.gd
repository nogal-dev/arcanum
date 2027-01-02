class_name Enemy
extends Body
## A creature (Enemy in the browser's types.ts; makeEnemy and the movement part of updateEnemies in enemies.ts).
## Its mind and magic are in Creatures (creatures.gd); this is the body: movement, drawing.

var def: Dictionary
var lvl := 1
var cd := 0.0
var aggro := false
var hx := 0.0
var hy := 0.0
## 'normal', 'elite' or 'boss'.
var tier := "normal"
## Where it can be hit: [from its middle, radius], as it was last drawn (Hits); and how far out they go.
var hits: Array = []
var hits_out := 0.0
var ename := ""
var dmg := 0.0
var atk_idx := 0
## Whom it goes for when somebody fights beside you (world/mates.gd), when you last made it angry, and the points it is on
## its way through, minding nobody who isn't in its way.
var prey: Body = null
var after: Body = null
var angry := -99.0
var march: Array = []
## The stand-in for a trouble (v0.54): not a creature at all.
var trouble := ""
## Elites and bosses: resistance built up to each kind of control.
var cc_res := {}
var resist_txt := -9.0
## People (v0.65, world/bandits.gd): their camp, surrender ("", "asking", "tied", "going", "gone"), whether you
## struck them, the assassin's hiding, what they say over their heads.
var camp := ""
var role := ""
## The Order's contract this creature belongs to (v0.66.1: the great beast's pack on the Rise), or "".
var contract := ""
var yielded := "":
	set(v):
		if v in ["asking", "tied"] and not has_meta("held"):
			set_meta("held", true)
			Bestiary.gave_up(self)
		yielded = v
var yield_rolled := false
var provoked := false
var hidden_t := 0.0
## Where it last got anywhere, for how long it has not, and for how much longer it keeps to one side (Creatures._going).
var got := Vector2.ZERO
var still := 0.0
var round_t := 0.0
var bark_at := -1e9
## How they notice you, while they have not (world/sight.gd); empty for whoever goes by nearness alone.
var wits := {}
var fade := 1.0
## How they are when nothing is up: "" standing, or another of their pictures ("sit" by a fire, "pick1", "cower").
var pose := ""
## Asleep where it lives, at night (Nightlife, v0.172).
var asleep := false
## The sips of the capital (v0.96, world/lamps.gd): the element they last drank, and the lamp they are drinking (-1: none).
var drank := ""
var drinking := -1
var no_death := false
## What it is made of, reacting (world/natures.gd): when each element can do it again, and until when it is cracked,
## slowed, shrunk (its next attack), swept or stirred up; "cut" only for the drawing.
var nat_again := {}
var nat := {"crack": -9.0, "slow": -9.0, "shrink": -9.0, "sweep": -9.0, "stir": -9.0, "cut": -9.0}
var say_text := ""
var say_t := 0.0
var rotation_face := PI / 2
## Held by the roots of a trap until then: it can't walk, but it does attack (Traps).
var clutched := -9.0
## Its last attack: when, for how long it warns, and which way (StoneArt).
var cast_at := -9.0:
	set(v):
		if cast_at > 0 and _at_you: _went = true
		cast_at = v
		_at_you = prey == null or prey == Run.P
## Has it gone for you, all the way through? And has any of it reached you? (Bestiary: beaten without a scratch.)
var _at_you := false
var _went := false
var touched := false
## (cut short: that one didn't go for you)
func missed() -> void: _at_you = false
## One of its attacks was cut short, and none has gone out since (Natures.cut); and whether it was in its last moment, shining, a frame ago.
var owes := false
var ripe := false
func tried() -> bool: return _went or cast_at > 0 and _at_you and Run.time > cast_at + cast_len
var cast_len := 0.0
var cast_ang := 0.0
var cast_lead := 0.0      # (how long before it lands the archer lets go: MarshArt.nock)
## Under the ground: nothing reaches it, nothing is seen of it (Deaf).
var sunk := false
## Which of its two looks it has (Dress): what its pictures' names end in.
var dress := ""
## What it is in the middle of (the Forge's creatures: ForgeFoes).
var act := {}
static var _tex := {}


## A creature of this type and level (makeEnemy).
static func make(type: String, at: Vector2, level: int, t := "normal") -> Enemy:
	var d: Dictionary = Bandits.kind(type)
	var e := Enemy.new()
	var hp_mul := pow(1.17, level) * (3.0 if t == "elite" else 1.0)
	var dmg_mul := pow(1.1, level) * (1.4 if t == "elite" else 1.0)
	e.team = "enemy"
	e.position = at
	e.r = d.r * (1.3 if t == "elite" else 1.0)
	e.hp = d.hp * hp_mul
	e.max = e.hp
	e.sp = d.sp
	e.def = d
	e.dress = Dress.pick(d.id)
	e.tier = t
	if ForgeFoes.is_it(e): e.r = ForgeFoes.feet(e)
	if WaterFoes.is_it(e): WaterFoes.born(e)
	if NightFoes.is_it(e): NightFoes.born(e)
	if Hunts.is_it(e): e.r = d.r
	e.lvl = level
	e.cd = 1 + Run.rand() * 1.5
	e.hx = at.x
	e.hy = at.y
	e.ename = d.name + (" (elite)" if t == "elite" and not Hunts.is_it(e) else "")
	e.dmg = d.dmg * dmg_mul
	return e


var _labels: Node2D


func _ready() -> void:
	_labels = Node2D.new()
	_labels.visibility_layer = GameWorld.LABELS
	_labels.z_index = 1
	_labels.draw.connect(_draw_labels)
	add_child(_labels)
	if Lamps.is_sip(self): add_child(SipArt.of(self))
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = Zone.L_WALK
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = r
	cs.shape = c
	add_child(cs)
	add_to_group("enemies")


## A creature that stands still and never attacks (the test panel's dummies, and parity scenarios).
func make_dummy() -> Enemy:
	sp = 0
	def = def.duplicate(true)
	for a in def.attacks: a.range = -100
	return self


## The moving part of updateEnemies: walking, knockback, ice, solids, the zone's edge, lava.
func move(dt: float, walk: Vector2, zone: Zone) -> void:
	var decay := exp(-6 * dt)
	if not Run.SPRUNG.is_empty() or not Shields.ice.is_empty() or Armours.icy() or has_meta("glide"): walk = Traps.underfoot(self, walk, dt)
	if not Run.NOVAS.is_empty(): walk = Novas.underfoot(self, walk, dt)
	var shove := Vector2(kx, ky) * Natures.swept(self)
	velocity = walk + shove
	if has_meta("nailed"): velocity = Umbra.leash(self, velocity, dt)
	if not Run.NOVAS.is_empty(): velocity = Novas.gate(self, velocity, dt)
	# Heights (v0.68): creatures never walk off an edge, but a hard push throws them over, and the fall hurts and stuns.
	var was := Storeys.height(self)
	var out := Storeys.outdoors(self)
	Peaks.may_fall = tier != "boss" and not Spire.flyer(self)
	if out: velocity = Heights.gate(zone, position, velocity, dt, r, shove.length() > 120)[0]
	Peaks.may_fall = false
	# the Sky Spire's edges (v0.71): walkers stop at them unless thrown; flyers cross the air
	if not Spire.flyer(self): velocity = Spire.gate(zone, position, velocity, dt, r, shove.length() > 120)
	if not Tide.swims(self): velocity = Tide.gate(zone, position, velocity, dt, r, shove.length() > 120)
	velocity = Storeys.gate(self, velocity, dt)
	var from := position
	move_and_slide()
	var fell := Storeys.came_down(self, was, out, from)
	if fell >= 1 and has_meta("hurled"): remove_meta("hurled")      # (the fall is enough)
	if has_meta("hurled"): Crash.check(self, shove)
	if Peaks.on() and Heights.in_void(zone, position):
		Peaks.gone(self)
		return
	if fell >= 1:
		var dmg := maxf(Heights.fall_damage(fell, max), HeightData.FALL_ONE * max)
		if dmg > 0: Combat.deal(self, dmg, Color("#e8dcc0"), true)
		Combat.stun_e(self, HeightData.FALL_STUN)
		Run.ring(x, y, 24 + 10 * fell, Color("#c8b89a"), .35)
	# On ice, a push carries a creature far: blow them across the lake.
	var d2 := exp(-1.3 * dt) if zone.on_ice(position) or Traps.slippery(self) else decay
	kx *= d2
	ky *= d2
	position = position.clamp(Vector2(r, r), zone.size - Vector2(r, r))
	Combat.lava_burn(self, dt, zone)


## Its name as shown, in the player's language.
func shown_name() -> String:
	if Witch.is_it(self) and Witch.named(): return tr(WitchWords.NAME)
	if Nest.is_it(self) and Nest.named(): return tr(NestWords.NAME)
	if Sickles.is_it(self): return tr(SickleWords.NAMES[Sickles.who(self)])
	return tr("{name} (elite)").format({"name": tr(def.name)}) if tier == "elite" and not Hunts.is_it(self) else tr(def.name)


func _process(_dt: float) -> void: queue_redraw()


## Words over their head for a few seconds.
func say(s: String) -> void:
	say_text = s
	say_t = BanditData.SAY_SECS


func _draw() -> void:
	if Nest.is_it(self) and Nest.on(): return      # (NestArt draws him, with his chain)
	if Lamps.is_sip(self): return        # (SipArt, its child, draws it)
	Hits.begin(self)
	_draw_it()
	Hits.end()


func _draw_it() -> void:
	if _labels:
		if def.has("person"): _labels.z_index = (6 if _labels.z_as_relative else 8) if say_t > 0 else (1 if _labels.z_as_relative else 7)
		_labels.queue_redraw()
	if def.has("person"): return _draw_person()
	if Forge.is_mother(self): return Forge.draw_mother(self)
	if DeepHeart.is_it(self): return DeepHeart.draw_it(self)
	if Colossus.is_it(self): return ColossusArt.draw_it(self)
	if Hermit.is_it(self): return HermitArt.draw_it(self)
	if Witch.is_it(self): return WitchArt.draw_it(self)
	if Porter.is_it(self): return PorterArt.draw_it(self)
	if ArchiveMaster.is_it(self): return ArchiveMaster.draw_it(self)
	if def.id == "minegolem": return DeepSouth.draw_golem(self)
	if Hunts.is_it(self): return HuntArt.draw_it(self)
	if StoneArt.is_it(self): return StoneArt.draw_it(self)
	var atks: Array = def.attacks
	var a: Dictionary = atks[atk_idx % atks.size()]
	var ec := Color(MagicData.ELEMENTS[a.el].c)
	Shade.disc(self, Vector2(3, 4), r)
	var up := Vector2(-4, -26) * Artifacts.lift(self)
	draw_circle(up, r, Color("#bfe9ff") if frozen > 0 else (Color("#9a94b8") if stun > 0 else Color(def.c)))
	draw_arc(up, r, 0, TAU, 32, ec, 2.0 if tier == "normal" else 4.0, true)
	Icons.draw(self, a.form, up, r * 1.25, Color(1, 1, 1, .8))
## Their picture now, among those they have (assets/people/foes): tied up they sit, walking they walk.
func _picture() -> Texture2D:
	var id: String = def.person
	var p := pose
	if yielded == "tied": p = "sit"
	elif velocity.length() > 22: p = "walk%d" % (1 + int(Run.time * 4.4 + hx) % 2)
	elif p == "sit" and (aggro or yielded != "" or wits.get("mood", "calm") != "calm"): p = ""
	for f: String in [id + "-" + p if p != "" else id, id]:
		if not _tex.has(f):
			var path := "res://assets/people/foes/%s.png" % f
			_tex[f] = load(path) if ResourceLoader.exists(path) else null
		if _tex[f] != null: return _tex[f]
	return null


## A person, from above (Cartographer sprites, facing up): turned toward you when fighting, toward where they go
## otherwise. Faint while hiding or slipping away; tied up with a rope ring.
func _draw_person() -> void:
	var P := Run.P
	var face := (P.position - position).angle() if P != null and (aggro or (yielded == "asking" and not wits.get("quiet", false))) else (velocity.angle() if velocity.length() > 5 and wits.is_empty() else rotation_face)
	rotation_face = face
	var a := fade
	if def.get("hidden", false) and hidden_t >= 0: a = .14
	var s := Player.SPR * (1.3 if tier == "elite" else 1.0)
	var up := Artifacts.lift(self)
	if up > 0: Shade.disc(self, Vector2(3, 4), r * .9, a)
	draw_set_transform(Vector2(-4, -26) * up, face + Traps.spin(self) + PI / 2, Vector2.ONE * s)
	var pic := _picture()
	draw_texture(pic, Vector2(-71, -72), Color(1, 1, 1, a) if frozen <= 0 else Color(.75, .92, 1, a))
	Hits.lay(pic, Vector2(-4, -26) * up, face + Traps.spin(self) + PI / 2, Vector2.ONE * s, Vector2(71, 72))
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if yielded == "tied":
		draw_arc(Vector2.ZERO, r + 2, 0, TAU, 24, Color("#a07a48"), 3, true)
		draw_arc(Vector2.ZERO, r - 3, 0, TAU, 24, Color("#a07a48"), 2, true)


## Bars, statuses, names and words, on their own node so the book's pictures leave them out (GameWorld.LABELS).
func _draw_labels() -> void:
	if Run.quiet or sunk or (ArchiveMaster.is_it(self) and ArchiveMaster.hidden()): return
	if Sickles.calm(self) or NightFoes.asleep(self): return
	if def.has("person"): _person_labels(_labels)
	elif Colossus.is_it(self) and (Colossus.together() or Colossus.asleep(self)): ColossusArt.labels(self, _labels)
	else: _creature_labels(_labels)


func _creature_labels(L: Node2D) -> void:
	var r := StoneArt.edge(self)
	if asleep:
		for i in 3:
			var k := fmod(Run.time * .35 + i / 3.0 + x * .013, 1.0)
			Look.wtext(L, Look.BODY_BOLD, 10 + int(5 * k), "z", Vector2(8 + 10 * k + sin(k * 9) * 3, -r - 4 - 26 * k), Color("#d8dcff", sin(k * PI) * .9))
		return
	var si := 0
	for k in st:
		if st[k] > 0:
			L.draw_circle(Vector2(-r + si * 8, r + 6), 3, Color(MagicData.ELEMENTS[k].c))
			si += 1
	if st.fire > 0:
		for k in burn_stacks: L.draw_circle(Vector2(-r + 3 + k * 6, -r - 15), 2.4, Color(MagicData.ELEMENTS.fire.c))
	if st.water > 0 and soak > 0:
		for k in soak: L.draw_circle(Vector2(r - 4 - k * 8, -r - 15), 3, Color("#9fd0ff") if soak >= 3 else Color(MagicData.ELEMENTS.water.c))
	L.draw_rect(Rect2(-r, -r - 9, r * 2, 4), Color(0, 0, 0, .6))
	L.draw_rect(Rect2(-r, -r - 9, r * 2 * maxf(0, hp / max), 4), Color("#ff5d73") if tier == "boss" else Color("#7ee07e"))
	if tier != "normal": Look.wtext(L, Look.BODY_BOLD, 13, "%s · %d" % [shown_name(), lvl], Vector2(0, -r - 14), Color.WHITE)


func _person_labels(L: Node2D) -> void:
	var a := fade
	if def.get("hidden", false) and hidden_t >= 0: a = .14
	if a < .5: return
	if say_t > 0:
		say_t -= get_process_delta_time()
		TroubleLayer.bubble_on(L, Vector2(0, -r - 34), say_text, minf(1, say_t * 3) * a)
	if yielded == "asking":
		Look.wtext(L, Look.BODY_BOLD, 13, tr("Yields"), Vector2(0, r + 16), Color("#e8d8c0"))
		if Run.talk_to == "foe" and Bandits.asking_near(Run.P.position) == self:
			Look.wtext(L, Look.BODY, 13, tr("Press {key} to decide").format({"key": Controls.prompt("interact")}), Vector2(0, r + 32), Color("#ffd76a"))
		return
	if yielded != "": return
	if not wits.is_empty(): Sight.draw_sign(L, self)
	var si := 0
	for k in st:
		if st[k] > 0:
			L.draw_circle(Vector2(-r + si * 8, r + 6), 3, Color(MagicData.ELEMENTS[k].c))
			si += 1
	# (in the dark, nothing says where somebody is but their light)
	if Sight.dark() and hp >= max and Sight.aware(self): return
	L.draw_rect(Rect2(-r, -r - 9, r * 2, 4), Color(0, 0, 0, .6))
	L.draw_rect(Rect2(-r, -r - 9, r * 2 * maxf(0, hp / max), 4), Color("#ff5d73") if tier == "boss" else Color("#7ee07e"))
	if tier != "normal": Look.wtext(L, Look.BODY_BOLD, 13, "%s · %d" % [shown_name(), lvl], Vector2(0, -r - 14), Color.WHITE)



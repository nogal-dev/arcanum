extends RefCounted
## Parity with the browser version (run by tools/godot/parity.mjs, which runs the same scenarios in the browser and
## compares). Each scenario: you in an open spot of Greystone Quarry, four creatures that stand still (one elite),
## one spell in slot 1 cast (or held for 2 seconds) at a point, randomness fixed at 0.5, then 3 seconds of play in
## frames of 1/60 s. What happened to each creature is written to test/parity-godot.json.

const FRAMES := 180
const HOLD := 120
const STEP := 1.0 / 60
## Where the creatures stand, from you, and where you aim.
const FOES := [[90, 0, "normal"], [130, 30, "normal"], [170, -30, "elite"], [120, -80, "normal"]]
const AIM := Vector2(150, 0)

var t
## The mastery and picks a scenario started with: the browser run uses exactly these.
var _xp0 := {}
var _picks0 := {}


func run(runner) -> void:
	t = runner
	var dir := ProjectSettings.globalize_path("res://../test/")
	var f := FileAccess.open(dir + "parity-in.json", FileAccess.READ)
	if f == null:
		t.check(false, "test/parity-in.json exists (run tools/godot/parity.mjs)")
		return
	var scenarios: Array = JSON.parse_string(f.get_as_text())
	await t.new_game("crag")      # (the quarry is another place in Godot since v0.115)
	var at := _arena()
	t.check(at != Vector2.ZERO, "found an open arena in Galecrag: %s" % at)
	Peaks.w = {}                 # (nor gusts nor cloud)
	# the browser's creatures are made of nothing in particular
	Natures.on = false
	ForgeFoes.on = false
	WaterFoes.on = false
	Hits.on = false             # (and all is hit in its circle)
	Run.fixed_random = .5
	var out := {"arena": [at.x, at.y], "results": []}
	for sc in scenarios:
		var t0 := Time.get_ticks_usec()
		out.results.append(_play(sc, at))
		if OS.get_cmdline_user_args().has("--timing"): print("   %s: %.2f ms a frame" % [sc.id, (Time.get_ticks_usec() - t0) / 1000.0 / FRAMES])
	Run.fixed_random = -1
	var w := FileAccess.open(dir + "parity-godot.json", FileAccess.WRITE)
	w.store_string(JSON.stringify(out))
	t.check(true, "%d scenarios played" % scenarios.size())


## Set up a scenario, play it frame by frame, and read back the creatures.
func _play(sc: Dictionary, at: Vector2) -> Dictionary:
	var world: GameWorld = t.main.world
	var P: Player = world.player
	_reset_save(sc)
	_xp0 = Save.d.xp.duplicate()
	_picks0 = Save.d.picks.duplicate()
	Run.clear_zone()
	# no troubles here: the browser has none where Godot has them, and a trouble's stand-in would take hits
	Save.d.troubles = {}
	for x in TroubleData.TROUBLES: Save.d.troubles[x.id] = {"state": "done", "at": -1e9, "el": "earth", "fit": "perfect"}
	Run.trouble = {}
	Run.cds = [0.0, 0.0, 0.0, 0.0]
	Run.retort = false
	Run.sanct = 0.0
	Run.converge = 0.0
	Run.pulse_t = 0.0
	Run.time = 100.0
	Combat.reset_module()
	Spells.orb_count = 0
	Spells.web_id = 1
	P.position = at
	P.blank()
	P.kx = 0
	P.ky = 0
	P.slide = Vector2.ZERO
	P.iframes = 0
	P.max_mana = Rules.max_mana()
	P.mana = P.max_mana
	P.hp = Rules.max_hp()
	Save.d.rested = 0
	var foe: bool = sc.has("foe")
	var frames := 600 if foe else FRAMES
	if foe: world.add_creature(Enemy.make(sc.foe, at + Vector2(200, 0), 3, sc.tier))
	for spec in ([] if foe else FOES):
		var e := Enemy.make("pebble", at + Vector2(spec[0], spec[1]), 3, spec[2])
		e.hp = 9999
		e.max = 9999
		e.make_dummy()  # stands still and never attacks, as the browser side sets them
		world.add_creature(e)
	var held: bool = MagicData.HELD.has(sc.form)
	var trace := []
	var xp0: Dictionary = Save.d.xp.duplicate()
	var hurt := 0.0
	for i in frames:
		var down := false if foe else ((i < HOLD) if held else (i == 0))
		world.test_input = {"slots": [down, false, false, false], "aim": at + AIM, "move": Vector2.ZERO, "run": false, "dash": false}
		world._physics_process(STEP)
		# what you took this frame, then back to full, so you never fall and regeneration never hides a hit
		if foe:
			hurt += P.max - P.hp
			P.hp = P.max
		if sc.has("trace") and Run.E.size() > int(sc.trace): trace.append([snappedf(Run.E[int(sc.trace)].x - at.x, .01), snappedf(Run.E[int(sc.trace)].y - at.y, .01), snappedf(Run.E[int(sc.trace)].max - Run.E[int(sc.trace)].hp, .01)])
	world.test_input = {}
	var you = null
	if foe:
		var pst := {}
		for k in P.st:
			if P.st[k] > 0: pst[k] = snappedf(P.st[k], .01)
		var learned := {}
		for k in Save.d.xp:
			if absf(Save.d.xp[k] - xp0.get(k, 0.0)) > .001: learned[k] = snappedf(Save.d.xp[k] - xp0.get(k, 0.0), .01)
		you = {"hurt": snappedf(hurt, .01), "st": pst, "learned": learned}
	return {"id": sc.id, "you": you, "xp": _xp0, "picks": _picks0, "slot": Save.d.slots[0].duplicate(true), "trace": trace, "unlocked": Rules.unlocked(sc.el) and Rules.unlocked(sc.form), "mana": snappedf(P.mana, .01), "foes": Run.E.map(func(e): return _read(e, at))}


func _read(e: Enemy, at: Vector2) -> Dictionary:
	var st := {}
	for k in e.st:
		if e.st[k] > 0: st[k] = snappedf(e.st[k], .01)
	return {"cd": snappedf(e.cd, .01), "atk": e.atk_idx, "aggro": e.aggro, "dmg": snappedf(e.max - e.hp, .01), "x": snappedf(e.x - at.x, .01), "y": snappedf(e.y - at.y, .01), "st": st,
		"stun": snappedf(e.stun, .01), "frozen": snappedf(e.frozen, .01), "soak": e.soak, "burn": e.burn_stacks, "held": snappedf(e.held, .01)}


## The save for a scenario: mastery xp per id, milestone and choice picks, the spell in slot 1.
func _reset_save(sc: Dictionary) -> void:
	var d := Save.d
	d.lvl = int(sc.lvl)
	d.cxp = 0
	d.nodes = []
	d.seals = []
	d.found = {}
	d.xp = {}
	for id in Magic.ALL_IDS: d.xp[id] = Rules.xp_for_level(id, int(sc.mastery)) + 1
	d.picks = {}
	if sc.pick >= 0:
		for id in Magic.ALL_IDS:
			for m in Magic.def(id).miles: d.picks["%s:m%d" % [id, m[0]]] = int(sc.pick)
			for L in Magic.choice_levels(id): d.picks["%s:%d" % [id, L]] = int(sc.pick)
	d.seen = Magic.ALL_IDS.duplicate()
	d.slots = [{"el": sc.el, "form": sc.form}, {"el": null, "form": null}, {"el": null, "form": null}, {"el": null, "form": null}]
	if sc.get("inf", false):
		# infused with the element three along, carrying the first milestones of it that are on
		var els: Array = MagicData.ELS
		var inf: String = els[(els.find(sc.el) + 3) % els.size()]
		var carry := []
		Rules.invalidate()
		for m in Magic.def(inf).miles:
			for o in Magic.mile_opts(m):
				if Rules.mile(inf, o[0]) and carry.size() < 3: carry.append(o[0])
		d.slots[0].inf = inf
		d.slots[0].carry = carry
	Rules.invalidate()
	Rules.reset_announced()


## An open spot near Galecrag's arrival point: nothing that blocks magic or walking within 260 units.
func _arena() -> Vector2:
	var z: Zone = t.main.world.zone
	var s = z.def.spawn
	var c := Vector2(s[0], s[1])
	for d in range(0, 2000, 60):
		for a in 24:
			var p := c + Vector2.from_angle(a * TAU / 24) * d
			if p.x < 300 or p.y < 300 or p.x > z.size.x - 300 or p.y > z.size.y - 300: continue
			var ok := true
			for gx in range(-260, 261, 26):
				for gy in range(-260, 261, 26):
					if Vector2(gx, gy).length() > 260: continue
					var q := p + Vector2(gx, gy)
					if z.blocks_magic(q, 8) or z.on_ice(q) or z.in_lava(q) or _walk_blocked(z, q):
						ok = false
						break
				if not ok: break
			if ok: return p.round()
			if d == 0: break
	return Vector2.ZERO


func _walk_blocked(z: Zone, p: Vector2) -> bool:
	var q := PhysicsShapeQueryParameters2D.new()
	var s := CircleShape2D.new()
	s.radius = 14
	q.shape = s
	q.transform = Transform2D(0, p)
	q.collision_mask = Zone.L_WALK
	return not z.get_world_2d().direct_space_state.intersect_shape(q, 1).is_empty()

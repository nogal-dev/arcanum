extends RefCounted
## The wire house (docs/capital-trefileria.md): the ring, the string and the carts, what a lance does through one, two and
## three plates, each element, what your lance's own milestones change, and what stays afterwards.

var t
const T := 48.0
const PARTS := ["ask", "carts", "rules", "rounds", "copper", "elements", "better", "after", "sights"]


func run(runner) -> void:
	t = runner
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part): await call("_" + part)


func _in(wire := {}, at := Vector2(98.2, 90.1), save := "late") -> void:
	t.main.world.test_input = {}
	var q := {"q1": {"state": "done", "n": 12}}
	if not wire.is_empty(): q.wire = {"state": "active" if wire.state == "on" else wire.state, "n": 0}
	await t.from_save(save, "workshops", at * T, {"wire": wire, "quests": q, "lamps": {"state": "done", "out": true, "nit": "free", "told": true, "trails": {}, "drunk": [], "slept": -1e9}, "notes": []})
	await t.step(6)
	Run.banner.t = 0.0
	Run.fade = 0.0
	for i in 4: Save.d.slots[i] = {"el": ["fire", "water", "steel", "lightning"][i], "form": "lance"}


func _choose(k: int) -> void:
	(t.main.dialog._opts.get_children().filter(func(b): return not b.is_queued_for_deletion())[k] as Button).pressed.emit()
	await t.step(2)


func _shot(file: String) -> void:
	t.main.world.test_input = {}
	await t.shot(file)
	await t.step(4)


func _until(what: Callable, most := 600) -> bool:
	for k in most:
		if what.call(): return true
		await t.step(1)
	return false


func _cart(size: int) -> Dictionary: return Wireworks.w.carts[size]


## Puts a cart on the string at x (squares).
func _on(size: int, x: float) -> void: Wireworks._put(_cart(size), Vector2(x * T, Wireworks.string_y(x * T + Wireworks.PLATE_X)))


## Throws the lance of a slot through the ring, and waits for how it ends.
func _throw(slot := 0, el := "") -> String:
	var W: Dictionary = Wireworks.w
	if el != "": Save.d.slots[slot] = {"el": el, "form": "lance"}
	await _until(func(): return Wireworks._still())
	Run.P.position = Wireworks.there(Wireworks.ring() + Vector2(-24, 4))
	Run.P.mana = Run.P.max_mana
	for i in 4: Run.cds[i] = 0.0
	var s := [false, false, false, false]
	s[slot] = true
	t.main.world.test_input = {"slots": s, "aim": Wireworks.there(Wireworks.bead())}
	await t.step(1)
	t.main.world.test_input = {"aim": Wireworks.there(Wireworks.bead())}
	if W.shot.is_empty(): return "none"
	var why: String = W.shot.why
	await _until(func(): return W.shot.is_empty() or W.shot.over >= 0)
	t.main.world.test_input = {}
	return why


func _ask() -> void:
	await _in({}, Vector2(103.4, 90.6))
	t.check(Run.people.has("wiredrawer"), "Yorre is at work")
	t.check(await _until(func(): return Run.talk_to == "wiredrawer", 60), "you can talk to them (%s)" % Run.talk_to)
	t.main.dialog.open("wiredrawer")
	await t.step(4)
	await _shot("wire-ask.png")
	await _choose(0)
	t.check(Wireworks.state() == "on" and Save.d.quests.wire.state == "active", "in one go")
	await t.step(90)
	t.check(_cart(0).here and not _cart(1).here and not _cart(2).here, "one cart to begin with")
	await _shot("wire-one.png")


func _carts() -> void:
	await _in({"state": "on", "round": 0})
	# the ring slides along the boards, and nowhere else
	Run.P.position = Wireworks.there(Wireworks.ring() + Vector2(-26, 0))
	await t.step(4)
	t.check(Run.talk_to == "grip", "beside the ring, you can take hold of it (%s)" % Run.talk_to)
	Grip.press()
	var y: float = Wireworks.w.ring
	for i in 30:
		t.main.world.test_input = {"move": Vector2(0, 1).rotated(Wireworks.lean())}
		await t.step(1)
	t.check(Wireworks.w.ring > y + 20, "it slides down (%.0f)" % (Wireworks.w.ring - y))
	t.main.world.test_input = {"move": Vector2(0, 1).rotated(Wireworks.lean())}
	await t.step(200)
	t.check(Wireworks.w.ring <= WireData.RING.to * T + 1, "and stops at the end of its rail")
	Grip.let_go()
	t.main.world.test_input = {}
	# a cart goes the four ways, and finds the string when you let go near it
	Wireworks.w.ring = 90.1 * T
	var q := _cart(0)
	Run.P.position = Wireworks.there(q.p - Vector2(0, 40))
	await t.step(4)
	t.check(Run.talk_to == "grip", "you can take hold of a cart")
	Grip.press()
	await _until(func():
		t.main.world.test_input = {"move": Vector2(0, -1).rotated(Wireworks.lean())}      # (you pull it up to you)
		return absf(Wireworks.due(q) - q.p.y) < 7, 200)
	Grip.let_go()
	t.main.world.test_input = {}
	await t.step(30)
	t.check(absf(Wireworks.due(q) - q.p.y) < 1 and q.lit > .5, "let go near the string, it finds it and lights up (%.1f)" % (Wireworks.due(q) - q.p.y))
	# never through the walls, the forge or the boards
	for p in [[104.6, 90.2], [99.0, 90], [103, 88.2], [114, 90]]: t.check(not Wireworks._clear(q, Vector2(p[0], p[1]) * T), "no cart at %s" % str(p))
	for p in [[105, 91.0], [100.5, 89.7], [108, 90.5]]: t.check(Wireworks._clear(q, Vector2(p[0], p[1]) * T), "a cart fits at %s" % str(p))
	# leaving puts it all back
	var was: Vector2 = Wireworks.sq([101.1, 91.2])
	Run.P.position = Wireworks.there(Vector2(97, 95) * T)
	await t.step(140)
	t.check(q.p.distance_to(was) < 1, "gone for a while, it is back where it was")


func _rules() -> void:
	await _in({"state": "on", "round": 0})
	_on(0, 102.0)
	Wireworks._put(_cart(0), _cart(0).p + Vector2(0, 14))
	t.check(await _throw() == "side", "off the string, it hits the iron")
	await _until(func(): return Wireworks._still())
	Wireworks._put(_cart(0), Vector2(102, 91.4) * T)
	t.check(Wireworks._aim("fire", 1.0).why == "short", "past the cart, it runs out of breath")
	_on(0, 103.2)
	t.check(Wireworks._aim("fire", 1.0).why == "bead", "through it, it gets there (%s)" % Wireworks._aim("fire", 1.0).why)
	# from anywhere else in the house, a lance is only a lance
	Run.P.position = Wireworks.there(Vector2(107, 91) * T)
	t.check(not Wireworks.takes("fire", {}, Wireworks.there(Vector2(107, 91) * T + Vector2(50, 0))), "not from there")
	# two, in the wrong order
	await _in({"state": "on", "round": 1})
	Wireworks.w.ring = 91.0 * T
	_on(1, 101.5)
	_on(0, 104.8)
	t.check(Wireworks._aim("fire", 1.0).why == "small", "the fine one first: it bursts (%s)" % Wireworks._aim("fire", 1.0).why)
	_on(0, 101.5)
	_on(1, 105.4)
	t.check(Wireworks._aim("fire", 1.0).why == "bead", "the wide one first: through (%s)" % Wireworks._aim("fire", 1.0).why)
	Wireworks.w.ring = 89.4 * T
	_on(0, 101.5)
	t.check(Wireworks._aim("fire", 1.0).why == "forge", "too high, the forge is in the way (%s)" % Wireworks._aim("fire", 1.0).why)
	Wireworks.w.ring = 91.0 * T
	_on(0, 101.5)
	_on(1, 109.0)
	t.check(Wireworks._aim("fire", 1.0).why == "short", "too far apart: it runs out (%s)" % Wireworks._aim("fire", 1.0).why)
	t.check(Wireworks._aim("water", 1.5).why == "bead", "with more reach, farther apart")
	Wireworks._put(_cart(1), Vector2(108, 91.3) * T)
	t.check(Wireworks._aim("water", 3.0).why == "missed", "past a plate, the bead rings but it doesn't count")


## The three rounds with real lances, as someone would.
func _rounds() -> void:
	await _in({"state": "on", "round": 0})
	_on(0, 102.8)
	t.check(await _throw() == "bead", "the first plate")
	t.check(_cart(0).hole == "fire" and _cart(0).hot > 0, "it has its hole, red hot")
	await _shot("wire-r1.png")
	t.check(await _until(func(): return Wireworks._d().round == 1 and Wireworks._still(), 400), "two now")
	await t.step(70)
	t.check(_cart(0).here and _cart(1).here and _cart(1).p.x < _cart(0).p.x, "and the fine one stands first")
	await _shot("wire-two.png")
	Wireworks.w.ring = 91.0 * T
	_on(1, 105.6)
	_on(0, 101.6)
	t.check(await _throw() == "bead", "both")
	t.check(await _until(func(): return Wireworks._d().round == 2 and Wireworks._still(), 400), "three now")
	await t.step(70)
	t.check(_cart(0).bolted, "the wide one is bolted down")
	Wireworks.w.slid = true
	await t.step(12)
	await _shot("wire-three.png")
	# the ring finds the bolted plate, and the others go on that string
	var q := _cart(0)
	var b := Wireworks.bead()
	Wireworks.w.ring = b.y + (q.p.y - b.y) * (b.x - Wireworks.ring().x) / (b.x - q.p.x) + 5
	Wireworks.w.slid = true
	await t.step(3)
	t.check(absf(Wireworks.due(q) - q.p.y) < .5, "the ring settles on the bolted plate")
	_on(1, 106.9)
	_on(2, 110.4)
	await t.step(20)
	t.check(_cart(0).lit > .9 and _cart(1).lit > .9 and _cart(2).lit > .9, "the three light up")
	var W: Dictionary = Wireworks.w
	Save.d.slots[1] = {"el": "water", "form": "lance"}
	await _until(func(): return Wireworks._still())
	Run.P.position = Wireworks.there(Wireworks.ring() + Vector2(-24, 4))
	Run.P.mana = Run.P.max_mana
	for i in 4: Run.cds[i] = 0.0
	t.main.world.test_input = {"slots": [false, true, false, false], "aim": Wireworks.there(Wireworks.bead())}
	await t.step(1)
	t.main.world.test_input = {"aim": Wireworks.there(Wireworks.bead())}
	await _until(func(): return W.shot.get("over", 0) >= 0)
	await _shot("wire-r3.png")
	t.check(W.pull >= 0, "all three in one go: the copper")
	await t.step(80)
	await _shot("wire-copper.png")
	t.check(await _until(func(): return Wireworks.state() == "ready", 900), "and the wire is drawn")
	t.check(Wireworks._d().el == "water" and Wireworks._d().at.size() == 3 and not Wireworks._d().has("run"), "your element and your plates are kept")


## The copper as it is drawn, moment by moment, and what is left of it for those who go before it ends.
func _copper() -> void:
	await _in({"state": "on", "round": 2})
	var W: Dictionary = Wireworks.w
	var b := Wireworks.bead()
	var q := _cart(0)
	W.ring = b.y + (q.p.y - b.y) * (b.x - Wireworks.ring().x) / (b.x - q.p.x) + 5
	W.slid = true
	await t.step(3)
	_on(1, 106.9)
	_on(2, 110.4)
	await t.step(20)
	Run.P.position = Wireworks.there(Wireworks.ring() + Vector2(-24, 4))
	for c in W.carts: c.hole = "water"
	Wireworks._through({"a": Wireworks.ring(), "u": Vector2.RIGHT, "el": "water", "n": 3, "d": 900.0, "stops": [], "b": b, "over": -1.0})
	var p := WireData.PULL
	var start := Wireworks._pulled(0.0)
	var end := Wireworks._pulled(1e6)
	t.check(start.left == 1.0 and start.u == 0.0 and end.left == 0.0 and end.u == 1.0, "the thick wheel empties and the small one fills")
	t.check(Wireworks._d().get("run") == true and Wireworks._d().at.size() == 3, "it is kept from the first moment")
	for k in 7:
		var when: float = [1.5, p.through + .3, 4.6, 6.4, 8.2, 9.3, 10.9][k]
		await _until(func(): return W.pull >= when, 700)
		await t.shot("wire-pull%d.png" % k)
	t.check(await _until(func(): return Wireworks.state() == "ready", 300), "and then it is done")
	await t.step(30)
	await t.shot("wire-pull7.png")
	# leaving while it runs doesn't lose it
	await _in({"state": "on", "round": 2, "run": true, "el": "fire", "ring": 91.18 * T, "at": [[102.2, 90.9], [106.9, 90.55], [110.4, 90.3]]}, Vector2(103.4, 91.0))
	t.check(Wireworks.state() == "ready" and Save.d.quests.wire.state == "ready", "whoever left while it ran finds it done")


func _elements() -> void:
	await _in({"state": "on", "round": 0})
	for el in WireData.PIERCE:
		_on(0, 102.4)
		t.check(Wireworks._aim(el, 1.0).why == "bead", "%s goes through" % el)
	for el in WireData.NOT:
		await _until(func(): return Wireworks._still())
		_on(0, 102.4)
		var x: float = _cart(0).p.x
		t.check(await _throw(0, el) == WireData.NOT[el] and _cart(0).hole == "", "%s doesn't" % el)
		await t.step(10)
		await _shot("wire-no-%s.png" % el)
		if el == "wind":
			await t.step(64)
			await _shot("wire-no-wind2.png")
		if el == "wind":
			await t.step(80)
			t.check(_cart(0).p.x < x - 8, "wind drags it (%.0f)" % (_cart(0).p.x - x))
	await _until(func(): return Wireworks._still())
	_on(0, 102.4)
	Wireworks._put(_cart(0), _cart(0).p + Vector2(0, 12))
	t.check(Wireworks._aim("sand", 1.0).why == "bead" and Wireworks._aim("lightning", 1.0).why == "bead" and Wireworks._aim("water", 1.0).why == "side", "sand and lightning forgive a little")


func _better() -> void:
	await _in({"state": "on", "round": 1})
	Wireworks.w.ring = 91.0 * T
	_on(0, 101.6)
	_on(1, 105.6)
	t.check(Wireworks._aim("fire", 4.0).why == "bead", "a long lance still needs its plates")
	Wireworks._put(_cart(1), Vector2(108, 91.3) * T)
	t.check(Wireworks._aim("fire", 4.0).why == "missed", "and can't do without one")


func _after() -> void:
	await _in({"state": "ready", "round": 2, "el": "lightning", "ring": 91.18 * T, "at": [[102.2, 90.9], [106.9, 90.55], [110.4, 90.3]]}, Vector2(103.4, 91.0))
	t.check(_cart(1).p.distance_to(Vector2(106.9, 90.55) * T) < 1 and _cart(1).hole == "lightning", "your plates stay where they were")
	await _until(func(): return Run.talk_to == "wiredrawer", 60)
	var lv := Rules.level_of("lance")
	t.main.dialog.open("wiredrawer")
	await t.step(4)
	await _shot("wire-ready.png")
	await _choose(0)
	t.check(Wireworks.state() == "done" and Save.d.quests.wire.state == "done", "done")
	t.check(Rules.level_of("lance") == lv + 1 or lv >= Rules.cum_of("lance").size() - 1, "one level of the lance (%d to %d)" % [lv, Rules.level_of("lance")])
	t.check(Run.zone.has_node("WireCable"), "a wire over the canal")
	Run.P.position = Wireworks.there(Vector2(103.5, 95.5) * T)
	await t.step(200)
	await _shot("wire-cable.png")
	Run.P.position = Wireworks.there(Vector2(102.6, 104.4) * T)
	await t.step(260)
	await _shot("wire-post.png")
	Run.P.position = Wireworks.there(Vector2(98.2, 90.8) * T)
	Wireworks.practise()
	await t.step(90)
	t.check(Wireworks.working() and _cart(0).hole == "", "new plates, to shoot again")
	Run.P.position = Wireworks.there(Vector2(97, 96) * T)
	await t.step(140)
	t.check(not Wireworks.working() and _cart(1).p.distance_to(Vector2(106.9, 90.55) * T) < 1, "you leave, and yours are back")


func _sights() -> void:
	for el in WireData.PIERCE:
		await _in({"state": "on", "round": 2}, Vector2(98.2, 91.2))
		Wireworks.w.ring = 91.17 * T
		Wireworks.w.slid = true
		Wireworks.w.bits = []
		Wireworks.w.fog = []
		_on(1, 106.4)
		_on(2, 109.9)
		await t.step(20)
		Save.d.slots[0] = {"el": el, "form": "lance"}
		Run.P.position = Wireworks.there(Wireworks.ring() + Vector2(-24, 4))
		Run.P.mana = Run.P.max_mana
		Run.cds[0] = 0.0
		t.main.world.test_input = {"slots": [true, false, false, false], "aim": Wireworks.there(Wireworks.bead())}
		await t.step(1)
		t.main.world.test_input = {"aim": Wireworks.there(Wireworks.bead())}
		await _until(func(): return Wireworks.w.shot.get("n", 3) == 3)
		await t.step(3)
		await _shot("wire-shot-%s.png" % el)

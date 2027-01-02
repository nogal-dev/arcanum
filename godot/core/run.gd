extends Node
## Everything that lives only while the game runs (W in the browser's world.ts): the mode and clock, notifications,
## the creatures and spell objects of the current zone, cooldowns and held spells, effects and floating text.
## The player (P) and the creatures are nodes; projectiles, traps, waves, ground zones and summons are plain
## dictionaries, as in the browser, updated by spells.gd and drawn by the world's effects layer.

## 'start' (title), 'play', 'menu' (the book) or 'dead'.
var mode := "start"
## Seconds of play since the game started (W.time).
var time := 0.0
## The grimoire is open: the world is drawn without text or interface (W.quiet).
var quiet := false
## The zone name shown on arrival, and the fade between zones.
var banner := {"name": "", "sub": "", "t": 0.0}
var fade := 0.0
var shake := 0.0

## You, and the creatures of the zone (W.P, W.E).
var P: Player
## The zone you are in (its solids, ice and lava).
var zone: Zone
var E: Array = []
## Projectiles, traps, waves, ground zones, summons (tornadoes, saplings), enemy telegraphs.
var PR: Array = []
var TR: Array = []
var SPRUNG: Array = []      # (traps that have gone off and are doing what they do: Traps)
var NOVAS: Array = []      # (your novas while they unfold: Novas)
var LANCES: Array = []      # (and your lances: Lances)
var CHANS: Array = []      # (your channels, while you hold them and a moment after: Channels)
var WAVES := []        # your waves, as they go along the ground and what they leave (Waves)
var ORBITS := []       # your orbits, while you hold them and as they go (Orbits)
var LINKS := []        # your chains, while they go from one to the next (Chains)
var SHIELDS := []      # your shields and what they leave behind them (Shields)
var FLAMES: Array = []      # (light's, on the ground: Flames)
var SHADES: Array = []      # (shadows that have risen: Umbra)
var WV: Array = []
var ZN: Array = []
var SU: Array = []
var TE: Array = []
## Effects (rings and lines that fade) and floating text.
var FX: Array = []
var TX: Array = []
## Things to do a moment later: {t, fn}.
var delayed: Array = []
var cds := [0.0, 0.0, 0.0, 0.0]
## Held spells, one per slot: tick timer, seconds held, whether it is running, angle (orbit), reach (channel, beam).
var chan: Array = []
var counters := {}
var pulse_t := 0.0
var orbs: Array = []
var BEAMS := []      # (your beams: Beams)
var RINGS := []         # (your circling shields, and those you have thrown: Rings)
var ARMS := []          # (the armour you wear, and what is left of the last one: Armours)
var BARRIERS := []      # (your barriers, shut and as they burst: Barriers)
var AURAS := []         # (your auras, and what is left of them: Auras)
## Seconds left in which hits carry an extra element (Convergence).
var converge := 0.0
var second_wind := 0.0
## The Forgemother's circling orbs (W.EO).
var EO: Array = []
## Guardians defeated since the game was loaded: they stay down until then (W.bossDown).
var boss_down := {}
## Seconds left on the death screen.
var dead_t := 0.0
## Dungeon hazards: the next rockfall or eruption, the Spire's gusts.
var haz_t := 0.0
var gust := {"t": 3.0, "warn": 0.0, "dx": 0.0, "dy": 0.0}
## The villager you are close enough to talk to ("" for none).
## Brannoc came down to the tower's hall to read your rune (v0.69), for this talk.
var brannoc_down := false
var talk_to := ""
## Where each villager of this zone is now and whether they have gone indoors or fled (world/marks.gd, v0.63.1).
var people := {}
## A guard walking you out (v0.64.1): {to: the way out}; empty when nobody is. And when you last cast a spell.
var escort := {}
## What the next talk shows instead of asking the person again: a dialogue a choice led to (a contract's details, a rank
## earned). Used once.
var dialog_next := {}
## Someone who comes up to talk to you by themselves ({"npc": id, "at": Run.time}): main opens the talk when it is time
## and you are free (the Circle's Contact, v0.67).
var talk_now := {}
## Something to look at from the front, as soon as there is nothing else up (FrontView.SCENES).
var front_now := ""
var last_cast := -1e9
## The trouble happening here (world/troubles.gd), someone's words in a bubble over them, the card that sums up a
## trouble's ending, the aftermath picture still to take for a deed, the deed the book opens on in a moment, and a
## picture of the world asked for (taken by the world on the next frame, without the interface).
var trouble := {}
## Conjuring (Conjure): where you conjure, with which element and what (each "" until chosen), the ring you choose them
## from (items) and the one pointed at (pick_id), and the circle forming at your feet (cast, at, hp).
var conj := {"open": false, "place": "", "el": "", "act": "", "spot": Vector2.ZERO, "spot_no": "", "stick": Vector2.ZERO, "items": [], "places": [], "all": {}, "pick_id": "", "steps": 0, "tabbed": false,
	"look_t": 0.0, "cast": -1.0, "at": Vector2.ZERO, "hp": 0.0, "fizzle": 0.0}
## Spell slots whose button was already down when the conjuring closed: they wait until it is let go.
var eat_slots := [false, false, false, false]
## How conjuring looks (ConjureFX): its motes, the stream to the scene, the pieces of a broken circle.
var cfx := {}
## Seconds the world stands still after a conjuring takes hold (a short pause, so it lands with weight).
var hitstop := 0.0
var bubble := {}
var card := {}
var snap_after := {}
var open_deed := {}
var snap_req := {}
var eat_click := false
var snap_busy := false
## The raised shield: seconds left, total, age, facing, half-width of its arc, radius, element, mods, damage, who touched it.
var shield := {}
## Retort: the next spell after a block deals more. Sanctuary: seconds of reduced damage after a perfect block.
var retort := false
var sanct := 0.0
## The element of the last spell you cast: the page of your grimoire and your casting hand light with it.
## Seconds left of the current fight: refreshed while any creature has noticed you, then runs out.
## Casting teaches mastery only while it lasts, so shooting at nothing in a cleared corner teaches nothing.
var fight := 0.0
const FIGHT_TAIL := 2.0
var gem_el = null
## Your grimoire: the form it is open at and its slot (its pages are in the order of your spell bar), how lit its page
## is (1 on a cast, fading), a page turning (0..1, or -1), how many more pages to turn and which way (1 forward).
var book_form = null
var book_slot := -1
var book_lit := 0.0
## How bright the page is while you channel, by how strong the spell is at that moment (v0.181).
var book_glow := 1.0
var book_turn := -1.0
var book_pages := 0
var book_dir := 1


## A spell cast (or held) from slot i: the book turns forward or back to its page, one page per slot between
## (from spell 1 to spell 3, two pages forward; from 4 to 1, three back), and lights up.
func cast_on_book(form: String, i: int) -> void:
	last_cast = time
	if book_slot >= 0 and book_slot != i:
		book_dir = 1 if i > book_slot else -1
		book_pages = absi(i - book_slot)
		book_turn = 0.0
	book_slot = i
	book_form = form
	book_lit = 1.0

## Tests fix randomness so both versions roll the same: a number from 0 to 1, or -1 for real randomness.
var fixed_random := -1.0

# ---------- notifications ----------
## Notifications sit above the experience bar, two at most: a third pushes the oldest out.
const MAX_TOASTS := 2
var toasts: Array[Dictionary] = []
## Calls (v0.74.1): a voice from somewhere in the zone, shown at the top of the screen, coming from the direction of
## who speaks and going back there, so you know where it came from. One at a time; the rest wait their turn.
var calls: Array = []
const CALL_IN := .45
const CALL_OUT := .55


## Someone calls out to you from `at` (a point in the world).
func call_out(who: String, text: String, at: Vector2, c := Color("#ff9a4a")) -> void:
	calls.append({"who": who, "text": text, "at": at, "c": c, "t": 0.0,
		"hold": 3.5 + text.split(" ").size() * .25})


func _init() -> void:
	clear_zone()


## Every creature and spell object of a zone gone (on entering a zone, as populate does).
func clear_zone() -> void:
	for e in E:
		if is_instance_valid(e): e.queue_free()
	E = []; PR = []; TR = []; SPRUNG = []; NOVAS = []; LANCES = []; CHANS = []; Channels.wipe(); Beams.wipe(BEAMS); BEAMS = []; Barriers.wipe(); BARRIERS = []; Rings.wipe(); RINGS = []; Armours.wipe(); ARMS = []; Auras.wipe(); AURAS = []; ORBITS = []; Orbits.wipe(); Waves.wipe(WAVES); WAVES = []; HeldRunes.wipe(); SHIELDS = []; Shields.wipe(); Chains.wipe(LINKS); LINKS = []; FLAMES = []; Flames.wipe(); Umbra.wipe(SHADES); SHADES = []; WV = []; ZN = []; SU = []; TE = []; FX = []; TX = []; delayed = []; EO = []; cfx = {}
	calls = []
	chan = []
	for i in 4: chan.append({"t": 0.0, "held": 0.0, "on": false, "ang": 0.0, "reach": 0.0})
	counters = {"pulses": 0, "traps": 0, "steamHits": 0, "sandCasts": 0, "frostHits": 0, "lightningCasts": 0, "windCasts": 0, "waterHits": 0,
		"lightningHits": 0, "tempoCasts": 0, "convergeCasts": 0, "earthHits": 0, "backdraft": 0, "upwelling": 0, "novas": 0}
	orbs = []
	shield = {"t": 0.0, "total": 0.0, "age": 0.0, "ang": 0.0, "half": 0.0, "R": 44.0, "el": "fire", "mods": null, "dmg": 0.0, "touched": {}}


## Math.random(), or the fixed number tests use.
## Is this a safe place now? (The capital is, but not the court while something comes up through its grate, v0.96.)
func safe() -> bool: return zone != null and zone.def.get("safe", false) and not Lamps.fighting() and not Cellar.fighting() and not Adventurers.fighting()


func rand() -> float: return fixed_random if fixed_random >= 0 else randf()


## Show a notification. The same message twice in a row is merged into one with a count.
func toast(text: String, c := Color("#ecebf7"), quest := "") -> void:
	for t in toasts:
		if t.text == text:
			t.n += 1
			t.t = maxf(t.t, 4.0)
			return
	toasts.append({"text": text, "c": c, "t": 4.0 + minf(3.0, text.length() / 40.0), "n": 1, "quest": quest})
	while toasts.size() > MAX_TOASTS: drop_toast()


## Quest cards on their way from the bottom to the top right: age in seconds (FLIGHT long).
var flights: Array = []
const FLIGHT := .6


## Remove the oldest notification; a quest's one takes off for the top right.
func drop_toast() -> void:
	var t: Dictionary = toasts.pop_front()
	if t.get("quest", "") != "": flights.append({"quest": t.quest, "text": t.text, "age": 0.0})


## Slips of paper with something just heard (rumours): {head, text, t: seconds shown}; one at a time, then into your book.
var slips: Array = []
const SLIP := 4.2
const SLIP_GO := .55


# ---------- effects (world.ts) ----------
## The cast being drawn (v0.76): its critical tier and element, so the rings and lines it makes wear its look. Set
## while a cast, a flying spell, a held spell or a trap acts; carried by `after` into what it leaves for later.
var fx_ctx := {}
func after(t: float, fn: Callable) -> void: delayed.append({"t": t, "fn": fn, "ctx": fx_ctx})
func ring(x: float, y: float, r: float, c, life := .35) -> void:
	FX.append(_crit_fx({"type": "ring", "x": x, "y": y, "x2": 0.0, "y2": 0.0, "r": r, "c": Color(c), "w": 4.0, "life": life, "t": life}))
func line(x: float, y: float, x2: float, y2: float, c, w := 3.0, life := .25) -> void:
	FX.append(_crit_fx({"type": "line", "x": x, "y": y, "x2": x2, "y2": y2, "r": 0.0, "c": Color(c), "w": w, "life": life, "t": life}))
## Only what is drawn in the cast's own colour wears it (not the white flash of a freeze, say).
func _crit_fx(f: Dictionary) -> Dictionary:
	if int(fx_ctx.get("tier", 0)) > 0 and (f.c as Color).is_equal_approx(Color(MagicData.ELEMENTS[fx_ctx.el].c)):
		f.tier = fx_ctx.tier
		f.el = fx_ctx.el
	return f
func txt(x: float, y: float, s: String, c, big := false, secs := 0.0, tier := 0) -> void:
	TX.append({"x": x, "y": y, "s": s, "c": Color(c), "t": secs if secs > 0 else 1.3 if big else .8 + .15 * mini(tier, 3), "big": big, "tier": tier})


## Living creatures within r of (x, y) (touching counts).
func enemies_near(x: float, y: float, r: float) -> Array:
	var s := Storeys.yours_now() if Storeys.on() else 0
	return E.filter(func(e): return e.hp > 0 and Hits.touch(e, x, y, r) and Storeys.reaches(s, e))


func nearest_enemy(x: float, y: float, r: float, skip: Array = []) -> Enemy:
	var best: Enemy = null
	var bd := r
	for e in E:
		if e.hp <= 0 or e.sunk or skip.has(e) or (Storeys.on() and not Storeys.reaches(Storeys.yours_now(), e)): continue
		var d := Vector2(e.x - x, e.y - y).length()
		if d < bd:
			bd = d
			best = e
	return best


## Is the point inside a line segment of half-width hw? Returns distance along it, or -1.
func on_segment(px: float, py: float, x: float, y: float, x2: float, y2: float, hw: float) -> float:
	var dx := x2 - x
	var dy := y2 - y
	var L := Vector2(dx, dy).length()
	if L == 0: L = 1
	var ux := dx / L
	var uy := dy / L
	var t := (px - x) * ux + (py - y) * uy
	var d := absf(-(px - x) * uy + (py - y) * ux)
	return t if t >= 0 and t <= L and d <= hw else -1.0


## Is the point (with radius r) inside the raised shield's arc in front of you?
func shield_covers(x: float, y: float, r := 0.0) -> bool:
	return Shields.stops(Vector2(x, y), r)


## Does it cover you from something that comes from there?
func shield_faces(x: float, y: float) -> bool: return Shields.stops(Vector2(x, y))


## End of a frame: run what is due, fade effects and text (the end of update() in game.ts).
func tick_effects(dt: float) -> void:
	for d in delayed: d.t -= dt
	var due := delayed.filter(func(d): return d.t <= 0)
	delayed = delayed.filter(func(d): return d.t > 0)
	for d in due:
		fx_ctx = d.get("ctx", {})
		d.fn.call()
	fx_ctx = {}
	for f in FX: f.t -= dt
	FX = FX.filter(func(f): return f.t > 0)
	for t in TX:
		t.t -= dt
		t.y -= 24 * dt
	TX = TX.filter(func(t): return t.t > 0)


func _process(dt: float) -> void:
	for t in toasts: t.t -= dt
	while not toasts.is_empty() and toasts[0].t <= 0: drop_toast()
	toasts = toasts.filter(func(t): return t.t > 0)
	for f in flights: f.age += dt
	while not flights.is_empty() and flights[0].age >= FLIGHT: flights.pop_front()
	banner.t = maxf(0.0, banner.t - dt)
	# a call waits for the zone's name to go, and stands still while the book or a menu is open
	if not calls.is_empty() and mode == "play" and banner.t < .5:
		var k: Dictionary = calls[0]
		k.t += dt
		if k.t > CALL_IN + k.hold + CALL_OUT: calls.pop_front()
	fade = maxf(0.0, fade - dt * 2.5)
	shake = maxf(0.0, shake - dt)

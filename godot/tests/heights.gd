extends RefCounted
## v0.68: heights inside one map. A test plateau (level 2) is laid over a dungeon floor, with a ramp of two squares up
## its south side. Cliffs stop you; at the edge you stop, and pushing on (or dashing) takes you over, with fall damage;
## creatures find the ramp, and a push throws them off; higher ground hits harder and reaches farther.
## Run one part alone: node tools/godot/test.mjs heights <part>

const PARTS := ["cliff", "edge", "dash", "ramp", "push", "chase", "high", "diag", "shore", "round", "maps"]
const W := 30
const H := 21
## the plateau: squares x 8..17, y 4..12 at level 2; the ramp at (12, 14) and (12, 13), going up north
const TOP := Rect2i(8, 4, 10, 9)
var t
var main
var P: Player


func run(runner) -> void:
	t = runner
	main = t.main
	var only := Array(OS.get_cmdline_user_args()).filter(func(a): return a in PARTS)
	for part in PARTS:
		if only.is_empty() or only.has(part):
			print("   -- %s" % part)
			await _setup()
			await call("_" + part)
	main.world.test_input = {}


func _setup() -> void:
	await t.from_save("mid", "deep2", Vector2(600, 860), {})
	for e in Run.E: e.hp = 0
	await t.step(2)
	var cells := []
	for y in H:
		for x in W: cells.append(2 if TOP.has_point(Vector2i(x, y)) else 0)
	cells[13 * W + 12] = 1
	main.world.zone.map.heights = {"w": W, "h": H, "cells": cells, "ramps": [[12, 14, 0, -1], [12, 13, 0, -1]], "diag": {"8,4": [0, 0]}}
	P = main.world.player
	P.hp = P.max
	main.world.zone.queue_redraw()


func _at(cx: float, cy: float) -> Vector2: return Vector2(cx, cy) * Heights.TILE


func _walk(dir: Vector2, frames: int) -> void:
	main.world.test_input = {"move": dir}
	await t.step(frames)
	main.world.test_input = {}


func _cliff() -> void:
	P.position = _at(6.5, 8.5)
	await _walk(Vector2(1, 0), 50)
	t.check(Heights.level(main.world.zone, P.position) == 0.0 and P.position.x < 8 * 48, "a cliff stops you from below")
	t.check(Heights.level(main.world.zone, P.position + Vector2(10, 0)) == 0.0, "right at its foot")


func _edge() -> void:
	P.position = _at(10.5, 8.5)
	var hp := P.hp
	await _walk(Vector2(-1, 0), 12)
	t.check(Heights.level(main.world.zone, P.position) == 2.0, "walking to an edge, you stop there")
	await _walk(Vector2(-1, 0), 60)
	t.check(Heights.level(main.world.zone, P.position) == 0.0, "pushing on, you jump down")
	t.near(hp - P.hp, P.max * HeightData.FALL[2], P.max * .03, "and a fall of two levels hurts")
	await t.shot("v068-fall.png")


func _dash() -> void:
	P.position = _at(9.0, 8.5)
	P.dash_cd = 0
	var hp := P.hp
	main.world.test_input = {"move": Vector2(-1, 0), "dash": true}
	await t.step(8)
	main.world.test_input = {}
	await t.step(10)
	t.check(Heights.level(main.world.zone, P.position) == 0.0, "a dash takes you over the edge at once")
	t.check(hp - P.hp > P.max * .1, "and the fall still hurts")


func _ramp() -> void:
	P.position = _at(12.5, 16.5)
	await _walk(Vector2(0, -1), 70)
	t.check(Heights.level(main.world.zone, P.position) == 2.0, "up the ramp onto the plateau")
	t.check(P.hp >= P.max - 1, "without a scratch")


func _push() -> void:
	P.position = _at(13.5, 8.5)
	var e := Enemy.make("pebble", _at(9.0, 8.5), 4, "normal")
	main.world.add_creature(e)
	await t.step(1)
	var hp0 := e.hp
	Combat.shove(e, -900, 0)
	await t.step(30)
	t.check(Heights.level(main.world.zone, e.position) == 0.0, "a push throws a creature off the edge")
	t.check(e.hp < hp0 and e.stun > 0, "the fall hurts it and stuns it")


func _chase() -> void:
	P.position = _at(12.5, 6.5)
	var e := Enemy.make("pebble", _at(5.5, 16.5), 4, "normal")
	main.world.add_creature(e)
	e.aggro = true
	for i in 40:
		P.position = _at(12.5, 6.5)
		await t.step(10)
		if Heights.level(main.world.zone, e.position) >= 2.0: break
	t.check(Heights.level(main.world.zone, e.position) >= 2.0, "a creature below finds the ramp up to you")
	await t.shot("v068-chase.png")


func _high() -> void:
	var z: Zone = main.world.zone
	t.near(Heights.adv(2.0, 0.0), 1.0 + 2 * HeightData.DMG, .001, "two levels above: harder blows")
	t.near(Heights.adv(0.0, 2.0), 1.0, .001, "from below: no bonus, no penalty")
	t.near(Heights.reach(z, _at(10, 8), _at(5, 8)), 2 * HeightData.RANGE, .001, "and farther reach down from the plateau")
	P.position = _at(10.5, 8.5)
	var e := Enemy.make("pebble", _at(5.5, 8.5), 4, "normal")
	main.world.add_creature(e)
	e.max = 10000
	e.hp = 10000
	await t.step(1)
	Combat.hit_enemy(e, 100, "fire", _mods(), {"no_proc": true, "no_status": true})
	var high := 10000 - e.hp
	P.position = _at(5.5, 12.5)
	e.hp = 10000
	Combat.hit_enemy(e, 100, "fire", _mods(), {"no_proc": true, "no_status": true})
	var flat := 10000 - e.hp
	t.check(high > flat * 1.2, "a blow from the plateau lands harder (%d against %d)" % [high, flat])


func _mods() -> Dictionary:
	var m := Rules.mods_for("fire", "orb")
	m.crit = -10.0
	return m


## The two zones with terraces (from the Cartographer's 'el' and 'ck'): the keep on its crag, the tower on the rise.
func _maps() -> void:
	await t.from_save("mid", "gallows", Vector2(1440, 1500), {})
	await t.step(5)
	var z: Zone = main.world.zone
	t.check(Heights.has(z), "Gallows Crag has heights")
	t.check(Heights.level(z, Vector2(1405, 1879)) >= 2.0, "the keep stands on the top terrace")
	t.check(Heights.level(z, Vector2(1152, 90)) == 0.0, "the way in from the reeds is on the ground")
	await t.shot("v068-gallows.png")
	await t.from_save("mid", "rise", Vector2(1632, 900), {})
	await t.step(5)
	z = main.world.zone
	t.check(Heights.has(z) and Heights.level(z, Vector2(1632, 720)) >= 2.0, "the Sunward Tower stands on the top of the rise")
	await t.shot("v068-rise.png")


## v0.68.1: a half square on the plateau's north-west corner. Its corner triangle is down below, and you meet the cliff
## on the diagonal line, not at the edge of the square.
func _diag() -> void:
	var z: Zone = main.world.zone
	t.check(Heights.level(z, _at(8.2, 4.2)) == 0.0 and Heights.level(z, _at(8.8, 4.8)) == 2.0, "a half square: its corner is down, the rest up")
	P.position = _at(8.15, 4.3)
	await _walk(Vector2(1, 0), 40)
	t.check(Heights.level(z, P.position) == 0.0, "walking into the diagonal from below, the cliff stops you")
	t.check(P.position.x > 8 * 48 + 4, "on the diagonal line, past the square's edge (%.1f squares)" % (P.position.x / 48))


## v0.68.1: a diagonal shore (a low triangle, as water): you stop on the line you see.
func _shore() -> void:
	var z: Zone = main.world.zone
	z.map.erase("heights")
	z.add_tri([600.0, 600.0, 700.0, 600.0, 600.0, 700.0, 1])
	await t.step(2)
	P.position = Vector2(690, 690)
	await _walk(Vector2(-1, -1).normalized(), 60)
	var s := P.position.x + P.position.y
	t.check(s > 1300 and s < 1345, "a diagonal shore stops you on its line (x + y = %d)" % s)
	t.check(P.position.x < 690, "well inside the square it cuts")


## A round hill, as the capital's: its middle at square (18, 9), a level inside 7 squares and another inside 3; stairs come up at an angle.
func _round() -> void:
	var z: Zone = main.world.zone
	var c := _at(18, 9)
	var way := Vector2.from_angle(deg_to_rad(150))
	z.map.heights = {"w": W, "h": H, "c": [c.x, c.y], "rings": [7 * 48.0, 3 * 48.0], "ways": [[c.x + way.x * 10 * 48, c.y + way.y * 10 * 48, c.x + way.x * 7 * 48, c.y + way.y * 7 * 48, 110.0]]}
	P.position = c + Vector2(-9.0 * 48, 0)
	await _walk(Vector2.RIGHT, 60)
	t.check(Heights.level(z, P.position) == 0.0 and absf(P.position.distance_to(c) - 7 * 48 - P.r) < 6, "a round wall stops you from below, right at its foot")
	var was := P.position
	await _walk(Vector2(.6, .8), 40)
	t.check(Heights.level(z, P.position) == 0.0 and P.position.distance_to(was) > 60 and absf(P.position.distance_to(c) - 7 * 48 - P.r) < 8, "and you slide along it (%d units)" % P.position.distance_to(was))
	P.position = c + way * 11 * 48
	await _walk(-way, 100)
	t.check(Heights.level(z, P.position) == 1.0, "its stairs take you up at any angle")
	P.position = c + Vector2(-5 * 48, 0)
	await _walk(Vector2.LEFT, 20)
	t.check(Heights.level(z, P.position) == 1.0, "at the edge above, you stop")
	await _walk(Vector2.LEFT, 60)
	t.check(Heights.level(z, P.position) == 0.0, "and pushing on, you jump down")

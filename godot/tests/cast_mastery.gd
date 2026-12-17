extends RefCounted
## Casting teaches only in a fight (v0.54.8): with no creature that has noticed you, a cast teaches nothing; once one
## has, it does; two seconds after the last one is gone, it stops again. Closes "stand in a cleared corner and shoot".

var t
var main


func run(runner) -> void:
	t = runner
	main = t.main
	await t.from_save("mid", "cinder")
	await t.step(30)
	var world = main.world
	var P := Run.P
	Run.E.clear()
	await t.step(160)
	var el: String = Save.d.slots[0].el
	var before: float = Save.d.xp[el]
	Run.cds[0] = 0
	Spells.cast_slot(0, P.position.x, P.position.y - 200)
	await t.step(2)
	t.check(Run.fight == 0.0 and absf(Save.d.xp[el] - before) < .001, "no fight: a cast teaches nothing")

	var e: Enemy = world.add_creature(Enemy.make("pebble", P.position + Vector2(220, 0), 3))
	await t.step(2)
	t.check(Run.fight > 0, "a creature notices you: the fight is on")
	before = Save.d.xp[el]
	Run.cds[0] = 0
	Spells.cast_slot(0, P.position.x, P.position.y - 200)
	await t.step(2)
	t.check(Save.d.xp[el] > before, "in a fight a cast teaches")

	Run.E.erase(e)
	e.queue_free()
	await t.step(60)
	t.check(Run.fight > 0, "the fight lingers for a moment after the last creature")
	await t.step(80)
	t.check(Run.fight == 0.0, "two seconds later it is over")
	before = Save.d.xp[el]
	Run.cds[0] = 0
	Spells.cast_slot(0, P.position.x, P.position.y - 200)
	await t.step(2)
	t.check(absf(Save.d.xp[el] - before) < .001, "and casting teaches nothing again")

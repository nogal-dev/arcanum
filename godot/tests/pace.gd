extends RefCounted
## How long a frame takes, zone by zone, with their creatures and without (for looking; nothing is checked).
func run(t) -> void:
	for z in [["crag", Vector2(2400, 1440)], ["crag", Vector2(2830, 3550)], ["crag", Vector2(3360, 5500)], ["crag", Vector2(5808, 9240)], ["gale", Vector2(900, 1150)], ["marsh", Vector2(4704, 3600)], ["marsh", Vector2(2000, 5200)], ["quarry", Vector2(5088, 7008)], ["quarry", Vector2(1680, 5680)], ["quarry", Vector2(5088, 2900)]]:
		await t.from_save("mid", z[0], z[1], {})
		await t.step(60)
		for quiet in [false, true]:
			var n: int = Run.E.size()
			if quiet:
				for e in Run.E: e.hp = 0
				await t.step(60)
			var all := []
			for i in 200:
				var a := Time.get_ticks_usec()
				await t.get_tree().process_frame
				Run.P.hp = Run.P.max
				all.append((Time.get_ticks_usec() - a) / 1000.0)
			all.sort()
			print("      %s %s, %d creatures: middle %.1f ms, one in twenty over %.1f" % [z[0], z[1], 0 if quiet else n, all[100], all[190]])
	t.check(true, "looked")

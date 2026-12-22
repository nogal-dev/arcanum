extends RefCounted
## Held spells with the real button held (v0.76): the beam and the channel reach out and wear their critical tier.

var t


func run(runner) -> void:
	t = runner
	await t.from_save("late", "quarry", Vector2(2700, 1850))
	t.main.debug._clear()
	Run.banner.t = 0.0
	for form in ["beam", "channel"]:
		for tier in [0, 2, 3]:
			Save.d.slots[0] = {"el": "fire", "form": form}
			Rules.invalidate()
			Combat.force_tier = tier
			Run.calls = []
			Run.P.mana = Run.P.max_mana
			Input.action_press("cast_1")
			await t.step(45)
			t.check(Run.chan[0].on and Run.chan[0].held > .5, "%s held: %.2f s, reach %.0f" % [form, Run.chan[0].held, Run.chan[0].get("reach", 0.0)])
			t.check(int(Run.chan[0].get("tier", -1)) == tier, "%s wears tier %d" % [form, tier])
			await t.shot("held-%s-%d.png" % [form, tier])
			Input.action_release("cast_1")
			await t.step(30)
	Combat.force_tier = -1

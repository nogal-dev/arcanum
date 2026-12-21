extends RefCounted
## The critical tiers on every element's ball (v0.76): a sheet to choose from, then the real thing in play.

var t


## Keeps a held spell held while the pictures are taken.
class Holder extends Node:
	var aim := Vector2.ZERO

	func _process(dt: float) -> void: Spells.hold_slot(0, dt, aim.x, aim.y)


class Sheet extends Node2D:
	var title := ""
	var els: Array = []

	func _process(_dt: float) -> void: queue_redraw()

	func _draw() -> void:
		draw_rect(Rect2(0, 0, 960, 600), Color("#3a3f35"))
		Look.wtext(self, Look.BODY_BOLD, 13, title, Vector2(480, 575), Color("#ffd76a"), 3)
		draw_set_transform(Vector2(0, 0), 0, Vector2.ONE)
		var names := ["normal", "critical", "overcrit", "double overcrit"]
		for j in 4: Look.wtext(self, Look.BODY_BOLD, 13, names[j], Vector2(170 + j * 200, 26), Color.WHITE, 3)
		for i in els.size():
			var y := 90 + i * 100
			Look.wtext(self, Look.BODY_BOLD, 13, els[i], Vector2(50, y), Color.WHITE, 3)
			# twice the size seen in play (a ball is about 9 units at the game's zoom), and at play size beside it
			for j in 4:
				draw_set_transform(Vector2(170 + j * 200, y), 0, Vector2.ONE * 2)
				Effects.ball(self, Vector2.ZERO, 9.0, els[i], j, Run.time + i)
				draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
				Effects.ball(self, Vector2(250 + j * 200, y), 7.2, els[i], j, Run.time + i)


func run(runner) -> void:
	t = runner
	await t.from_save("late", "quarry", Vector2(2700, 1850))
	Run.banner.t = 0.0
	var all := ["fire", "earth", "water", "wind", "steel", "plant", "frost", "lightning", "steam", "sand"]
	for v in [["A: the same sparks for every element", false, "crit-a1.png", all.slice(0, 5)], ["A: the same sparks for every element", false, "crit-a2.png", all.slice(5)],
			["B: sparks in each element's shape", true, "crit-b1.png", all.slice(0, 5)], ["B: sparks in each element's shape", true, "crit-b2.png", all.slice(5)]]:
		Effects.motes = v[1]
		var layer := CanvasLayer.new()
		layer.layer = 90
		var sh := Sheet.new()
		sh.title = v[0]
		sh.els = v[3]
		layer.add_child(sh)
		Run.P.get_tree().root.add_child(layer)
		await t.step(20)
		await t.shot(v[2])
		layer.free()
	Effects.motes = true
	t.check(true, "sheets drawn")
	# every form in play, fire and frost, at each tier
	var panel: DebugPanel = t.main.debug
	var P: Player = t.player()
	for el in OS.get_environment("CRIT_ELS").split(",") if OS.get_environment("CRIT_ELS") != "" else ["fire", "frost", "lightning"]:
		for form in ["lance", "nova", "chain", "wave", "trap", "beam", "channel", "aura", "orbit", "shield"]:
			for tier in [0, 2, 3]:
				panel._clear()
				for k in ["PR", "ZN", "FX", "TR", "WV", "TX", "orbs"]: Run.get(k).clear()
				Run.calls = []
				Run.shield.t = 0.0
				for i in 4: panel._spawn("normal")
				await t.step(1)
				var foes := Run.E.filter(func(x): return x.trouble == "")
				for i in foes.size():
					foes[i].position = P.position + Vector2(120 + i * 45, -40 + (i % 2) * 80)
					foes[i].max = 99999.0
					foes[i].hp = 99999.0
				Save.d.slots[0] = {"el": el, "form": form}
				Combat.force_tier = tier
				Run.cds[0] = 0
				P.mana = P.max_mana
				var aim: Vector2 = P.position + Vector2(200, 0)
				var holder: Holder = null
				if MagicData.HELD.has(form):
					holder = Holder.new()
					holder.aim = aim
					P.get_tree().root.add_child(holder)
					await t.step(40)
				else:
					Spells.cast_slot(0, aim.x, aim.y)
					await t.step(8 if form in ["lance", "nova", "chain", "wave", "shield"] else 30)
				await t.shot("forms/%s-%s-%d.png" % [el, form, tier])
				if holder:
					holder.free()
					Spells.release(0)
				await t.step(30)
	Combat.force_tier = -1

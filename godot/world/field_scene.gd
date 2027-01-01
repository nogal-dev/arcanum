class_name FieldScene
extends EndingScene
## Wenna's dry field on the Cinder Road (v0.205), with an ending for each element. The water left in its furrows never stops, the old pump is iron and stops your feet, and
## the life you draw out of the plants runs to your hands wherever you stand.

var _drops: Drops
var _pump: StaticBody2D


func _init() -> void: q = FieldData.SCENE


func setup(d: Dictionary) -> void:
	super(d)
	_drops = Drops.new()
	_drops.cols.assign(FieldData.DRAWN.cols)
	_drops.z_index = 5
	_drops.z_as_relative = false
	add_child(_drops)


func _goes(from: float, until: float) -> void:
	if _look == "absorber": _drops.fall(from, until)


func _process(dt: float) -> void:
	super(dt)
	var there := visible and _look == "acero" and _film == null
	if there == (_pump != null): return
	if _pump != null:
		_pump.queue_free()
		_pump = null
		return
	_pump = StaticBody2D.new()
	_pump.collision_mask = 0
	_pump.collision_layer = Zone.L_WALK
	var s := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = FieldData.PUMP_R * FieldData.PX
	s.shape = c
	s.position = FieldData.PUMP * FieldData.PX
	_pump.add_child(s)
	add_child(_pump)


func _alive(e: String) -> void:
	var list: Array = info(e).loops
	for i in list.size():
		var s := _loop("%s-live-%d" % [e, i], Vector2(list[i][0], list[i][1]) - q.mid, 1, Vector2i(int(list[i][2]), int(list[i][3])))
		move_child(s, _bits[0].get_index() + 1)      # (on the ground and under the plants)


class Drops extends CartScene.Drops:
	func fall(from: float, to: float, _how := {}) -> void:
		var D := FieldData.DRAWN
		if from > D.until: return
		_owed += (to - from) * 70
		while _owed >= 1:
			_owed -= 1
			# from where they are losing it: it begins at the near corner and goes across
			var p := Vector2(randf_range(-1, 1) * D.half, D.rows.pick_random())
			if absf(from - .9 - .34 * Vector2(p.x + 2, p.y - 2).length()) > .8: continue
			list.append({"from": (p + Vector2.from_angle(randf() * TAU) * D.wide) * FieldData.PX, "t": 0.0, "side": randf_range(-.5, .5), "r": randf_range(.02, .045) * FieldData.PX})

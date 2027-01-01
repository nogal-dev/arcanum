class_name WellScene
extends EndingScene
## The frozen well of Rimewater (v0.204), with an ending for each element. Its water and the ember that floats in it never keep still, and what you draw out of it,
## ice or water, runs to your hands wherever you stand.

var _drops: Drops


func _init() -> void: q = WellData.SCENE


func setup(d: Dictionary) -> void:
	super(d)
	_drops = Drops.new()
	_drops.z_index = 5
	_drops.z_as_relative = false
	add_child(_drops)


func _lost(st: Dictionary) -> String: return "reventado" if st.get("look", "") == "overdone" and st.get("by", "") == "earth" else super(st)


func _goes(from: float, until: float) -> void:
	if WellData.DRAWN.has(_look): _drops.fall(from, until, WellData.DRAWN[_look])


func _alive(e: String) -> void:
	_loop(e + "-live", Vector2.ZERO, 1)
	if e != "fuego": return
	for s in _bits: if s.z_index == 5 and s.texture.resource_path.ends_with("-over.webp"): s.visible = false
	_loop("fuego-flame", WellData.FLAME, 3)


class Drops extends CartScene.Drops:
	func fall(from: float, to: float, how: Dictionary = {}) -> void:
		if from > how.until: return
		cols = how.cols
		_owed += (to - from) * 55
		while _owed >= 1:
			_owed -= 1
			var p: Vector2 = how.holes.pick_random() + Vector2.from_angle(randf() * TAU) * randf() * how.wide
			list.append({"from": p * WellData.PX, "t": 0.0, "side": randf_range(-.5, .5), "r": randf_range(.02, .048) * WellData.PX})

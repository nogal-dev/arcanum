class_name TroubleScene
extends Node2D
## A trouble that is a whole little scene rather than a building: what SlideScene (the rockslide), CartScene and EndingScene (the well, the field, the fog) share.

var def: Dictionary
## What magic leaves on its loose pieces, and how it shakes them (MagicMarks): their places are the scene's, so it adds the shake to them.
var _marks: HitMarks


func setup(d: Dictionary) -> void: def = d


## A spell reached it: on to the first piece that way, or toward its middle if that way there is none.
func struck(el: String, at: Vector2, way: Vector2) -> void:
	if _marks == null: return
	for d: Vector2 in [way.normalized(), at.direction_to(global_position)]:
		for i in 40:
			if d == Vector2.ZERO or _marks.at(at + d * 6 * i) == null: continue
			_marks.hit(el, at + d * 6 * maxi(0, i - 1), d)
			return

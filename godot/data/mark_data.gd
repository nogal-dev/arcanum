class_name MarkData
extends RefCounted
## What magic leaves on solid things (world/magic_marks.gd): whose rocks are whose, and the pieces of the troubles that take marks.

## Each zone's sheet of rocks (assets/rocks).
const SHEET := {"quarry": "quarry", "marsh": "marsh", "cinder": "ash", "crag": "crag", "rime": "rime", "gale": "gale"}
## The pieces of a trouble's scene that take them (by how their names begin), whether they are stone, and how heavy (above 1, it moves less).
const SCENES := {
	"rockslide": {},      # (every stone of it: world/slide_scene.gd)
	"cartmud": {"pieces": ["cart"], "stone": false, "heavy": 2.2},
}

class_name MarkData
extends RefCounted
## What magic leaves on solid things (world/magic_marks.gd): whose rocks are whose, and the pieces of the troubles that take marks.

## Each zone's sheet of rocks (assets/rocks).
const SHEET := {"quarry": "quarry", "marsh": "marsh", "cinder": "ash", "crag": "crag", "rime": "rime", "gale": "gale"}
## Which way the faces of a piece look, if it has them.
const FACES := "res://assets/rocks/slide-%s-faces.png"
## The pieces of a trouble's scene that take them (by how their names begin), whether they are stone, and how heavy (above 1, it moves less).
const SCENES := {
	"rockslide": {"pieces": ["rock", "wall"], "stone": true, "heavy": 1.0},
	"cartmud": {"pieces": ["cart"], "stone": false, "heavy": 2.2},
}

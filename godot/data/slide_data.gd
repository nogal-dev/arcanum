class_name SlideData
extends RefCounted
## Dunstan's rockslide as the Cartographer draws it (v0.202; world/slide_scene.gd): which ending each element has, where each one can be left halfway, and how
## what it was worse for comes off. The pictures are assets/slide, by tools/carto/slide.cjs.

const PX := 96.0                              # pixels a square, in the sheets
const MID := Vector2(4.72, 3.35)              # the middle of the road, in squares from their corner
const SIZE := Vector2(9.2, 7.02)
const LEAN := -.13                            # how the road leans

## What clears it, by element; drawn out (absorbed) it is "absorber".
const CLEAR := {"earth": "tierra", "steel": "acero", "lightning": "rayo", "plant": "planta", "sand": "arena", "fire": "fuego", "frost": "hielo", "water": "lodo", "steam": "lodo"}
## And what makes it worse: after this much harm of theirs, there is more on the road than before. Lost by itself, it is "cae".
const WORSE := {"water": "agua", "wind": "viento", "steam": "vapor"}
const WORSE_AT := 10.0
## Seconds of each ending where it can wait, shared out over the way: before the road is open, and nothing in the air. Who is not here waits at the beginning.
const WAITS := {"tierra": [.87, 1.33, 1.6], "rayo": [.47], "planta": [.5, .93, 1.4], "acero": [.6, 1.2, 1.57], "arena": [.47, .93, 1.17], "fuego": [.9, 1.3, 1.67], "hielo": [.5, .83, 1.17], "absorber": [.57]}
## What an element shows, and until which second, when another conjuring may go on from it (PairData.begun): the stones white with frost, and red-hot.
const BEGUN := {"frost": ["escarcha", 2.1], "fire": ["fuego", 1.27]}
## The endings that have in them what the water had brought down.
const HAS_MUD := ["agua-planta"]
## The ice doesn't last: once it is gone, the stones of the middle had been carted off.
const AFTER := {"hielo": "absorber"}

const FADE := .35            # seconds from one drawing to another that doesn't come from it
const STIR := 9.0            # drawings a second, while it waits
const CLIMB := .5            # how fast you go over the stones
const CRUMB := [1.6, 4.2]    # every how long a pebble comes down, while it has not settled

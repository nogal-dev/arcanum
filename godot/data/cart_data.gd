class_name CartData
extends RefCounted
## Corbin's cart as the Cartographer draws it (v0.203; world/cart_scene.gd): which ending each element has, where each one can be left halfway, and the way it
## goes once it is out. The pictures are assets/cart, by tools/carto/cart.cjs. Places are squares from the middle of the mud.

const PX := 96.0                              # pixels a square, in the sheets
const MID := Vector2(4.6, 3.7)                # the middle of the mud, in squares from their corner
const SIZE := Vector2(10.8, 8.4)
const LEAN := PI / 6                          # how the road leans there

## What gets it out, by element; drawn out (the water, absorbed) it is "absorber".
const CLEAR := {"earth": "tierra", "steel": "acero", "plant": "planta", "sand": "arena", "frost": "hielo", "fire": "fuego", "wind": "viento"}
## And what sinks it. By itself it goes down in LEVELS steps, and lost that way it is "hundido"; struck too hard by lightning, "quemado".
const WORSE := {"water": "agua", "steam": "vapor", "lightning": "rayo"}
const LEVELS := 9
const AFTER := {"hielo": "blando", "agua-hielo": "blando", "hielo-planta": "blando"}            # the ice melts: soft mud again, with the ruts
## How much it must have been helped (or harmed) since the last time that changed, for it to show.
const TURN := {"help": 4.0, "harm": 8.0}
## Seconds of each ending where it can wait, before the cart moves and with nothing in the air. Who is not here waits at the beginning.
const WAITS := {"tierra": [.6, 1.0, 1.4], "acero": [.6, 1.1, 1.55], "planta": [.5, .95], "hielo": [.5, .9, 1.3], "arena": [.5, 1.0, 1.5], "fuego": [.7, 1.4, 2.1], "absorber": [.8, 1.4, 2.0]}
## From where each of the bad ones goes down with the bar.
const SINKS := {"agua": 1.4, "vapor": 1.6, "rayo": 1.6}

const FADE := .35            # seconds from one drawing to another that doesn't come from it
const STIR := 9.0            # drawings a second, while it waits
## The way out: the planks that begin where the road bends, to the village on stilts; the mule goes along them and the cart after her.
const ROAD: Array[Vector2] = [Vector2(4.15, 2.22), Vector2(6.2, 3.85), Vector2(8.25, 5.58), Vector2(10.3, 7.3), Vector2(12.35, 9.05), Vector2(14.35, 10.8), Vector2(16.35, 12.6), Vector2(18.25, 14.5), Vector2(20.2, 16.5), Vector2(22.0, 18.6)]
const SHAFT := 2.05          # from the cart's middle to the mule's
const PACE := {"fuego": 2.9, "viento": 1.75}      # squares a second as it leaves the mud, and then
const ROLLS := 2.45
const TROTS := 4.6           # the mule by herself
const GONE := [17.0, 19.0]   # squares along the road: it begins to be lost from sight, and is
const SEEN := 7.5            # until here you watch them go, before the book opens
const TURN_ROUND := .35      # seconds it takes her to turn and be put to the cart again
const CALLED := 7.0          # from how far she comes back when she had bolted
const LOOSE := 1.6           # seconds after the cart is lost: Corbin cuts her loose

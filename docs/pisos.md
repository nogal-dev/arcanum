# Floors in the same map

**In the game since v0.114:** eleven of the capital's houses, turned to any angle (`capital-acabado.md`; `world/homes.gd`). What follows is the trial it came from (23 December): a house with a ground floor, an upper floor and a terrace, all in one map, with nothing to load between them. The owner's idea: in a small house it is odd to load another scene to go upstairs, and odder still when you can reach the upper floor from a roof. It is stand-in art, put together from the Cartographer's present pieces. **Nothing in the real maps uses it yet.**

Try it: F1, "A house with two floors", with four starts (from the street, from the bedroom, from the terrace, with a creature after you).

## How it works

- **A storey is a number on every body** (`Body.storey`: 0 is the street and the ground floor). Each storey has physics layers of its own, so walls and furniture count only for whoever is on that floor. `world/storeys.gd` holds it all.
- **Stairs are ground you walk on**, slower, with the way in only by the foot and the top. Half way up, the floor above appears, all at once: stopping on a step never leaves it a ghost.
- **What you see** is the floor you are on. Below you, the street stays, darker. From the street, a house shows its roof, and a terrace shows as what it is, with its people.
- **A terrace** is a floor with no roof. You leave it by its steps, by the door into the bedroom, or over the parapet: push on it for a moment, or dash. A flowerpot in the way is no reason not to.
- **Magic goes down, never up.** From a terrace it falls to the street; indoors it stays on its floor.
- **Creatures** that are after you take the stairs. They don't attack from another floor.
- **People and doors** belong to a floor: you only talk to, or open, what is on yours.
- The floor you were on is saved.

## What it lacks

- (Done in v0.114: things you conjure and what you leave on the ground know their floor.)
- Marks on the ground left on another floor are not hidden.
- No aiming up from the street at a terrace.
- No chests upstairs, and nothing to grab but the rocks you make.
- Creatures don't open doors, here or anywhere.
- (Three floors: the bell tower, v0.114.)

## Where it goes

- **Small houses with two floors** (the owner's idea, 23 December): like this one, never another map.
- **Big buildings** (proposed; the owner leans the same way): their gate still leads to a map of their own, but inside it the floors are joined, without a cut. The Wheel and the adventurers' guild would be born so, with a gallery from which you see the people below. The tower, the catacombs and the glassworks would lose their fade.
- **Loading stays** for what really is another place: dungeons, the sewer, big cellars.

## What we ask of the Cartographer

The request is `para-cartografo-pisos-y-escaleras.md`, in its folder (sent on 24 December; answered there: the hole in a floor comes transparent, with nothing of the floor below nor any shadow in it, and a stone floor gets a thin stone parapet, a wooden one a wooden railing), with a sheet: `pisos-pedido.jpg`. Looking through it first (v1025) showed that most of the drawing exists:

- **Its raised floors (`hf`) are our gallery and our balcony:** boards, dark edge, wooden railing with posts. Missing: that edge on the upper floor of a house, a layer of its own, a railing that opens only at the head of the stair, and its solids.
- **`strip('stairs')`** reads better than the wooden stair the trial uses, straight and in an arc. Missing: one square wide with its rails (it takes 1.3), rails by side, and landings at corners.
- **No second drawing of a stair seen from above:** it is the same one, through the hole, and we darken it.
- Also asked for: a parapet that opens where a stair arrives, a spiral of 3 by 3, and the chimney breast on the floor above.

**Phase 1 is in (Cartographer v1031, 24 December): the edge of a floor above.** Its own document is `instructions/raised-floors-and-holes.md`, in its repository. What we use:

- **The edge of a hole or a raised floor** (`hf`) gets a wooden railing on wooden floors and a thin stone parapet on the rest; per square it can be chosen (`tp`: 'hw', 'hs' or 'hn' in the hole's `tc`).
- **It opens only at the head of a stair,** ladder or rope that reaches it, so the stair must be in the document even when we draw it apart.
- **`CARTO.render`:** `holes: 'clear'` (nothing seen through), `shadow: 'floor'`, and `layer: 'low' | 'high' | 'highShadow'`, which are the layers the game needs to put you under a gallery or on it.
- **`CARTO.solids(doc, {floor})`:** `raised` (each square's level), `rails` (lines, low) and `mouths` (where it is open and which way you leave).

**Phase 2 is in (Cartographer v1033, 24 December): the stair as a stroke.** `CARTO.strip('stairs', ...)`:

- **In:** `w` is the width of the treads (1 to 6), `width` the whole of it with its walls inside (1 to 6.5; it wins if both come). `walls: true | false | 'left' | 'right'`, looking up. `landings: false` takes the landings away.
- **Out:** `w` (clear way) and `width` (the whole; before v1033 it was the treads'). `flights: [{foot, head, w, steps, from, path}]` from the bottom up (`from`: treads below it), `landings: [{poly, step}]`, and `solids` only where there are walls, each with its `side` and its `flight` or `landing`.
- **In a map** `w` is still the treads', `ps` is 'walls' | 'left' | 'right' | 'open', and `ld: 0` takes the landings away. So the city's stairs (`city.py`) stay as they are.
- A landing comes by itself at each bend of 60 degrees or more. One square wide leaves .77 clear.

**Phase 3 is in (Cartographer v1034, 24 December): the terrace you walk out onto, the spiral and the chimney breast.** Tried with the trial house's documents put together whole, in `test/`, and all of it fits; the trial house in the game still has its old art.

- **A door onto a terrace** is drawn on the floor **above** the terrace's; a plain gap in the wall ('.'), up to 3 squares wide, counts as a door. `CARTO.roof(obj, doc).gaps`: `[{kind: 'door'|'stairs'|'ladder', x1, y1, x2, y2, out, keep}]` in squares of the map, `out` ('N', 'E', 'S', 'W') the way you leave the terrace, `keep` the square left clear of pots. Its solids come cut by them.
- **It needs the whole document,** with the floor above in `levels` and its walls, and so does drawing it (`layer: 'roof'`). `storeys.py` gives it a document with roofs only: to be changed when the houses are done.
- **The spiral of 3 by 3:** with `holes: 'clear'` the one seen from above is only its landing and railing, and the one on the floor below shows through and matches it. `CARTO.solids` gives `spirals`: `start` is always the foot, `end` the head, `turn` the way it goes climbing, seen from above; `rails` for what you can't cross. We darken it ourselves. Mind `out`: in `mouths` and `gaps` it is the way off the floor, in a spiral's `landing` the way off the stair, so they are opposite.
- **The chimney breast** comes by itself on the floors above a fireplace, solid and tall (`what: 'flue'`), .62 deep: keep beds and desks off that wall.
- **Floors above:** `','` is nothing at all; `'.'` draws the rock's hatching outside the walls.

Measures from the trial: 4 squares a floor (1.2 s at a walk; 3 to 5 will do), 0.74 squares free between rails (the mage takes 0.5), one free square at the foot and at the head.

## Files

`tools/carto/storeys.py` and `storeys.cjs` draw the trial (`python tools/carto/storeys.py <cartografo.html>`) into `godot/assets/storeys/` and `godot/zones/floors.json`. Test: `node tools/godot/test.mjs storeys` (parts: stairs, terrace, people, magic, chase, saved; `film` records a walk through it).

# Floors in the same map

A trial (23 December), not a version yet: a house with a ground floor, an upper floor and a terrace, all in one map, with nothing to load between them. The owner's idea: in a small house it is odd to load another scene to go upstairs, and odder still when you can reach the upper floor from a roof. It is stand-in art, put together from the Cartographer's present pieces. **Nothing in the real maps uses it yet.**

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

- Things you conjure (a campfire, a rock) have no floor.
- Marks on the ground left on another floor are not hidden.
- No aiming up from the street at a terrace.
- Nothing to grab, and no chests, upstairs.
- Creatures don't open doors, here or anywhere.
- Three floors or more: the code allows them, but nothing has tried it.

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

Measures from the trial: 4 squares a floor (1.2 s at a walk; 3 to 5 will do), 0.74 squares free between rails (the mage takes 0.5), one free square at the foot and at the head.

## Files

`tools/carto/storeys.py` and `storeys.cjs` draw the trial (`python tools/carto/storeys.py <cartografo.html>`) into `godot/assets/storeys/` and `godot/zones/floors.json`. Test: `node tools/godot/test.mjs storeys` (parts: stairs, terrace, people, magic, chase, saved; `film` records a walk through it).

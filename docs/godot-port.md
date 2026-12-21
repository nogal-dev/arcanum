# Porting Arcanum to Godot

Decided by the owner on 16 December: Arcanum moves from the browser (TypeScript and canvas) to **Godot 4**, starting now. The owner uses **Godot 4.7.2, standard build** (not .NET), so the project targets 4.7 and GDScript. The port is done in Claude Code. This file is the plan. Update it as steps finish, and record any changes to the plan here.

## Ground rules

- **The browser version is frozen at v0.48.** No new features there, only fixes for bugs that would also mislead the port. It stays in `src/` as the reference: when the Godot version and the browser version disagree, the browser version is right, unless the owner decides otherwise.
- **Port faithfully first, improve later.** A port step should play the same as the browser version, so any difference can be treated as a bug. Ideas noticed during the port (and there will be many, because Godot makes some things cheap) go into a list at the end of this file and become their own versions after parity. The one exception is when the browser's way only existed to work around the browser (the SVG taint, `file://` maps, the two builds): drop those.
- **Same repo, new folder.** The Godot project lives in `godot/` (with `project.godot` there). `maps/`, `tools/carto/`, `docs/`, `README.md` and `CLAUDE.md` stay where they are and serve both versions. `src/` is deleted only when the owner signs off parity.
- **Version numbers continue:** the first Godot version is v0.49. The version shown in the game comes from `application/config/version` in `project.godot`. Commit and push each version as before (`v0.49: ...`).
- **GDScript, with static types** (`var hp: float`, typed arrays, `class_name`). The owner's Godot is the standard build, which has no C#, so GDScript it is. Godot 4.7 may be newer than what Claude knows well: when unsure about an API, check the 4.7 docs instead of assuming an older 4.x behaviour.
- **Plan first still applies** per step: before each step, say what will be built and how it will be checked, and wait for the owner's okay.

## Keep the same units and numbers

Every number in the data tables (ranges, speeds, radii, `TRAVEL`, `FORM_BASE`, pack sizes, zone sizes) was tuned in game units. Keep them unchanged:

- **One game unit = one Godot pixel.** One Cartographer square is 48 units (`convert.py`'s `unit`); zone pictures are rendered at 64 px per square and drawn scaled by 48/64, as now.
- **Seconds stay seconds.** The browser clamps a frame to 0.05 s (`main.ts`). Run gameplay in `_physics_process` at 60 Hz; the clamp is no longer needed.
- **Angles stay in radians, with y pointing down**, which both systems already use.
- The camera, the visible area ("wider screens see more of the world") and the HUD scale (`hudScale`) are the things to re-match by eye.

If a number must change because Godot behaves differently, write it down here with the reason.

## How the code maps

| Browser | Godot |
|---|---|
| `src/data/*.ts` (magic, world, races, names, troubles, icons) | `godot/data/*.gd`: scripts holding `const` dictionaries and arrays, named and shaped like the TS tables, so the two can be compared line by line. Not `.tres` resources: plain text tables are easier to diff, review and edit with Claude. |
| `S`, the save (`state.ts`) | Autoload `Save` (`godot/core/save.gd`): the same fields, stored as JSON in `user://slot1.json` etc. Missing fields get defaults on load, as `loadSlot` does now. Browser saves are not carried over. |
| Mastery, levels, unlocks, choices, `charStat`, `raceFx`, `zoneLevels` (`state.ts`) | Autoload `Rules` (`godot/core/rules.gd`): pure functions over `Save` and the data. |
| `W`, the runtime world (`world.ts`) | The running scene: a `World` node holding the zone, the player, and groups `enemies`, `projectiles` and `ground_zones`. Things that are only state (cooldowns, the active trouble, the card being shown) live on an autoload `Run`. |
| Frame update (`game.ts`), keys and mouse (`main.ts`) | `Player` (`CharacterBody2D`) for movement, dash, ice and lava; an Input Map with actions, never raw keys, bound to both keyboard and mouse and a controller (see Controller). |
| Collisions (`solids.ts`) | Godot physics for walking: each zone's solids become `StaticBody2D` shapes, TALL on layers *walk + magic*, LOW on *walk* only, LAVA and ICE as `Area2D`. The player and creatures are `CharacterBody2D` with `move_and_slide`. Magic asks `blocksMagic` through a raycast or shape query on the *magic* layer. |
| Casting (`spells.ts`) | `godot/magic/`: one script per form (`ball.gd`, `lance.gd`, ...), with the element signatures read from the data tables as now. Hits keep the browser's own circle and line maths against the enemy list (it is tuned, and it is what makes parity checkable); projectiles are plain `Node2D`s, not physics bodies. |
| Damage, statuses, combos, control (`combat.ts`) | Autoload `Combat` with the same functions (`hit_enemy`, `deal`, `hit_player`, `apply_status`, `stun_e`, `freeze_e`, `root_e`, `shove`, `control`). The rule that control always goes through these stays. |
| Creatures (`enemies.ts`) | `Enemy` scene (`CharacterBody2D`), with behaviour and steering ported as-is, and telegraphs as child nodes. |
| Troubles (`troubles.ts`, `data/troubles.ts`) | `godot/troubles/`. Keep the stand-in creature in the enemy group for parity (every form reaches it for free); `Combat.hit_enemy` hands its hits to `trouble_hit`. |
| Drawing (`render.ts`) | Per-object `_draw()` on each node. Godot's `draw_*` calls match the canvas ones closely (`draw_circle`, `draw_arc`, `draw_polyline`, `draw_texture_rect`), so most effect code ports almost line by line. Particles, lights and shaders come after parity. |
| HTML menus and the grimoire (`ui.ts`, `index.html` CSS) | `Control` scenes with one shared `Theme`. This is the largest rewrite (see step 5). |
| Zone data (`src/data/maps/*.ts`, `*.webp`) | `godot/zones/<name>.json` plus `godot/assets/maps/<name>.webp`, loaded by one generic `Zone` scene. |
| `asset:`/`map:` strings, `build.mjs`, the two builds | Gone: Godot imports images itself. |

## Controller

The owner decided (16 December) that **playing with a controller is a goal**. It is built into the port from v0.49, not added at the end, because it shapes the input, aiming and menu code:

- **Actions, not keys.** Everything reads Input Map actions (`move_*`, `cast_1`..`cast_4`, `dash`, `interact`, `book`, `book_spells`...), each bound to keyboard and mouse and to a controller. No code checks a key or button directly.
- **Aim is its own abstraction.** One function gives the aim direction and point: with the mouse, towards the cursor (as now); with a controller, the right stick, falling back to the walking direction when it's idle. Forms that use a target point (nova, trap, aura placement) need a range for stick aim, and probably a light aim assist toward the nearest creature in a narrow cone. Design that with the owner in v0.50, because it changes how spells feel.
- **The last device used wins.** Track whether the player last used the mouse and keyboard or the controller. It decides the aim mode and which button prompts show (the mouse PNGs today, controller glyphs too). Prompts come from one table keyed by action and device.
- **Menus work with focus.** Every `Control` in the grimoire, the title screen and dialogue must be reachable with focus navigation (d-pad or stick, confirm, back, shoulder buttons to turn sections). Check it on each menu page in v0.53, not after.
- **Four slots on a controller:** the face or shoulder buttons map naturally to four spells, and held forms (channel, beam, shield) need buttons that can be held. Agree the default layout with the owner before v0.50.
- **Tests:** the test hooks can inject actions (`Input.action_press`) and a stick vector, so both devices are checked by the same scripts.

## English and Spanish from the first line

The owner decided the game ships in English and Spanish. Godot has translation built in, so it goes in from v0.49, not at the end:

- **Every player-facing string goes through `tr()`** (or a `Label` with auto-translate), keyed by its English text, from the first version. Translations live in `godot/i18n/strings.csv` (key, en, es), which Godot imports. A string that skips `tr()` is a bug, like a key read without an action.
- **Generated text uses templates, not glued fragments.** Deeds, villager memories, reward cards and "you helped Pell save his farmhouse by dousing the flames with water" are built from pieces today. In Spanish, gender and agreement change the pieces ("la casa quemada", "el granero quemado"), so each sentence is one template with named slots (`{person}`, `{place}`, `{element_did}`), and the slots carry their grammatical gender where it matters.
- **Spanish terms are agreed with the owner** in a glossary at the end of the CSV's notes (`docs/glossary.md`). Known so far: the channel form is *canalización*, never *canal*.
- The Spanish column can stay empty until a step is done; the game falls back to English.
- Fonts: Cinzel and Alegreya Sans both cover Spanish (á, é, í, ó, ú, ñ, ¿, ¡). Check them on the first Spanish screen.

## Things that must survive the port

These are easy to lose because they live in conventions, not in one obvious place:

- **Centre text by its ink** (an owner rule). Godot's `Font.get_string_size` gives the character box, not the ink. Write one helper (`ink_offset(font, size, text)`) that measures the drawn glyph once, rendered to an `Image` and cached, and use it for every glyph in a circle, frame or badge (runes, badges, the HUD level, the orb number).
- **World text with an outline** (`wtext`): use `draw_string_outline` then `draw_string`, or a `Label` with `outline_size`. HUD text uses the ink helper.
- **`W.quiet`:** while the book is open, hide all world text and the HUD.
- **Control resistance** on elites and bosses (`CONTROL` in `data/magic.ts`), per kind, building up and fading.
- **Nothing starts instant:** every form travels from the gem at the `TRAVEL` speeds, and spell speed makes them faster.
- **The staff gem per race** (`GEM` in `render.ts`): the sprites are unchanged, so the numbers hold. (v0.54.5: gone in Godot. The staff is taken out of the mage sprites by `tools/carto/unstaff.py`, run after `people.cjs`, until the Cartographer draws a wizard without one; the grimoire floats over a hand instead, drawn by `world/held_book.gd`, with the form glyphs in `ui/form_glyph.gd`. Spells still start from your centre, as before, so parity is untouched; only the lance's description still says "from your gem", kept to match the browser's data.) v0.55: the Cartographer draws the mage without staff (v899+), so `unstaff.py` is gone. `people.cjs` with an out dir under `godot/` renders every race and robe in three poses (book, cast, run) with three variants, the book in the right hand, and writes `palms.json` (both hands per race and pose, from `CARTO.palms`); `Player` picks the pose, mirrors the sprite for a left-handed mage and `HeldBook.on_hands` draws the book over the book palm and the glow in the other. The plain `mage-*.png` names are the book1 pose, for the menus.

v0.56 (Cartographer v890): the farmhouse's marks for all ten elements. `troubles.cjs` renders, over each damage state (intact, scorch, burnt, ruin), each element at three amounts (a third, two thirds, all; wind toward each of eight directions) and keeps only the pixels that differ from the plain state, as lossy WebP over an area three squares wider than the house (`assets/troubles/marks/`, about 5 MB for 290 layers; empty ones are skipped: fire over a scorch, the ruins' roof). `TroubleArt.mark` picks the next amount up; `TroubleLayer` stacks each state's base, its marks, its roof and the roof's marks in one CanvasGroup, so they fade together. `Troubles.hit` grows `t.marks[el]` with every hit (helping or not, steel too) and records where the wind blew from you; the save keeps the saviour's or destroyer's amount (`mark`) and the wind's direction. The covers (wet, sand, frost, mud) and the marks drawn in code are gone.

v0.57 (Cartographer v891+): the scene troubles. `troubles.cjs` (with `scenes` it renders only them, keeping the rest of `art.json`) renders each scene in `SCENES` per stage, per element at the three amounts, per state and its combinations, and overdone: the ground without its pieces, each loose piece (cart, animal) and where they go (`CARTO.parts`), as WebP in `assets/troubles/scenes/` (the cart: 84 looks, 4 MB). `TroubleArt.scene_look` finds the closest look; `TroubleScene` (one node per scene trouble, made by `TroubleLayer` when you enter the zone) lays the ground along the road at the trouble's `rot`, cross-fades it, glides the pieces to their places, runs off a piece that disappears (the mule) and drives the cart off when solved. The trouble logic is generic now: a kind has its own bar colour, danger line and lost or razed texts; `states` (set by an element past an amount, overriding some reactions, cleared by some elements) and `overdone` (an element used too hard ruins it at once, razed). `TroubleFX`'s fire effects are only for fire. `Quests._npc` looks in every zone. `check-data.mjs` has a `GODOT_ONLY` list for what Godot has added since the browser froze.

v0.58: `dryfield` and `frozenwell` in `SCENES` (the art lists its `pieces`; the well's winch is drawn over you). A kind now says its `stages` (mild to worst), whether its pieces `sinks` when lost or `leaves` when solved (the cart), and a `rest` look for long after (the green field, the open well). A state can carry `fit` and `did` for the elements that help through it; `t.via` remembers which, so the saved look, fit and deed follow. `burst`: one hit at or over that damage overdoes it. A state is reached by how much its element did either way (frost harms the field and still frosts it).

v0.59: `rockslide` and `fogroad` in `SCENES`. A scene's `lists` turns a list in `CARTO.parts` (the rocks) into one piece per item (`rock0`...), each already turned as drawn, null when gone (a blasted rock just goes; only the `BOLT` pieces, the mule, run off). A kind with `fog` gets `TroubleScene.Fog`: soft puffs drifting along the road and past it, above you, as thick as the bar, thinning over 2.5 s when solved. The debug panel's clear keeps a trouble's stand-in; parity marks every trouble done so none starts in the quarry; the magic test counts only creatures.

v0.60: conjuring. `world/conjure.gd` (class Conjure) keeps the raised book in `Run.conj` and does the wheel (`TroubleData.WHEEL` filtered by what you have), the verb, the circle (`CONJURE`: mana, cast time, reach, how far you may move) and blessings (`BLESSINGS`, `BLESS_TIME`; offered in `Save.d.bless_offer`, kept in `Save.d.blessings`, added in `Rules.mods_for` after the memo so they run out). `Troubles.conjure(el, verb)` reads a kind's `conjure.create/absorb` table; `t.cdid` keeps conjurings apart from spells, and `_conjured`/`_did` give the conjuring's fit and words when it did most of an element's work. The HUD draws the book (`_conjure_book`) and the blessings. Actions `conjure`, `conjure_prev`, `conjure_next`, `conjure_verb`. Test: `conjure` (book, create, absorb, nothing). Only the farmhouse has a table yet; the conjured objects are not drawn yet (the Cartographer's v905 art comes next).

v0.60.3: a blessing with `per` (Lingering) is only offered for elements in it (not wind). In `combat.gd`, sand no longer adds damage taken (only `t.erode` from Erosion), slows 40% (60% Quicksand, 20% on the player), and earth's stun is multiplied by `1 + statusDur`. Sand's status, desc, milestones and lance text differ from the browser's on purpose (`GODOT_ONLY` in `check-data.mjs`). Test: `conjure statuses`.

v0.60.4: wind's status is Eroded. `apply_status` "wind" sets `Body.wind_dmg` (3 × (1 + dmg) × (1 + 0.03 × wind level) × strength; from a creature, max(0.75, 1.5% of your health)) and pushes 50; `hit_enemy` adds it to any hit on an eroded creature, at most every 0.5 s per creature for the forms in `Combat.HELD` (`Body.wind_t`); `hit_player` adds yours. Wind lasts 3 s (`BASE_STATUS`). The wind ball's knock is 250. Test: `conjure wind`.

v0.61: conjuring in the five scenes. `KINDS.<kind>.conjure` for mud, drought, ice, rocks and fog (a `state` key leaves the scene in that state). Creating marks the scene (absorbing does not); `Troubles.look_el(t, el)` gives `"c:<el>"` when creating did most of what the element did, and the saved ending keeps it in `show`. `tools/carto/conjures.cjs <cartografo.html> [farm]` adds the conjuring looks to `art.json` after `troubles.cjs` (keys `<stage>--c:<el>-100`, pieces per item, `extras` for strips and objects in squares: the channel, the vine rope and stump; conjurings the Cartographer draws as a spell get that spell's look), and the farmhouse's earth, wind and steel layers (`<state>-c:<el>-100-base`) and its brambles (`buildings.farmfire.brambles`). `TroubleScene` grows new pieces out of `Run.conj.at`; `TroubleLayer` draws the brambles. Tests: `conjure tables`, `conjure scenes`, `conjure farm`.

v0.62: how conjuring feels. `world/conjure_fx.gd` (`ConjureFX`, two nodes in `GameWorld`: GROUND under you for the circle, its flash and its pieces; AIR for the motes and the stream), state in `Run.cfx`, moved on in real time by the GROUND node. `Troubles.answers(el, verb)` says whether anything here answers without doing it; `Conjure.update` then either cracks the circle (`ConjureFX.fizzle`, and the line "Nothing here answers.") or sends the stream (`ConjureFX.release`, `STREAM` seconds), whose landing calls `Troubles.conjure`, sets `Run.shake` and `Run.hitstop` (the world's physics step waits it out). `TroubleScene` grows conjured pieces from `Run.cfx.land` (where the stream arrived). The conjuring book is drawn on its own layer in the HUD (`_book_layer`) so it can shrink and fade while `Run.conj.cast` runs and for a second after. Test: `conjure feel`.

v0.71: the Sky Spire of our own, floors 1 and 2. `data/spire_data.gd` (`SpireData`: every floor in one frame around the tower's axis `C`, in squares and degrees: hall or ring, arches, turrets, bridges, pillars, vanes, mills, the gusts' order, waystone; the wind's timing, falls, the current, texts) and `world/spire.gd` (`Spire`: `ground`/`gate`/`at_edge` for the edges, used by `player.gd`, `enemy.gd` and `Creatures.steer`; `build` adds the parapets, walls, pillars and pieces as circles before `Zone._add_solids` and a drawing node; `lay_mills` puts the mills in `Run.E` as stand-ins with `trouble` "mill<i>", which `Combat.hit_enemy` hands to `mill_hit`; `update`, last in the frame, runs the wind, mills, grilles, waystones, falls and the ride; `Save.d.spire` {open, woken, way, vanes}). Zones `spire1`/`spire2` have `spire` and no map (`Zone` skips its ground for them); `GameWorld.respawn` asks `Spire.waystone_back`. The old floor 3 and summit are unchanged until v0.72. Test: `tests/spire.gd`; the world test skips the new floors.

v0.70: Brannoc's errand and trial, Step on a target. `world/rune_trial.gd` (`RuneTrial`): the chisels by the quarry camp (`chisels_at`, `talk_to` "chisels"), and the trial's three seals as stand-ins in `Run.E` with `trouble` "seal0".."seal2" (`Combat.hit_enemy` hands them to `RuneTrial.hit`), state in `RuneTrial.state`, cancelled on any zone change. `Save.d.runes.errand` ("" / asked / found) and `proven`; `Guild.standing` asks `RuneData.PROVEN_KARMA` less of the proven for the Order. Step: `Spells.step_by(mods, target)`, called on a ball's first hit, at the lance's last pierced target, the chain's last target and a trap's burst. The rune chest is the Cartographer's `runeChest` (v963, `tools/carto/runes.cjs`). Windows export: `export_presets.cfg`, `--export-release "Windows" ../build/Arcanum.exe` (templates in `%APPDATA%/Godot/export_templates/4.7.2.stable`).

v0.69: spell runes. `data/rune_data.gd` (`RuneData`: the runes, the forms each fits, slots by form mastery, Inversion's paces, every number, the chests and all texts) and `core/runes.gd` (`Runes`: `Save.d.runes` {can, have, unread, on {"el:form": [ids]}, chests}, `on`, `fits`, `slots`, `inscribe` (moves a rune from the spell it was on), `give`, `learn`, `talk` for Maren, the Order's doorkeeper and Brannoc, Ilsabet). Spells: `_mods_of_slot` puts `mods.runes` (and Inversion on `mods.speed`); `cast_slot` goes through `_form`, `_twin` (Gemini), Resonance (`Run.after`), Seeking on the lance (`_seek_aim`), Distance (`mods.at`, `far_point`, read by `nova` and `_wave`; `ch.at` for aura and orbit); `trail` and `step_to` where each form ends (ball end, lance tip, last chain target, nova centre, wave end, trap eruption, trap placement for Step). New Trail zones: embers, mud, static, blades (`update_zones`, drawn in `effects.gd`); wind leaves a short tornado. `world/chests.gd` (`Chests`: laid on zone entry, `talk_to` "chest:<id>", opened with the talk key in `main.gd`, drawn in code until the Cartographer's `runeChest`, asked in `para-cartografo-cofre-runa.md`). The grimoire's spell page has a Runes section (`BookPages._runes`). Test: `tests/runes.gd` (11 parts).

v0.68.1: diagonals. The Cartographer's half squares (`lk` "d<x>,<y>": {hc, hd}, the corner hd of the square is floor hc) reach the game: `convert.py` cuts those squares out of the floor rectangles and writes two triangles, each solid by its own floor (`tris` [x1, y1, x2, y2, x3, y3, kind], `Zone.add_tri`, a `ConvexPolygonShape2D`, lava pulled in 5 px), and for heights `diag` {"x,y": [corner, level]}, the corner triangle down at the level beside it. `Heights.level` and `step` look at the point, not the square (`in_corner`), so the edge is the diagonal; the creatures' way round stays by squares. `compose.py` writes the half squares of the terraces (v948 rule); shores in composed maps still come out by squares (to do when each zone is redrawn). Tests: `heights` parts diag and shore.

v0.68: heights inside one map. The Cartographer's doc carries `el` (a level 0-3 per square) and `ck` (the high square's edge: 0 step and 4 slope are walked, 1-3 are cliffs), with stairs, ramps, ladders and ropes as objects (`r` the way up, `h` long). `convert.py` turns them into the zone json's `heights` {w, h, cells, open, ramps [[x, y, dx, dy]]}; `compose.py` makes them from a recipe's `heights` blobs (cliffs, slopes where the road crosses, optional stairs), done last so the rest of the map stays as it was. `world/heights.gd` (`Heights`) has the rules: `level`, `step` (walk, cliff, or a drop of n), `gate` (stops each axis of a velocity at a cliff unless the body may drop), `at_edge`, `fall_damage`, `adv` (harder from above), `reach` (farther from above), and `toward_player`, a flow field over squares from the player's, built again when the player changes square, that creatures follow when on another level or facing a cliff. Numbers in `data/height_data.gd`. Hooks: `Player.step` (edge hold, dash or blow drops, `land`), `Enemy.move` (a push drops them: fall damage and a stun through `Combat.stun_e`), `Creatures.steer` and the creature AI (reach and the way round), `Combat.hit_enemy` and `hit_player` (what creatures cast carries `lv`), `Spells` (range of a cast from above). CARTO.solids (v947) also returns `heights`, `cliffs` and `ramps`, for dungeon floors later. Test: `tests/heights.gd` (a test plateau over a dungeon floor, and the two zones).

v0.67.1: your mage's gender. `Save.d.gender` ("m" or "f", "m" when missing). A translation writes both forms as `[Brother|Sister]` or `[bienvenido|bienvenida]`: `core/gendered.gd` wraps every loaded translation at boot (`Gendered.wrap_all` from Save) so `tr()` gives the right form everywhere; `Gendered.force` draws another mage (the save slots, whose meta now carries the gender). `Names.mine(race)` rolls a name of your gender. `Menus.gender_row` on the new-mage screen and the Profile. Test: `tests/gender.gd` (every marked line resolves with no marks left, in both genders).

v0.67: the Circle of Ash. `Guild` now serves both guilds: `D(id)` gives a guild's data script (`GuildData` for the Order, `AshData` for the Circle, the same constant names), `gid()`, `member(id)`, `of(npc)`, `lean(id)` (karma times the guild's `SIGN`), `standing(id)`, `stairs_shut(floor, id)` (a zone's `guild` field says whose stairs), `contracts(id)` (by giver), `join(id)`, `leave()`, `_giver` (Edric and the Warlock), `cloak_art()` (a guild's cloaks show only once their sprites exist). Exits may be `hidden` behind a key of `Save.d.ways` (`Guild.exit_open`); the way to Gallows Crag is the first. `Run.talk_now` opens a talk by itself when it is time (the Contact). Hooks: `Troubles._lose` (razed: `on_trouble_razed`), `Bandits` SPARE (`on_spared`), `camp_check` passes the camp (`on_camp_broken(camp)`), `on_death` (the quarry chief). Gallows Crag: `compose.py gallows`; Saltmarsh's south branch taken to the edge with `extend.py marsh 0 24,57 24,60 --exit gallows`. The Circle's people: `people.cjs <carto> godot/assets/people ash`. Art from the Cartographer (asked in `para-cartografo-circulo-ceniza.md`): `node tools/carto/ash.cjs <carto>` (v940: the keep `ashCastle` and the reeds `reedPass` in three stages, into `godot/assets/ash/`, laid by `Guild.lay_tower` and `lay_reeds`), `tower.cjs <carto> ash` then `tower_zones.py ash` (v941: the catacombs `ashLair`, zones ash0-2), `people.cjs <carto> godot/assets/people cloaks ash` (the cloaks ash1-3). Tests: `tests/circle.gd`.

v0.66.1: inside the Order. Contracts are `WorldData.QUESTS` entries with `"contract": true` and giver `master` (goal kinds `camp`, `pack`, `page`), so the Journal, pinning and the HUD treat them as quests; Tobin only offers his own (`q.giver == "tobin"`), and `Quests.giver_name` finds a giver in any zone. `Guild`: `contracts`, `contract_state`, `complete(id)` (ready, reward with Edric), `promote()` (`GuildData.RANKS` with contracts and karma per rank), `cloak_word()` (the doorkeeper keeps or gives back the cloak), `cloak()` (the sprite ending `-order1..3`, `""` when not a member, kept, or `Save.d.guild.wear` is false), and the world hooks: `spare_chief` (Combat.deal leaves a chief at 1 health while c_rope is taken; the yield roll is then `ROPE_CHIEF_YIELD`), `on_bound`, `rope_fail`, `on_camp_broken`, `on_death`, `populate` (the pack with `Enemy.contract`, and the `GuildPage` node in archive2). `Run.dialog_next` is a dialogue the next talk shows instead of asking the person again (a contract's details, a rank earned). The cloaked mage: `node tools/carto/people.cjs <cartografo.html> godot/assets/people cloaks` (Cartographer v938) writes `mage-<race->-<robe>-order<n>[-<pose><v>].png` and portraits (1200 sprites and 120 portraits, about 23 MB). Tests: `tests/contracts.gd` (work, page, pack, rope, rank, cloak, look).

v0.66: the Sunward Tower. `data/guild_data.gd` (`GuildData`: the Order, the karma to join, ranks with the highest floor each opens, its people, the lines) and `world/guild.gd` (`Guild`: `member`, `rank`, `stairs_shut(floor)`, `join`, `lay_tower(zone)`, `talk`, `maren_hint`). Your place is `Save.d.guild = {id, rank, since}`; `Save.d.guild_told` once Maren has spoken.
- Maps: `tools/carto/extend.py crag 1 36.5,4 37,0 --exit rise --floor s` takes Stormcrag's second branch on to the north edge without composing again (composing with a longer branch redraws the whole map, since the random stream shifts); `compose.py rise` makes the Sunward Rise, with `fixed` clearings marked `site` kept out of the packs' clearings and written to the layout as `sites` (convert.py passes them on). Run compose with `PYTHONUTF8=1` on Windows, or floors like `ü` are written in cp1252 and the app reads them wrong. `convert.py` also writes the frozen browser's `src/` files: put them back (`git checkout src/`).
- The tower: `node tools/carto/tower.cjs <cartografo.html>` (v937+) writes `assets/tower/tower-outside.png` and `outside.json` (parts and solids of the 8×8 scene) and, from `CARTO.generate('guildTower')`, `tower-<i>.png` per floor (clear outside the walls) and `tower.json` (each floor's layout: stairs `up`/`down`, `door`, people's `spots`, furniture `solids`, and the walls from `CARTO.solids(map, {floor})` as edges); `python3 tools/carto/tower_zones.py` turns the floors into `zones/tower<i>.json` (walls as thin tall rects, door edges open; furniture tall or low). The floors are zones `tower0`..`tower3` (`safe`, `indoors`: a dark `Ground` behind the picture), their stairs and door are exits marked `inner` with a `dir`: you go through by walking into them that way, and a stair up to a floor your rank doesn't reach is shut (`Guild.stairs_shut`). Arrivals are 1.3 squares in from the stair, below the middle, clear of the furniture.
- People: `node tools/carto/people.cjs <cartografo.html> godot/assets/people guild` writes `people/guild/<id>.png` and their portraits; an npc's `sprite` (marks.gd) and `portrait` (`Quests._say`) can name them.
- Tests: `tests/tower.gd` (road, door, join, climb, maren).

v0.65.1 and v0.65.3: camp art. `node tools/carto/camp.cjs <cartografo.html>` (Cartographer v934 'campLarge') writes, per camp, `assets/camp/camp-<zone>-live.png`, `-broken.png` and `<zone>.json` (its seed and `parts` per stage: fire, entrance, watch, tents, solids..., in scene squares; the picture has half a square of margin). It tries seeds until the way in faces the zone's entry (`CAMPS` in the script). `Bandits.lay_camp(zone)` (after populate in `enter_zone`, and again when a camp breaks while you are there) centres it on the camp's pack with a tall body (walk and magic) and a low one; `Bandits.populate` places each role from the parts.

v0.65: outlaws. `data/bandit_data.gd` (kinds, camps, surrender, the three answers) and `world/bandits.gd`. `Bandits.kind()` answers for creatures and people (Enemy.make uses it; bandit ids must not clash with creature ids: the browser has an "archer"). A camp replaces one pack by index in `Creatures.populate`; `Bandits.update` runs first in `Creatures.update` for people (yielding, tied, going, the assassin's hiding, friendly outlaws). New attack forms strike, shot, stab, as line telegraphs with el "" (`Combat.PLAIN`; no status, nothing learned). `Combat.deal` ignores the yielding and provokes the whole camp. `Enemy` draws people with their sprite from `assets/people/foes` (`people.cjs <app> godot/assets/people foes`, which also writes their portraits). Talking to someone who yields is `dialog.open("foe")`; `Quests.talk` hands it to `Bandits.talk`, and a talk can name its `portrait`. `Karma.word(..., all)` marks word every faction takes as its own; `tally/opinion/view` take an optional faction to see as. Test: `bandits`.

v0.64.1: guards. In `ZoneMarks`, the guard (`KarmaData.GUARD`) at the guards or alarm stage comes to you, warns once (`GUARD_WARN`), and after `GUARD_GRACE` seconds or a spell (`Run.last_cast`, set in `cast_on_book`) calls `_walk_out`: `Run.escort` with a way from `_way()` (a BFS over 48 px cells tested with `intersect_shape` on `Zone.L_WALK`, kept to the turns); `game_world` walks you along it (no running, dashing or casting), and puts you out after `ESCORT_LONG` seconds if it must. `Save.d.barred[zone]` until a day later; `Karma.barred()` and `_exits()` keep the gate shut. Test: `villagers guard`.

v0.64: dialogues. `DialogBox` (ui/dialog.gd) is a scene: a radial dim (`GradientTexture2D`), `Run.quiet` while it is open (restored only if it set it), two `TextureRect` portraits laid out in `_process` (theirs at the left, yours at the right at .85, sliding in over `SLIDE`), the box between them, the plate on its edge, text written at `WRITE` letters a second; answers start disabled and wake (with focus) when the words are said; the opening key doesn't skip them. `DialogBox.portrait(id)` loads `assets/people/portraits/<id>.png` cropped to the figure; `node tools/carto/people.cjs <cartografo.html> godot/assets/people portraits` writes them (every person's `…Front` with `face: 'on'`, the mage with `staff: 'none'`, px 640, Cartographer v928+).

v0.63.1: villagers react. `ZoneMarks` keeps each villager in `Run.people` (`at`, `to`, `gone`, `fled`, a bark), moved every frame by the zone's stage (`KarmaData` NEAR, WATCH, STEP, SLIDE, RUN, BARKS, HOMES, BELL, FLEE); `ZoneMarks.where(n)` and `gone(id)` are where they are and whether you can talk to them (talking and trouble bubbles use them). The bell rings `BELL_AFTER` seconds after you arrive. Bundles: picked up by walking over them, recorded in `Save.d.gifts` like gifts. `TroubleLayer.bubble_on()` draws a bubble on any canvas. Test: `villagers`.

v0.63: reputation as fame and opinion. `Karma.reached(w, zone)` is one deed's word in a zone; `tally(zone)` sums fame and the good and bad as the zone's faction sees them (`faction(zone)`, `relation(of, to)`, `KarmaData.FACTIONS`, word entries carry `f`, old ones are `FOLK`); `fame()`, `view()` (opinion), and `stage()` reads `KarmaData.GRID[fame][opinion]`, returning [fame id, stage id, text]; `hostile()` and `wary()`. Test saves `rep-<cell>.json`, one per cell; test: `karma rep`. The troubles' art: `troubles.cjs` asks for `ground: 'inside'` on the farmhouse base (not the roof, which then gets a black frame), and copies `ground` and `road` from `info().troubles` into `art.json`.

v0.62.1: first-harm warnings. `TroubleData.WARN` (per kind, keyed by element or `absorb:<el>`) and `WARN_ANY`; `Troubles.knows(k, key)` (warned, or the field note) and `Troubles.warn(k, key)` (saves `Save.d.warned`, a line over the reaction for `WARN_TIME`; `Run.txt` takes a duration now). Spells and creating share the element's key, absorbing has its own; malign conjurings skip it and count at once. The field notes draw `_cracked_seal()` beside a warned element. Test: `karma warn`.
- **Casting teaches mastery only outside the village**, except through Troubles.
- **Troubles** need two elements known, one of them helpful; the reward card shows each part on its own line; deeds take two pictures; aftermaths stay a while; people remember.
- **Deed pictures** get easier: `get_viewport().get_texture().get_image()`, crop the area, save as JPEG data in the save (or a file in `user://` named in the save). The checks that the area is at least 85% on screen and that speech bubbles are hidden in the picture stay.
- **Saves** keep the optional-fields-with-defaults rule, and zones keep `ver` (old saves start at the entry when a zone's map changes).

## The Cartographer pipeline

Steps 1 and 2 (make the map, render it with `CARTO.render`) don't change. Step 3 does:

- `convert.py` gets a Godot output: `godot/zones/<name>.json` (size, solids with their kind, names, road ends, the layout from `compose.py`) and the picture in `godot/assets/maps/`. Keep the TS output until `src/` is retired.
- Try `CARTO.solids(doc)` from the export mode as the source of the solids, instead of `convert.py` working them out. If it matches `shapes.py`'s kinds, it can replace that part; the owner is still extending export mode.
- People sprites (`people.cjs`) stay as they are; copy them to `godot/assets/people/`.
- Dungeon floors from the Cartographer (`generate` and `solids`) were already the next pipeline goal, and fit the port's world step.

## Testing

Godot 4.7.2 is installed on the owner's machine at `C:\Tools\Godot` (`godot.cmd`), so Claude Code runs the game and its tests directly.

**Data parity is checked by script, not by eye.** The tables in `src/data/` are many (milestones, pools, creatures, zones), and hand-copying them is where a 0.3 for a 0.35 slips in silently. So:

- `tools/godot/export-data.mjs` bundles the TypeScript data modules with esbuild, imports them in Node and writes them as GDScript `const` tables in `godot/data/`. The first port of the data is generated, so it is exact by construction; after that the GDScript files are the source and are edited by hand.
- `tools/godot/check-data.mjs` dumps the TS tables to JSON, runs Godot headless to dump its tables to JSON, and compares them key by key. Run it whenever a table changes in either version before parity.
- Functions that live inside tables (a few zone helpers) are ported by hand and listed in the export's report.

The browser checks drove the real game through Playwright. The same idea in Godot:

- An autoload `T` (only loaded when the game starts with `--test`) exposes the same hooks as `window.__t`: `make_enemy`, `cast_slot`, `gain`, teleport the player, reset cooldowns, load a save.
- Test scenes or scripts in `godot/tests/` set up a situation, run frames, print state and take screenshots with `get_viewport().get_texture().get_image().save_png()`. Run them with `godot --path godot -- --test <name>`.
  - `--headless` is fine for logic, but has no drawing, so screenshots need a window. On the owner's Windows machine that's simply a normal run.
- **Parity checks:** for each step, take the browser check for the same thing (`tools/test/`) and compare numbers. For example: a fire ball at a test group of five, and the damage, statuses and positions after one second. Positions won't match exactly once physics replaces the old push-out, but damage, statuses, cooldowns and mastery gains should.
- Collect errors (`push_error`, script errors in the output) and report them, as with `pageerror` now.

## Steps

Each step is a version, and each step is playable. "Matches" means compared with the browser version, side by side, numbers where possible.

**v0.49 — Skeleton.** Done (16 December). Checked by `godot/tests/skeleton.gd`: walking 190 units a second, running 266, the dash adding 136 units, its 1.2 s cooldown, TALL and LOW solids stopping you at their edge, ice sliding, a stick walking at the same speed, saving and continuing; screenshots of the title in Spanish, the hub with the HUD, and a race and robe change. Changes from the plan:
- Every zone drawn from the Cartographer is in, not only Greystone Quarry: the Zone scene is generic, so it cost nothing. Exits to dungeons turn you back with a message until v0.52. A new game starts in Hollowmere, as in the browser.
- Input actions are defined in code (`BINDINGS` in `core/controls.gd`), one table for keyboard, mouse and controller, rather than in project.godot's Input Map, so they are easy to read and to rebind later.
- Godot rescales the stick past its deadzone (0.25): half tilt walks at a third of full speed. That is how a stick should feel; keys are unchanged.
- The game follows the system language on first start (Spanish on the owner's machine); the title switches it.
- Text is centred by its ink with `Ink` (`core/ink.gd`), measured from the glyph outlines (TextServer contours), so nothing has to be rendered first.
- The Theme and the HUD drawing helpers live in `ui/look.gd`.

- The shared `Theme` (colours, fonts, panel frames) from the start, even if only the HUD uses it, so the look is settled long before the grimoire.
- `tr()` and the translation CSV from the first string.
- The Godot project, the autoloads, all data tables ported, saves (new game straight into Greystone Quarry, save, continue).
- The pipeline's Godot output, one zone (Greystone Quarry) with its picture and collisions.
- The mage sprite (race and robe), walking, running, dash, the camera.
- The minimal HUD: health, mana, an experience line.
- Input through actions, with walking and dashing on keyboard and controller, and the last-device switch.

Matches: walking speed, dash distance and cooldown, where TALL and LOW block. The same walk works with a controller.

**v0.50 — Magic.** Done (16 December). Checked by `tools/godot/parity.mjs`: 440 scenarios (every element and form at mastery 5, at 30 with either milestone, and infused), played in both versions with randomness fixed, 180 frames each at a group of four with an elite; 424 match to the hundredth in damage, position and every status, and the other 16 differ only after creatures are thrown into walls outside the arena (the browser's push-out slides them along a wall, or lets a fast one tunnel through a thin one; Godot's physics stops them). `godot/tests/magic.gd` casts through the real frame loop, takes screenshots, and checks the aim assist and rebinding. Changes from the plan:
- One batch, not two: all eleven forms, infusion and carried milestones came at once, since the parity script made checking the derived ones as cheap as the base ones.
- Spell objects stay plain dictionaries in lists on `Run` (`PR`, `TR`, `WV`, `ZN`...), as in the browser, not nodes: `world/spells.gd` and `world/combat.gd` then read line by line beside `spells.ts` and `combat.ts`, which is what made 424 exact matches possible. Creatures and the player are nodes (`Body`, `Enemy`, `Player`). Drawing is in `world/effects.gd`, on three layers (ground, air, text).
- `core/rules.gd` remembers its answers until a level, a pick or the save changes (`Rules.tick` each frame, `Rules.invalidate` by hand): `mods_for` was 3.5 ms a call uncached, and a held beam asks it every frame.
- Module timers (Wildfire, Storm...) reset with each scenario in both versions; the browser test build adds the reset functions at bundle time, the game source untouched.
- Playwright is now a dev dependency, for the browser half of the parity runs (it uses the Chromium already installed if its own is missing).
- Creatures still only stand and take hits; the old Godot creatures from v0.49 are gone until v0.51.

Decisions agreed with the owner on 16 December:
- **Controller layout:** the four spells on the triggers and shoulders (RT, LT, RB, LB), so the right thumb never leaves the aim stick (twin-stick). Dash on A, interact on B, the book on Start, run by clicking the left stick (on while you move, off when you stop).
- **Every control can be rebound** by the player, keys, mouse buttons and controller alike; ours are only the defaults. The bindings live in the settings from v0.50; the options page to change them comes with the grimoire (v0.53).
- **Light aim assist on the stick**, on by default and switchable off in the options (some players aim precisely and want it exact): within about 10° either side of the stick, the aim bends to the nearest creature in range; chain starts on it, trap lands on it (or at its maximum range if there is none). Never with the mouse.
- **The player's side of combat moves here from v0.51:** damage, statuses, combos, control resistance and damage numbers, because the signatures depend on them. v0.51 keeps the creatures (behaviour, their magic, dodges and blocks, death, levels).
- **A debug panel** (F1 or Select) sets slots, infusion, mastery levels and milestone picks, and spawns test dummies, until the grimoire exists.
- **Parity scenarios** are described once and run in both versions (the browser through tools/test, Godot through godot/tests), with randomness fixed in both, and a script compares damage, statuses, positions and cooldowns.
- Built in two batches, both v0.50: first the combat core, the panel, dummies, the base forms (ball, lance, nova, shield, channel) with their signatures and the spell bar; then the derived forms, infusion and the rest of the checks.
- Four slots, every form (ball, lance, nova, channel, shield, chain, orbit, beam, aura, wave, trap), held forms, infusion.
- The ball and lance signatures for all ten elements, and the ground zones.
- Mana, cooldowns, mastery from use, spell speed and area.
- Aiming with the mouse and with the right stick (with the aim-assist decision agreed first), and the four slots and held forms on a controller.
- The spell bar in the HUD.
- Test creatures that only stand and take hits.

Matches: the v0.46/v0.47/v0.48 checks (each element on a test group).

**v0.51 — Creatures and combat.** Done (16 December). The player's side of combat had come with v0.50, so this step was the creatures: packs and guardians (`populate`, the same seeded places), noticing you and calling the pack, keeping their distance, walking around solids, every attack of every creature with its warning (balls, lines, rings, chains, traps, waves, the Forgemother's orbs, the Gale Sovereign's ricochet), dodges and blocks of them, learning by facing them, kills and experience, seals from dungeon masters, guardians staying down until the game is loaded, falling and waking in Hollowmere, screen shake and the boss bar with its control resistances. All in `world/creatures.gd` (enemies.ts), the body in `world/enemy.gd`. Checked by `tools/godot/parity.mjs foe-`: every one of the 37 kinds of creature (normal and elite, bosses as bosses) fights you for 10 seconds in both versions; all 65 fights match in damage you take, your statuses, every point of mastery learned, the number of attacks and where the creature stands (within a unit: steering through physics instead of push-out moves them a hair differently). `godot/tests/creatures.gd` plays it in the quarry with screenshots. Changes from the plan:
- Hazards (rockfall, eruption, tide, gust) belong to dungeon floors, so they move to v0.52 with the dungeons. Quest kills too, with the quests. (Both done in v0.52.)
- The health orb shows 0, not a negative number, when you fall (the browser shows e.g. -1147).
- The test panel can set out creatures that fight back (the default) or stand still.

- Packs and `populate`, every creature behaviour, telegraphed attacks, enemy magic.
- Statuses, combos, control resistance, perfect dodges and blocks.
- Being hit teaches mastery, death and respawn, levels and experience.
- Damage numbers, screen shake, the boss bar.

Matches: a few fights recorded in both versions, with time to kill, damage taken and mastery gained. Creature steering was written against the browser's push-out collisions; with Godot physics it will move a little differently around obstacles, which is an expected difference, not a bug (tune it, don't chase exact positions).

**v0.52 — The world.**
- Every zone: Hollowmere, the four roads, Quarry, Cinder, Saltmarsh, Stormcrag, Rimewater.
- Exits and arrivals, lava, ice, the world level.
- Villagers (facing you), quests and dialogue, the four dungeons with floors, bosses and seals.
- Map preloading (likely unnecessary in Godot; check), notifications, pinned quests, the away bonus.

Matches: a route through all zones, and every quest turned in.

Done (16 December). The four dungeons with their four floors each (floors with no Cartographer map are drawn in the dungeon's colours, with its rocks), sealed ways up until a floor is cleared, the darkness, each dungeon's hazard (rockfall, eruption, the tide with its dry platforms, the gust with its warning and the gaps in the spire floor) and the masters with their seals. The six villagers of Hollowmere from the Cartographer, facing you as you come near, with their names, roles, "press to talk" and the gold "!" of a waiting reward; the dialogue box (portrait, name plate, options by click, keys 1 to 9 or the controller); Warden Tobin's four quests from first to last, Old Maren's lessons (forms, channel, a second element), the villagers' lines; quest kills; the quests icon with its count, up to three pinned quests at the top right, and the notification of a finished quest flying up into its card. Exits show where they lead, and shut ones say so. The away bonus and the world level had come earlier. Map preloading is not needed: Godot loads a zone picture in a few milliseconds. Checked by `godot/tests/world.gd`: every quest taken and turned in, Maren's second element, every floor of every dungeon sealed and then opened, every hazard, every seal, and all 44 exits of every zone leading to open ground. Changes from the plan:
- **Test saves** (from the owner, 16 December: tests must start right at what they check, never play their way there). `godot/tests/saves/*.json` hold only what differs from a new game, with shorthands for "every mastery at N" and "every milestone on option 0 or 1"; `t.from_save(name, zone, at, extra)` in `tests/runner.gd` starts a test from one, anywhere. The test panel (F1) has "Save as test start", which keeps the current moment there. The world test is split into parts that each start from their own save, and one part runs alone with `node tools/godot/test.mjs world <part>` (a few seconds each).
- Tests press their inputs again every frame: Godot lets go of every input when its window loses focus, which happens when the owner uses the computer while a test runs, and it made the stick check fail now and then.

**v0.53 — The grimoire.**
- The title screen, save slots, options, new game (name generator, race, element).
- The cover with the magic circle, the book growing out of the mage, the Spells, Self and Journal sections, the character tree with respec, milestones and choices.
- The rune circles with orbiting mastery points.

This is the largest step and may split in two (cover and Self, then Spells and Journal). Build it as `Control` scenes with a shared Theme; the rune circles and the cover are custom `_draw()` controls. The owner should see screenshots of each page before it is called done. Every page must work with controller focus navigation.

Done (16 December), in one step. `ui/menus.gd` (title, slots, options, new mage), `ui/book.gd` (cover, the open book, tabs, ribbons, growing out of the mage), `ui/book_pages.gd` (what each page says), `ui/book_page.gd` (parchment and night vellum), `ui/rune_circle.gd` (the circles with orbiting mastery) and `ui/kit.gd` (sizes in the browser's CSS pixels, styles of every button). Pages are built in code from the browser's markup and CSS rather than as scenes: each page is a function, as in `ui.ts`, and a rebuild after every change keeps them honest. Esc opens the cover; T, C and J a section (C goes to the tree when points are waiting); Q and E turn tabs; the controller's Start, bumpers and Y do the same. Checked by `godot/tests/book.gd` from test saves, with a screenshot of every page in `test/v053-*.png` beside the browser's in `test/ref/`. Changes from the plan:
- The HUD gained the "bars" health mode the options offer (it had only the orb), and the interface size option.
- Every text the grimoire shows from the data (elements, forms, milestones, level choices, signatures, races, the tree, landmarks) is now translated; `i18n-check.mjs` reads those tables too (1160 strings). New Spanish terms chosen: statuses Ardiendo, Fracturado, Tambaleado, Enraizado, Empapado, Helado, Arrastrado, Electrizado, Escaldado, Erosionado; landmarks are "Hitos del camino" (a milestone is a "hito"); keystone "Piedra angular"; dash "impulso".
- Deeds and field notes show their empty pages until Troubles arrive (v0.54).

**v0.54 — Troubles.**
- Pell's fire with every element's reaction, speech bubbles, the reward card, losing.
- Deeds with both pictures, the Deeds tab, aftermaths, memories, the razed outcome.

Done (16 December). `world/troubles.gd` (starting, reactions, speech, solving, losing, razing, deeds, memories, aftermath timing), `world/trouble_layer.gd` (fire, smoke, steam, ruins, each element's aftermath, the bar, speech bubbles) and the card in `ui/hud.gd`. The deed pictures are taken by the world (`GameWorld._snap`): one frame is drawn without the interface, world text or bubbles, then the area is cut from the screen and kept in the save as a small JPEG in base64, as the browser kept a data URL; the book shows them as old photographs (a sepia shader, redder for a deed that went wrong). Checked by `godot/tests/troubles.gd` from four test saves (fire, fire-lost, fire-done): put out with water balls thrown at the walls, the deed with both pictures and the book opening on it, burned down with fire (razed, ruins, Pell shouting from the door), burning again after a loss and the card, the aftermath of every element and Pell's memory. Changes from the plan:
- A helper named `hash` in `world/effects.gd` (since v0.50) and in the new trouble layer was shadowed by Godot's own `hash()`, so every effect that scattered things with it drew them far off screen (parts of the ground zones' look). Renamed `hh`; the logic was never affected.
- A click on the card closes it, as in the browser, and the quests icon opens the journal when clicked; neither click casts (the HUD keeps a list of what can be clicked, like the browser's `hudBtns`, and the left button casts nothing until it is let go). Fixed after v0.54 was pushed.
- Parity reported one difference now and then: the browser's first scenario (m5-fire-ball) sometimes missed, because it started from whatever state the page had after loading. `parity.mjs` now warms the browser up for 240 frames, with the mouse where every scenario puts it, before the first one; three full runs in a row gave 0 differences (it had failed 2 runs in 3).
- The skeleton test's half-tilt stick walk failed now and then: a creature from the quarry's nearest pack sometimes walked up and hit you. The movement checks now clear the zone first.

**After v0.54: the Troubles' look (v0.54.2, first version).** The browser drew fire, smoke and aftermaths with circles in code, and they never matched the Cartographer's art. The split agreed with the owner: whatever stays still (the building's damage states, the marks each element leaves, rubble) will come from the Cartographer's export mode (a request was sent to its session: building states, ground patches, rubble objects, later the next Troubles' objects); whatever moves is Godot's. `world/trouble_fx.gd` does the moving part with CPU particles (the compatibility renderer), a 2D light (which skips the particles, so it never washes out smoke) and two shaders: `burn.gdshader` chars the zone picture under the fire, as high as it got, with a glowing edge while it burns, and keeps a close call's scorch; `heat_haze.gdshader` shimmers the air. `godot/tests/trouble_fx.gd` shoots every state (`test/fx-*.png`) for tuning by eye.

v0.54.3: the still art arrived (Cartographer v888, `CARTO.info().api` 2). `node tools/carto/troubles.cjs <cartografo.html>` renders each trouble's building in four damage states (intact, scorch, burnt, ruin; base and roof layers, cut to the building plus one square and aligned with the zone picture) and the stamps (patches and rubble) into `godot/assets/troubles/`, with `art.json` saying where each goes. `world/trouble_art.gd` reads it; `trouble_layer.gd` fades the building from state to state as the fire grows and builds each element's mark from stamps (where and how many is ours; the pieces are the Cartographer's). Buildings without art fall back to the shader char and the marks drawn in code. v0.54.4 (Cartographer v889): a saved building wears its element's cover (`wet`, `sand`, `frost`, `mud`, shaped to the walls; steam uses a fainter `wet`), over a scorch after a close call (`state: ['scorch', cover]`); the loose stamps only add what lies further out. Each state's base and roof sit in a CanvasGroup so they fade as one picture. The farm's walls are given by hand in `troubles.cjs` (`[3, 31, 7, 6]` in Hollowmere); a generated town lists them in `CARTO.generate('town').buildings`.

**v0.55 — Parity sign-off.**
- The owner plays the Godot version through.
- Fix what's left of the open issues in `CLAUDE.md` that still apply.
- Update `README.md` and `CLAUDE.md` for Godot, and delete `src/`, `build.mjs` and the browser test tools.
- From here on, new work (the nova signatures first) is Godot only.

Order notes:
- Magic comes before creatures on purpose: it is the heart of the game and the most tuned code.
- The grimoire comes late because the game is playable without it (a debug panel can set slots until then). It will also benefit from everything learned about Godot's UI by then.

## What changes for the owner

- The game stops being playable as an artifact in the Claude app for now. Godot 4.3 and later have a single-threaded web export that needs no special server headers, so publishing a web build as an artifact is probably possible again; unchecked, and not worth chasing before parity.
- **The owner plays v0.48 in the browser first**, since it is the reference: its control resistance and travelling forms are new and unplayed, and a wrong number is cheaper to fix before it is ported. (`dist/arcanum.html` plays from a double click.)
- The game runs as a normal Godot project on the owner's machine; desktop exports (Windows first) come whenever they want to share it.
- Some work can happen in Godot's editor by hand (placing things, tweaking a scene). Scene files are text, so Claude sees those changes in the repo.
- The claude.ai session can no longer build or play the game, but can still read the repo, design, write docs and work on the Cartographer side.

## Open questions for the owner

- Should the Godot project keep the name Arcanum for now? (It's provisional; renaming a Godot project is cheap, so no hurry.)

## Ideas noticed during the port (after parity)

Add here, one line each, as they come up.

- Creatures still cast without line of sight, into trees that block their magic (as in the browser): a sight check before attacking would make them step around cover.

- Sound: the browser version has none; Godot makes it easy.
- Particles, lights and shaders for spells and aftermaths.
- Controller vibration on hits, dashes and big spells.
- Spanish mage names: the Cartographer's name generator has Spanish surnames for every people (`src/data/names.ts` keeps them under the English ones); a Spanish game could roll from those.
- Zone pictures are imported lossless (about 100 MB of video memory for a large zone, as in the browser); VRAM compression would cut that if it ever matters.

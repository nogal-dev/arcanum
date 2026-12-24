# Arcanum: notes for Claude

> **The port to Godot is the current work.** The owner decided on 16 December to move Arcanum to Godot 4, starting now. The browser version in `src/` is frozen at v0.48 as the reference. Read `docs/godot-port.md` for the plan, the order of steps and what must survive the port. "The game today" describes the Godot version; "Code layout" is still the browser's.

Read this first. It explains what Arcanum is, where it is going, how the owner likes to work, how the code fits together, and how maps and sprites come from the Dungeon Cartographer. `README.md` describes every feature in the game as it stands; this file is the context around it.

## Working with the owner

The owner is **nogal-dev** (GitHub). They are Spanish and write to you in English, often by voice, so messages can be long and loosely punctuated: read for intent. All game text and code comments are in English.

Standing rules, from them:

- **Plan first.** Before working on something in Arcanum, explain what you understood and your plan, then wait for their okay. Small, explicitly requested fixes ("fix that first") can go straight ahead, but design work, new systems and anything ambiguous get a plan first. When they answer "yes" or "go for it", that is the okay.
- **Give your own opinion.** They want a collaborator, not an executor: say what is good, suggest improvements, push back when something seems a bad idea, and propose alternatives. When you propose designs, give options with a recommendation and say why.
- **Centre text by its ink.** In circles, frames and badges, centre a glyph by its visible ink, not its character box (`inkText` in `src/render.ts`, `inkOffset` in `src/ui.ts`).
- **Show, don't tell.** For visual work they like to see prototypes and screenshots before choosing (rune designs, covers and layouts were all picked from side-by-side sheets).
- **Commit and push** to `main` on `nogal-dev/arcanum` after each version, with a message starting with the version (`v0.47: ...`).
- **Keep `README.md` current** with every feature change (it is the full feature description). The design doc (below) also has a versions table and a status line ("The game is at v0.47.").
- **Know what the game has before you speak.** Check "The game today" below and the code before proposing something or saying it is missing; keep that section current with every version.
- **Note problems for them.** When you notice a risk, an imbalance or a loose end, say so, even if you are not fixing it now.
- **Reviewers' complaints left undone go in `docs/quejas-revisores.md`** (owner, 23 December), grouped by what they are about, with the reason; go over it now and then.
- **Outside reviewers only for final art** (owner, 23 December, firmly): never for stand-ins, prototypes or anything the Cartographer will redraw. Provisional designs need no review; look at them yourself, show them and go on.
- **This is a big game.** The owner has decided it (16 December): stop steering toward keeping it small, don't trim ideas to save scope, and don't frame proposals as "the smallest version". Size each feature for what it should be; they don't mind the game or the files growing.
- **Two sessions, one owner.** The owner works with Claude both here (Claude Code) and in the claude.ai app. Whatever one session reports from the owner counts as the owner's own decision for the other, even if it was never said there.

Where things live outside the repo:

- **Design doc:** `docs/design.md` (exported from the shared Claude doc, artifact `EtRNE5BKWTgrRMd4HaXpNb`, on 16 December). It records the design reasoning per system and the versions table; update it with each version. `docs/design-notes.md` holds the decisions and history from the conversations with the owner that weren't written anywhere else (rejected ideas, pacing, publishing, how to share the work between sessions).
- **Playable build:** published as a claude.ai artifact (`N3UBqssRwVZhpQwvPjnUR1`) by the other Claude session. From Claude Code, build and open `dist/index.html` instead (see Building).
- **The Dungeon Cartographer:** the owner's own app (below), a single HTML file on their machine (`cartografo.html`). Ask for its path when you need it.

## What Arcanum is

A single-player ARPG about a **wandering mage who sets out to master every element and every form of magic**. It was born from a love of elemental magic in games and anime. It is **not** modelled on Path of Exile: never propose something because "PoE does it".

Core principles (from the owner):

- **No equipment for damage, no main story.** Power comes only from magic. Tools are coming (owner, 23 December): fixed, useful, made by hand or found in the world as artifacts (like Hollow Knight's charms: owner, 24 December), never random and never more damage. The world has quests, creatures, dungeons and people, and a late game where you have everything and can combine it freely.
- **Incremental in spirit, not in genre.** By the end you have it all, and "all" means your own magic, what depends on your mastery; what depends on others or on karma (cursed and blessed artifacts, perhaps a form taught only by one school) may be missed for ever, and that makes each game its own (owner, 24 December). It should be long but not 200 hours. No idle progress (this rule is from when the game was going to be a Survivors; it says nothing against allies, such as a summoned creature that fights beside you: owner, 23 December); there is an away bonus that still needs you to play.
- **Mastery is the core progression.** Every element and every form has its own mastery, earned by using it, by hitting with it, and by facing it (being hit by enemy magic teaches too; strong enemies teach more because they use more kinds of magic). Basic spells are never abandoned for advanced ones.
- **Experience and levels are separate from mastery.** Levels come from creatures and quests and feed a character tree (health, mana, movement, defence) with free respec at any time. Trees should have few, meaningful nodes: big steps like +20 health, never pages of +1.
- **Every base element must be attractive on its own** as a first choice, not dependent on combos.
- **Elements have roles**, without being exclusive: fire bursts, lightning chains, steel hits single targets hard, earth controls by impact, sand holds, frost slows to freezing, plant snares, water groups enemies, wind moves them, steam lingers. Control elements hit softer; damage elements control nothing. Going pure works, mixing is stronger.
- **Elements are tools, not only weapons.** Deep combat and deep world-building: situations in the world are solved with magic (Troubles), the world shows how you solved them, and people remember.
- **Not everything works with every element** (owner, 23 December): each element does what it would really do, and nothing where it has no business (plant on hot glass). That some missions need one element and others another is what having elements is for; if everything works with everything, choosing means nothing. All ten serve only where each leaves a different result worth choosing (a bell's voice, a lantern's light). Never invent a mirrored version so that the rest fit; if a rule needs a paragraph to explain, it is wrong.
- Steel's main inspiration is **Full Metal Alchemist** (transmutation, alchemy circles).

### Where it is going (ideas, not all agreed in detail)

- **More forms with element signatures.** Next is the nova (see Element signatures below). Then the rest, one form at a time, each designed per element and proposed to the owner first.
- **Mastery milestones that amplify signatures** (fire's burn spreading to the splash, sand's cloud becoming a prison, water's whirl a vortex).
- **Karma:** karma 0.1 is in Godot (v0.54.9: `core/karma.gd`, numbers in `data/karma_data.gd`). Karma is what you are (one axis, moved by what you do knowingly); reputation is what people know, per place, spreading from each deed along the roads. The full plan (two guilds and their cloaks, sabotage and building contracts, atonement, light and dark magic, hunters) is in `docs/design-notes.md` §6. Built since: villagers who hide or flee (v0.63.1), guards that act (v0.64.1), both guilds. Next: malign conjurings (not yet, says the owner).
- **More guilds** (owner, 23 December; decided, not built; `docs/gremios.md`): the adventurers (market quarter: a board, hunts, ranks; money comes in with them; since 24 December they don't take an evil mage, whose counterpart is one guild of thieves and assassins in the outlaws' town) and, for anyone, the artificers (the workshops' own guild: recipes, magic tools you make and wear, such as a belt lantern).
- **A guild of cartographers** (owner's idea, 24 December; a draft, not built; `docs/cartografos.md`), outside karma too: a tiny office in the capital and explorers you meet out in the world, eccentrics who take anyone, good or evil (one is of the Circle); it goes with the map that you learn. Its centenary quest ends only once you have founded your village, the piece missing from the map of the continent. The Journal gets a Guilds tab, so its sections are to be shared out again: show the owner drawings before doing it.
- **More Troubles:** the first six are built. Next: random recurring ones out in the zones, with nameless people; then the named ones happen only once (owner, 24 December).
- **The zones outside are made again, here, before going on with the capital** (owner, 24 December; `docs/zonas.md`): one at a time, like the city: what the place is and what happened there, a plan the owner corrects, the missing pieces from the Cartographer, then built. Bigger than now and of different sizes, the dungeons far from the village, each place built round what is in it. Each zone has a main quest of its own besides its dungeon, and its people change with it (at the quarry you win it back step by step with the quarrymen). Hollowmere too. The four round Hollowmere are designed first, all of them, and then built one at a time, so the Cartographer's pieces stay one zone ahead. The four are designed, each with its plan drawn (`docs/zona-cantera.md`, `zona-marisma.md`, `zona-ceniza.md`, `zona-stormcrag.md`, `docs/zonas/`) and their pieces ordered; they are built in that order.
- **The capital must look right before more is added to it** (owner, 24 December): houses done well and the Cartographer's missing pieces in, not every quarter. The owner will play its missions then, not before: don't ask for impressions until that version. The order is in `docs/capital-acabado.md` (proposed); the first lantern and the sewer come after it (`docs/capital-cloaca.md`, proposed).
- **Rest of the second ring of areas** (on hold until the owner has gone over the first ring's zones; its layout is open again) (steel, steam, sand, lightning, plant), each between the roads of its two parents.
- **A map that you learn** (the owner's idea, 16 December; for later, agreed as wanted, not designed yet): a map and a minimap, and no re-hiding of layouts you have already seen (unlike games where every visit redraws the fog). The map grows with the time your mage spends in each zone: first the general shape, then, on later visits, the important people, then every trader, then relief and detail (at first only a flat top-down view). It tells your mage's story: where you have been and where you spent the most time. It fits the game's theme of starting with nothing and slowly mastering everything around you. See `docs/design-notes.md`.
- **A larger world** (owner, 20 December; `docs/design-notes.md` §6, "The world grows"). Built: both guilds' homes, floors, heights. To come: the rest of the capital (`docs/capital.md`: six quarters and the Crown, of our own, one at a time; the first is in), later cities given to an element (dwarves in the mountain, elves in the forest, a lake city, a hanging one in a windy gorge), paid carts between villages, wind flight and free portals, more magic used in the world. Moving is not conjuring: abilities that move you hang off your normal controls, never the conjuring ring. Never random gear (no rolled stats, no random drops); fixed gear made for a mage may come one day.
- **Both mage guilds are to be made again** (owner, 24 December; not built; `docs/torres.md`): longer branches with four ranks and a title, fixed: the third is reached by founding your village, and Grand Master ends the guild's arc, once enemy mages, who attack your village first, are driven back. Don't tune the ranks' numbers until there are more missions.
- **The final mission** (owner's idea, 24 December; far off, not designed; `docs/final.md`): only for a Grand Master of either guild. The dark one conquers the capital with creatures at their side; the light one stops a hidden being that has fed on the power of every master you defeated.
- **A settlement of your own** (also for a mage of no tower, through the adventurers, and with companions who fight beside you; owner's idea, 24 December; for after the capital, a draft, not designed in full or built; `docs/asentamiento.md`): a big mission from either mage guild gives you a village, a different one in a different place for each: for the light, a town outlaws have always ruled, which you free and rebuild; for the dark, an outpost of the Order in a zone beside Gallows Crag, which you take, with the people it held. It grows with missions, the people you help and money, never by gathering materials. When writing a new person, ask whether they would come to live there one day.
- Maybe: creatures from the Cartographer's races, a camera distance option, shield fusions, dungeon maps from the Cartographer.
- The owner's other Claude session in the Cartographer may make better aftermath art; when it arrives, it replaces the code-drawn aftermaths in `drawTroubles`/`aftermath` in `render.ts`.

## The game today (Godot, v0.113.1)

**Check here before proposing anything** (owner, 22 December: I kept proposing things the game already has, or saying it lacks things it has). Never say "the game has no X" or propose X from memory: read this section, then `grep` `godot/` and `README.md`, then `docs/design-notes.md` for what is already decided or rejected. **Update this section with every version**, together with README. It is a list of what exists; details are in README ("The Godot version" on) and the numbers in `godot/data/`.

**Magic**
- 10 elements: fire, earth, water, wind; steel, plant, frost, lightning, steam, sand. 11 forms: orb (the **ball** up to v0.101, and still in the browser's `src/`; the owner found "bola" took the magic out of it), lance, nova, channel, shield (base); chain, trap, orbit, wave, beam, aura (derived). Four spell slots, infusion, combos, control resistance, held forms. Signatures only for orb and lance.
- **Making a spell and naming it** (v0.105, `docs/nombres-hechizos.md`, `core/spellbook.gd`, names in `data/spell_data.gd`): an element and a form joined for the first time in the book make a spell; the two runes meet in the air (`ui/spell_birth.gd`) and you learn it by its name, which you can change whenever you like (`ui/name_pad.gd`, with keys on the screen for a controller). Orbs and lances have names of their own; the other forms are called by what they are made of until their effects are designed. The bestiary uses your names. In the book the Spells page does one thing at a time: what a spell is, Change (the ones you have made, by form) or Make. **Not built:** an icon of its own for each spell.
- Mastery with choices and milestones, deep mastery, arcane insight. Teaches only in a fight. Critical hits in three tiers, seen on the spell (look 0.1).
- Spell runes: seven (Inversion, Seeking, Distance, Resonance, Trail, Step, Gemini), found in chests, inscribed on a spell; Brannoc's errand and trial.
- **Designed, not built:** shield fusions: + orb (shields circling you), **+ lance (a wall placed in front of you)**, + nova (barrier), + channel (toggled barrier); the water nova as whirlpool, sand nova as prison; signatures of the other forms.

**Conjuring** (F: a ring round the mage, by steps: where, element, what, and, for what stays put, the exact spot up to 5 squares away; absorbing is one of the choices)
- Troubles: all six answer all ten elements. Blessings from absorbing.
- Crossings: the river (Saltmarsh), the lava (Cinder Road) and the chasms (Stormcrag, Stoneheart Deep) answer all ten; bridges that stay or fade, a second conjuring on top, absorbing for mana; glow along the real shore.
- Right here: campfire (with ring, spring, breeze and leaving gifts), will-o'-wisp, spark lantern, stalk, torch, glowing mushrooms, a rock (v0.87: a weight that stays, one at a time). The other elements do nothing right here yet (table approved by the owner, not built: `docs/conjurar-aqui-mismo.md`).
- Secrets behind elements: the Forge's broken channel (conjure steel), the Spire's lightning rod (strike it with lightning), Stoneheart Deep's hanging tank (fill it with sand) and the Drowned Archive's mirror (mist it with steam; it shows four signs, and dots under them that say the order of four books to pull).
- **Not built:** brambles, rockslides closing hidden places, hidden chests, the lake, absorbing from pools and braziers, known compounds in one cast, books that teach them, conjurings earned by mastery.

**Moving and the ground**
- Walk, run, dash (perfect dodges), sliding on ice, lava that burns, solids (tall and low). No jump key, no glide, no climbing.
- **Heights** (v0.68, `world/heights.gd`): levels 0 to 3, cliffs, slopes and stairs, on Gallows Crag and the Sunward Rise. You jump down by pushing on an edge or dashing; you go up only by slopes and stairs. Falls hurt from two levels; higher ground gives damage and reach; creatures can be thrown off.
- **Hands on things** (v0.88, `world/grip.gd`): nothing moves by bumping into it; the interact button takes hold. Carts are pushed and pulled, and take bends with you behind; free-standing things (the Archive's shelves) also go sideways while held, and you take hold anywhere along a side; a boat is towed by its rope from the quay; rocks are carried (their weight goes with you) and put down where you point. Each thing can be push only or pull only. A puzzle that needs starting again has its own button in the floor as you come in, and its pieces go back by themselves (owner's rule; the first is the Archive's shelves). Too big to grab: magic or golems.
- **Seen from the front** (v0.104, `docs/vista-de-frente.md`, `ui/front_view.gd`): things that only make sense from the front (a mirror, the spines of books) are seen from above in the room, and the interact button takes you to a scene of theirs that fills the screen; B leaves. Where you can conjure, your book comes up from below in your hands, with your elements in an arc. Each puzzle brings its scene (`FrontScene`) and its rules; no combat there, and what can be solved in the room stays in the room. The first two are the Archive's mirror (your reflection, your breath, a mist that lasts 15 seconds and goes before your eyes) and its bookcase (nine marked books among the plain ones, in three families of signs that look alike). **Not built:** the final art (stand-ins by `tools/front/`).
- Doors that open and close, furnished houses with roofs that hide, floors joined by stairs (tower, catacombs, dungeons). A **trial house of two floors** in one map (`world/storeys.gd`, `docs/pisos.md`, zone `floors`, from the F1 panel): you go up its stairs and out onto its terrace without loading anything, and what is upstairs doesn't touch what is below. **Not built:** real houses like it, which wait for the Cartographer's stairs and floors.

**World**
- Hollowmere; the four roads (Cinder Road, Saltmarsh, Stormcrag, Greystone Quarry); Rimewater (frost, second ring); the Sunward Rise (north of Stormcrag) with the Sunward Tower, four floors; Gallows Crag (hidden, south of Saltmarsh) with the catacombs, three floors.
- **The capital** (`docs/capital.md`, `docs/capital-acabado.md`): one hill in round terraces, planned whole in `tools/carto/city.py` (v0.112), from which each quarter's zone is a window. **Every house faces its street**, at any angle: the fronts of a row make the curve, the walls of the terraces follow it, stairs climb the way their street goes, and between houses there are yards, gardens and stone walls. A roof colour rules each quarter (red in the west, brown and slate in the workshops) with a few poorer and richer ones, and a roof of quite another colour means there is something there: the violet house to the hidden court, the teal Wheel.
- **What the houses are like** (v0.113, `tools/carto/homes.py`): six shapes, one to three floors, terraces, cut corners; steps, porches and awnings; a piece of ground behind each, by quarter and money; the foundry with its yard and the glassworks from street to street; a neighbours' court in each quarter, with talkers. The inn, the house you pass through, Linnet's, Sorrel's and others already look as if they had a floor above. **Not built:** those floors (v0.114), the quests' things in the Cartographer's art (v0.115).
- **Its west quarter** (v0.95, zone `capgate`), east of the Sunward Rise. Gate, market along the terrace, inn, baths, exchange, shops, a house you pass through up the hill, a hidden court with a grating; some 125 houses, 17 open; 19 people to talk to and others who walk about (`world/townsfolk.gd`). Safe. **Not built:** other missions, money, carts, the sewer, the other quarters (their streets are staked off), guards who act there.
- **The workshops, the capital's second quarter** (v0.99, zone `workshops`, `docs/capital-talleres.md`, `world/workshops.gd`), south of the market across the avenue, shut by stakes until the lamps' quest is done: a canal that comes down three falls with waterwheels (the shut mill's is still), a round basin with a fountain, benches, a footbridge over each mouth, barges and a crane, dyes in the high canal, smoking chimneys, trades that each have their noise (and can be hushed terrace by terrace); some 90 houses, 17 open, among them the wire house and the Wheel, the artificers' guild; 15 people to talk to. Safe. The fourth commission is here, in the **wire house** (v0.106, `world/wireworks.gd`, `data/wire_data.gd`, `docs/capital-trefileria.md`), the lance's: pierce three steel plates in one shot, so Yorre's copper can run through three holes in a line. You shoot through a ring on a rail; a string shows where to; you push the carts onto it, the wide plate first and the fine one last; each funnel squeezes the lance thinner and sends it further, round a forge. Fire, water, sand, lightning and steel go through; the other five don't, each its own way. A copper cable crosses the canal with the boatmen's lunch, and one level of the lance, once. The fifth and last is in **the kilns' yard** (v0.108, `world/kilns.gd`, `data/kiln_data.gd`, `docs/capital-hornos.md`), the nova's: Madda's three wood kilns breathe each at its own pace, and a kiln starts its breath again when the air your nova pushes along the ground gets to its fire; you look for the place from which it gets to all of them at once (two kilns, then three, the old one with a long throat), and from there you blow three times more, as they draw in, keeping off their tongues of fire. Only what feeds a fire serves (fire, lightning, steam, wind). They breathe together for ever, your tiles mend the canteen's roof, and it teaches one level of the nova, once. **Not built:** the sewer, the guild's ranks, recipes and forge room, its garden side.
- **The quarter that goes quiet** (v0.111, `docs/capital-silencio.md`; `world/hush.gd` where the quest is, `hush_talk.gd` who says what, `cellar.gd`, `ui/front_ledger.gd`; `data/hush_data.gd`, `cellar_data.gd`, `hush_words.gd`), the workshops' quest, from Orsola with two commissions done: three water keys you walk round (the top one sealed by the Crown, the middle one unwinds unless something holds it, the low one kicks), a quarter that stops workshop by workshop until one thump is left, the shut mill whose floor bursts, its cellar (zone `mill`: Osanna's pump, six taps with basins where the sips go to drink, a crack that what holds things plugs), her account book from the front, and the yard, where everyone waits for what you say. Three answers (the third needs four commissions): Linnet's loom and Sorrel's hammer never sound again; the tools stop as you go by; or the mill grinds and the wall street of `capgate` gets lamps. Everyone has something to say of it, once and now and then, and both guild masters. F1 starts it at four points.
- **Big buildings are maps of their own** (v0.100, `docs/capital-edificios.md`, `world/portals.gd`): beside their gate the interact button takes you in; the map loads as you come near. The first is the **foundry** (zone `foundry`, `world/foundry.gd`, words and numbers in `data/hall_data.gd`): a casting hall, a pattern shop and a store, with Ottar, Tam and Idony, and the first of the workshops' commissions, **the bell in the clay**: an orb at each crack that glows, on a table that turns; three nicks spoil it; at the end you strike the bell and it keeps your element. It hangs in the market's belfry and tolls in both quarters. It teaches one level of the orb, once. The second is **Ilvo's glassworks** (v0.102, zones `glass` and `glassup`, two floors, `world/glassworks.gd`, `data/glass_data.gd`, `docs/capital-soplador.md`) with the channel's commission, **the glass of a lantern**: your stream keeps each part of the turning glass at its point (its colour says it), in three rounds: fire, lightning and steam warm it, water, wind and frost calm what has too much, the other elements do nothing; at the end one touch of any element, which it keeps; then you carry it upstairs in your hands to the window, where it throws your element's light on the floor until the Wheel makes your lantern. Nit works there if you spoke up for him, and sweeps the foundry if you accused him. The third is **the proving house** (v0.103, zone `proof`, `world/proving.gd`, `data/proof_data.gd`, `docs/capital-pruebas.md`) with the shield's commission, **the blow of a ram**: on a stone, you raise your shield as a hanging ram's head crosses a brass line, which is the perfect block of every fight; a little early you are dragged back, much too early you end in the straw; three rounds (one ram, two, then Stane with the lever, feints and weights) and the Grandmother, who splits. Only shields with a body stop a ram (earth, steel, sand, frost, plant, each its own way); the other five it goes through. Her head stands by the gate with your shield's mark, it teaches one level of the shield, once, and you can practise there whenever you like. What commissions share is in `world/commission.gd`. **In a commission magic is the tool of a real trade, never the material.** Next, by the owner's plan: the Wheel and the adventurers' guild.
- **The lamps that go out** (v0.96, `world/lamps.gd`, `docs/capital-farolas.md`), the capital's first quest, with steps: one night of its own, dead lamps lit with any element (conjured or thrown) whose light runs off along the ground, Nit and the guard (three answers), a fight in the hidden court (sips that go to any light, the Great Gulp), lamps that keep your colours, a free bed at the inn, absorbing a lamp. The sips are drawn by code, as stand-ins.
- Dungeons: the **Sky Spire** (v0.71+) and the **Ember Forge** (v0.77 to v0.84) are our own, with puzzles, waystones and secrets; **Stoneheart Deep** is our own as well (v0.87 to v0.92, `docs/stoneheart-deep.md`), all of it in the Cartographer's art since v0.98 (`world/mine_art.gd`; only the bars of its shortcuts are still drawn by code): one big floor about weight, with the hall (heart, slab, chains, waystone, shortcuts), the balance (cart, ore, platforms), the props (ceiling, plate), the track (a cart you ride over a chasm, switches you shoot), the golems (a rolling boulder, a plate only a golem brings down) and the sand secret (a hanging tank, the Inversion chest). All four galleries open the slab, and under it is the Stoneheart (`world/deep_heart.gd`): armour that only a stun, the roof its stomps crack or the slab itself opens, and stones it calls near the end. The **Drowned Archive** is our own and complete (v0.91 to v0.94, `docs/drowned-archive.md`, `world/archive.gd`), in stand-in art: rooms whose water follows the tide unless their sluice is shut, water and frost conjured on them, floating rafts, currents, a bell that calls the tide; the scriptorium and the stacks; the canal (`archive_locks.gd`: gates that open only between level waters, the monks' boat on a tow rope whose load lifts the great gate), the floating shelves (`archive_shelves.gd`: pushed by hand or waves at high water, they settle as a way across, with a reset stone in the floor) and the baths (`archive_baths.gd`: the misted mirror and the bookcase, both looked at from the front, the Resonance chest). Its master, the **Abyssal Archivist** (`world/archive_master.gd`), hides under the water at high tide and is on the floor with you at low; with both sluices shut at low water he is stranded and takes much more; at the end he breaks them, and the bookcases float round as rafts. **Not built:** the Cartographer's art. Seals raise the world level.
- Six troubles: Pell's farmhouse on fire, Corbin's cart in the mud, Wenna's dry field, Ilse's frozen well, Dunstan's rockslide, Odo's caravan in the fog. Calls for help with an arrow, deeds with pictures, aftermaths, people who remember.
- Darkness only in dungeons and in the lamps quest's one night; no day and night. No map or minimap.

**People**
- Karma and reputation (fame and opinion per place, spreading along the roads); villagers who hide or flee; guards who warn and walk you out; a double-sided dialogue with portraits.
- Guilds: the Sunward Order and the Circle of Ash, with ranks, cloaks and three contracts each. Outlaw camps whose fighters may yield (spare, tie up, finish).
- **Relationships** (v0.101, `docs/relaciones.md`, `core/people.gd`, texts in `data/people_data.gd`): a tab in the Journal with a page for each of the 27 people you have dealings with (a quest, a lesson, a trouble, a guild, a judgement; talking is not enough, and enemies stay in the bestiary, named outlaws too, unless one comes back as someone you deal with). Who they are, what others say of them (written down when you hear it) and the thread of all you have been through, with what is still to do. Everything is noted in `Save.d.people` with its moment. **A new person with a quest, a lesson or a trouble needs their texts there** (the `people` test fails without them). **Not built:** the relationship itself (in words, not a bar; each step should bring something), a diary in order.
- **Rumours** (v0.109, `docs/rumores.md`, `core/rumours.gd`, `world/gossip.gd`, words in `data/rumour_data.gd`): how you find out there is something worth looking into, with nothing ever marked. Pairs of nameless people who talk in the streets of Hollowmere and the capital (heard as you walk by), the tables of the Lit Lamp when you sit by its fire, people with a name, seven papers to read (`ui/paper_view.gd`) and outlaws you let go. A slip on the screen, and a second list in the quests' tab. Eighteen so far, all leading to something real; not told if you got there first (they talk about what you did). **A new quest or secret should get its rumour there**, and a condition for when it is settled (the `rumours data` test checks both). **Not built:** talkers out on the roads, savings hidden by the river (when there is money), the papers' final art.
- **A new game** (v0.110, `ui/new_mage.gd`, words in `data/start_data.gd`): race, looks (man or woman, robe, leather, book hand), element and name, in steps you can go back and forth through, with your mage from the front in a circle of runes; each element shows its first spell; nothing begins until Begin. A woman mage has her own pictures everywhere (`mage-f-...`, v0.110.1; `Player.art` gives the name).
- Quests: Tobin's four, Maren's lessons, the lamps of the capital, Ottar's bell, Ilvo's glass, Stane's ram, Yorre's wire, Madda's kilns, the quarter that goes quiet. Races (5), man or woman, 25-node character tree.

**Creatures** notice you within a distance and call their pack. They have no line of sight: they don't lose you behind things, nor hide-and-seek, nor stealth.

**Bestiary 0.1** (v0.97, `docs/bestiary.md`, `core/bestiary.gd`, a tab in the Journal): 45 pages (28 common creatures, 9 bosses, 6 kinds of outlaw, and the capital's Sip and Great Gulp, whose pages complete with their quest) that go from charcoal to ink to colour as you see, face, defeat and understand each one. Understanding an attack (10 points: hit 1, dodge or block 2, perfect 3) shows a red sign before it, whose shape says what is coming (`world/foretell.gd`; can be turned off); understanding the creature teaches its magic once. **Natures** (`docs/naturalezas.md`, `world/natures.gd`, table in `data/nature_data.gd`): common creatures and guardians are made of embers, stone, water, frost, air, iron or plants, and react to your elements in six ways that help you (cut short, shrink, slow, crack, spread, sweep) and one that doesn't: their own element stirs them up. Never more or less damage; people and dungeon masters have none. Maren tells how her first spell went, if asked. **Not built:** named outlaws and their pages, front portraits of creatures and bosses.

**Interface:** on a controller A dashes, X interacts, Y conjures, B only cancels; the grimoire is every menu (Journal, Spells, Self) (Esc shows its cover, Tab opens and shuts it where you left it) and a real book, with nothing on it like a button of a computer window: a leather clasp closes it, and is seen caught on the cover (v0.106.4, `ui/book_close.gd`); in the world it hangs from your belt while nothing is going on and flies to your hand by itself when you cast, conjure or are noticed (v0.107, `Player._carry_book`, `world/held_book.gd`; in the Cartographer's art since v0.113.1, three ages by mastery, `tools/carto/grimoire.cjs`; how it moves is in `docs/libro-cinturon.jpg`); HUD, options with every control rebindable, controller, English and Spanish, sound (v0.73), three save slots, the F1 test panel.

## Building and running

**The Godot version** (`godot/`, Godot 4.7.2 standard, installed on the owner's machine at `C:\Tools\Godot`): open `godot/project.godot`, or run `C:\Tools\Godot\Godot_v4.7.2-stable_win64_console.exe --path godot`. After adding files, import once (`--headless --path godot --import`) so new assets and translations exist. Tests: `node tools/godot/test.mjs <name>` runs `godot/tests/<name>.gd` in a window placed off screen (`--show` to watch), with screenshots in `test/`; it fails on any failed check or script error. **Tests start from test saves** (from the owner): `godot/tests/saves/*.json` hold only what differs from a new game, and `t.from_save(name, zone, at, extra)` starts there, so a test checks what it is about without playing up to it; add a save when a new situation is needed, or keep one from the game with "Save as test start" in the F1 panel. Split long tests into parts that can run alone (`node tools/godot/test.mjs world dungeons`). `node tools/godot/check-data.mjs` compares the data tables of both versions. `node tools/godot/parity.mjs [filter]` plays the same spell scenarios and creature fights (`foe-`) in both versions (Godot first, then the browser test build through Playwright, with randomness fixed) and compares every creature and you; `--trace N` shows the frame where they part. `node tools/godot/i18n-check.mjs` finds strings with no translation. The rules in `core/rules.gd` keep their answers (`mods_for`, `mile`, levels...) until a level or a pick changes: after changing `Save.d.xp` or picks by hand, call `Rules.invalidate()`. GDScript lambdas copy the locals they capture, so magic that unfolds over frames keeps its state in a shared dictionary (see `world/spells.gd`). Godot follows the system language (Spanish on the owner's machine); the title has the switch. All player-facing text goes through `tr()`, with translations in `godot/i18n/strings.csv`.

**The browser version** (frozen at v0.48) requires Node.js 18 or newer.

```
npm install
npm run build        # type-check (tsc) + dist/index.html with zone pictures in dist/maps/, and dist/arcanum.html (self-contained)
npm run check        # type-check only
```

- **`dist/arcanum.html`** has everything inside, maps included (about 20 MB). It plays from anywhere, deed pictures too: opened as a file, or in the desktop app's browser pane, which loads local files as `data:` URLs, so relative `maps/` paths can't work there.
- **`dist/index.html`** needs `maps/` beside it. Opened from `file://` it plays, but the deed pictures can't be taken, because the canvas gets tainted. Served over http they work; `.claude/launch.json` serves `dist/` on port 5180. If the pictures can't be found, the game says so instead of loading forever.
- **The version** shown in the game comes from `version` in `package.json` only (injected by `build.mjs`; "0.48.0" shows as v0.48). Bump it with each version.

### Testing with Playwright

There is no unit test suite; every change is checked by driving the real game in Chromium. Playwright is already a dev dependency and Chromium is already installed on the owner's machine.

**Playwright rule (from the owner, 16 December): never let it fill the disk.** In another project its leftover profiles once reached 280 GB.
- Start Chromium only through `launch()` in `tools/pw.cjs`, never `chromium.launch()` or `launchPersistentContext` directly. It keeps the profiles in `test/.pw-tmp/` (cleaned on every launch and on exit, even after a kill) and always closes the browser.
- Never download browsers or dependencies: no `npx playwright install`, no Playwright version bumps that need a new Chromium. `tools/pw.cjs` uses whatever Chromium is installed. If none fits, ask the owner first.

Then:

```
node tools/test/build-test.mjs      # test/test.html with window.__t (W, S, castSlot, makeEnemy, gain...) exposed
node tools/test/example.cjs         # loads a save, casts a spell at a test group, prints results, screenshot in test/
```

How checks are usually written:

- Write a save straight into `localStorage` (`arcanum-slot1`), reload, click `[data-continue]`.
- Use `window.__t` to set up the situation: spawn creatures with `makeEnemy`, teleport `W.P`, reset `W.cds`, call `castSlot`.
- Read back state, take screenshots and look at them.
- Serve the page through `page.route` on a fake origin (as `example.cjs` does), not `file://`.
- Always collect `pageerror` events and report them.

`test/` is git-ignored.

## Code layout

Plain TypeScript, no framework, bundled by esbuild into one page (`build.mjs`). The world is a `<canvas>`; menus are HTML overlays.

| File | What it holds |
|---|---|
| `src/main.ts` | Boot, the frame loop, keys and mouse, HUD clicks. |
| `src/state.ts` | The save (`S`), save slots, options, mastery levels and unlocks, choices, character stats (`charStat`, `maxHp`, `maxMana`), race effects (`raceFx`), world level (`zoneLevels`), toasts. |
| `src/world.ts` | Everything that lives only while the game runs (`W`): player, creatures `W.E`, projectiles `W.PR`, ground zones `W.ZN`, effects, the active trouble, the HUD's clickable areas. |
| `src/game.ts` | Frame update: movement, dash, ice sliding, lava, exits, entering zones (`enterZone`). |
| `src/spells.ts` | Casting: every form (`CAST`), held forms, projectiles and their impacts, traps, waves, ground zones (`spawnZone`, `updateZones`), element signatures for orb and lance. |
| `src/combat.ts` | Damage (`hitEnemy`, `deal`, `hitPlayer`), statuses (`applyStatus`, `tickStatus`, `speedFactor`), combos, dodges and blocks. |
| `src/enemies.ts` | Spawning packs (`populate`, `makeEnemy`), creature behaviour and steering, telegraphed attacks. |
| `src/troubles.ts` | Troubles: starting them, reactions, speech, solving and losing, deeds, aftermath timing, what people say later. |
| `src/quests.ts` | Quests and dialogue (`talk`), including trouble memories. |
| `src/render.ts` | Drawing the world, people sprites (`PERSON_SRC`, `mageSprite`), troubles, aftermaths, zones, the HUD, reward cards, speech bubbles. |
| `src/ui.ts` | All HTML menus: title, slots, new game (name, race, element), options, dialogue, and the grimoire (cover with `runeCircle`; sections Spells, Self, Journal; deeds). |
| `src/solids.ts` | Collisions: a grid index of rects and circles per zone (`pushOut`, `blocksMagic`, `inLava`, `onIce`). |
| `src/types.ts` | Shared types (`Save`, `Ent`, `Enemy`, `Proj`, `Zone`, `Deed`...). |
| `src/data/magic.ts` | Elements, forms, milestones, level-choice pools, combos, base numbers (`FORM_BASE`), element signatures (`BALL_SIG`, `LANCE_SIG`). |
| `src/data/world.ts` | Creatures, zones (`composedZone`), dungeons, quests, character tree, villagers. |
| `src/data/troubles.ts` | Trouble kinds (reactions per element, fits, lines, what each element did) and places (who, where, memories), rewards. |
| `src/data/races.ts`, `names.ts`, `icons.ts` | Races and their numbers; the name generator (ported from the Cartographer); element and form icons. |
| `src/data/maps/*.ts` | Generated from Cartographer maps by `convert.py` (size, solids, names, layout). Don't edit by hand. |
| `src/index.html` | The page and all CSS. |
| `src/assets/` | Images. `asset:name.png` strings are inlined by the build (name must match `[\w-]+`); `map:name.webp` zone pictures are copied to `dist/maps/` and loaded separately. |

Conventions:

- **Data-driven:** numbers and content go in `src/data/` tables, so tuning is one place. Comments explain why, in plain English.
- **Saves:** add new save fields as optional, with defaults filled in `loadSlot` (`state.ts`), so old saves keep working. Bump a zone's `ver` when its map changes (old saves then start at its entry).
- **Control:** stuns, freezes, roots, holds, pushes and pulls on creatures always go through `stunE`, `freezeE`, `rootE`, `shove` or `control` in `combat.ts`, never by setting `e.stun`, `e.frozen`, `e.st.plant` or `e.kx` directly. Those apply the elite and boss resistance (`CONTROL` in `data/magic.ts`), which builds up per kind and fades.
- **Nothing starts instant:** forms travel from the gem at the speeds in `TRAVEL`, and spell speed makes them faster. An instant version is a mastery reward for later.
- **Troubles** use a stand-in creature in `W.E` (`trouble` field) so every spell form reaches them; `hitEnemy` hands those hits to `troubleHit`. Anything that loops over `W.E` for creature behaviour must skip `e.trouble`.
- **No SVG images on the canvas.** They would taint it and break the deed pictures; use PNG (the mouse prompts were converted for this reason).
- **World text** uses `wtext` (outlined), HUD text `inkText`. While the book is open `W.quiet` hides all world text and the HUD.

## Element signatures (the current design thread)

Each element has a role, and **each element-and-form pair gets its own behaviour designed by hand around that role**. The theme stays and the shape changes per form; never copy one effect onto every form. The **orb is the simplest** expression of each element, and the more interesting effects come with later forms. Each new form should be one step richer.

- **Orbs** (`BALL_SIG`): fire explodes in a circle (only the target burns); water splashes in a cone behind its target; lightning jumps to a second enemy; steel is a heavy slug that pierces one; earth knocks back with a short stun; wind blasts away; sand leaves a dust puff that slows a little; frost chills hard; plant roots the target; steam leaves a short puff.
- **Lances** (`LANCE_SIG`, a line that grows from the gem and pierces everything): fire leaves burning ground; water is a jet that bunches enemies at the tip; earth's spikes burst up behind the crack, one after another, and stun; wind drags enemies toward you; lightning forks at the tip; steel is transmutation (alchemy circle, blades from the ground, harder per enemy in the line); frost pins the first enemy; plant leaves vines that root whoever crosses; sand scours at double strength; steam leaves a wall of steam.
- **Planned map for later forms** (not promised): water nova = whirlpool that drags enemies together; sand nova = sand prison; plant trap = seed that bursts into roots; frost wave or nova = freezing ice field; steam nova or channel = lingering cloud; steel wave or a steel milestone = a transmuted fence enemies can't cross. The whirlpool, cloud, ice, seed and steam zones already exist in `spells.ts` (`ZONE_SIZE`, `updateZones`), unused by the orb.
- The owner's example combo, which should need several forms: water nova groups them, sand nova holds them, a fire orb or meteor lands in the middle.
- **Process:** propose a table of all ten behaviours for a form, mark favourites and doubts, let the owner change them, then build, test each element on a test group, and ship. The spell's name comes out of the effect, never the effect out of the name (owner, 23 December); `docs/nombres-hechizos.md` keeps loose ideas for names, which bind nothing.

## Maps and sprites from the Dungeon Cartographer

The Dungeon Cartographer (*Cartógrafo de Mazmorras*) is the owner's own D&D map editor and game table: a single, very large HTML file with map generators (villages, roads, dungeons), floors, paths, objects, people and races. They tweak its generators and models themselves. Arcanum uses it as the art source: zone pictures, collisions and people all come from it. The tools in `tools/carto/` drive the app headlessly with Playwright through its **export mode**: `carto.cjs` opens `cartografo.html?export&lang=en` and waits for `window.CARTO` (`render`, `person`, `people`, `generate`, `options`, `solids`, `name`, `info`). No clicking, no patched copies. **Needs Cartographer v880 or newer**; older copies fail with a clear message. They take the path to `cartografo.html` as an argument (on the owner's machine: `C:\Users\Nogal\Documents\ClaudeCode\Artifacts\DND\cartografo.html`). The owner is still improving export mode, so expect more in later versions (dungeon floors via `generate` + `solids` are the obvious next use; there is no volcanic road yet, so Cinder still goes through `remix.py`).

Pipeline for a zone:

1. **Make the map file** `maps/<name>.carto.json`:
   - **Compose** a large outdoor area: `python3 tools/carto/compose.py <recipe> [seed]`. Recipes live in `RECIPES` in the script:
     - zones of other floors (value noise), keeping 2 or 3 floors per large map;
     - one road with branches (`br`, widths `bw`) so paths join without seams, the way the app's village generator does it;
     - rivers (water, lava, chasm, frozen) with bridges where the road crosses;
     - pools, painted blobs, walls;
     - clearings for creature packs and a boss arena;
     - rock formations and scatter on the quarter-square grid, turned and sized;
     - a gentle-to-dangerous gradient away from the village.

     It also writes `maps/<name>.layout.json` (exits by name, clearings, boss), and runs a reachability check.
   - **Generate** one with the app's own generators: `node tools/carto/generate.cjs <cartografo.html> <kind> "<description>" maps/<name>.carto.json [seed]` (kind is `village`, `road`, `dungeon`...; `CARTO.options(kind)` lists what a description can ask for). It prints what the app understood and what it couldn't do, and saves the seed beside the map.
   - **Re-theme** one: `python3 tools/carto/remix.py <in> <out> cinder`.
   - Or the owner exports a map from the app. Hollowmere is a generated village, with roads added by hand in its JSON.
2. **Render** it with the app itself: `node tools/carto/render.cjs <cartografo.html> maps/<name>.carto.json <out.png>` (`CARTO.render(doc, {px: 70})`). Labels, exit markers and people are left out (`KEEP_NPC=1` keeps people).
3. **Convert:** `python3 tools/carto/convert.py maps/<name>.carto.json <out.png> <name> 48 64` writes `src/assets/<name>.webp` and `src/data/maps/<name>.ts`. Solids are rects and circles with a kind; the kinds are shared in `tools/carto/shapes.py`:
   - TALL (blocks walking and magic)
   - LOW (blocks walking)
   - LAVA
   - ICE

   `shapes.py` also says which floors and objects count as what.
4. **Use it** in `src/data/world.ts` with `composedZone(id, name, map, ground, lvl, packs, boss, ways, entry)`; exits and arrival points come from the layout (`edge()`, `arrive()`).

**Troubles' art** (building damage states, the ten elements' marks, aftermath stamps, and scenes such as the cart): `node tools/carto/troubles.cjs <cartografo.html> [scenes]` (Cartographer v891+) writes `godot/assets/troubles/` and `art.json`; then `node tools/carto/conjures.cjs <cartografo.html>` (v906+) adds the conjurings' art; see `docs/godot-port.md` after v0.54.

**People** (villagers, the player's mage in every race and robe colour): `node tools/carto/people.cjs <cartografo.html>` writes `src/assets/person-*.png`, one `CARTO.person(spec, {px: 70})` call per sprite (transparent PNG). The mage is `npcWizardTop` with `hat: 'off'`, `beard: 'none'`; orcs get green skin. `CARTO.people()` lists the models and their options.
- Sprites are 140×140 px, with the body centre at (71, 72).
- The staff gem position differs per race (`GEM` in `render.ts`, measured from the sprites), because races differ in size.
- For Godot (`node tools/carto/people.cjs <cartografo.html> godot/assets/people`), the mage has no staff (Cartographer v899+): three poses (book, cast, run) with three variants each, and `palms.json` with where the hands are; `people.cjs <cartografo.html> godot/assets/people hands` adds the push and carry poses (v997+), `rest` instead the mage with free hands; `women [race]` draws everything of the mage as a woman and `walk [race]` the calm walk and the idle shifts of both (about 8 s a race; run the five side by side); `folk` only the villagers.

The capital's big buildings: `python tools/carto/halls.py <cartografo.html> [hall]` composes each one square by square, draws it and writes its zone (`halls.cjs pieces` for what moves, such as the bell).

The capital: `python tools/carto/city.py <cartografo.html> [zone]` draws each quarter (about two minutes each; run the two side by side) from one plan of the whole hill, in polar coordinates; `data [zone]` writes only the zone's data and `plan` a quick look at the plan. What it is built with (walls, stairs, floors, how a straight drawing is turned with its light right) is in `town.py`, what the houses are made of (shapes, heights, porches, the ground behind) in `homes.py`, what the open houses hold in `rooms.json`, and `reach.py <zone>` checks that you can walk everywhere. It refuses to write a map where two houses overlap. Things inside a house are placed in the house's own squares (`Settle.spot(zone, house, x, y)`), so they go with it when the plan changes. `node tools/carto/workshops.cjs <cartografo.html>` draws the boats, crane and stakes. `python tools/carto/wire.py` draws the wire house's own things (ring, carts, plates, basket) by itself, in the same manner, and `kilns.py` Madda's kilns, their fires and the tiles; both draw with `draw.py`.

The front views' stand-in art: `node tools/front/export.cjs` draws the scenes by code and writes them in layers, with their places, to `godot/assets/front/`; the final art comes in the same shape. The Archive's baths seen from above: `node tools/carto/baths.cjs <cartografo.html>` (v1007+).

Dungeons are composed by our own tools from Cartographer pieces (`spire.cjs`, `forge.cjs`), never by its dungeon generator. Stoneheart Deep's ground is carved by `tools/carto/deep.py` (solids and heights; positions match `data/deep_data.gd`); with the path to `cartografo.html` it also draws both floors, through `deep.cjs` (Cartographer v987+: its mountain as walls, with a fine outline, over its mine floors). Its mechanisms, golem and Stoneheart come from `node tools/carto/mine.cjs <cartografo.html>` (v996+).

## Open issues to keep in mind

- Stormcrag may be hard at its entrance; lava may hit too hard; Rimewater's levels rise from the Stormcrag side to the Saltmarsh side.
- Enemies don't look for a line of sight before casting, nor lose you behind things.
- Hollowmere still uses its older all-tall collisions.
- At 1280×720 a couple of character-tree cards clip a line.
- The water orb's whirlpool strength and the zones in general have had no real playtesting yet; the owner should play orb and lance before more forms pile on.

## Version history (short)

- v0.2–v0.10: mastery progression, character tree, Hollowmere, dungeons and seals, derived magic, held forms, two-option milestones, infusion.
- v0.11–v0.29: menus and saves, base elements standing alone, element rules for enemies, burning stacks, the ARPG HUD, weaker start, running, dash, perfect dodges, the shield.
- v0.30–v0.33: the map pipeline. Hollowmere and the outdoor zones from the Cartographer; large composed zones.
- v0.34–v0.36: joined paths and formations; the three collision kinds and lava; the four starter roads and the world level; Rimewater and ice.
- v0.37–v0.38: notifications; quests turned in to their giver; Cartographer people; robe colour; element-tinted gem.
- v0.39–v0.42.2: the grimoire as the whole interface:
  - the cover's magic circle
  - the open book with Journal, Spells and Self
  - names and the Profile page
  - rune circles for elements and forms, with mastery shown as orbiting points that light up in gold
- v0.43: races, map preloading, HUD fixes.
- v0.44–v0.45.1: Troubles; the reward card; deeds in the grimoire; aftermaths; memories.
- v0.46–v0.47: element roles and signatures for the orb and the lance.
- v0.47.1–v0.47.2: version from `package.json`, the self-contained `dist/arcanum.html`, descriptions that match the code.
- v0.48: control resistance on elites and bosses, per kind; combos only where statuses meet; every form travels from the gem (speed matters everywhere); area makes every orb bigger; "+X% damage to {status} enemies" counts only that element's status.
- Godot, v0.49 to v0.113.1: one row per version in `docs/design.md`, newest on top.

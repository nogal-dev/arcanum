# Arcanum

A single-player ARPG about a wandering mage who sets out to master every element and every form of magic. No equipment and no main story: power comes from magic itself, and the endgame is having all of it and combining it freely.

The full design lives in the shared design doc. This repository holds the playable game and design prototypes.

## Building

Requires Node.js 18 or newer.

```
npm install
npm run build
```

This type-checks the code (`npm run check` does only that) and writes the page to `dist/index.html`, with the zone pictures beside it in `dist/maps/`. Open `dist/index.html` in a browser to play (keep the `maps` folder next to it).

## What is in the game (v0.28)

- **Every base element stands on its own:** fire burns: each fire hit adds a stack of burning (3 at first, up to 6 with mastery and 9 with Stoke), and each stack burns for a set amount that does not depend on the hit; earth hits 30% harder and staggers (a short stun); water builds layers of soak, so every third water hit on the same enemy crashes for 60% more and splashes; wind spells recover and fly 15% faster, crit 15% more often and push enemies away. Their statuses still feed combos on top. Magic moves at its element's speed: wind fastest, then fire, water, and earth slowest; derived elements sit between their parents, except lightning, the fastest of all. Enemy elements follow the same rules on you, a little softer: fire burns you, earth hits you 15% harder and staggers you, water soaks you and crashes at 3 layers for 25% more, wind pushes you.
- **Races:** chosen once, at the start, like your first element; each changes how your mage looks in the world (Cartographer sprites in every robe colour) and gives one trait that works with every kind of magic. Human, Steady growth: +15% character experience. Elf, Quick to learn: magic you have not opened yet grows 30% faster, 10% less maximum health. Dwarf, Deep roots: past base mastery, mastery comes 20% faster, +15% maximum health, the dash recovers 15% slower. Halfling, Nimble: the dash recovers 25% faster and dodging enemy magic teaches 30% more. Orc, Battle-hardened: being hit by enemy magic teaches 50% more, +10% maximum health, dodging teaches 25% less. All the numbers are in `src/data/races.ts`. Older saves are human.
- **Your name:** a new game asks for your mage's name, or rolls one with the Dungeon Cartographer's name generator, from your race's people. Change it on the Profile page; older saves get a rolled name.
- **Menus:** a main menu (Continue, New game, Load game, Options) with three save slots. A save from before v0.11 moves into slot 1. Esc pauses the game (the grimoire, below). Options: damage numbers, screen shake, interface size, and a list of the controls.
- **Weak start:** the ball fires about 1.25 times a second and firing nonstop empties your mana in about 10 seconds; every form costs more mana and regeneration is lower, so mana cost, regeneration and cooldown upgrades matter.
- **Running:** hold Shift to run 40% faster (more with movement bonuses and the Long stride node); you cannot cast while running.
- **Dash:** Space dashes a short way and makes you briefly untouchable, from the start; dashing through enemy magic that would have hit you is a perfect dodge, which teaches 50% more mastery than an ordinary dodge. The Blink node makes the dash go further.
- **Shield:** a fifth base form taught by Old Maren. Raise a shield in front of you for 0.6 s to block enemy projectiles and line attacks from the front; you can't cast while it is up. A block in its first 0.2 s is a perfect block (more mastery). Enemies touching it get your element's status.
- **Pacing:** every mastery level costs at least 60, so early levels take real time (about ball 2 after the first quest, 3 with the away bonus).
- **Solid world:** trees, boulders, walls and buildings block walking and magic (yours and the enemies'), so they give cover; small rocks, stumps, logs, water and chasms block walking but magic flies over them. Creatures collide too and steer around obstacles. Ice can be walked on but you slide. Lava can be walked into but burns: 8% of health every half second plus a fire burn (a quarter of that for fire creatures and bosses); dashing over it is safe, and pushing creatures into it works. What blocks what is one table, `tools/carto/shapes.py`, used by both map tools; the game side is `src/solids.ts`.
- **Maps from the Dungeon Cartographer:** Hollowmere (a generated village, with a road added for each direction) and four large areas of 100 by 60 squares (4800 by 2880 units), composed by `tools/carto/compose.py` from the Cartographer's own floors, paths and objects (two or three floors in large zones; one road whose side paths are branches of the same path, as the Cartographer's village generator does, so they join without seams; rock formations placed on the quarter-square grid, turned and in several sizes): the Cinder Road (ash and volcanic rock, two lava rivers with stone bridges, lava pools, boulder fields, obsidian and lava vents, rock walls), the Saltmarsh (swamp and bog water, a log causeway, a foul river, ponds, willows and reeds), Stormcrag (a basin under cliffs, snow on the high ground, a chasm, pines) and Greystone Quarry (dry meadows, then cracked quarry ground, flooded pits and rubble). Each recipe keeps the gentle part near the village and the dangers past halfway. Creature groups stand in open clearings, bigger and mixed further from the entry; each zone has 13–15 groups and a boss arena. The pictures and their solids (buildings, trees, walls, cliffs, rivers) come from the Cartographer, scaled so one map square is 48 game units.
- **Casting in the village:** you can cast in Hollowmere too (to help with troubles, or just to try your spells); casting only teaches mastery out in the world, so the village is not free practice.
- **Troubles (magic beyond combat):** situations in the world that magic can solve, each reacting to every element in its own way: some help a lot, some a little, some make it worse, and the first time each element touches it the game says what it does. The element that did most of the work decides the fit (perfect, good or works); better fits teach more mastery and experience, and the first time you solve a kind of trouble with a new element teaches more still. Finding out what an element does teaches a little even when it makes things worse. A trouble you made worse on purpose counts as razed (groundwork for a karma system later). The first one: Pell's farmhouse in Hollowmere catches fire when you come near (once you know an element that can help); water and sand are perfect, frost good, steam and earth work, while fire, wind, plant and lightning feed it. Left at full blaze for 25 seconds it burns down, and is rebuilt after a while. The journal's Field notes tab records what each element did and how each place ended. Kinds and places live in `src/data/troubles.ts`.
- **Loading:** while the main menu is up, the game loads the place Continue leads to and the places next to it; in the world it always keeps the zones next to yours loaded, so walking from one to the next has no wait. If a picture is not ready yet, a short loading screen shows instead of a half-drawn world.
- **Interface:** the game fills the window; wider screens see more of the world. ARPG layout: health and mana at the bottom left (an orb with a mana arc carrying its number, and your level at its top left; or bars, chosen in Options), spells at the bottom right, experience as a purple line in 10 segments along the bottom, boss bar between them, Menu with the upgrade badges under it at the top left, the zone name at the top centre, the quests icon (always there; opens the journal) and up to 3 pinned quests at the top right (pin them in the journal). Notifications appear above the experience line, two at most: a third pushes the oldest out.
- **People:** villagers and you are drawn with people from the Dungeon Cartographer, seen from above (`tools/carto/people.py` renders them with transparency). Villagers turn to face you when you come near. You are a young mage without a hat, turned towards where you aim, in a robe colour you choose on the character screen (C); the staff's gem shines with the element you last cast. Text over the world (area titles, names, exits, damage numbers) has a dark outline so it reads on any ground.
- **The grimoire (pause):** Esc or Menu opens your grimoire, closed, over the dimmed world: it grows out of your mage and shrinks back into it when you resume. Its leather takes your robe colour. The cover has Resume, Options and Save and return; bookmarks come out from between the pages (Spells T, Self C, Journal J); and a magic circle of the elements, different for every player: the element you started with at the heart, the other three base elements on a triangle around it, and each element made from two others exactly between its parents (on the ring between two outer elements, or halfway along a spoke from your first element). Each line is drawn in the colour of the base element it comes from. Runes are dark until learned and flare the first time you see them lit. Mastery shows as points orbiting each rune, with no numbers: one point from mastery 2, two from 6, three from 10, four from 15, five at base mastery (20). Deep mastery lights them up in gold one by one (21–22, 23–24, 25–26, 27–28, 29), and at 30 the ring they sit on lights up too (forms, whose base mastery ends at 30, step in proportion). In the book, a rune with a choice waiting has a pulsing gold edge. The same runes appear in the book's Elements and Forms circles.
- **The grimoire, open:** J (or the Journal bookmark) opens the book on two parchment pages, with tabs along the top (Q and E turn them) and the bookmarks on the right. Journal: quests (pin them, see who gives the reward), combos, seals and knowledge, a list on the left page and the details on the right. Spells (T): Spells, where you make your four spells (the four on the left, the chosen one opened on the right: element, form, infusion, and what it does); Elements and Forms, each a circle of runes like the cover (your first element, or the ball, at the heart; every blend between its parents; the shield apart), click a rune to see its levels and choices on the right; and Insight. Self (C): your Profile (portrait, name, the runes you know, your journey and all your numbers at a glance), the character tree across both pages with no scrolling (three branches left, two right), and the mirror (robe and the grimoire's leather). Spells and the tree are written on dark night pages. While the book is out the world stays behind it with no interface or writing, only the place and its people. The book is bigger. T, C and J switch between the sections, or close the book if you are already there; Tab and Esc close it.
- **Spellbook:** when several levels have a choice waiting, their cards glow one after another, top to bottom, like a wave.
- **Quests are turned in:** a finished quest's reward waits with whoever gave it (a gold "!" over their head). Its notification flies to the top right when it leaves: into the quest's pinned card, which then reads "Quest completed! Go to … to get your reward", or into the quests icon, which shows how many rewards are waiting.
- **Start:** choose one of four base elements (fire, earth, water, wind). You begin with that element and the ball form.
- **Mastery:** every element and form has its own mastery. It grows by casting, by hitting, by being hit by enemy magic and, most of all, by dodging it. Using something also teaches its neighbours in the tree at a quarter of the rate.
- **Spellbook grids (T):** a grid for elements and one for forms. Base elements and forms sit on the diagonal; above it, the fusion of each pair; below it, the combo between two elements (and, later, form imprints). Every level offers a choice of two small upgrades; the skipped one opens 10 levels later (deep mastery). Milestones give big variations. Every milestone of all ten elements and ten forms is a two-way choice; once deep mastery opens the skipped option, the two merge into a stronger version.
- **Magic so far:** four base elements (fire, earth, water, wind) and six fusions (steel, steam, lightning, plant, sand, frost); five base forms (ball, lance, nova, channel, shield) and six fusions (chain, trap, orbit, wave, beam, aura). Channel, Orbit, Beam and Aura are held spells that drain mana while you hold the button.
- **Spell slots:** four slots, each an element plus a form, set in the spellbook (T or Tab), the Spells section of the grimoire.
- **Infusion:** once a spell's element reaches mastery 10, its slot can be infused with another element you know. The infused element applies its status (a chance, then always, then at full strength as its mastery grows) and the spell carries one of its chosen milestones per 10 levels of its mastery. An infused spell sets off its own combo only when both elements are at mastery 20.
- **Arcane insight:** a level for every 5 total mastery, each with a small general reward, plus landmark rewards for breadth. The spellbook only shows magic you have seen and levels you can see ahead.
- **Combos:** hitting an enemy carrying one base element's status with another base element (Steam, Forge, Overload, Entangle, Freeze, Sandstorm).
- **Character (C):** levels from defeating enemies and quests; a 25-node tree (five branches of five) with free respec.
- **World:** Hollowmere, a village with houses, an inn, a farm and villagers to talk to, and four roads out of it, one per base element: the Cinder Road (fire, east), the Saltmarsh (water, south), Stormcrag (wind, west) and Greystone Quarry (earth, north). Every area starts at creature level 1 near the village and reaches 5 in front of its dungeon, where the element's dangers are (lava, deep water, cliffs and a chasm, flooded quarry pits) and a guardian waits (Cinder Warden, Rime Witch, Tempest Lord, Quarry Colossus). So any element can be your first, and any road your first road. Enemies cast elements and forms, with warnings you can dodge.
- **Second ring (started):** areas for the derived elements, each between the roads of its two parents. The first is Rimewater (frost, creature level 6–10), reached from both Stormcrag and the Saltmarsh: snow, ice walls, a frozen river and a frozen lake you slide on (your speed follows your input slowly on ice, and pushes and dashes carry far, so wind can blow creatures across it), with Rimelings, Glacial hulks, Frost archers and the Rimeheart waiting out on the ice.
- **World level:** every seal (a dungeon conquered) raises the creatures of every area and every dungeon by 3 levels, conquered ones included, so every element has something to fight at every stage. The current levels show under the area's name.
- **Four dungeons**, one per base element, all starting at level 4–7, each with three floors that add lance and nova to the ball one at a time, a hazard, a boss with a signature form you have not learned yet, and a seal for the first clear:
  - **The Ember Forge** (fire, at the end of the Cinder Road): erupting floor vents; the Forgemother circles herself with orbiting fire (Orbit).
  - **The Drowned Archive** (water, at the end of the Saltmarsh): a tide that soaks and slows you off the platforms; the Abyssal Archivist sends rolling waves (Wave).
  - **The Sky Spire** (wind, at the end of Stormcrag): gusts that push you toward pits; the Gale Sovereign lunges about and fires bolts that ricochet off the walls (Chain).
- **Stoneheart Deep:** the earth dungeon, at the end of Greystone Quarry. Floor 1 creatures throw balls, floor 2 adds lances, floor 3 adds novas; each floor is sealed until cleared, and rocks fall from the ceiling. The armoured Stoneheart only takes full damage while staggered, stunned or cracked open, and its traps are your first glimpse of the trap form. The first clear earns the Seal of Stone.
- **Learning derived magic:** a derived element or form must be seen first. Facing it teaches only its first 2 levels; after that it grows from practising its parents, and it opens at 3 levels of its own with both parents at 5.
- **Away bonus:** every 6 minutes away gives 1 minute of double mastery and experience, up to 30 minutes, spent only while adventuring outside the village.
- **People:** Warden Tobin gives a chain of four quests, rewarded when you come back to him (creatures on any road, any road guardian, any dungeon master, all four guardians); Old Maren teaches the nova, lance and shield forms, and a second element after your first road guardian falls.

## Code layout

- `src/data/magic.ts`: elements, forms, milestones, level-choice pools, combos, base numbers.
- `src/data/world.ts`: enemies, zones, quests, character tree.
- `src/state.ts`: save data, mastery levels and unlocks, choices, character stats.
- `src/combat.ts`: damage, statuses, combos, and element milestone effects on hit and on death.
- `src/spells.ts`: the six forms and their milestones; projectiles, traps and waves.
- `src/enemies.ts`: spawning, enemy behaviour and telegraphed enemy attacks.
- `src/game.ts`: the frame update, movement, zones and exits.
- `src/state.ts` also holds the save slots and the options.
- `src/solids.ts`: collisions (what blocks walking, what blocks magic, lava).
- `src/data/names.ts`: the name generator, taken from the Dungeon Cartographer.
- `src/render.ts`, `src/ui.ts`: drawing the world and HUD; the main menu, pause, options, spellbook, character, journal and dialogue screens.
- `src/data/icons.ts`: element and form icons.
- `src/assets/`: images. Small ones (panel border, runes, cursor, menu icons, mouse prompts), referenced as `asset:name.png`, are inlined by the build with the fonts from `@fontsource`. Zone pictures, referenced as `map:name.webp`, are large, so the build copies them to `dist/maps/` and the game loads them from there (only the last three used stay in memory).
- `prototypes/spell-tree/`: the standalone spell tree prototype.

Element milestones are written as effects that run when a spell of any form hits or kills, which is the hook infusion will build on.

## Credits

- Element and form icons: Lorc, Delapouite and Carl Olsen, from [game-icons.net](https://game-icons.net), licensed [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/).
- Panel border, runes, cursor, menu icons and mouse prompts: [Kenney](https://kenney.nl), CC0.
- Fonts: Cinzel and Alegreya Sans, SIL Open Font License.

## Notes for interface work

- Centre text in a circle or frame by its visible ink, not its character box: `inkText` in `src/render.ts` for the canvas, `inkOffset` in `src/ui.ts` for menus.

## Maps from the Dungeon Cartographer

Some zones are drawn from maps made in the Dungeon Cartographer (a separate app, not in this repository).

1. Keep the map file in `maps/<name>.carto.json` (exported from the Cartographer, composed, or generated).
   - **Compose** a large area (the outdoor zones): `python3 tools/carto/compose.py <recipe> [seed]` with a recipe from `RECIPES` in the script (size, base floor and patches, roads and branches, rivers and bridges, pools, walls, clearings, exits, scatter lists). It writes the map and `maps/<name>.layout.json` (exits by name, clearings, boss arena). The map opens in the Cartographer like any other, so it can be touched up by hand there.
   - **Generate** a small one with the Cartographer's road generator: `node tools/carto/generate.cjs <path to cartografo.html> "A stretch of outdoors" "a swamp road" maps/<name>.carto.json`.

2. Render it to a clean image with the Cartographer itself (labels and NPC tokens are stripped):
   `node tools/carto/render.cjs <path to cartografo.html> maps/<name>.carto.json <out.png>`
3. To re-theme a generated map first (for example desert to burnt land): `python3 tools/carto/remix.py <in.json> <out.json> cinder`.
4. People (villagers, the player's mage): `python3 tools/carto/people.py <path to cartografo.html>` writes `src/assets/person-*.png`.
5. Turn it into game data: `python3 tools/carto/convert.py maps/<name>.carto.json <out.png> <name> 48 64`.
   This writes `src/assets/<name>.webp` and `src/data/maps/<name>.ts` (size, solids, building names, road ends, and the composer's layout if there is one).
6. Use it in a zone: `composedZone` in `src/data/world.ts` for a composed map (exits, arrival points, creature groups and boss come from its layout), or by hand with `art`, `houses` from `rects`, `rocks` from `circles`, and your own names, people and exits. Bump the zone's `ver` when its map changes, so old saves start at the zone's entry.

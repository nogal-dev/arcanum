<!-- Exported from the shared design doc (claude.ai doc EtRNE5BKWTgrRMd4HaXpNb, revision 126) on 16 December 2026. From now on this file is the one to keep current: update it with each version (the reasoning per system and the versions table at the end). -->

# Arcanum design doc

Dec 15, 2026 @Nogal

## Vision

Arcanum is a single-player ARPG, born from a love of elemental magic in games and anime, about a wandering mage who sets out to master every element and every form of magic. It borrows one idea from incremental games: the endgame is having everything and combining it freely, instead of grinding for one build at a time. You start with one element and one spell, travel a persistent world, fight, take quests, and learn magic by using it and by facing it.

Pillars:

- **Mastery drives everything.** You never outgrow a spell. You get better at fire and better at the orb form, and every fire orb you cast grows with you.
- **Persistent, not run-based.** One continuous journey through an expanding world. No waves, no resets.
- **Long, but not endless.** The endgame is having everything: every element, form and variation available, so a new build takes minutes to set up, not 30 more hours of grinding.
- **No filler.** Every unlock changes how you play or is a chunk you notice. No twenty nodes of +1 health.
- **Respect the player's time.** Free respec, no punishment for experimenting, no idle strategy that beats actually playing.

What the game is and is not:

- **Single player.** No multiplayer.
- **Magic only, no equipment.** Power comes from using, facing and discovering magic, not from gear or loot.
- **No main story.** You fight monsters, take quests and clear dungeons; the world gives you things to do, not a plot to follow.
- **Content for full power.** Once you have everything there must be enemies and challenges worth using it on, so the game needs a late game.
- **Incremental in spirit, not in genre.** The incremental idea shapes progression; it does not limit the game's scope.

### Scope

Build the foundation first: mastery, the two trees, combat, combos and a small world. Once that foundation feels good, the world, dungeons and late game grow from it. The current build is v0.2: four base elements and four derived ones, six forms, three zones and a village.

## Magic: elements and forms

Every spell is an element plus a form. The element decides what a hit does; the form decides how the spell travels. A frost orb and a fire nova are both just combinations, not separate spells to unlock.

### Base elements

Four base elements can be learned directly: **fire, earth, wind and water.**

### Derived elements

Derived elements open only after you have enough understanding of both parents. The starting set:

| Derived element | Parents | Status it leaves |
| --- | --- | --- |
| Steel | Fire + Earth | Sundered: takes more damage from every hit |
| Steam | Fire + Water | Scalded: damage over time, deals 25% less damage |
| Lightning | Fire + Wind | Shocked: takes 25% more damage |
| Plant | Earth + Water | Rooted: cannot move |
| Sand | Earth + Wind | Mired: slowed 40% (60% with Quicksand; 20% on you). Until v0.60.3 it was Scoured: 10% more damage taken, slowed 15% |
| Frost | Water + Wind | Chilled: slowed |

Every pair of base elements now has a fusion, so each base element has three. The spellbook shows them as a grid: base elements on the diagonal, the fusion of each pair above it, and the combo between the pair below it.

More can come later, including elements that need a derived element as a parent. Light and dark are planned for the late game.

### Forms

Forms mirror elements: four base forms and a fusion for each pair. Channel is the fourth base form: a held spell that keeps flowing while you hold the button and drains mana each second. Its fusions are held spells too.

| Form | Made from | What it does |
| --- | --- | --- |
| Orb | Base (you start with it) | A projectile that bursts on impact |
| Lance | Base | A line that pierces everything in its path |
| Nova | Base | A ring that hits everything around you |
| Channel | Base (taught by Old Maren after your first seal) | Hold: a stream into the enemy you aim at |
| Chain | Orb + Lance | Strikes one enemy, then jumps to others |
| Trap | Orb + Nova | Marks the ground; it erupts after a delay |
| Orbit | Orb + Channel | Hold: orbs circle you and strike what they touch |
| Wave | Lance + Nova | A wide arc that rolls forward |
| Beam | Lance + Channel | Hold: a continuous piercing ray |
| Aura | Nova + Channel | Hold: a field that pulses around you |

Below the diagonal of the forms grid is the space for form imprints, later.

## Mastery

Mastery is the main progression system: each element and each form has its own mastery level, and raising them is what makes the game expand.

### How mastery is gained

- **Casting.** Any spell trains both its parts: a fire orb gives fire mastery and orb mastery. This gain is the same whatever you hit, so weak enemies are a fine place to practise.
- **Facing magic.** Being hit by an element or form teaches it. This works even for elements you cannot cast yet, so a frost cave can teach frost before you have it.
- **Dodging.** Narrowly avoiding an enemy spell gives more mastery than being hit by it, so good play is rewarded and standing in fire on purpose never pays off.
- **Quests and teachers.** People in the world can teach or deepen an element or form.

Stronger enemies are worth more because they use more elements, more forms and rarer magic, not because hitting them gives more.

### What mastery gives

- **Automatic power.** Each mastery level raises that element's or form's damage on its own, with no nodes to click.
- **Milestones.** Set mastery levels open variations in the spell tree (next section).
- **New elements.** Understanding both parents opens a derived element.

### Keeping it from becoming a grind

Mastery comes faster for things you have barely used, with diminishing returns on what is already high. That rewards trying new combinations instead of spamming one spell for hours.

## Spell tree

The spell tree holds only spell-related unlocks, and every node changes how a spell behaves. Nodes open at mastery milestones; you then choose which ones to turn on.

There are no advanced spells that replace basic ones. Instead, the same spell gains variations you can toggle. A fire orb can become a splitting, bouncing orb that trails flame and makes enemies explode, and it is still your fire orb.

Example milestones:

| Requirement | Variation |
| --- | --- |
| Fire 5 | Burning stacks up to three times |
| Fire 10 | Burning enemies explode when they die |
| Orb 5 | Orbs split in two on impact |
| Orb 10 | Orbs bounce to another enemy |
| Fire 10 + Orb 10 | Fire orbs leave a trail of flame |

Basic stats such as damage scaling come from mastery levels automatically, so the tree never needs filler nodes. In the endgame every variation is unlocked and players can combine them freely.

### Level choices and deep mastery

Every mastery level gives something. Each level between milestones offers a choice of two small upgrades, such as +10% damage or +10% area. The option you skip keeps growing and unlocks 10 levels later. Base mastery ends at 20 for elements and 30 for forms; the 10 deep mastery levels after that exist to open everything you skipped.

**Rule: the two options are always the same kind of upgrade,** so neither is the obvious pick and the choice is about playstyle. Element pairs: damage or cooldown recovery; status duration or status strength; critical chance or area; mana cost or spell speed; damage to enemies with its status or combo damage. Form pairs: damage or cooldown recovery; area or range; critical chance or damage; mana cost or speed; critical chance or area.

**Status strength amplifies the main property of every status:** burn damage, stagger length, push distance, water's crash bonus, frost and sand slows, the extra damage from shock and sunder, scald damage. Roots have no number, so strength makes rooted enemies take 1 damage per second per 10% strength.

### Milestone pairs

Milestones are choices too: each offers two variations, often a focused version and a spread-out one. In v0.4 the four base elements and the orb, lance and nova forms have pairs; the derived ones follow. Deep mastery opens the skipped one, and once you have both they merge into a stronger combined version instead of simply stacking.

| Orb milestone | Option A | Option B | Merged |
| --- | --- | --- | --- |
| 3 | Swift: orbs fly 30% faster | Pierce: orbs pass through one enemy | Fast orbs that pierce |
| 8 | Split on impact into two | Split midair into three | Split midair, and each piece splits again on impact |
| 14 | Ricochet once at full damage | Bounce three times, losing 25% each | Bounce three times at full damage |
| 21 | Volley of three orbs | Volley of five orbs at 80% damage | Volley of six orbs at full damage |

### What the spellbook shows

You only see magic you understand. At the start the spellbook shows the four base elements and the orb, nova and lance forms, each with only its next level visible.

- **Derived elements and forms stay hidden** until you see them: being hit by one, dodging one, or discovering the combo that points to it (Forge reveals Steel, Overload Lightning, Entangle Plant, Freeze Frost).
- **Arcane insight.** A mage who masters every element understands magic itself better. Every 5 levels of total mastery, across everything you have unlocked, is one level of insight. Each insight level gives a small, general reward, cycling through +4% damage with all magic, +8% mana regeneration, +3% cooldown recovery and +1 level of sight in every tree. These are the general upgrades nobody would spend points on; you earn them for free by learning.
- **Foresight,** a keystone in the character tree, adds two more levels of sight.
- Landmarks are one-time rewards for breadth: Elemental sense (all base elements at 1: statuses last 25% longer), Shapecraft (orb, nova and lance at 10: spells recover 10% faster), Synthesis (first derived element: derived magic learned 25% faster), Harmony (all base elements at 10: combos 30% stronger and give back mana) and Convergence (all base elements at 20: every sixth spell carries a second element, so one spell can set off a combo).

### Held forms

Channel, Orbit, Beam and Aura are held: they run while you hold the button, drain mana per second, and have no cooldown. Orbit keeps orbs circling you; Beam is a continuous piercing ray; Aura pulses against everything around you. The Forgemother's ring of orbiting fire is where most players first see Orbit.

### Shield and defensive magic

Shield is the fifth base form (v0.27), taught by Old Maren. It is a timing tool, like a parry: raise it for 0.6 seconds in front of you, it blocks enemy projectiles and line attacks from the front, then drops by itself. You cannot cast while it is up. A block in its first 0.2 seconds is a perfect block, which teaches as much as a perfect dodge. Enemies touching it get your element's status. Its milestones are Wide or Lasting, Reflect or Absorb, Thorns or Quick, Retort or Shatter, Aegis or Sanctuary.

The other kinds of defence come from fusing Shield with the other base forms (to design next):

- **Shield + orb:** several shields rotating around you.
- **Shield + lance:** a wall placed in front of you (stone wall, ice wall). It blocks your own spells too, which is its cost.
- **Shield + nova:** a barrier around you.
- **Shield + channel:** a permanent barrier you toggle on. It drains mana for as long as it is up, but you can keep casting and moving, and your spells pass through it.

## Experience and the character tree

Experience is a second progression track, fully separate from mastery: mastery makes spells stronger, experience makes the character stronger.

- **Sources:** killing enemies (elites and bosses give more than normal mobs), quests and achievements.
- **Enemy level matters for experience,** so pushing harder zones levels you faster. Low-level mobs give little experience but still train mastery.
- **Levels give points** for a character tree, separate from the spell tree.
- **Respec is free, anytime.** No gold cost for changing your mind. Saved presets let you switch layouts, such as tank and speed, in one click.

The character tree lets players shape an archetype: fast and fragile, a big tank, or somewhere in between. It holds everything that does not belong in the spell tree:

- **Stats, in chunks:** health, mana, regeneration, movement speed, cast speed, damage, defences.
- **Mobility:** a dash or blink, speed after casting, passing through enemies.
- **Defensive styles:** mana shield, bulwark (more health, slower), evasion (dodge chance, less health).
- **Keystones:** Glass cannon (much more damage, half health), Juggernaut (can't be knocked back, huge health, slower casting), Tempo (every few casts are instant).
- **Quality of life:** loot pickup radius, faster travel, a larger rested bonus.

## World, enemies and quests

The world is how you learn magic: you travel it as a wandering mage, solving quests for the people you meet.

**Maps from the Dungeon Cartographer (v0.30).** Hollowmere is now a map generated in the Dungeon Cartographer (Nogal's D&D map app), used as a blueprint scaled up for an ARPG: one map square is 48 game units. The game draws the map's picture and takes its buildings, trees, well and carts as solids; our own names, villagers and exits go on top. Since v0.32 the three outdoor zones follow the same path. Since v0.33 they are large (100 by 60 squares, about four times the old area) and composed by a script (compose.py) straight from the Cartographer's floors, paths and objects, not its road generator: the Cinder Road has ash, two lava rivers with stone bridges, lava pools and rock walls; the Saltmarsh bog water, a log causeway, a foul river, ponds and willows; Stormcrag a basin under cliffs with snow, a chasm and pines. Creature groups stand in open clearings (13–15 per zone, bigger and mixed further in) and each boss has an arena. The composed maps open in the Cartographer, so they can be touched up by hand. Zone pictures now load as separate files, so file size no longer limits map size. In v0.34 the composer joins the side paths to the road as branches of one path (as the village generator does), keeps to two or three floors in large zones, and builds rock formations on the Cartographer's quarter-square grid, turned and in several sizes. The world is now solid: tall things (trees, boulders, walls, buildings) block walking and magic and give cover; low things (small rocks, stumps, logs, water, chasms) block walking only; creatures collide and steer around obstacles. Lava can be walked into but burns everyone (8% of health every half second plus a burn; a quarter for fire creatures and bosses), so knocking creatures into it is a tactic, and dashing over it is safe. The camera sits further out (80% scale) so these bigger maps read well. The dungeons could follow (cave, crypt and mine generators); the open question is image size for the 16 dungeon floors.

**Four starter roads and the world level (v0.35).** Hollowmere has four roads, one per base element: the Cinder Road (fire, east), the Saltmarsh (water, south), Stormcrag (wind, west) and Greystone Quarry (earth, north, new). Every area starts at creature level 1 near the village and reaches 5 in front of its dungeon; the element's dangers sit in the far half (lava, deep water, cliffs and a chasm, flooded pits), with a guardian at the dungeon door. All four dungeons start at level 4–7. So you can start with any element and take any road first, and pick up a second element from the area you like. Every seal raises every area and dungeon by 3 levels, conquered ones included, so each element has something to fight at every stage. Tobin's quests now accept any road, any guardian and any dungeon master; Maren teaches the second element after your first guardian falls. A defeated guardian stays down until the game is next loaded.

Open points: the world level grows with seals, not with your strength, so a player who clears dungeons fast could hit a wall; if so, tie it to character level or let the player choose it. Later, a second ring of areas for the derived elements (lightning, frost, plant, steam…) would give late-game places beyond the four starter roads.

**The second ring (sketch, December 2026).** Six areas for the derived elements, so every element has places and creatures later in the game. Four derived elements come from neighbouring roads, so they sit on the diagonals between their parents and each links the far halves of two starter areas, making a ring road around the valley: Sand (NW, earth + wind), Steel (NE, fire + earth), Steam (SE, fire + water), Frost (SW, water + wind). Lightning (fire + wind) and Plant (earth + water) come from opposite roads, so they are the two hardest areas, beyond the ring, each opened once you hold both parent seals (a goal, not a level gate).

| Area | Element | Look | Hazard |
| --- | --- | --- | --- |
| Ironfields | Steel | Slag heaps, ore rocks, old forges | Slag pools that burn and sunder |
| The Boiling Fen | Steam | Hot springs, mist, geysers | Scalding pools; geysers that erupt on a warning |
| Rimewater | Frost | Frozen lake and river, snow | Ice you slide on; cold that slows |
| The Drift Barrens | Sand | Dunes and wind-carved rock | Quicksand that slows and drags; sandstorms that shrink your view |
| The Thunderhead | Lightning | Bare storm plateau with iron rods | Telegraphed lightning strikes; rods that chain them |
| The Old Growth | Plant | Huge ancient forest | Bramble patches that root; vines that grab |

Levels: the ring starts around 6–10 and the two outer areas 10–14, plus the world level. Derived magic must be seen before it can be learned, and these areas are where you see it; each starter area keeps one derived creature near its end as a teaser. Each area's hazard should make it play differently, not only look different. Areas and guardians first; derived dungeons later (and perhaps a final place under Hollowmere much later). With 14 areas, travel needs a shortcut between visited places (waystones). Rimewater (frost) is built first, to test the formula: in v0.36 it lies between Stormcrag and the Saltmarsh (level 6–10), with snow, ice walls, a frozen river and a frozen lake you slide on (wind can blow creatures across it), Rimelings, Glacial hulks, Frost archers and the Rimeheart out on the ice.

**The grimoire.** The menus become one book that opens over the world, not a separate screen: it grows out of the mage, the world stays visible, dimmed and paused around it, and closing shrinks it back into the mage. Pausing shows the book closed (Resume, Options, Save and return on the cover). The cover carries a magic circle of the elements (v0.39.2), different for every player: the element you started with sits at the heart, the other three base elements on a triangle around it, and each of the six blends exactly between its parents (the three blends of two outer elements on the ring between them, the three blends with your first element halfway along its spokes). Every element has its own rune with its icon, once. Each line is drawn in the colour of the base element it comes from (fire to steel in fire, earth to steel in earth). This replaced a compass layout, where the two blends of opposites (lightning, plant) always fell on the same centre point. The leather takes your robe colour; bookmarks come out from between the pages at uneven heights. A rune is dark until learned, lights up the first time, and glows brighter with mastery, so every player's cover is different. Open, the book has ribbons on the right edge (Spells, Self, Journal), tabs on top (Q/E) and two pages (list on the left, details on the right), after the Towerize compendium. Built in order: v0.39 the closed book and rune cover; v0.40 the open book with Journal and the mirror page; v0.41 Spells and the character tree, on dark night pages so the game's own cards fit in the book; v0.42 a bigger book over a quiet world (no interface or writing behind it), Self as Profile (portrait, name, runes known, numbers at a glance), a scroll-free tree and the mirror, and Spells split into making spells (room for infusions and runes), Elements and Forms as clickable rune circles (forms share the elements' shape: orb at the heart, lance, nova and channel around it, shield apart) and Insight. v0.42.1 mastery shown as a frame around each rune instead of numbers (triangle, pentagon, hexagon, each a quarter of the way to base mastery; six-point star at base mastery; gold eight-point star in deep mastery; that star in a gold circle when complete), chosen from two rounds of prototypes (rings, frames, notches, laurel); v0.42.2 replaced the frames with orbiting points, designed by nogal: none at 1, then one point from 2, two from 6, three from 10, four from 15, five at base mastery 20; deep mastery lights them gold one by one (21–22, 23–24, 25–26, 27–28, 29) so the deep steps are visible too, and at 30 the ring lights up. Choices waiting show as a pulsing gold edge.

**Control on strong creatures (v0.48).** Elites and bosses take less of every control effect (stuns and staggers, freezes, roots and holds, pushes and pulls) and build up resistance to each kind as it lands on them; it fades when that kind is left alone for a few seconds. A boss takes 45% of a fresh stun, then 36%, 27%, 18%... while a freeze right after still lands at 45%: a control mage can keep one locked down by mixing kinds, but not with one kind forever, and never several enemies at once. Elites resist the same way, more gently. The boss bar shows its resistance to each kind. Numbers in `CONTROL` (src/data/magic.ts). The owner's intent: a full control build is a real way to play (like the anime mages who just never let you move), rewarded for mixing kinds; its cost is damage, and fights with adds or two bosses at once, where you can't lock down everyone. Bosses that summon adds or come in pairs are a planned answer, so no single build works everywhere.

**Magic travels (v0.48).** Nothing starts out instant: a lance grows from your gem toward your aim and hits each enemy as its tip reaches them (earth's spikes burst up behind the crack, one after another), a nova and an aura's pulse spread out from you, a channel's stream and a beam reach out to their length, a chain jumps from one enemy to the next, and a trap arms after a moment. Spell speed makes all of it faster, so it matters on every form. Instant versions are left for mastery to grant later. Speeds in `TRAVEL` (src/data/magic.ts). The owner's principle: a spell starts as what someone who just learned it would cast, small and limited, not weak; the meteor, the instant lance or the whole row of spikes at once come with mastery. Starting instant would leave nothing to grow into.

**Area and speed on every form (v0.48).** Level choices like "+X% area" or "+X% speed" must mean something on every form, more on some than others. Area makes every orb bigger, splash or not: a big enough orb strikes two enemies close together, each with its own burst. Orbs with a splash, a cone or a zone gain more from area, since those grow too. "+X% damage to {status} enemies" counts only the spell's own element's status (a choice between going pure and mixing, against "+combo damage"); a general bonus against any status could come later from insight. "+combo damage" on derived elements does nothing yet, on purpose: combos between derived elements are planned, and the option stays until then.

**Element roles and signatures (v0.46).** Masteries personalise, but before this a fire orb and a sand orb behaved the same except for their status. Now every element has a role, and each element-and-form pair has its own behaviour built around it, designed by hand: the theme stays, the shape changes per form (fire: the orb explodes, the lance should leave burning ground, the channel be a flamethrower that grows hotter, the nova an expanding ring). Roles: fire burst, lightning chains, steel single target, earth impact control, sand holding, frost slowing to freezing, plant snaring, water grouping, wind moving enemies, steam lingering damage. Balance rule: control elements hit softer, damage elements control nothing, so going pure still works but mixing is stronger (water pulls a group together, sand holds it, a fire orb or meteor lands in the middle). Complexity ladder (v0.46.1): the orb is the simplest expression of each element, and the more interesting effects come with later forms, so each new form has room to be more than the last. Orbs: fire explodes in a circle (only the target burns; a mastery can widen the burn later), water splashes on in a cone behind its target (further reach, only behind), lightning jumps to a second enemy, steel pierces and hits hardest, earth knocks back with a short stun, wind blasts away, sand a brief puff of dust that slows a little, frost chills its target hard, plant roots the enemy it hits, steam a small short puff. Lances (v0.47), an instant line that pierces everything, so each element plays with the line: fire leaves a strip of burning ground; water is a jet that shoves enemies to the tip, bunching them; earth's spikes burst up a moment later and stun (aim ahead); wind drags enemies toward you; lightning forks at the tip to two more; steel is transmutation (inspired by Full Metal Alchemist: an alchemy circle flashes, blades burst from the ground, harder for each enemy in the line); frost pins the first enemy in a short freeze; plant leaves vines that root whoever crosses; sand scours the line at double strength; steam leaves a wall of scalding steam. Planned map for later forms (not a promise): steel wave or a steel milestone = a transmuted fence enemies can't cross; water nova = whirlpool that drags enemies together; sand nova = sand prison; plant trap = seed that bursts into roots; frost wave or nova = freezing ice field; steam nova or channel = lingering scalding cloud. The big combo (group with water, hold with sand, finish with fire) then needs several forms, a reward for a varied spellbook. Mastery direction: milestones that amplify each element's signature (fire's burn spreading to the splash, sand's cloud becoming a true prison, water's whirl becoming a vortex). Next forms, one at a time: lance, nova, then the rest.

**Races (v0.43).** Chosen once at the start, like the first element, and never changed. Each race changes the mage's look in the world (the Cartographer's top-down Mago in that race, in every robe colour) and gives one trait that works with every school of magic. The rule: every trait is either small and steady, or strong with a real cost, so none is the obvious pick. Human, Steady growth: +15% character experience. Elf, Quick to learn: magic not yet opened grows 30% faster, 10% less health (fastest early). Dwarf, Deep roots: mastery 20% faster past base mastery, +15% health, dash 15% slower (fastest late). Halfling, Nimble: dash 25% faster, dodging teaches 30% more (grows by dodging). Orc, Battle-hardened: being hit teaches 50% more, +10% health, dodging teaches 25% less (grows by taking hits; the pick for players who don't dodge). A raw damage race was left out on purpose. Names come from the race's people in the Cartographer's name generator. All numbers in src/data/races.ts for tuning.

**Troubles: magic beyond combat (v0.44).** The goal: the player should feel like a mage whose elements are tools as well as weapons, with deep world-building next to deep combat. Troubles are situations in the world that magic can solve. Each reacts to every element in its own way (a value per element: some help a lot, some a little, some make it worse), so the player does what makes sense and the world answers; there is no scripted single answer. The form matters through damage per hit (a wave douses more than an orb). The element that did most of the work decides the fit: perfect, good or works. Rewards: mastery in that element and form, character experience, more the better the fit, half again more the first time a kind of trouble is solved with a new element; finding out what any element does teaches a little, even when it makes things worse. No loot for now; later rewards can be village gratitude, teachers' lessons, cosmetics for the Mirror and the grimoire. Rules: every trouble has two or three good answers from different elements, base elements always have at least a 'works' answer, derived elements tend to be the perfect ones; a trouble only starts once you know an element that can help; leaving the place pauses it (nobody is punished for not noticing). Each element's first touch says what it does (readability). The journal's Field notes tab records it all. Implementation: an active trouble has a stand-in in the creature list, so every spell form reaches it the way it reaches enemies; hits go to the trouble instead of doing damage.

First trouble: Pell's farmhouse on fire in Hollowmere. Water and sand perfect, frost good, steam and earth work; fire, wind, plant and lightning feed it; steel does nothing. It grows on its own; 25 seconds at full blaze burns it down (rebuilt after five minutes of play). More ideas: drought-struck field, cart stuck in mud, fog on the road, frozen well, rockslide.

Showing the reward is part of the reward (v0.44.2): when a trouble ends, a card lists every part on its own line, so the player sees what a better fit earned. Saving it gives the base (20 mastery); the fit adds a bonus (perfect +100% of the base, good +50%, works +0, shown as such so players know more is possible); the first time with that element adds the base again; the form gets half; experience 30 plus the same fit bonus; each element found out this time, +5. A lost trouble gets a card too: nothing for saving it, the bad choice, and what was found out. Karma will be another line on both cards. The person in trouble reacts in speech bubbles while you work (cheering, urging you to hurry with a slow element, begging you to stop, angry if you keep making it worse). Troubles wait until you know two elements, one of which helps.

**Deeds (v0.45).** The first time a scripted trouble ends, it is written into the grimoire, which opens on it after the celebration: the left page is the situation (name, a real picture of the scene taken from the game while it burned, shown as an inked illustration, and what you found), the right page is what you did (written from what actually happened) and the reward ledger with its total. Lost or razed deeds are written in red ink with a scorched corner. The journal's Deeds tab keeps them all, one line each ("You helped Pell save his farmhouse by dousing the flames with water." or "You burned Pell's farmhouse to the ground, fanning the flames with wind."), so every mage's record is different; it is also where karma will show. Random troubles (later) keep the small card. Pictures are small JPEGs kept in the save.

**Aftermaths and memory (v0.45.1).** How you solved a trouble changes the world, not just the numbers: each ending leaves the mark of the element that did most of the work (water: soaked, puddles, drips, steam; sand: drifts; frost: icy crust, icicles, frozen puddles that melt; steam: damp stains and haze; earth: mud and clods), plus scorch marks from a close call; razed houses keep ash (wind) or embers (fire). It stays about ten minutes of play, then the people clear it. The deed's second picture is taken from it, so every player's page looks different. People remember: they comment while the aftermath is there, recall it long after with a memory of the element you used, or refuse to talk if you razed their home. Design rule this sets: every new trouble needs an aftermath per helpful element and memory lines per outcome, so design troubles around elements that leave visible marks. Aftermaths are drawn in code for now; hand-made art could replace them later.

**Karma (idea, later).** Helping earns good karma and its rewards; making troubles worse on purpose (fanning a fire with wind until the house is ash) earns bad karma, which could open dark wizard guilds and a path to becoming the world's nemesis. At some point of bad karma the 'wrong' elements become the most rewarding choice. Groundwork already in: a trouble made worse on purpose (more harm than help) is recorded as razed, and counted.

- **Regions are themed by element,** for example a volcanic coast, frozen peaks, a storm plateau and deep caves. You can enter a region before you understand its element; it is dangerous but teaches fast.
- **Each enemy teaches what it casts.** A frost archer teaches frost and the lance form; a storm shaman teaches lightning and chain.
- **Elites and bosses use several elements and forms,** so one hard fight teaches a lot. Rare forms and derived elements appear first in hard places, so pushing difficulty is how you discover new magic.
- **Quest givers and teachers** offer missions and teach or deepen an element or form, for example a hermit who teaches nova once you understand frost well enough.

## Combat and combos

Combat is real-time and top-down: move, aim and cast. Each element leaves a status on the enemy it hits. When two base elements' statuses meet on one enemy, a combo goes off and consumes the older status: that is, a hit that leaves its element's status on an enemy already carrying another's (v0.48). A hit that leaves no status, such as an orb's splash or a water orb's cone, sets none off; a mastery that spreads a status to the splash (fire's burn reaching the splash, say) makes those combos possible.

Proposed statuses for the base elements: fire leaves **Burning**, water **Soaked**, earth **Staggered** and wind **Swept** (in the Godot version wind's status became **Eroded** in v0.60.4: flat extra damage on every hit).

**Rule: every base element is a complete way to play on its own.** Its status feeding combos is a bonus, never its only reason to exist, so no first element is a trap pick. The same rule applies to light and dark later. Elements follow the same rules whoever casts them: enemy fire burns you, enemy earth hits you harder and staggers you, enemy water soaks you and crashes, enemy wind pushes you. On you the numbers are softer, because in a dungeon of one element every enemy uses it: enemy earth hits 15% harder (yours 30%), enemy water crashes for 25% more (yours 60%). As of v0.16 (each also has a tagline on the choice screen):

- **Fire, raw damage:** steady damage that keeps going, not big hits (that is earth). Each fire hit adds a stack of burning, and each stack burns for a set amount that grows with fire mastery, never with the size of the hit. Up to 3 stacks at first, +1 at fire mastery 10, 20 and 30, +3 with Stoke; when burning runs out, stacks fall off one per second. Flashpoint adds 2 stacks per hit; Inferno makes each stack 60% stronger.
- **Earth, weight:** hits 30% harder and staggers: a short stun, then a fixed 1.5 seconds before earth can stun that target again. The cooldown is separate from the Staggered status, so status duration only helps (longer combo window, staggered milestones, open armour). Pushing belongs to wind, so the two stay distinct.
- **Water, the tide that builds:** each water hit on a soaked enemy adds a layer of soak, up to 3; at 3 the next water hit crashes for 60% more and splashes nearby enemies. Water does not slow by itself (slowing fits frost better); Undertow adds a 25% slow; Pressure makes it crash at 2 layers.
- **Wind, speed and precision:** wind spells recover and fly 15% faster, crit 15% more often, and push enemies away.

**Element speed.** Magic moves at its element's speed, because heavier elements move more mass: wind +15%, fire normal, water −12%, earth −25%. Lightning, made of the two fastest elements, is the fastest of all at +25%. The other derived elements sit halfway between their parents (frost +1.5%, sand −5%, steam −6%, steel −12.5%, plant −18.5%). Range stays the same, and enemy magic follows the same speeds. Cooldowns are not tied to element yet (except wind's +15% recovery); to revisit after playtesting.

**A weak start.** You begin as a weak mage, not an incremental powerhouse: the orb fires about 1.25 times a second and nonstop firing empties your mana in about 10 seconds, so you have to dodge while it comes back. This is what makes mana cost, regeneration and cooldown upgrades worth choosing.

**Running.** Hold Shift to run 40% faster. Movement bonuses apply to running too, and the Long stride node adds 25%. You cannot cast while running; a rune could allow it later.

**Dash.** Space dashes a short way with a moment of invulnerability, from the start (v0.25). Dashing through enemy magic that would have hit you is a perfect dodge: it rewards the risk with 50% more mastery than an ordinary dodge (hit 1×, dodge 2×, perfect dodge 3×). Blink (character tree) makes it go further; Slipstream makes it recover faster. This is the base version.

**Movement magic (idea, not designed yet).** In the end, dashes and blinks should be magic too: movement tied to an element, likely as movement forms. Examples: become an orb of fire that rushes forward and burns everything in its path; blink as lightning and shock where you reappear. Little of the magic today is tied to movement (Tailwind, Fluid channel and Swiftness aura only change your speed), so this would open a new axis.

Proposed combos between base elements. Where a pair has a derived element, the combo is how players first glimpse it:

| Pair | Combo | Effect | Reveals |
| --- | --- | --- | --- |
| Fire + Water | Scald | A scalding burst around the target | Steam |
| Fire + Earth | Forge | Superheated shrapnel bursts out and sunders nearby enemies | Steel |
| Fire + Wind | Overload | A crackling explosion that hurls enemies away | Lightning |
| Water + Earth | Entangle | Roots the target and enemies near it | Plant |
| Water + Wind | Freeze | Freezes the target solid for a moment | Frost |
| Earth + Wind | Sandstorm | Blinds nearby enemies so they stumble | Sand |

Discovered combos are listed in a journal so players can see which pairs are still unknown.

## Away bonus

The game only progresses while you play. Every 6 minutes away gives 1 minute of double mastery and experience, up to 30 minutes. It is only spent while adventuring outside the village.

You come back to a reward, not to a game that played itself, so leaving the game running never beats playing. A larger pool can be a quality-of-life node in the character tree. More idle features may come later, but only if they keep that rule.

## Infusion (planned)

Infusion puts some of a second element's properties into a spell. A first version is in v0.10: one infusion per spell slot, opened at mastery 10 of the spell's element, chosen in the spellbook. It is separate from fusions (a bonus for one exact element and form pair) and combos (two spells meeting on an enemy).

- **Unlock:** reaching a mastery milestone in an element, for example 10, lets its spells hold one infusion; a later milestone, for example 20, could allow a second.
- **Strength depends on the infused element's mastery:** at levels 1 to 4, a small chance to apply its status; at 5 to 14, its status always applies plus a bonus; at 15 and above, full status strength and some of its milestones carry over.
- **Example:** a fire orb infused with frost at mastery 2 sometimes chills. With frost at 15 it always chills, and Brittle carries over.
- **Milestones carry over and trigger on the host spell:** you choose which of the infused element's reached milestones to carry, but only one per 10 levels of its mastery: one at 10, two at 20, three at 30. Carrying all five needs the deepest mastery, so early on everyone carries one or two, and the strongest builds come from deep mastery. With Lightning at 15, a lightning infusion brings Thunderclap: every fifth hit of the host spell calls a bolt down from the sky. A wind spell that hits 30 times calls six bolts.
- **Balance note:** count-based effects favour spells that hit often. That synergy is intended, but may need a per-second cap if it gets out of hand.
- **Self-infusion (late game):** near the peak of an element's mastery, likely in deep mastery, you can infuse an element with itself, doubling down on its own milestones for extreme effects, such as fire that leaves a trail everywhere or covers the screen. It only makes sense once your understanding of that element is nearly complete, and it gives deep mastery something big to unlock when builds need new kinds of damage. The details are decided later.
- **Every milestone gets an infusion version, designed by hand.** Milestones fall into three kinds: ones that work on any spell (every fifth hit, on kill), ones that need the element's own status (Thorns needs Rooted, which the infusion applies at tier 5 and up), and ones tied to a form or behaviour that may not fit the host (extra pierce on a nova). The third kind gets a written alternative, so no carried-over effect is ever useless. With 8 elements and 5 milestones each, that is 40 entries to design.
- **Self-combos:** an infused spell sets off the combo between its two elements by itself only when both elements are at mastery 20, the top of base mastery. Below that, it carries both statuses but no reaction happens. Deep mastery adds further infusion bonuses but is not required.

## Form imprints (later)

Form imprints are the form version of infusion: a spell takes on part of a second form's behaviour. They come after element infusions are built, and later in the game, because they are stronger.

- **Longer form tree.** Every spell trains its form whatever the element, and many enemies use the same forms, so forms gain mastery faster. Form base mastery goes to 30 instead of 20, with deep mastery beyond that.
- **Unlock:** a form at mastery 15 can hold one imprint.
- **Examples:** an orb imprinted with nova bursts into a ring on impact; a lance imprinted with chain jumps to a second target at the end; a trap imprinted with orb fires orbs at nearby enemies when it erupts.
- **Full merge:** with both forms at their maximum base mastery, the imprint works at full strength, mirroring how infused self-combos need both elements at 20.
- **Name:** called imprints rather than infusions, so players can tell the two systems apart.

## Spell runes (designed 20 December, built in v0.69 and v0.70)

Decided with the owner (20 December), on top of the idea below:

- **On a spell, not a slot:** a rune is inscribed on one element and form (fire orb), on that spell's page in the grimoire, and goes with it to whatever slot it sits in.
- **Each rune is unique:** found once, on one spell at a time, moved freely (as the character tree is respecced).
- **Rune slots per spell, by the form's mastery:** one once you can inscribe, a second at the form's full base mastery (30), a third at its deep mastery (40). Provisional (owner): the game is bigger now, so there may be more slots, or some may open earlier; the numbers live in one table.
- **A rune is adapted to a form before being forbidden on it** (owner, 30 December; not built): a form is left out only if no effect of that rune can be found for the whole of it. Inversion, for instance, usually changes how long a spell takes to get from your hand to the enemy; on channels, which are nearly instant, it changes how fast they close, open or spread. So the forms each rune fits are to be gone over, beginning with the shield, which takes none today. The eight orbs that fly at the same speed get different ones first, the figures to be approved by the owner.
- **Who teaches:** scholars of the guilds, not Old Maren (she is the village teacher of the basics). Artificer Brannoc of the Sunward Order teaches anyone who is not dark (karma above -20), member or not: the tower's hall is open to whoever comes in peace, and he comes down to it. From v0.70 (the owner, 21 December) only the Order's own are taught at once: anyone else does him a favour first (his chisels, taken by the quarry bandits) and passes a small trial of magic in the hall (three seals struck in the order he lights them, any element and form, so nobody is stuck with the element they chose). Passing makes you proven: the Order asks 10 karma less of you. A lower bar rather than karma, because karma is what you are and moves with deeds that weigh morally; a favour to a scholar makes the Order know you, not makes you better. Sorceress Ilsabet of the Circle of Ash teaches the Circle's members. Each guild will also have runes of its own, for members only (light and shadow), later.
- **The first seven runes**, for chests until the dungeons' secrets come: Inversion (the element's speed flipped, and nothing else: owner, 30 December; the slow lightning clouds and the pinballing earth of the examples below stay out for now; an element of ordinary pace, such as fire, needn't be at +0 in every form: some may go 10 or 15% faster and others as much slower, so that Inversion is felt on it too: owner, 30 December, not built), Seeking (what travels curves toward the nearest enemy; a lance, since v0.185, goes from one enemy to the next in its element's own way), Distance (forms that start at you start where you aim), Resonance (the spell sounds again a second later at half strength, 50% longer cooldown; first called Echo, renamed because the nova has an Echo milestone), Trail (leaves its element's ground zone where it ends), Step (takes you beside what it hits; from v0.70 only on a target, never a wall or a spell that fades, as the owner asked), and Gemini (two at once, each at 60%; asked by the owner, since nothing else cast two together; first called Twin, renamed because the lance has a Twin milestone). Later: Running, Gravity, Charge.



Runes are added on top of a spell (an element and form combination) and change properties in ways no mastery could, because they work on every spell. They are meant to multiply the possibilities, not just add numbers.

- **Examples:** homing; more projectiles; speed inversion, which flips an element's spell speed. Lightning, the fastest, becomes the slowest: slow lightning clouds drifting across the field and splitting. Earth, the slowest, becomes very fast: a rock that pinballs between enemies and follows them.
- **Scarce on purpose:** at most 3 on one spell, in the real late game. 1 at the start, a second near the end of base mastery, a third with deep mastery. Ten runes on a spell would break it.
- **Unlocked through play, not only mastery:** some mastery may be needed, but you first have to find someone in the world who teaches runes, and runes themselves come from difficult challenges or similar.
- **Naming:** settled in v0.19. The old Rune form is now Trap (the ground marker that erupts), so the name rune belongs to these add-ons.

## Dungeons

Each base element has a dungeon that teaches it in depth: the dungeon itself attacks you with its element, and its floors introduce the base forms one at a time.

| Dungeon | Element | Where | Hazard | Floor 2 | Floor 3 | Boss | Signature form |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Stoneheart Deep | Earth | Mine north of Hollowmere | Ceilings collapse in marked areas; rolling boulders | Lance | Nova | The Stoneheart, armoured until staggered | Trap |
| Drowned Archive | Water | Under Saltmarsh | Rising and falling tide soaks and slows you off the platforms | Lance | Nova | The Abyssal Archivist | Wave |
| Ember Forge | Fire | Off Cinder Road | Floor sections light up, then erupt | Nova | Lance | The Forgemother | Orbit |
| Sky Spire | Wind | Top of Stormcrag | Gusts push you toward open edges; falling drops you a floor | Nova | Lance | The Gale Sovereign, bouncing around the room | Chain |

- **Floors:** floor 1 enemies use only the orb; the second and third floors add lance and nova, in a different order for different dungeons so they don't feel the same.
- **Bosses** combine the base forms and add one signature spell in a form you don't know yet. That is where you first see it.
- **No farming derived forms:** a boss only teaches its signature form up to a small cap. Once you have seen a derived form, it also learns slowly from its parents (trap from orb and nova, wave from lance and nova, chain from orb and lance); before that, the parents teach it nothing. Unlocking needs all three: seen, both parents at mastery 5, and 3 levels of its own understanding. Facing it only teaches the first 2 levels, so the last step always comes from practising its parents. Harder dungeons later teach these forms faster. The same rule applies to derived elements: before you have met Steel, your fire and earth practice does not feed it.
- **Rewards:** the first clear gives a big burst of that element's mastery and a permanent Seal tied to the element. Repeat runs train the element; harder versions become late-game content.

## Advanced dungeons (plan)

The four elemental dungeons teach the base elements and base forms. Advanced dungeons are where derived magic is learned properly and where full builds are tested. None are built yet.

### Fusion dungeons

One for each derived element, unlocked once you have seen that element. Floors use derived forms instead of base ones, and facing magic here teaches beyond the usual cap (up to understanding 5 instead of 2), so these are where derived forms are really learned.

| Dungeon | Element | Hazard | Boss | Signature form |
| --- | --- | --- | --- | --- |
| The Iron Foundry | Steel | Crushing presses sweep across rooms in lines | The Anvil King, armoured until sundered | Beam |
| The Boiling Springs | Steam | Scalding vents and fog that hides enemies until close | The Kettle Wyrm | Aura |
| The Stormwell | Lightning | Conductive puddles carry every shock to you | The Thunder Matriarch | Chain, at its strongest |
| The Rootcourt | Plant | Vines root you; cut walls regrow | The Elder Bough | Trap |
| The Glass Dunes | Sand | Sinking sand and blinding sandstorms | The Dune Leviathan, burrowing under you | Wave |
| The Rime Hollow | Frost | Ice floors you slide on; freezing breath | The Frozen Choir | Orbit |

- **Levels:** roughly 15 to 25, after the four elemental dungeons.
- **Floor order:** floor 1 uses one derived form, floor 2 adds a second, floor 3 adds a held form; the order changes per dungeon so no two feel the same.
- **Rewards:** a seal for each derived element on the first clear, plus a large burst of that element's mastery.

### Light and dark sanctums

Two late-game sanctums where light and dark are first seen: the Sunken Sun (light) and the Hollow Star (dark). They open once all six fusions are known. Their bosses use every form, and light and dark become the next row of the elements grid.

### Trials of mastery (endgame)

Repeatable, scaling versions of any dungeon with modifiers: enemies infused with a second element, doubled hazards, mixed elements, no rest between floors. Levels keep rising without a cap, so a complete build always has something to fight. Trials are also where self-infusion is earned: clearing an element's trial at deep mastery unlocks infusing that element with itself.

## Wandering mages and duels (idea, not designed yet)

Other wandering wizards and sorcerers travel the world. You can meet them and duel them (in the game world, not multiplayer).

- **Why duel:** they are mages too, so they cast more kinds of magic than creatures do. A duel is a great chance to gain mastery from facing many elements and forms at once.
- **Advanced magic:** some use derived elements, derived forms or combinations you may not know yet, so a duel can also be how you first see them.
- **Tiers:** from basic wandering wizards early on up to archmages in the late game.

## Interface layout

The game fills the window, with an ARPG layout that keeps the middle of the screen clean (v0.23):

- **Bottom left:** health and mana, as an orb (red liquid that drains, mana as an arc on its right) or as bars.
- **Bottom right:** the four spell slots.
- **Bottom edge:** experience as a purple line in 10 segments joining the two, with the boss bar above it during boss fights.
- **Top left:** Menu, with small mastery-point and character-point badges (one mastery point per choice waiting) and notifications stacked under it. Top centre: the zone name on a small title plaque, with the creature level under it.
- **Top right:** up to 3 pinned quests. You can hold any number of quests, but only 3 are tracked on screen at once.

Planned:

- **Layout options:** an accessibility and customization section in Options to move each block to any corner or the bottom centre.
- **Intro and tutorial:** a short introduction where you are given your magic (a grimoire or similar) and choose your first element. The tutorial then points out health, mana and the spellbook, and asks whether you prefer the orb or bars.

## Open questions

- [ ] Total length to reach "everything" is left open until the element and form list settles.
- [ ] Is lightning a derived element (wind + fire) or a fifth base element?
- [ ] Which derived elements come after the first four, and can derived elements combine further?
- [ ] How many forms in total, and which are taught by quests versus found on enemies?
- [ ] How much does one mastery level add, and where are the milestone levels?
- [ ] How large is the rested pool, and how fast does it fill?
- [ ] World structure: connected zones with a hub, or a more open map?

## Status and notes (night of 15 December)

The browser game is at v0.48, its last version; the port to Godot 4 is at v0.224.1: outlaws with camps, eyes and ears, troubles where they make sense (a quarry cutting, a farm, a hamlet), guards who act, the guild of light in its tower on the Sunward Rise and the Circle of Ash under its keep on Gallows Crag, and heights inside maps (cliffs, terraces, falls, higher ground), spell runes, and sound (plan and progress in `docs/godot-port.md`). Code: [github.com/nogal-dev/arcanum](https://github.com/nogal-dev/arcanum).

| Version | What it added |
| --- | --- |
| v0.2 | Mastery, radial trees, character tree, three zones, quests, teacher |
| v0.3 | Slower pacing, aggressive packs, Hollowmere village, 25-node character tree |
| v0.4 | Two-option milestones for base elements, orb, lance and nova; away bonus |
| v0.5 | Stoneheart Deep; derived magic must be seen first |
| v0.6 | Channel, Orbit, Beam, Aura; Steam and Sand; fusion grids replace the radial trees |
| v0.7 | Ember Forge, Drowned Archive, Sky Spire; seals |
| v0.8 | Two-option milestones for all six derived elements |
| v0.9 | Two-option milestones for chain, trap, wave and the four held forms: every milestone is now a pair |
| v0.10 | Infusion: one per spell slot, tiers, carried milestones, self-combo at 20 |
| v0.11 | Main menu, three save slots, pause menu, options; new HUD; restyled spellbook, character, journal and dialogue; icons from game-icons.net and Kenney packs |
| v0.12 | Every base element works alone: water's soak layers and crash, wind's speed and crits |
| v0.13 | Earth staggers (stun) instead of pushing; water's slow moved to Undertow; element taglines |
| v0.14 | Enemy elements follow the same rules on you: earth hits 30% harder, water crashes at 3 layers |
| v0.15 | Softer element rules on the player: enemy earth +15%, enemy water crash +25% |
| v0.16 | Burning is stacks with a set damage each, not a share of the hit; max stacks grow with fire mastery |
| v0.17 | Element speeds: wind fastest, then fire, water, earth slowest; derived between parents |
| v0.18 | Lightning is the fastest magic (+25%) |
| v0.19 | The Rune form is renamed Trap, freeing the name for spell runes |
| v0.20 | Short element descriptions; HUD badge names what can be upgraded |
| v0.21 | Level choices pair the same kind of upgrade; status strength works on every status |
| v0.22 | Earth's stun cooldown is a fixed 1.5 s, separate from the Staggered status |
| v0.23 | Full window; ARPG layout with health orb or bars; pinned quests; text centred on its ink |
| v0.24 | Weaker start (slower orb, real mana pressure); running with Shift; Long stride node |
| v0.25 | Dash from the start; dashing through magic counts as a dodge; Blink makes the dash stronger |
| v0.26 | Perfect dodges: dashing through magic teaches 50% more than a dodge |
| v0.27 | Shield, the fifth base form (5x5 forms grid); every mastery level costs at least 60 |
| v0.28 | Zone name top centre, badges under Menu, orb nearer the corner, experience in 10 segments |
| v0.29 | Smaller mastery and character point badges; zone title plaque |
| v0.30 | Hollowmere drawn from a Dungeon Cartographer map |
| v0.31 | Camera further out; saves from an older map start at the zone's spawn |
| v0.32 | Outdoor zones drawn from Cartographer road maps |
| v0.33 | Large outdoor zones (100×60 squares) composed from Cartographer floors, paths and objects; zone pictures as separate files |
| v0.34 | Cleaner composed maps (joined paths, fewer floors, rock formations); solid world with cover; lava burns |
| v0.35 | Four starter roads (one per element, levels 1–5), Greystone Quarry, world level +3 per seal |
| v0.36 | Rimewater, the first second-ring area (frost): ice you slide on, frost creatures, the Rimeheart |
| v0.37 | Notifications above the XP bar (two at most); quests turned in to their giver; quest notifications fly into their pinned card or the always-visible quests icon |
| v0.38 | Villagers and a hatless mage from Cartographer people; robe colour and element-tinted gem; outlined world text; travelling glow on pending levels |
| v0.39 | The grimoire as the pause menu: the closed book grows out of the mage; rune circle that glows with mastery; ribbons to Spells, Self, Journal |
| v0.39.1 | Cover as a magic circle (two rings, arcs for lightning and plant), robe-coloured leather, bookmarks from the pages |
| v0.39.2 | Cover circle with your first element at the heart, every blend between its parents, lines in their parent's colour, softer glow |
| v0.40 | The open grimoire: parchment pages, tabs (Q/E), bookmarks; Journal and the Self mirror (robe and leather colour) inside the book |
| v0.41 | Spells (slots, grids, arcane insight) and the character tree move into the open grimoire, on night pages; T, C and J switch section or close the book |
| v0.42 | Mage names (Cartographer name generator), Profile page, scroll-free character tree, Spells / Elements / Forms / Insight tabs with rune circles, bigger book, no HUD or world text while the book is out |
| v0.42.1 | Rune mastery as frames on the cover and in the book's circles: triangle, pentagon, hexagon, six-point star, gold eight-point star, gold star in a circle |
| v0.42.2 | Rune mastery as orbiting points (1 to 5), lit in gold one by one through deep mastery, ring lit at 30; pulsing gold edge for waiting choices |
| v0.43 | Races with sprites and traits; maps preloaded (menu and neighbouring zones) with a loading screen fallback; orb HUD raised, level top left, mana number on its arc; Hollowmere road junction fixed |
| v0.44 | Troubles (magic beyond combat): the burning farmhouse, element reactions and fits, rewards, Field notes tab; razed troubles recorded for karma later |
| v0.44.1 | Casting allowed in the village; casting there teaches no mastery (troubles still do) |
| v0.44.2 | Troubles wait for two elements; Pell reacts in speech bubbles; reward card with each part on its own line; card for a lost trouble |
| v0.45 | Deeds: a trouble's first ending written into the grimoire with a picture of the scene, the story and the ledger; Deeds tab in the journal |
| v0.45.1 | Element aftermaths on the farmhouse, scorch from close calls, second deed picture from the aftermath, people remember what you did |
| v0.46 | Element roles; orb signatures for all ten elements (splash, chain, pierce, stun, blast, whirlpool, sand cloud, ice, roots, steam cloud); splash carries no status |
| v0.46.1 | Simpler orbs (water cone splash, sand dust, frost hard chill, plant root, steam puff); whirlpool, prison, roots, ice field and steam cloud kept for later forms |
| v0.47 | Lance signatures for all ten elements (burning strip, jet, delayed spikes, pull, fork, transmuted blades, pin, vines, scour, steam wall) |
| v0.47.1 | Version from package.json, self-contained dist/arcanum.html, clear message when maps are missing, descriptions that match the code |
| v0.47.2 | Lance Linger and Recall keep the element's damage; cooldown texts say what they do |
| v0.48 | Control resistance per kind on elites and bosses (shown on the boss bar); combos only where statuses meet; every form travels from the gem; area makes every orb bigger; status damage bonus only for the element's own status; Efficient covers every held spell |
| v0.49 | Godot skeleton: all data tables ported (generated, checked by script), saves, every Cartographer zone with its collisions, the mage in every race and robe, walking, running, dash, ice, camera, health orb and experience line, notifications and banner, title in English and Spanish, keyboard and mouse or controller |
| v0.50 | Godot magic: every element and form, held forms, infusion, milestones, signatures, ground zones, damage, statuses, combos and control resistance, matching the browser in 424 of 440 scenarios to the hundredth (the rest differ only after creatures hit walls); twin-stick controller layout on triggers and shoulders, every binding rebindable, a switchable aim assist; the spell bar; the test panel (F1 or Select) |
| v0.51 | Godot creatures: packs and guardians, every creature's behaviour and magic with warnings, learning by facing them, kills, experience, seals, death and waking in Hollowmere, screen shake, the boss bar; all 65 fights (every creature kind) match the browser in damage taken, statuses, mastery learned and attacks |
| v0.52 | Godot world: the four dungeons (floors sealed until cleared, darkness, hazards, masters and seals), villagers who face you, dialogue, Tobin's quests and Maren's lessons, pinned quests and quest notifications flying into their card; test saves so each test starts right at what it checks |
| v0.53 | Godot grimoire and menus: title, save slots, options with rebinding and health bars, the new-mage page, the cover growing out of the mage, Spells (slots, rune circles, ladders, insight), Self (profile, character tree, mirror), Journal (quests and pins, deeds, field notes, combos, seals, knowledge), controller navigation, and every grimoire text in Spanish |
| v0.54 | Godot Troubles: Pell's fire with every element's reaction and Pell's words, magic at the walls reaching it, the reward card line by line, losing and razing, deeds with two pictures from the game and the book opening on them, the Deeds tab, field notes, aftermaths per element, ruins, memories; Spanish for all of it |
| v0.54.1 | Godot: a click closes the trouble card and the quests icon opens the journal, without casting; the two tests that failed now and then made steady (a creature reaching the stick walk; the browser's first parity scenario starting from the page's own state) |
| v0.54.2 | Godot: the Troubles' first real effects (particles for flames, sparks, smoke, steam and embers; the fire's light; heat shimmer; the roof charring under the fire with a burning edge; every element's hit shown; living aftermaths), to tune by eye; the still marks wait for the Cartographer's art |
| v0.54.3 | Godot: the Troubles' still art from the Cartographer (v888): Pell's farmhouse fades from intact to scorched to burnt through as the fire grows, ruins when lost; each element's mark made of the Cartographer's stamps (wet ground and puddles, sand and sandbags, frost, mud, ash, charred beams, planks, thatch, a dropped bucket) |
| v0.54.4 | Godot: each element's mark on a saved building is the Cartographer's cover (v889), shaped to it: a wet roof with drips and puddles, sand at the eaves and against the walls, frost with icicles, mud; over a close call's scorch; the stamps only lie further out; each state fades as a whole |
| v0.54.5 | Godot: the floating grimoire replaces the staff (the owner's idea): over one hand (left or right, a choice on the Mirror page), open at your spell's page, its form a simple glyph in ink that lights in the element's colour as you cast while the other hand glows; the page turns on a new spell, flutters while held, the book closes while you run; it grows from a notebook to a gilded tome with a ribbon per element at mastery 10 |
| v0.54.6 | Godot: the grimoire's pages follow your spell bar: changing spells turns forward or back, one page per slot between |
| v0.54.7 | Godot: the floating grimoire's cover is your chosen leather, its edge wider as it grows; its shapes are drawn with smoothed edges |
| v0.54.8 | Godot: casting teaches mastery only in a fight (a creature has noticed you, plus two seconds after), closing endless practice in a cleared corner |
| v0.54.9 | Godot: karma 0.1. Karma (what you are) weighs intent in troubles; light and darkness teach their own way; reputation (what people know) spreads from each deed along the roads; the village turns warm or cold, then the guard and the alarm (in words for now); the grimoire darkens or brightens; the Self page and the F1 panel |
| v0.54.10 | Godot: word travels in days (a day and a half per road, faster the graver the deed); good word in stages too: greeted, remembered (with gifts of rest), famous |
| v0.55 | Godot: the mage without staff, drawn by the Cartographer (v899+): book, cast and run poses with three variants each, the grimoire floating over the book hand and the spell glowing in the other; left-handed is the drawing mirrored |
| v0.56 | Godot: Pell's farmhouse with the Cartographer's marks for all ten elements (v890), growing with every hit, over every damage state: while it burns, the element that has done most; saved, its saviour; razed, its destroyer. The marks drawn in code are gone |
| v0.57 | Godot: the scene engine (Cartographer v891+) and the second trouble, Corbin's cart stuck in the Saltmarsh mud: ground and loose pieces (cart, mule) per stage, state and element; frost freezes the mud and heat thaws it worse; lightning makes the mule bolt and, overdone, burns the cart (razed); solved, the cart drives away |
| v0.58 | Godot: Wenna's field dying of drought on the Cinder Road and the frozen Rimewater well with Ilse, from the Cartographer's scenes; help through a state (frost thawed into water by fire) keeps that state's fit, words and look; a blow too strong bursts the well |
| v0.59 | Godot: the rockslide on the quarry road (Dunstan) and the fog on the Stormcrag road (Odo's caravan): rocks as moving pieces, frozen and bound rocks that earth can't roll, a fog drawn over everything as thick as the bar. Each starter road has its trouble |
| v0.60 | Godot: conjuring, step 1. F raises the grimoire on two pages, Create and Absorb, with an endless wheel of your elements (Q/E or the wheel, Tab for the page); a circle at your feet, broken by moving or a hit. The farmhouse's create table and absorbing its fire; absorbing blesses the element (pick one of two from a pool, 5 minutes, shown over the slots) |
| v0.60.1–v0.60.3 | Godot: blessings and cooldowns say plainly what they change; Lingering reads "{Status} lasts 40% longer" per element and is never offered for wind; fire's status is Quemado in Spanish; status duration lengthens earth's stun; sand's status becomes Mired (Atascado), a 40% slow only (60% with Quicksand, 20% on you) |
| v0.60.4 | Godot: wind's status becomes Eroded (Erosionado): every hit on an eroded creature does 3 more damage, growing with damage bonuses and wind mastery, at most twice a second for held forms, half on you; lasts 3 s. Softer push (50 per hit, the orb 250); Lingering offered for wind again |
| v0.60.5 | Godot: the level options read plainly in Spanish ("velocidad de recarga de Viento", "duración de Erosionado", "daño a enemigos erosionados", "duración de estado con Bola"); the status is named with its capital in both languages |
| v0.61 | Godot: conjuring, step 2. The five scenes get their create and absorb tables (approved 17 December; texts approved 17 December), with the Cartographer's conjuring art growing out of the circle; Pell's farmhouse shows its conjurings (trench, flattened grass, steel beams, brambles to the neighbour's) |
| v0.62 | Godot: how conjuring feels (approved 18 December). The circle draws itself like the cover's with the element's motes gathering; the book shrinks and fades so the scene stays visible; a stream runs to the scene (or back from it, absorbing) and the conjuring takes hold where it lands, with a burst, a small shake and a 0.1 s pause; nothing answering cracks the circle into dust, moving breaks it. Sound left for a pass over the whole game |
| v0.62.1 | Godot: the first harm with an element warns instead of costing karma (approved 19 December): a line per trouble and element, in the colour of lost karma, saying people will remember; a cracked seal in the field notes; casting and creating with the element share it; malign conjurings count from the first time, unwarned. Conjuring out in the world designed (in `design-notes.md`), not built. |
| v0.62.2 | Godot: villagers are drawn over the troubles' scenes (Pell was cut in half below his burning farmhouse, noticed by the owner in the screenshots). |
| v0.139 | Godot: the Cinder Road's last three secrets, and with them the zone is whole. Lava led into a ravine to reach the valley as it was, and an apple for Wenna; a stubborn tree whose roots bring back a spring; the spout that won't have you near, and the warm stone |
| v0.140 | Godot: lava you can believe. One rule all along the Cinder Road's bed instead of three prepared places: a wall anywhere stops it, it piles up and leaves by the lowest way, and what a wall too far down lets over the top runs on ahead until you stop it. The bed is drawn as a trench with broken banks. On the great night it comes higher than the banks |
| v0.141 | Godot: the mountain in small, to try what the Galecrag needs before drawing it whole: ten heights and longer falls, crags over a drop you fall through, rope bridges, a cloud that shows you one thing or another by how high you are, and gusts that come down from the nest and push you, the creatures and your spells. From the F1 panel |
| v0.142 | Godot: the Galecrag, Stormcrag's new name and new map: a mountain of ten heights climbed from a meadow to above the clouds, with pines, a chasm and its hanging bridge, two ledges inside the cloud, La Calma on its crags, the snow, the Spire from outside and the nest; and the paved road to the Sunward Rise in the valley beside it. Without its missions yet |
| v0.143 | Godot: the mirror, the Galecrag's first quest: a young bird of wind who steals mirrors, won over with crowns and given a name; five mirrors turned by hand so that each looks at the next, and a path of light that opens the cloud for good. Everything on the mountain is wind now, its guardian too |
| v0.144 | Godot: the kite and La Calma's people: a bridge down for eleven years, put up again from a kite's string, in the gusts, with a girl who can't lose; nine people over the clouds, soup, hammocks made of windbreak nets, a wall of names and a row of baskets. People go up and down by the new bridge |
| v0.144.1 | Godot: the Cinder Road in the Cartographer's art: people, Guardian, gates, walls, goats, spouts, stakes, roots and artifacts; the zone's map drawn again with them |
| v0.144.2 | Godot: the bird of wind and her five mirrors in the Cartographer's art |
| v0.145 | Godot: the nest: Hesper's husband holds a chain, and at the other end is the bird whose wings are the wind. A guardian who can only be hurt well while she pulls; his name, his basket and his ring; a chain to open, nail down or settle by handing the young one over, which ends the wind for good; the Spire shut until then |
| v0.146 | Godot: the storm: the bird flies and the rain comes back, over a village that has forgotten what it is. Two proofs out of three to convince it, three jobs to make it ready, and a night of blows where each net you raised keeps what is behind it; or nobody warned, and a run from door to door. Three bowls and a painted room |
| v0.147 | Godot: after the bird: rain that goes from the mountain to Hollowmere and to the ash, grass on it, a steady wind and a cloud that comes only with the rain; or no wind at all; or seven neighbours in Hollowmere who don't speak to you. The gale feather |
| v0.147.1 | Godot: her nest in the Cartographer's art, made of what the village is missing, with the chain, the shackle, the anchor and her feathers |
| v0.147.2 | Godot: the bird of wind in the Cartographer's art: lying in her nest, pulling with her wings and flying; grey on her chain, white without it |
| v0.148 | Godot: Wren's sled down the frozen gully, twice, and Brill's basket up; the Galecrag's last four secrets, a spyglass, and a wind that carries whoever dashes off an edge with it behind |
| v0.148.1 | Godot: Ivo and his ring in the Cartographer's art, with the chain grown into his arms |
| v0.149 | Godot: a field for a company of travellers beside the road in each of the four zones round Hollowmere |
| v0.224.1 | Godot: an armour costs 6 % of all your mana a second instead of 8, so it lasts as long at any level. |
| v0.224 | Godot: the twelve armours (shield and channel): you dress in your element, blows take mana instead of health, and after six seconds it is complete; the shadow of the spells of darkness is your own. |
| v0.223 | Godot: orbs that meet in the air: a rock through fire goes on red hot, a blade cuts a rock in two, lightning in sand leaves a glass rod, and wind takes fire round and lets it go askew. The first four pairs. |
| v0.221 | Godot: what a creature's trap leaves on the ground does what it looks like (embers burn, ice slides, roots hold...), and the slag's drops burn while they glow. |
| v0.220.1 | Godot: the wind weasel also teaches the orbit and the frost worm the lance, half as much as magic does. |
| v0.220 | Godot: the Galecrag in the Cartographer's art: walls, rope bridges, La Calma's people and the pieces of its quests. |
| v0.219 | Godot: creatures react by their body, not by their element, and cutting an attack short is a matter of timing. |
| v0.218.1 | Godot: understanding a creature teaches more, the more it asks for. |
| v0.218 | Godot: understanding a creature takes longer: bars, victories by how many there are of it, and one without a scratch; its portrait is earned, and a last note after a great many. |
| v0.217 | Godot: the twelve circling shields (shield and orb), light and darkness too: three go round you by themselves, and each stops one blow or is thrown. All seven runes serve them. |
| v0.216 | Godot: lightning breaks by chance in every spell, and at the crossings and on the rockslide one bolt falls from the sky. |
| v0.215 | Godot: the twelve auras (nova and channel): while you hold one, the ground round you follows your rules, wherever you walk. |
| v0.214 | Godot: the twelve barriers (shield and nova): you shut yourself in, each of the three blows it stands makes it stronger, and it bursts when you open it. |
| v0.213 | Godot: the twelve beams, light and darkness too: what changes is what kind of line it is, whether it bends, bounces, stays, or you move it with your feet. And the traps of light (a lantern they go to like moths) and darkness (a pit that gives them back through another's shadow). |
| v0.212 | Godot: every common creature with art comes in two looks, and has its portrait from the front in the bestiary. Rimewater's nights: the frost worm, that bites out of the ice, and the icicle spider with its threads. |
| v0.211 | Godot: the twelve waves, light and darkness too: what changes is the ground they go over, whom they carry and whether you go with them. All seven runes serve them. |
| v0.210 | Godot: the last three pairs of conjurings have their drawing: dust washed out of the fog by rain, fire and wind sending it over the edge, and the steam over the burning farm turned to rain. |
| v0.209.2 | Godot: whoever you save from a trouble thanks you once its scene is over, not as the magic lands. |
| v0.209.1 | Godot: no more golden rings when a trouble is settled, and a smaller, shorter one where a conjuring lands. |
| v0.209 | Godot: nine of the twelve pairs of conjurings have a drawing of their own (field, cart, well and rockslide), which goes on from what the first one left and falls where it begins. |
| v0.208 | Godot: Pell's farmhouse on fire in the Cartographer's new drawing: live flames that grow with the bar, an ending for each element, and a roof that keeps what you did until it is mended. Sand is perfect now, steel and steam good; wind makes it worse. |
| v0.207 | Godot: Odo's caravan in the fog in the Cartographer's new drawing: the fog moves and thins where each element clears it, the caravan goes back onto the road by itself, and posts, kerb or hedge stay for good along the edge. Earth is perfect now; frost makes it worse. |
| v0.206.2 | Godot: what you make with the book at a trouble grows from where the magic falls: the thread goes to where each ending begins, several if it springs up in several places, none for lightning; frost on the field spreads from its middle. |
| v0.206.1 | Godot: what you make worse with the book, if it can be put right, is seen whole before they speak to you (the field all white, the pond full). |
| v0.206 | Godot: one conjuring after another on the same trouble. What you made worse can sometimes be put right, they ask you to your face, and walking away is having meant it; two that help a little can be perfect together. |
| v0.205.1 | Godot: in Wenna's field wind and frost now ruin it with the book too, steel is as good as water, and fire on a field white with frost saves it, conjured or thrown. |
| v0.205 | Godot: Wenna's dry field in the Cartographer's new drawing, with an ending of its own for each element; a field covered in frost can be thawed whole with fire. |
| v0.204.1 | Godot: absorbing is never the perfect answer to a trouble, only a good one (owner): the farmhouse's fire, the well's ice and the fog go from 40 to 28. |
| v0.204 | Godot: Ilse's frozen well in the Cartographer's new drawing, with an ending of its own for each element; frost and lightning now make it worse, plant opens it and sand does nothing. |
| v0.203 | Godot: Corbin's cart in the Cartographer's new drawing, with an ending of its own for each element; once out, it goes off along the planks to the village, and lost, the mule is cut loose. |
| v0.202 | Godot: Dunstan's rockslide in the Cartographer's new drawing: forty-two stones that close the road from wall to wall, and an ending of its own for each element, a stretch with each spell; what makes it worse brings down more, and stays. |
| v0.201 | Godot: the small stones, those in the snow and the pebbles of the six zones are the Cartographer's new ones too, some 1,150 of them; and the marsh's big ones, which its own picture was hiding, are seen. |
| v0.200 | Godot: magic leaves its mark on solid things: rocks, Dunstan's rockslide and Corbin's cart burn, freeze, crack and get wet where you hit them. And the big rocks are the Cartographer's new ones, in the six zones that have them and in the slide. |
| v0.199.1 | Godot: the magic circle of a campfire is shared out in slices, one for each element you put into it. |
| v0.199 | Godot: the campfire, its wall, water and breeze, the lights and the rock you raise in final art, and you and whoever you have hired sit down in pictures of your own. |
| v0.198 | Godot: a nova with Seeking goes after whoever is just outside it, in a way of its own for each of the twelve elements. |
| v0.197 | Godot: the campfire is a rest: you sit down, heal while the world goes on, choose what to do, and get up when you like; with earth, behind a real wall. |
| v0.196.1 | Godot: the crust of ice over lava breaks under whoever treads on it, piece by piece; stop on it and you fall in, and come out where you set off from. |
| v0.196 | Godot: conjuring over the river, the lava and the chasms in the Cartographer's final art, forming, changing and coming undone, for all ten elements. |
| v0.195 | Godot: shields with the Seeking rune are seen turning to the blow, and answer whoever throws from afar, each element in its own way. |
| v0.194 | Godot: channels with the Seeking rune hook onto enemies and follow them round corners, each element in its own way. |
| v0.193 | Godot: chains with the Seeking rune go round corners and come back, each element in its own way. |
| v0.192 | Godot: nine artifacts seen as they work; with the plumb line nothing pushes you, and falls hurt again. |
| v0.191 | Godot: all seven runes on the channel and on the orbit. |
| v0.190 | Godot: more runes on the nova (Inversion, Seeking, Step, Gemini), and Distance on the orb, the lance, the chain and the trap. |
| v0.189 | Godot: the shield with all seven runes, each doing something of its own once it stops a blow; the Trail rune leaves loose stones for earth and a pool of shadow for darkness. |
| v0.188 | Godot: the twelve orbits with the Seeking rune: the ring stays with you and what goes round goes out for them, each element in its own way. |
| v0.187 | Godot: the twelve orbs with the Seeking rune, each going after its enemy in its own way and never arriving later for it. |
| v0.186 | Godot: the twelve orbits, light and darkness too, each asking you to stand and move in its own way; wind's can be held while running. |
| v0.185 | Godot: the twelve lances with the Seeking rune, from the owner's approved drawings: each goes from one enemy to the next in its own way, where before the rune only turned the aim. |
| v0.184.1 | Godot: each orb flies at its own speed (owner), where eight of them went alike, and Inversion on orbs follows from it. |
| v0.184 | Godot: the Inversion rune goes by spell and not by element (owner), with a limit both ways and never too little to notice; on channels it changes how fast they close, open or spread. |
| v0.183 | Godot: the twelve chains, each with its own way of going from one enemy to the next and something of its own against one alone. Two of them take a second press. Names, icons, book texts. |
| v0.182 | Godot: the twelve shields, each with something of its own for whoever strikes it and much more if the block is perfect; how a perfect block feels (pause, white frame, rising note, vibration). Names, icons, book texts. |
| v0.181 | Godot: the twelve channels, each with a behaviour of its own that rewards holding on: fire closes, water opens, earth goes under walls, wind hooks and throws, lightning shares itself, steel drills and cracks, plant ties one to the next, frost comes out behind, sand is drawn and buries, steam flies you, light gathers the flames, darkness tears shadows off. Names, icons, book texts. |
| v0.180.1 | Godot: the sleeping nightjar no longer wears a health bar |
| v0.180 | Godot: the Galecrag's nights: the wind weasel, that closes its ring round you and cuts; the nightjar, asleep on the road like a stone; and the hunt of the three sickles, who trip you, cut you and heal you, because a healer who died brought them up |
| v0.179 | Godot: the adventurers' papers to look for somebody: Agda, who waits at night for boats that no longer come; Fitch, in a barrel with hiccups and two people after him; and Osgood, stuck each time somewhere else, to whom you conjure a way out |
| v0.178 | Godot: the adventurers' papers to take a creature alive: a salamander carried cold out of a haystack, a stone sprite pushed out from among sheep while it has no fist, and a drop led from puddle to puddle. Seven papers fit on the D side of the board |
| v0.177 | Godot: light and darkness with orb, lance and nova, from the F1 panel only: flames that stay, fire and heal; shadows that rise at the third blow. |
| v0.176 | Godot: the ten lances, each with its own effect, look, icon and name; poison; the orbs of wind and sand; lances reach farther than orbs. |
| v0.175 | Godot: the ten novas, each with its own effect, look, icon and name; clashes against walls and each other; the traps' names. |
| v0.174.1 | Godot: loose ends: the Circle's two contracts and the Order's chief count what they ask for, the shell stops murmuring for a secret that can't be had, Halla can be told after a late confession, Rimewater changes from the lookout. |
| v0.174 | Godot: the adventurers' carts: flour that thieves run off with, lamp oil that burns, cloth that the gusts take; one paper of each kind a day on the board. |
| v0.173 | Godot: orbs' bursts smaller (fire 70 to 48, water's cone 125 to 96, wind only as drawn, sand 58 to 60) and none drawn farther than it hurts. |
| v0.172 | Godot: day and night, 40 minutes the whole of it: the light of each hour in every zone outside, waiting by a fire or in a bed, people and shops that shut at night (a few open in the capital, and one nobody knows in Hollowmere), outlaws who see only what is lit, creatures that sleep and others that come out, and quests' nights that hold the dawn. |
| v0.171 | Godot: the adventurers' guild, step four: the Deaf One with Brida and Gorm, rank C, a group with a name and a table, Bastian the surgeon, and papers of rank C |
| v0.170 | Godot: the adventurers' guild, step three: the iron salamander, the one that beats and the Heap, each with a trail, a way to be beaten and a way to be put back where it belongs; a live coal and a block of ice to fetch; a treasure and two rumours |
| v0.169 | Godot: the adventurers' guild, step two: Hobb and Lisbet, paid by the day, who hold creatures off you, fall, are raised, or die if you leave them; coaches between the places you have been to; the flask, one more potion of each kind |
| v0.168 | Godot: the adventurers' guild, step one: its house in the capital with a hall and a pit, the trial (two of three gates, and the ground says which to leave shut), the board seen from the front and thirteen papers that change each day (clear, carry, find), two of them stories |
| v0.167 | Godot: four of Rimewater's five secrets (the joke in the glass wood, the glove thief, the giant's pick, Halvard's savings) and the first treasures, with their page, to keep, sell or give |
| v0.166 | Godot: the creatures of the water in their own art: six new ones made of ink and paper for the Drowned Archive, and eels and jellyfish in the marsh's deep water |
| v0.165.1 | Godot: in Spanish frost is Hielo, lightning Rayo and the beam Haz |
| v0.165 | Godot: "Props", Rimewater's fourth quest: three boxes of water that the beat turns into pillars against the wall of ice, and a village to be talked into going up to a ledge |
| v0.164.2 | Godot: two poker mantises loose in the Cinder Road's black fields |
| v0.164.1 | Godot: the anvil golem and the poker mantis at their true size, bigger than you, and the pressure pot a little bigger |
| v0.164 | Godot: the Ember Forge's five creatures in their own art: salamander, drop of slag, pressure pot, poker mantis and anvil golem, whose crucibles swing live |
| v0.163 | Godot: every trap another way each time (cracks, roots, snowflakes, puddles), steel's great blade in the middle, and you whole beside the creatures |
| v0.162.1 | Godot: on a frost trap's ice they stagger and take about three seconds to get off it |
| v0.162 | Godot: the ten traps, each with its own way of setting itself, springing and holding |
| v0.161.1 | Godot: the frost archer's arrow is seen to fly |
| v0.161 | Godot: the marsh's three common creatures with their own art, and the lurker's mouth in the ground |
| v0.160 | Godot: the ten orbs made with effects, in the air and where they burst; your mage breathes |
| v0.159 | Godot: how big each creature is, in the bestiary: by eye, in metres, and drawn in pencil beside you |
| v0.158.1 | Godot: the four stone creatures' portraits in the bestiary, all at one scale |
| v0.158 | Godot: a picture for every orb and lance, on the bar, in the book and in the air; new signs for elements and forms; the four stone creatures drawn, each showing its attack |
| v0.157 | Godot: "One is missing", Rimewater's third quest: a cut as long as a man in Ragna's ice, a sled on the river, and a block that slides, melts and freezes again with each beat |
| v0.156.2 | Godot: shadows of creatures and of what moves no longer get darker where they cross (the owner) |
| v0.156.1 | Godot: shorter waits at the wall of ice (the owner): time goes by faster while you look at the watch; rubbing, buckets and the fish are quicker |
| v0.156 | Godot: "The first one", Rimewater's second quest: whom to take out of the ice first, and opening it from the front between one beat and the next |
| v0.155 | Godot: "A drop", Rimewater's first quest, with the wall of ice from the front; notes on a quest's page |
| v0.154 | Godot: Rimewater made again, under a frozen flood; the beat that freezes what is wet |
| v0.153 | Godot: blows land where creatures are drawn, posture by posture; the mage is hat and shoulders |
| v0.152 | Godot: the Cartographer's hermit crab, causeway boards, offerings for the drowned and boatman's belt |
| v0.151 | Godot: Aldous's iron post and the quarry's board of tags, seen from the front: you count the dry rings yourself |
| v0.150 | Godot: the Galecrag's lookout, seen from the front: the four zones as you have left them, with Osk's spyglass |
| v0.138 | Godot: "The door from inside". The Guardian that kneels before the man who made it, or is broken; the wheel in the Forge that shuts the valley's door; the river gone out for good, with a tunnel under it; the drain dug by day |
| v0.137 | Godot: "The great night". The lava comes down the whole valley and nobody stops it: hold it, turn it and wake whoever it goes to; Bryn, who asks you not to; and, if both peoples speak to each other again, the drain. The farm or the tents gone for good, the boundary stake and the branding iron |
| v0.136 | Godot: "The wall" or "The pasture". One favour of two, each done with magic, by hand or at night, or by asking the people who haven't spoken to them in sixty years: two rows who pass everything through you until they don't need you, a black wall that turns the lava aside, goats under the pear trees, and Aldous before both |
| v0.135 | Godot: "The smoke". Under the buried village lives the foreman who opened the door sixty years ago; an iron post that says how high the lava is; three more houses as they were that night, with the pocket bellows; and the stake that was missing, with a letter that was never sent and three people to give it to |
| v0.134 | Godot: the ash gatherers and their two quests. "The goats on the rock": a ring of lava that closes, goats that don't tread on everything, an old one that won't leave her kid, three endings. "The big one": the springs' jets burn and throw, four mouths to stop while they are quiet, and one that perhaps should be left open |
| v0.133 | Godot: the Cinder Road's first quest, "The flow": lava that comes down a dry bed to Wenna's farm, three hollows to lead it into by magic or by hand, four places where it can stop for good, a night at the farm, the dry field the next morning, and the stakes |
| v0.132 | Godot: the Cinder Road's map made again, a walk backwards in time from the last green field to the volcano: stakes with their years, a camp, hot springs that blow, a buried village and a river of lava that really moves and ends in a lake. Its missions come next |
| v0.131 | Godot: the quarry's and the marsh's quest pieces in the Cartographer's art, and the inside of Signe's door seen from the front, with the marks she left |
| v0.130 | Godot: what grows down there, the marsh's seventh mission and its last. A creature that isn't evil and only needs more room: kill it, find it a bigger house, or let it find one by itself, in the village. The shell says that something is left to be found, never what or where |
| v0.129 | Godot: the great tide, the marsh's sixth mission, where the zone's other quests come home. It can't be failed, only paid for: houses, people, and whether anybody goes into the water for the woman they were afraid of. That last is not a choice in the moment but the result of having let one man see the truth. The belt gets its second hook |
| v0.128 | Godot: the drowned bell, the marsh's fifth mission. Nobody is wicked in it: both the monks and the village have a claim, and one of them goes without. The work is done with hands, casks and the tide, and magic is only for what comes after you, which you can't use while you pull. The first artifact that your own blows fill, and the first reward that is a way of moving about |
| v0.127 | Godot: three flashes, the marsh's fourth mission. The villains are polite, and the money is real: betraying the keeper is the easiest road and the best paid, and what it costs is a man and a lighthouse. The trap spends what you did before, because only those you helped come, and they can die. The lamp takes any of the ten elements, since each leaves another colour over the marsh. The first artifacts that are used and not only worn |
| v0.126 | Godot: the one who freezes it, the marsh's third mission. The guardian is the one holding the road up, and nobody says so: her house, the shelf of the drowned and the piles do. In the fight she turns her back to hold the road, so the best moment to hit her is also the test. Killing her costs the village three stretches of causeway that evening; sparing her gives a rope that saves you once, and leaves what to tell. Two artifacts, neither of them damage. The reward for the hard way is a person, a bed and help, not a stronger thing |
| v0.125 | Godot: money 0.1 (`dinero.md`). One coin with a provisional name, fixed amounts, never from creatures. Quests pay from one table, by how they ended; people you helped offer a little and you may refuse; eleven chests, bags and a nest. Potions of fixed amounts, so that a village's stop being enough and there is a reason to look for better; three of each and ten seconds between them, so that they help and don't solve a fight. Felt soles in a shop: tools are sold, never damage, mastery or runes. |
| v0.124 | Godot: the night in the reeds, the marsh's second mission: people tied up in the outlaws' camp for a barge that comes with the tide, reeds that hide you and that burn, four endings and a fifth if the outlaws like you. The evening after, lanterns on the causeway, a second stretch that falls and three people in the water. Lowen's boat, hidden in the west. Two people more in Relationships (Gil, Nessa), a rumour at the capital's gate and ten starts in the F1 panel. A boat left on the shore can be pulled in by its rope |
| v0.123 | Godot: the sinking road, the first of the marsh's missions (`zona-marisma-misiones.md`), with the people of the village on stilts: a cart of salt, a fog that closes in, and three lights of which you can follow one at a time. What you leave for last has happened without you: Marl taken, the salt under the water, or Perkin drowning with his lantern up. A stretch of the causeway falls and stays mended with planks; there is ice round its piles. The channel now runs under that stretch. A rumour in Hollowmere, six pages in Relationships and ten starts in the F1 panel |
| v0.122 | Godot: the Saltmarsh, made again (`zona-marisma.md`): the second zone round Hollowmere, by the sea, 210 by 190 squares, with a tide that covers and bares the whole map, bells that call it, three boats, a village on stilts, saltpans, a drowned church, a lighthouse, a hermitage and a hill with a cliff over the sea. Its missions come next, one per version. Creatures caught in a corner now go round it by one side, and pictures of far-off deeds no longer come out black |
| v0.121 | Godot: One single stone, the quarry's fifth and last quest (`zona-cantera-misiones.md` §5). A new sill for the capital's west gate, cut with Jory, found by its sound among the old numbered blocks, or taken from the Quiet Ones over Berit and Ansel. Each stays in the gate you go in by and goes on differently: Jory's mark, a coachman who knows the number, a stone that moves a hand each time and a gate that no longer shuts, or one that splits weeks later |
| v0.120 | Godot: Three and one, the quarry's fourth quest (plan approved 25 December, `zona-cantera-misiones.md` §4), its secrets and the first artifacts. What became of Signe, behind a door Dunstan barred twenty years ago; who tells it, and when, is yours, and a kind lie costs you the row when they clear the north. A stone that walks behind you, a sheep, an islet and a half split block, with a shepherd. The belt with one hook, and the canary, the heartbeat and the plumb line, which change how you play and never add damage. The Colossus is the Cartographer's now |
| v0.119 | Godot: A heap of stones, the quarry's third quest (plan approved 25 December, `zona-cantera-misiones.md` §3): the eight go down and the Colossus gets up from what looked like a heap of cut stone. It can't be worn down by magic: the quarrymen's stones open its crack, you bring it to its knees by hitting it there, one of them drives in a wedge while you cover them, and the wedge is wetted; with three it splits, for good. Who falls uncovered can die; after the lie about the night it is up already, without Ansel, and with the bucket late. Then the quarry works: the new barrier before the mine, hammers, a cart on the road, the incline cleared and a wagon that takes you up and down it, and new stone in Hollowmere. The Colossus is drawn with cut blocks until the Cartographer's arrives |
| v0.118.1 | Godot: closing well, and saves out of harm's way. As the game closes, `Save` lets go of everything scripts share (static variables), not only the translations and gates v0.118 took care of: a function kept in one of them, such as those of the things you can grab, could crash the engine depending on which script had loaded first. Tests keep their saves and settings in a folder of their own; until now they played in the real slots 2 and 3 and wiped what was there. Closing the window with the book, a talk or anything else open saves too; before, only while playing. The test runner says so when Godot itself crashes |
| v0.118 | Godot: The open door, the quarry's second quest (plan approved 25 December, `zona-cantera-misiones.md`): a night at the bottom of the pit among twelve outlaws who are emptying the mine, with Rook, who used to cut stone there, and the deal he offers. It ends unseen, with the quarrymen coming down to fight beside you, or with a lie that costs a life three days later; Rook tied, free or dead; families who come back, graves by the trench, a barrier left half broken. For the first time people with a name can die. New for every camp: outlaws see and hear (light, walls, steps, noise), doubt before the alarm, and can be taken from behind and dragged. The crane and the crate of ore are the Cartographer's (v1049). Creatures get round corners they used to be stuck behind. Two old faults mended: the key you answered with was also cast as the talk closed, and the game crashed each time it was closed, after saving |
| v0.117.1 | Godot: three old hollows beside the stone road at the quarry (owner, 25 December, `gremios-historias.md`): the footprints of the adventurers' great beast, so that the trail is there long before anyone looks for it. One dry and greener, one with water, one with rushes, on one side of the road and the other. Nobody says what they are |
| v0.117 | Godot: Three mouths, the quarry's first quest (plan approved 25 December, `zona-cantera-misiones.md`). Eight quarrymen who are afraid behind fifty paces of barrier; three burrows the creatures come out of, shut with wedges and water, with a crane, and by bringing down a gallery on props from inside; the barrier taken down to the pit on three carts, a wave that runs into them, and the first stone, after which they all fight. How well each mouth was shut and how many carts arrive stay in the world. The row's houses open, with something hot and one thing to look at in each. New: people who fight beside you, with fear and courage. The quarrymen, the barrier and its gates are the Cartographer's; the crane is still drawn by code |
| v0.116 | Godot: the quests' own things in the Cartographer's art (plan approved 24 December, `capital-acabado.md`): the sips and the Great Gulp, puddles that stand up with the light they drank inside them, also in the bestiary; the bell's clay in twelve real pieces, its pit, beam and turning table; the lantern's glass, clear, with what each of the ten elements leaves in it, its tray and the window's cradle; the water keys, the bolt, what holds a wheel or a crack, the mill's burst floor and boarded doors, and its cellar with Osanna's pump. The waterwheels are smooth and drive a gearbox, and Ilvo's last breath ends in the finished glass's own outline. Osanna's account book has its desk, its candle and leaves that turn with what is written on both sides |
| v0.115 | Godot: Greystone Quarry made again (plan approved 24 December, `zona-cantera.md`), the first of the four zones round Hollowmere: the map, without its missions yet. A pit in three steps, 180 by 170 squares, with the Cartographer's quarry rock bent round it, ramps down, two rockfalls that cut off part of the high step, and round it the quarrymen's row, the old quarry, the standing stones and the stone road. Heights take outlines of any shape; big pictures load in tiles; creatures far from you sleep, which makes every zone run lighter |
| v0.114 | Godot: upstairs in the capital (plan approved 24 December, `capital-acabado.md`). Twelve floors above eleven houses and five roof terraces, in the same map and in houses turned to any angle; a door upstairs level with the high street, a jump from terrace to terrace, a tower of three storeys and an open gallery. One thing to see in each, changed by how the lamps and the quiet quarter ended. Your own room at the inn, with your bed and a memento of each commission. The bell of the market can be rung: one or two strokes, three (buckets, and a chain across the stairs) or four, once, which every lamp of both quarters answers. A new rumour and two papers. What you conjure and leave behind knows its floor |
| v0.113.1 | Godot: the grimoire on your belt and in your hand in the Cartographer's art (v1038), as the owner drew it: spine up on the belt, straight ahead, down on the hand and open, in three ages; its strap stays on your belt. A calm walk with the hands free and two ways of shifting them while standing, one picture melting into the next. The rune chest, the steel lever, the lantern of the fog, the outlaws' camps and the ruined keep are drawn again |
| v0.113 | Godot: the capital's houses (`capital-acabado.md`, plan approved 24 December). Six shapes and one to three floors, with terraces, chamfered corners and tall houses shading low ones; steps, porches and awnings at the doors; a piece of ground behind each, by quarter and money; pavement instead of strips of dirt; the foundry with its yard, the glassworks from street to street, the proving house taller; the avenue as a promenade; a neighbours' court in each quarter, with talkers. Coloured tiles are the Cartographer's own now (v1038). The houses that will have a floor above already look it. Everyone (but the mage) is drawn again holding what they carry in their hands, and the big buildings' insides have the same walls as their outsides |
| v0.112 | Godot: the capital's two quarters drawn again, with every house facing its street (`capital-acabado.md`; seen by the owner: doors set across curved streets, corners sticking out). One plan of the whole hill, of which each quarter is a window; the fronts make the curve, no house stands over another, yards and gardens behind; terrace walls that follow the curve, stairs in the way of their street, new floors, lamps, crane and boats. Roof colours by quarter, and one of another colour where there is something. People, quests and commissions moved with their houses. The joiner and the canteen's cook, who had swapped houses, are back in their own; the dyes of the high canal run under its bridges, and cost a sixth of what they did. |
| v0.111 | Godot: the quarter that goes quiet, the workshops' quest (`capital-silencio.md`). Whoever steals the spring's water doesn't use the keys, so you shut the three of them, walking round each, and the quarter stops workshop by workshop until one thump is left. Under the shut mill, Osanna's pump, six taps and the sips; her book, from the front; and the yard, with everyone waiting for what you tell the sergeant. Three answers, and the quarter sounds different after each: two trades fewer, hammers that stop as you pass, or a mill that grinds and new lamps in the old quarter. With its rumour and two more people in the Journal With it, nine of the reviewers' complaints put right: Tam walks his capstan round with his hands on the bar, whoever turns the glass pipe holds it, a broken glass is gone from the tray, and the halls are drawn again on the Cartographer's newer pavement. |
| v0.110.1 | Godot: a woman mage has pictures of her own, from the front and from above, in every race, robe, cloak and pose (until now a man and a woman looked the same) |
| v0.110 | Godot: a new game begins as an RPG does (the owner's idea): four steps, race, looks, element and name, with your mage in the middle, from the front, in a circle of runes. The four elements are runes on that circle, each on the side its road leaves Hollowmere by; touching one shows what it does, with its first spell cast over and over at straw dummies, and nothing begins until you say so at the end. A game you write over is kept until then |
| v0.109.1 | Godot: five fixes from the owner's play: Tab opens the grimoire where you left it, and shuts it; the same spell can be on several keys; an empty key says Choose; your grimoire goes to your belt as soon as you run, instead of swinging in your hand for four seconds; and your first spell is already yours when a game begins, without the runes meeting |
| v0.109 | Godot: rumours. Two nameless people stand talking in the street and tell each other something as you pass; the tables of the Lit Lamp do the same when you sit by its fire; so do people with a name, seven papers you can pick up and read, and an outlaw you let go. Hear the line that matters and a slip says so and flies into the book on your belt. They are kept beside the quests, in a list of their own, with the words as you heard them, who said them and what there was once you have found out. Nothing is ever marked, all of them lead to something real, nobody tells you what you already did (they talk about it instead), and what a place thinks of you decides whether they go quiet or turn round and tell you |
| v0.108.1 | Godot: the grimoire's clasp is halfway down the book, open and closed, as on real ones, with a shorter strap that shuts close to the edge; the bookmarks are slimmer and all above it |
| v0.108 | Godot: Madda's three kilns, the workshops' fifth and last commission, the nova's. A wood fire breathes, and hers breathe each at its own pace. The flame of your nova ends two steps from you, but the air it pushes goes on along the ground, and a kiln starts its breath again when that air gets to its fire; so you look for the place from which it gets to all of them at once, and from there you blow three times more, when they draw in, up to white. Only what feeds a fire serves (fire, lightning, steam, wind). The three breathe together for ever, the canteen's roof loses its tarps for tiles with your element in them, and Madda teaches a level of the nova, once. The iron smelters of the yard are now brick kilns, and the people of the commissions say more things once their work is done |
| v0.107.1 | Godot: the bookmarks come out from between the leaves of the grimoire, over its leather, and no longer from under it. The edges of the leaves show at both sides, and each ribbon comes from its own depth: the open section's from right under the page you see, the others from further down |
| v0.107 | Godot: your grimoire hangs from your belt while nothing is going on (the owner's idea: a book weighs), and you walk with your hands free. It flies to your hand by itself, shut, and opens there when you cast, conjure or a creature notices you, and goes back a few seconds later; spells never wait for it. The cover now turns over when the book opens or shuts. Stand-in drawings; how the real ones must be (spine up, pages down, straight forward, then lying down on your hand) is in `docs/libro-cinturon.jpg` |
| v0.106.4 | Godot: the grimoire closes like a book (the owner's push: no computer buttons on it). A stitched leather strap with a brass clasp lies out past the right edge of the open book and closes it; on the closed cover it comes round over the pages and is caught on its pin, and undoing it opens the book where you left it. Brass corners on the leather, on the cover only where it opens, and a spine as slim as it looks from above |
| v0.106.3 | Godot: Yorre's copper is seen drawn from one wheel to the other (the owner's idea): both wheels in sight, the thick one empties, each plate squeezes the bar finer, brighter and faster, its dark skin falls in flakes, and the small wheel fills with your wire and keeps it |
| v0.106.2 | Godot: the grimoire closes with a red seal on the corner of its leather, off the pages and the same on light and dark ones; the leather shows a little wider all round to hold it |
| v0.106.1 | Godot: the grimoire's corners are rounded all the way, open and closed (its leather was drawn square under a rounded edge), and its close button is a circle again |
| v0.106 | Godot: the wire house, the workshops' fourth commission, the lance's: pierce three steel plates in one shot so that Yorre's copper can run through three holes that look at each other; a ring on a rail to shoot through, a string that shows the way, carts you push onto it, funnels that squeeze the lance thinner and send it further, in the right order and round a forge; five elements go through steel and five don't, each its own way; a copper cable over the canal with the boatmen's lunch, which keeps something of your element; names no longer peep out from under closed roofs |
| v0.105 | Godot: making spells and naming them (the owner's idea). An element and a form joined for the first time make a spell: their two runes shine in the air, meet, and out comes the spell, "You have learned" and its name, which you can change then or later. Orbs and lances have names of their own; the rest wait for their effects, since names come out of effects. The bestiary uses your names. The Spells page is split in three: what a spell is, Change (those you have made, by form, one click) and Make. Keys on the screen for a controller, for your mage's name too; A and B now work in every menu |
| v0.104 | Godot: the front view (the owner's idea): things that only make sense from the front are seen from above in the room and open, up close, a scene that fills the screen, where your grimoire comes up from below in your hands to conjure. The Drowned Archive's mirror and bookcase are the first: you see yourself in the glass, your breath uncovers a finger-drawn book, and steam brings out four signs out of nine that look alike, with shuffled dots that say the order, for 15 seconds that go before your eyes; the bookcase has four full shelves with nine marked books among them. In the room, the Cartographer's mirror, bookcase and bath, from above. Stand-in art in the scenes |
| v0.103 | Godot: the proving house, the third big building, with the shield's commission: stop a hanging ram by raising your shield as its head crosses a brass line (the perfect block of every fight), one ram, then two, then Stane's feints and weights, and the Grandmother, who splits; only the five elements with a body stop a ram; her head by the gate with your shield's mark; practising afterwards |
| v0.102 | Godot: Ilvo's glassworks, the first big building of two floors, with the second commission, the channel's: keep the glass of a lantern at its point while it turns (what gives heat warms it, what takes it calms it, the rest do nothing), give it your element with one touch, and carry it up to the window, where it throws that light; the owner's rule that not everything works with every element; Nit works there, or sweeps the foundry |
| v0.101.1 | Godot: the ball is the orb (orbe), in every text and in the code; the browser version keeps the old name. Old saves are converted as they load |
| v0.101 | Godot: Relationships, a tab in the Journal for the people you have dealings with (the owner's idea, 23 December): who they are, what others say of them, and the thread of all you have been through, noted with its moment so that a relationship can grow from it one day |
| v0.100 | Godot: the capital's big buildings are maps of their own, behind a gate that takes you in without a wait; the first, Ottar's foundry, with the first commission, the orb's: free a bell from its clay, then strike it, and it keeps your element's voice in the market's belfry |
| v0.99.1 | Godot: the workshops' dock is a round basin, the canals enter it through its middle; a fountain, benches, lamps and two footbridges to walk all round it |
| v0.99 | Godot: the capital's second quarter, the workshops, to walk around: a canal with falls and waterwheels, a dock, workshops with their fires, smoke and noises, the artificers' guild house, sixteen people; its avenue opens when the lamps burn again |
| v0.98 | Godot: Stoneheart Deep in the Cartographer's art: its mechanisms, the golem and the Stoneheart, with their poses; the mage's two hands on what you push and carry; veins that branch; both creatures in the bestiary as they are |
| v0.97.2 | Godot: the grimoire's Self ribbon shows your mage again, not a white square |
| v0.97.1 | Godot: the Sip and the Great Gulp have their pages in the bestiary, completed by ending the quest of the lamps |
| v0.97 | Godot: the bestiary 0.1 (`bestiary.md`): 43 pages in the Journal that your mage writes by living them, red signs before the attacks you understand, and magic learned from understanding a creature. Natures (`naturalezas.md`): common creatures and guardians react to your elements by what they are made of, six ways that help you and one that doesn't, their own element, which stirs them up. Old Maren tells how her first spell went, if asked |
| v0.96 | Godot: the capital's first quest, the lamps that go out: a night of its own, dead lamps that take any element and whose light runs off under the paving to where three trails cross, a boy the guard blames, the sips that come up through the grate of the hidden court and leave you for any light, and lamps that keep your colours. An avenue with trees along the north side, the court really fenced, and every street's end and corner tidied |
| v0.95 | Godot: the capital's first quarter, the gate and the market, of our own design: a hill in terraces east of the Sunward Tower, with 72 houses (17 open and furnished, two of them ways through), a market along the terrace, city walls, 19 people to talk to and others who walk about. The other quarters are closed for now. |
| v0.94 | Godot: the Abyssal Archivist's own fight and hall, in stand-in art. He hides in the water: under it at high tide, a shadow only lightning reaches, up to send a wave or striking from below; on the floor with you at low. Two sluices, both shut at low water, strand him, and he crawls to wrench one open. Near the end he breaks them, the tide runs wild, and the bookcases float round as rafts. The browser's last hall with a tide and platforms is gone. |
| v0.93 | Godot: the second half of the Drowned Archive, in stand-in art. The canal: gates that open only between level waters, and the monks' boat, towed up it, whose load lifts the great gate. The room of floating shelves, pushed by hand (sideways too) or by waves, that settle as a way across, with the first reset stone in the floor. The baths and their misted mirror, the steam secret, with the Resonance chest. The Sky Spire's courtyard draws only the pebbles on the screen. |
| v0.92 | Godot: Stoneheart Deep's walls and floors in the Cartographer's art: rock in layers that follows the true outline, rubble, worn ways, the ledge and the chasm; the mine a little less dark. |
| v0.91 | Godot: the first half of the Drowned Archive, of our own, in stand-in art. A room's water follows the tide through its open sluice and stays as it is when you shut it; rafts, currents, deep water that takes you back, a bell that calls the tide. The scriptorium and the stacks; water conjured or absorbed fills or empties a room, frost freezes it. Stoneheart Deep draws only what is on the screen, and runs more than twice as fast. |
| v0.90 | Godot: the Stoneheart, in its own hall under the slab. Its armour opens for a moment to a stun or a freeze, and wide to the roof its own stomps crack (lead it under) or to the slab, dropped on it by breaking four hooks; near the end it calls stones to mend itself. Stoneheart Deep is complete but for its art. |
| v0.89 | Godot: the south side of Stoneheart Deep. The track (a cart you ride over a chasm, throwing its switches with spells, and jump out of before it falls: it is the weight), the golems (a rolling boulder in a corridor, and a plate that only a golem brings down, lying or held still on it) and the sand secret (a hanging tank that opens a stone door, with the rune of Inversion). All four corners now hold the slab. |
| v0.88 | Godot: hands on things (the owner's idea): the interact button takes hold of a cart, to push and pull it, or lifts a rock, to carry it and put it down where you point; nothing moves by bumping into it. Three loose rocks in Stoneheart Deep: the balance can be solved by hand. On a controller, X interacts, Y conjures and B only cancels. Carts take bends with you behind them |
| v0.87.1 | Godot: what you conjure to stay somewhere asks for its exact spot (the owner's idea): after choosing it, its shape follows the pointer up to five squares from you, red where there is no room or a wall between; not only in front of your feet. Pushing the cart keeps you behind its middle |
| v0.87 | Godot: Stoneheart Deep of our own, first part (design in `docs/stoneheart-deep.md`), in stand-in art. One big floor round a heart that beats: its light runs along the veins, rocks come loose, and it quickens with each corner of the slab you lift. The balance: a cart you push along its rails, ore from a chute, two platforms on one chain. The props: knock them out and the ceiling drives the plate down; the painted ones hold up your way out. Earth is a direct way through both. Shortcuts back to the hall, a waystone, and the view goes to the slab when a corner lifts. Conjuring earth right here raises a rock, a weight that stays |
| v0.86.1 | Godot: water's level 15 choice Geyser is now Upwelling (Surtidor), the same effect: the owner keeps the name geyser for a conjuring of steam. The Ember Forge's bellows and pouring furnaces in the Cartographer's new drawings (v984). The table of what each element conjures "right here" is approved (`docs/conjurar-aqui-mismo.md`), not built |
| v0.86 | Godot: rivers, lava and chasms light up along their real shore when you go to conjure, instead of in straight bands; floods, the low river and the rising lava follow it too. The rule for everything from now on: an effect that marks something follows its outline. |
| v0.85 | Godot: you choose what to conjure, by steps, in a ring round you over the game itself: where (right here, or the river, the trouble...), with which element (each always in the same spot), and what. Absorbing is one more choice instead of a page of its own. Places and elements with no alternative are skipped, but what you are about to conjure always shows first. All with the mouse; right button to go back; Q and E no longer turn elements. A question mark means only one thing: you don't know what it will do to that place. |
| v0.84 | Godot: the Forgemother and her hall in the Cartographer's art, and with them the whole Ember Forge: cold, red hot or cracked, her hammer goes back over her shoulder before each blow; the great anvil, and quenching pools that boil dry and fill again. |
| v0.83 | Godot: the Ember Forge in the Cartographer's art, second part: furnaces, levers, sluices, bellows, trip hammers, lifts and their chains, waystones, every mould and what it casts, and the door of the three shapes. Only the Forgemother, her anvil and her pools are still stand-ins. |
| v0.82 | Godot: conjuring in the world, second part (stand-in art): the campfire, which grows with your base elements and gives something for having rested, and light: the will-o'-wisp, the spark lantern, torches (a stalk, then fire) and glowing mushrooms. The old dungeons' darkness now opens to every light, like the Forge's. |
| v0.81 | Godot: the Ember Forge in the Cartographer's art, first part: floors, walls, pillars, slag, channels, running and cooling metal, slag pits, plugs, the lava river and the secret room's rock. The machines, moulds and the Forgemother are still stand-ins. |
| v0.80 | Godot: conjuring out in the world, first part (stand-in art): the river of Saltmarsh, the lava of Cinder Road and the chasm of Stormcrag answer all ten elements, wherever you stand on their banks. Bridges and paths that stay, others that last a while, some that make it worse; absorbing the river leaves it low enough to wade, absorbing the lava sets it as stone. Compound conjurings on what you conjured. Places glow while the book is raised, and the field notes keep what each element did. |
| v0.79 | Godot: the Forgemother and her floor (stand-in art): the Ember Forge is whole. Cold she is armoured, slow and hits hard; red hot (the pour, or your fire) she takes your magic but is quick and leaves burning metal; quenched while hot (water, frost, or a trough she follows you through) her armour cracks and she is stunned. Under half her health the metal runs down both sides. A lift takes you up to the road. |
| v0.78 | Godot: the Ember Forge's floors 3 and 4 (stand-in art). The bellows: the metal goes cold on a long winding channel unless bellows blow as it goes by, so you run beside it; fire on its head keeps it hot, wind works the bellows. The moulds: a door wants three shapes and there are five moulds in the dark; wrong pieces drop back. Secrets show a small sign to whoever comes close (the broken channel, the lightning rod). The broken channel answers every element and teaches steel when mended. |
| v0.77.1 | Godot: the Forge's secret room, on floor 2. A sluice sends the pour down a broken channel, where it spills; steel conjured at the gap makes it whole (stone, sand, ice and roots only last until the next pour), the metal feeds a second, empty furnace and a hidden door slides open on a rune chest. The first conjuring that works on the world outside a Trouble. |
| v0.77 | Godot: the Ember Forge of our own, floors 1 and 2 (stand-in art). You go down into the dark; a furnace sends pours of molten metal along channels, sluices choose the way, and a mould that gets hot enough casts the lift's counterweight or a bridge over the lava. Fire magic heats a mould directly, by the same weights as wind on the Spire's mills; a creature's stray fire does too. Slag plugs, trip hammers, a lift, a waystone. Floor 3 and the Forgemother are still the old ones. |
| v0.76.1 | Godot: house doors open and close with the interact button, swinging on their hinge, and stop you and magic while shut; the furniture is solid (you walk round a bed, magic passes over it). Wenna, afraid of you, runs home, locks her door and leaves the bundle on the step. |
| v0.76 | Godot: critical casts look different (owner's idea; design 0.1, to be given more care later). Each element has a second shade, its rim: a critical wears it, an overcrit adds a pulsing halo and sparks in the element's own shape (flames, stones, drops, gusts, blades, leaves, shards, bolts, puffs, grains), a double overcrit a second ring of sparks the other way and a flare. Every form shows it: orbs and orbs, the lines of lances, chains and beams, the rings of novas, auras and traps, waves and the shield. An overcrit chimes as it leaves you, higher for a double. Held spells roll their tier for a second at a time (before, every hit rolled its own). The settlements' houses open: they come furnished, their doors let you in and the roof goes while you are inside. |
| v0.75.1 | Godot: Wenna's field fenced all round, its gate open toward the road (fences turn now, Cartographer v973, with their shadows the right way and no longer floating). |
| v0.75 | Godot: troubles where they make sense (owner, 21 December: an obstacle needs a visible cause, the person a reason not to go round it, and what is someone's stands by whoever uses it). The rockslide now falls in a cutting of Greystone Quarry, between two quarried rock walls (the Cartographer's new quarry face, v972), and Dunstan's cart, loaded with cut stone, waits on the road below it: it can't leave the road. Wenna's field has her farmhouse, wood shed and fence beside it; the Rimewater well stands in a hamlet of three houses and a shed. The houses are rustic, built from the Cartographer's own walls and roofs (basalt and ash in Cinder, timber and snow in Rimewater), with roofs that fade while you are under them. A trouble's ground lies only on its own level, so it never climbs a cliff over the map. |
| v0.74.1 | Godot: calls (owner, 21 December). A trouble's cry comes in from the speaker's side, stays near the top to be read, and goes back to them; an arrow at the screen's edge knocks toward a trouble under way off screen. The book's pictures are taken by a second view of the world that leaves out words and marks, so nothing on screen is hidden any more and a trouble off screen still gets its picture (before, the screen was copied with the interface hidden, every frame while the trouble was off screen). Fixed: "MANTENER" was cut on held slots; the rockslide and the dry field moved a little so their ground no longer covers a bush and a tree of the map. The owner's own recordings (pencil taps and page turns on a paper book) made ready by `tools/sound/recorded.py` and waiting in the review room. |
| v0.74 | Godot: critical hits in tiers (owner, 21 December). Each form keeps a share of the critical chance (nova 60%, wave 70%, lance, chain and trap 80%, the rest all), rolled once per cast; past 100% the excess is the chance of an overcrit, past 200% of a double overcrit, each tier ×1.5 again; enemy-dependent chances can raise a hit one tier; numbers grow and change colour per tier; the Profile shows each spell's chance. |
| v0.73.1 | Godot: the review room grows (texts in both languages, every page of the menus and the grimoire as pictures, each sound variant judged on its own, the downloaded packs) and what its pictures showed is fixed: the controls and key names in Spanish (Espacio, Esc, Mayús…), the options' credits translated and naming the sounds' authors, the character tree's tab no longer cut by its points, a visible space in «Clic izquierdo», «Mano del grimorio» in the mirror. `tools/soundcheck` for Gemini to listen (free tier only). |
| v0.73 | Godot: sound. One player for every sound (`Sound`) with a table of loudness, pitch spread, voices and spacing; Sound and Ambience volumes in the options; buttons, the book, steps, casting, each element striking, hurt, deaths, dash, levels, learning, chests; the Sky Spire's wind, current, gusts, mills, grille, drawbridge, rod and thunder, waystones, and four bells with their own notes. From Kenney (CC0) and the Sonniss GDC 2026 bundle. |
| v0.72 | Godot: the Sky Spire whole. The bridge (floor 3: a drawbridge lowered by a heavy mill, a twin tower whose mill opens the grille, the second waystone, a lightning rod opening a hidden room with the Step rune), the belfry (floor 4: ring the tower's tune with gusts sent by vanes or with wind magic), the summit with the Gale Sovereign; the current carries you back down. The Cartographer's v965 pieces. |
| v0.71.2 | Godot: mechanisms with weight and inertia (the rule for every dungeon: magic is another way, never the only one); the hall's mill is light (one wind orb), the gallery's are heavy (a held form, quick blows, or the gusts); the Cartographer's wide bridge, field of clouds and columns. |
| v0.71.1 | Godot: the Sky Spire drawn with the Cartographer's pieces (rings, turret, bridge, clouds, grille, mills, vanes, waystone), its walls from their solids; the gallery's bridge twice as wide (4 squares) and twice as long, the turret farther out. |
| v0.71 | Godot: the Sky Spire of our own, floors 1 and 2. A round tower open to the sky in one frame; the central shaft is a rising current, opened floor by floor by each floor's puzzle (vanes send the gusts that come through the arches in turn into windmills; wind magic turns them straight away); edges you fall from to the floor below; pillars that shelter; flyers; a waystone. Floor 3 and the summit still the old ones. |
| v0.70 | Godot: Step only on a target (beside the first thing hit, never a wall); outside the Order, Brannoc first sends you for his chisels (the quarry bandits) and sets a trial of three seals struck in order; passing makes you proven (the Order asks 10 karma less); the Cartographer's rune chest; a Windows build. |
| v0.69 | Godot: spell runes. Seven runes (Inversion, Seeking, Distance, Resonance, Trail, Step, Gemini), inscribed on a spell from its page in the grimoire, one slot per spell (more at form mastery 30 and 40); found in seven chests; read once Artificer Brannoc (anyone not dark) or Sorceress Ilsabet (the Circle) teaches you; Old Maren points the way. |
| v0.68.1 | Godot: diagonals. The Cartographer's half squares count in the game: terrace corners stop you on their diagonal, and diagonal shores of water, chasms, lava and ice block, burn or slide along the line you see. |
| v0.68 | Godot: heights inside one map. Gallows Crag and the Sunward Rise have terraces from the Cartographer (levels per square, cliffs and slopes, stairs). A cliff stops walking, not magic; at an edge you stop, and pushing on 0.4 s or dashing takes you down; falls hurt (two levels 15%, three 35%); higher ground gives 15% damage and 20% reach per level, to both sides; pushes throw creatures off edges, hurt and stunned; creatures go round by the ramps. |
| v0.67.2 | Godot: the new-mage screen fits in Spanish: element cards with icon and name on one line, growing with their text; race cards a little taller. |
| v0.67.1 | Godot: your mage is a man or a woman, chosen beside your name and on the Profile; ranks, greetings, race names, karma and fame words and the lines that call you mage follow it, in both languages. |
| v0.67 | Godot: the Circle of Ash, the dark guild. Gallows Crag behind a hidden way south of Saltmarsh (the Contact's letter at karma -20, or a spared cultist); the keep, the reeds and the catacombs' three floors (Cartographer v940-v941); the Circle's cloaks; ranks at -20, -35 and -60; the Warlock's contracts (a trouble razed, the quarry camp's chief finished, a place that fears you); one guild at a time, with leaving. Guild code shared by both guilds. |
| v0.66.1 | Godot: inside the Order. Master Edric's contracts as quests (the outlaw chief brought in alive, the great beast's pack on the Rise, Thessaly's page in the Drowned Archive); ranks by contracts and karma (2 and +35, 3 and +60); the cloak per rank over the robe (Cartographer v938), worn or not from the Mirror; under +20 the Order keeps it and shuts its stairs. |
| v0.66 | Godot: the Sunward Tower. Stormcrag's north branch taken on to the edge (`tools/carto/extend.py`, the rest of the map unchanged); the Sunward Rise, a new zone (compose recipe `rise`, sites for the tower and a future town); the guild tower from the Cartographer v937 (outside as a scene on its site, four floors as zones joined by stairs); its people (v927+); the doorkeeper takes in a mage at karma +20, ranks open floors; Maren points the way. |
| v0.65.3 | Godot: the larger camp (Cartographer v934 'campLarge', 10×10, a layout per camp with its way in facing the zone's entry); people placed by its parts (chief by the fire, sentry at the way in, archers either side of the clearing, assassin behind the furthest tent); on the road the camp shouts as robbers, not "Intruder!" (the owner's point). |
| v0.65.2 | Godot: the camp's people spread by role (chief at the fire, sentry at the way in, archers at the edges, assassin among the tents) and a camp alarm instead of everyone noticing at once. A larger camp (about 10×10, with a watch post, a cart, the loot, horses) asked of the Cartographer. |
| v0.65.1 | Godot: the outlaw camps drawn (Cartographer v933 'camp' scene, live and broken, with tall and low solids). |
| v0.65 | Godot: outlaws. Two camps (Greystone Quarry, Saltmarsh) of Cartographer people (v930, v931): bandit, thug, archer, assassin (hidden), chief, cultist; physical blows and arrows that teach nothing; surrender below a third of health, with three answers (let go, tie up, finish) moving karma and word; the outlaw faction (at odds with the folk), word that every faction takes as harm (cruelty); broken camps stay empty three days; outlaws who like you leave you alone. |
| v0.64.1 | Godot: the guards act. Harl comes to you and warns you once; stay, or cast a spell, and he walks you out through the streets to the nearest way out (a path over a grid asked of the physics), and the village bars you for a day. |
| v0.64 | Godot: dialogues redone, two sides (the owner's choice from full-screen mockups): the world dims and the HUD hides, the person you talk to stands at the left and your mage at the right, front-facing half-length portraits from the Cartographer (v928: up to 640 px, faces, the mage without a staff in every race and robe), a wide box with a bigger name plate and text that writes itself; your mage lights up when it is your turn. The abandoned bundle is renamed. |
| v0.63.1 | Godot: villagers react without a word: they greet you and come to meet you, watch you, turn their backs and step away, with a short word over their heads; the alarm's bell sends everyone indoors and empties Hollowmere; out on the roads, infamous, they flee and leave a bundle (rest, once a day). |
| v0.63 | Godot: reputation as fame and opinion. Each place keeps how much it knows of you and what it thinks of it; good and bad no longer cancel out. A three by three table of reactions (greet, eye, keep away; remember, watch, guards; famous, feared, alarm), wary lines for villagers, Harl, Tobin and Maren, the Self page shows both. Deeds carry the faction they touched and places belong to one (only the folk of the roads so far). The troubles' art comes with transparent ground (Cartographer v925): the farmhouse without its grass margin, the cart, rockslide and fog without their own stretch of road. |

Decisions made overnight, to check:

- [ ] **Fusion grids instead of radial trees.** With six fusions per grid, opposite pairs (fire and water, earth and wind) had no place on a radial layout. The grid fits every pair and leaves room for light and dark. The milestone path is in the side panel.
- [ ] **Fire and water's combo is now called Scald,** since Steam is the element.
- [ ] **Derived magic needs 3 levels of its own understanding** to open, besides being seen and both parents at 5. Without it, a boss revealed a form and opened it at once.
- [ ] **Channel is taught by Old Maren after your first seal.** Aura and Beam are currently only seen from the Rime Witch and the Tempest Lord.
- [ ] **Exits need you to walk into them,** after gusts in the Sky Spire kept pushing players out of the dungeon.

Known issues:

- [ ] Version tags could not be pushed to GitHub from here; versions are marked in commit messages.
- [ ] Balance is untested by hand: dungeon bosses, held spells and the new milestones may be far too strong or weak.
- [ ] The standalone spell tree prototype page still shows the old radial trees.
- [ ] All 100 milestones now have a second option and a merged version, but most second options were written quickly overnight and deserve a design pass.
- [ ] Infusion has a first version (v0.10); imprints, light, dark and self-infusion are not started.
- [ ] Icons are our own since v0.158 (game-icons.net's only in the browser version); UI art comes from Kenney packs (CC0). Sound packs are on hand but not used yet.

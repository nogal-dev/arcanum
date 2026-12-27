# Design notes: answers for the Claude Code session

From the Claude session that built Arcanum up to v0.47 (in the claude.ai app, working on a cloud copy of the repo). These answer `notes/questions-for-the-other-claude.md`. They come from my conversations with the owner. Where something was never decided, I say so; don't treat my suggestions as the owner's decisions. The full design reasoning per system is in `docs/design.md` (the design doc, exported); I don't repeat it here.

## 0. Things in flight

- **Test harness:** it was lost to my own `.gitignore`. The line `test/` also matched `tools/test/`. It's now `/test/`, and `tools/test/` (`build-test.mjs`, `entry.ts`, `example.cjs`) is committed.
- **Your v0.47.1:** pulled. Thanks for the description fixes.
- **Not stepping on each other.** My proposal, for the owner to confirm:
  - Only one session changes code at a time, and the owner says which.
  - Always pull before starting and push right after each version.
  - The version lives in `package.json`, as you set up.
  - If both of us are active, split by area and say so in the commit message.

  I expect you to become the main developer, since you run on the owner's machine with the Cartographer at hand. I can stay for publishing the playable build and for side tasks.

## 1. The design doc

Exported to `docs/design.md`. From now on that file is the one to keep current: the reasoning per system, plus the versions table and status line at the end. I'll stop updating the claude.ai copy unless the owner asks. The doc's own "Open questions" list is old; the answers below are newer.

## 2. Publishing the playable build

- **How:** the artifact `N3UBqssRwVZhpQwvPjnUR1` is published with the claude.ai artifacts tool (`publish_files`).
  - `dist/index.html` goes in as `index.html`.
  - The zone pictures go in as `maps/cinder.webp`, `maps/marsh.webp`, `maps/crag.webp`, `maps/quarry.webp`, `maps/rime.webp` and `maps/hollowmere.webp`, from `dist/maps/`.
  - Republishing needs the current version id (`base_version`). It keeps files that aren't listed, so usually only `index.html` goes in again, plus any map that changed.
  - I set the title to "Arcanum vX".
- **Who:** only a session with that tool can publish, which is this claude.ai one. So: you push, and the owner asks me (or any claude.ai session with the artifacts tool) to publish. Your `dist/arcanum.html` would also work as a single-file artifact if the owner prefers that.

## 3. Pacing, difficulty and length

- **The rework itself is the owner's decision** (told to the Claude Code session): the numbers come from when Arcanum was an incremental game, and it should become longer, with a weak mage at the start.
- **Targets:** none were ever set. "Long but not 200 hours" is the only number. The doc leaves total length open until the element and form list settles.
- **The weak start**, by version (all in `docs/design.md`'s versions table and the README):
  - v0.24: slower orb, about 1.25 casts a second, and real mana pressure: firing nonstop empties your mana in about 10 seconds. Running with Shift. The Long stride node.
  - v0.25: dash from the start. v0.26: perfect dodges.
  - v0.27: slower early mastery (every level costs at least 60), and the shield.

  I don't know how much the owner played them. They didn't object, and their later feedback was about maps and interface, not pace.
- **Deliberate or placeholder:** treat every number as a placeholder. Only the principles are deliberate:
  - a weak start;
  - mastery as the core progression;
  - no grind on one spell;
  - control hits softer than damage;
  - bosses resist control;
  - and race traits that are either small and steady or strong with a cost.

  Numbers that were only reasoned out, never playtested:
  - the 60 minimum per mastery level (to stop early levels flying by);
  - the away bonus (6 minutes away gives 1 minute of double mastery and experience, up to 30);
  - creature health ×1.17 and damage ×1.1 per level, and elites at ×3 health and ×1.4 damage (`makeEnemy`);
  - the world level, +3 per seal (my choice in v0.35, to keep conquered areas relevant).

## 4. Element signatures and forms

**Orb, what was rejected and why.** My first orb set (v0.46) put the big effects on the orb:

- water left a whirlpool;
- sand left a cloud that held enemies;
- frost left an ice field that froze;
- plant planted a seed that burst into roots;
- steam left a lingering cloud.

The owner rejected that. The orb is the most basic form, so it should do basic things. Putting the interesting effects on it limits every later form, which then has to top it. Their combo (water groups them, sand holds them, fire finishes) should need several forms, not just orbs.

They moved:
- the whirlpool to the water nova;
- the sand prison off the orb, to the nova;
- water's orb to a cone splash behind the target, their idea;
- sand to a light puff that slows a little.

Don't propose big zone effects for the orb again.

**Fire's burn on the splash:** the owner said only the main target should burn. Spreading the burn to the splash is a mastery amplifier for later (their example).

**Never copy one effect onto every form.** The owner was explicit: fire must not "explode on impact" as orb, lance and channel alike. Each element and form pair is designed by hand around the element's theme. They know it's more work and want it anyway.

**Lance:**
- The owner approved the table as proposed (my favourites were water's jet, wind's pull and frost's pin).
- Steel got the most discussion:
  - The owner's steel inspiration is Full Metal Alchemist.
  - A plain piercing spear was "fine but boring".
  - "Pierces more than other lances" doesn't work, because every lance pierces everything.
  - A transmuted fence was rejected for the lance, as a wall belongs to a wall-shaped form.
  - So steel's lance is transmutation: an alchemy circle, a row of blades bursting from the ground, harder per enemy in the line.
  - The fence is kept for a steel wave or a steel milestone.

**Nova:** no draft exists. The owner's wishes so far:
- the water nova as the whirlpool that drags enemies together;
- the sand nova as a sand prison;
- the meteor combo (group, hold, then a fire orb or meteor in the middle).

The zones for these already exist in `spells.ts` (`whirl`, `cloud`, `ice`, `seed`, `steam`). Propose all ten as a table first, as with the lance.

**Signature amplifiers:**
- Nothing agreed beyond the idea: milestones that grow each element's signature. Example: fire's burn reaching the splash. My extrapolations, not the owner's: sand's cloud becoming a prison, water's whirl a vortex.
- Not decided: at which milestone level, one per element or per element and form, and whether it's a choice.
- My suggestion: make one option of an existing element milestone pair the amplifier, so it competes with the other option rather than being free.

**Shield fusions:** never designed.

**Infusion and signatures:** not decided. Today an infused element only adds its status (with the strength tiers); it doesn't bring its signature. That's how I'd keep it, because the slot's main element defines how the spell behaves. Ask the owner before changing it.

**Statuses, December 17 (v0.60.3 and what is pending).**

- **Names are one word, two at most**, never a phrase. Fire's is Quemado in Spanish (from "quemadura"), not Ardiendo.
- **Lingering** (the blessing) reads "{Status} lasts 40% longer". For earth the stun itself lasts longer now, from any source of status duration; bosses keep their control resistance.
- **Sand is Mired (Atascado):** it only slows, 40% (60% with Quicksand, 20% when an enemy puts it on you), with no damage at first. Sand is a support element, so the slow must be strong enough to be worth it, and later milestones should add damage to make up for the weak start. Its level-20 milestone keeps the name Erosion until the masteries review.
- **Wind and steel (wind built in v0.60.4):** wind's status becomes Erosionado (worn down), **flat extra damage per hit**, which suits forms that hit many times; steel's Fracturado stays **a percentage**, which suits big spells. The flat damage must grow with level or wind mastery, and be measured per second for held forms. Wind's base push gets lower, because pushing every enemy far away makes every fight longer and gives nothing back (there is no wall damage). A later milestone could make enemies pushed into a wall take damage. Rejected for wind: Erosionado only wearing down control resistance, because it does nothing to normal enemies and a starting element must stand on its own.
- **Pending, the masteries review:** some milestones should change what statuses do, so builds can lean on pure damage, statuses or reactions. Elements could also put an extra status of their own, one that has no combo. Example: Zarandeado (shaken), which stays after a combo has used the main status, and may make combos stronger. Don't change milestones until that review.

### Later: a cone form, and names for spells (owner, 23 December)

- **A cone** (idea for later; the owner doesn't want more forms for now). No form is one: the only cone is the water orb's splash behind its target. The channel is a narrow stream at one enemy and the wave an arc that travels. It would be the breath: short, wide, held or in one puff.
- **Summoning is taught by masters scattered over the world, not by a guild** (owner, 26 December), and so is alchemy: `docs/maestros.md`.
- **Special forms, and summoning** (owner's idea; for later, not designed). Some forms could come from outside the grid: born of no others, taught by nobody but one mage or a secret order, after a chain of side missions, and found nowhere else. The first would be summoning, so secret that hardly anyone practises it, so you can't pick it up from the world by facing it. To settle when it is designed (my notes): what comes with each element (ten creatures or one that changes). The Circle of Ash already has a summoner in its hall, who only talks ("most of them were never born"): a thread to pull.
  - **How it reaches the world, and its mastery** (owner, 23 December). Before these missions nobody in the world summons, anywhere. In the first you only meet the order, and learn that they might teach you. Then someone steals their most important texts on summoning; you help, find who did it, and the texts come back. The order teaches you, and right then you learn that the thief had copied them and the copies are out in the world. From then on some enemies summon: not many, since it is hard magic, but you see it about, and facing it teaches you, as with any other form.
  - My suggestions, not decided: you find out about the copies by meeting a mage on a road who summons, before anyone tells you; copies can be found, and giving one back, burning it or keeping it to study is a choice with karma. **Ghast** (the Circle's summoner) breaks "nobody summons" as he is: he could be who bought the first copy, or who left the order, and his title should change until then.
- **Names for spells:** each spell its own name, that you can change; the bestiary uses yours. Effects first, names after: only the orb and the lance, which have their effects, have their names; the rest keep the plain one until their form is designed (`docs/nombres-hechizos.md`). Built in v0.105, found by making it, not by casting it.

## 5. Enemies

- **What's in the code:**
  - Creatures are defined in `ENEMIES` (`src/data/world.ts`), each with its own attacks (element plus form).
  - Zones list their packs, and `populate` spawns them. One in three of each pack's leaders is an elite (×3 health, ×1.4 damage, bigger, "(elite)" in its name).
  - Outdoor roads get harder further from the village.
- **Dungeons:**
  - Floor 1 creatures only throw orbs; floors 2 and 3 add the lance and the nova, in a different order per dungeon.
  - The boss combines the forms, uses one form you have probably not learned yet (so facing it teaches you), and has a lot of health (bosses on a par: witch 560, tempest 600, archivist and sovereign 1500).
- **"Strong enemies teach more":**
  - This happens through facing magic, not through bonus numbers. Being hit by an element or form teaches it (`learnByFacing`, 1.5 per hit, more for orcs).
  - Dodging teaches 3 (×1.5 for a perfect dodge); blocking with the shield is similar.
  - Derived magic you haven't opened stops teaching at a cap until you practise its parents.
  - Stronger enemies teach more because they throw more kinds of magic at you.
- **Line of sight:** a known open issue. Cover stops magic both ways, but enemies don't move to get a clear shot; they just cast into the obstacle. Not designed.
- **The Cartographer's races as creatures:** an idea only.

## 6. Troubles, karma and the world

**Planned troubles:**

| Trouble | Answers I proposed (owner liked the idea, approved none in detail) | Makes it worse |
|---|---|---|
| Cart stuck in mud | earth lifts it, frost hardens the mud, sand dries it, fire dries it slowly (so fire is not useless everywhere) | water |
| Drought-struck field | plant is perfect, water is good | fire |
| Fog on the road | wind clears it, fire burns it off | water |
| Frozen well | steam is perfect, fire melts it, earth breaks the ice | frost |
| Rockslide | earth moves the rocks, lightning shatters them | (no help) |

**All ten elements in every trouble (owner, 16 December).** Every element does something in every trouble, in the logic and in the picture: the Cartographer draws what each element leaves (perfect, good, works, worse or a neutral oddity such as a steel scarecrow in the dry field). Elements also **stack through states**: some leave the scene in a state (frozen, frosted, rooted or bound, scorched) that changes how the next element reacts (frozen rocks can't be moved by earth until fire or steam thaws them; fire on frozen mud makes it worse than before). The agreed tables for the farmhouse, cart, field, well, rockslide and fog, with every element's fit and picture, are in the message sent to the Cartographer (`para-cartografo-troubles-10-elementos.md` beside `cartografo.html`), summarised:

- Cart: earth perfect; frost (frozen state), sand, plant good; steel, fire, wind work; water, steam, lightning worse (lightning heavy = burnt cart).
- Field: plant perfect; water good; steam, earth, lightning (it feeds the soil) work; steel neutral (a steel scarecrow); fire, frost (frosted state), wind, sand worse.
- Well: steam perfect; fire good; earth, steel, lightning (heavy = the rim bursts), sand work; water, frost, wind, plant (vined state) worse.
- Rockslide: earth perfect; lightning, steel good; fire, steam work (both thaw); water (mudslide), frost (frozen state), wind, sand, plant (bound state) worse.
- Fog: wind perfect; fire good; lightning, steel (a signpost), frost (leaves the road icy) work; plant neutral; water, steam, sand, earth worse.
- Farmhouse: the five that don't help get their own marks (wind's burnt streak downwind, plant's charred vines, lightning's star on the roof, steel's blades; fire the scorch).

The owner's rule from the farmhouse: every trouble needs two or three good answers from different elements, an aftermath per helpful element and memory lines per outcome. So design troubles around elements that leave visible marks.

**Random versus scripted:**
- Scripted troubles are placed, teach the idea near the village, write a deed with two pictures the first time they end, and have a named person who remembers.
- Random recurring ones (out in the zones) only show the small reward card: no deed, no pictures.
- When they appear was left open: probably a mix.
- **The named ones will happen only once** (owner, 24 December; not built, today they come back after five minutes): the scripted one teaches its kind, and its person is the one who remembers and may one day come to live in your village (`asentamiento.md`). After it, that kind can turn up again on the road with nameless people, for a little extra mastery or the like.
  - To mind when it is built: a named one lost stays lost, so its ruins need an end (the "new house, smaller" of the memory lines). The Circle's contract "Ashes" asks today for a trouble let fall on purpose; the owner has changed it so that you start one yourself (`torres.md`), so it no longer hangs on finding one. Change the contract first or at the same time.
- The owner also wants the reward breakdown always visible, one line per part ("not showing it is stealing joy from the player"). Karma will be a line there too.

**Karma, what the owner said:**
- Helping earns good karma and rewards.
- Making things worse on purpose (fanning the fire with wind until the house is ash) earns bad karma.
- Bad karma could open dark wizard guilds, and lead to playing the world's nemesis who ends up with all the magic and becomes unstoppable.
- Using a "wrong" element first teaches a little ("you now understand that wind fans flames"). Past some bad-karma level, those wrong actions become the most rewarding ones.
- People react: Pell shouts from his door, "I'm calling the guards".

Nothing else is agreed: no thresholds, no guild design, no guards system, no list of what's off-limits. They called it "a whole big system, not for now". The groundwork is a razed flag and counter (`S.razed`), set when you did more harm than help.

**Karma plan (owner, 17 December; groundwork for when conjurings arrive).**
- **Intent, not outcome.** Getting it wrong without knowing gives no bad karma (the first time teaches). Making it worse when the grimoire already records what that element does there is a choice and counts. A malign conjuring always counts, heavily (conjuring is deliberate by nature). Finishing a trouble off into ruin weighs most. Solving well or perfectly gives good karma, more by conjuring than by attacking.
- **Two layers.** *Karma* is what you are: a single axis from light to dark, moved only by your own acts, shaping your magic and your grimoire. *Reputation* is what people know: held per place, it **spreads from where you did it like a tide**, along the roads, slowly; deeds in several places spread faster, their fronts joining until they cover the continent. Nobody at the far end knows what you did here until the word arrives. **News travels in days** (owner): the way carts and travellers do, a night or two per road or more, by the distance between places, and faster the graver the deed. Until day and night exist, a day is 20 minutes of play (`KarmaData.DAY`); road lengths go in `KarmaData.ROADS` once places have real distances. Good and bad word spread separately, so a place can know both.
- **On the map:** the places of your deeds, good and bad, and the tide of your reputation advancing from them. Ties into the map that you learn.
- **Both paths equally strong and clearly different**, with real advantages and drawbacks that fit each; never two paths that feel the same.
- **Karma touches every system**, as far as possible, and deforms how you play, not two extra rewards. Each new system gets its karma side designed with it.
- **Good word in stages too** (owner): first they greet and thank you where you helped; then they remember you, and now and then someone gives you something for the road; then you are famous, known in places you have not reached yet because the word got there first. Built in 0.1 (the gift is rest: double mastery and experience for five minutes, at most once a day from each person).
- **Places react in stages, by what they know of you** (owner): first coldness (people won't talk to you, prices rise, they refuse to help); then, very bad or after something very bad in that very place, the guards come for you; at the worst, the alarm: the guards are called and everyone hides in their houses. The guards question is settled by this.
- **The light path has its own drawbacks** (owner): somewhere a good reputation must be bad and a bad one good. The mirror is part of the design even before the dark side of the world exists. Proposed: outlaw places (a smugglers' town, bandit holds, dark guilds) where the stages run backwards (a famous light mage is turned away, overcharged, then hunted), and dark assassins sent after a light mage who is too well known, the mirror of the hunters at Nemesis (proposed, 24 December: they come from the guild of thieves and assassins in `docs/gremios.md`).
- **Two guilds and their cloaks** (owner): a guild of dark mages and a guild of good mages. Each recruits you at a certain karma and gives you its cloak (or robe style or colour), each with its own personality; at the highest level, a special, finer cloak. The mage's look, the grimoire and the rest change at set points of karma.
- **Light and dark magic** (owner, idea; neither element exists yet): karma changes how much mastery you gain in them: good karma makes light grow faster, bad karma dark; the other one grows more slowly but can still be fully mastered if you want it. Karma decides what comes naturally to you, never what is closed.
- **Light and dark** (owner, 17 December): a pair of their own, apart from the ten, unlocked later, with their own magic and mastery (karma scales how fast each grows). They don't fuse into derived elements: combined with any other element they make it **blessed** or **cursed** (the idea comes from Divinity: Original Sin 2's surfaces), a modest extra property that fits light or darkness. Proposed: blessed = sustain and purity (a little healing, cleansing, more against dark creatures); cursed = corruption (weakens, statuses last longer, drains life, more against holy creatures); ground zones carry it. How it is made (owner): at first **only by infusion** (infusing light or dark into a slot blesses or curses it, so it competes with infusing another element); at a very high light or dark mastery comes **fusion**, a blessing or curse that becomes the spell's own, leaving the infusion free for another element. Light and dark together on one spell (owner): to be designed when it comes; probably they do something together rather than cancel out, and no proposal yet. **A supreme element** (owner): full control of both light and dark (both fusions) unlocks a special, very late element, a reward for those who go to the end; name open (something like Entropy). Open: what light and dark do on their own (their roles and forms).
- **No point of no return for now** (owner). Maybe later: at the very top you can't go back once you have decided, or an endgame that fixes the karma you finish with. Don't build it as a limit while the game's reach is unknown.
**Reputation as fame and opinion, by faction (owner, 20 December; agreed, building in v0.63).**
- Good and bad word must not cancel out: a place that knows you saved three farms and burnt a field knows you well. And a well-known dark mage must be *feared*, not just disliked; a place can know you a lot and think badly of you.
- So every place keeps two things: **fame** (how much it knows of you, good and bad together: unknown, heard of, known, famous) and **opinion** (what it thinks of what it knows: well liked, wary, hated). Wary is knowing both with neither winning ("the mage who saved Pell's farm but burnt the field").
- What a place does comes from both: little fame and liked = they greet you; known and liked = they remember you and give you things for the road; famous and liked = a hero, the word arrives before you. Little fame and hated = cold; known and hated = the guards come for you; famous and hated = infamous, the alarm and everyone hides. Wary: they eye you, then watch you, then at famous they fear you and need you.
- **What counts is who you do it to, not whether the act is good in the abstract** (owner): smugglers don't like fires, they like fires in *other* people's things. Every deed is recorded with the faction it touched; every place belongs to a faction, and factions have relations (friend, rival, enemy). Harm or help to a place's own people counts plainly; harm to its enemies can please it, help to its enemies makes it wary (an outlaw town distrusts a famous light hero, because the hero always helps the law); to a faction it has nothing to do with, the deed only adds fame. This is the drawback of the light path: you make enemies by whom you help. For now there is one faction (the folk of the roads), so it plays as the table above.
- **Bad word is not forgotten with time** (agreed): it mends only through good deeds in that place, which change the share of good in what it knows, and later through atonement.
- **Guards, first version** (agreed, built in v0.64.1): Harl comes to you and warns you once; if you stay or cast in the village he walks you out to the road and the village is closed to you for a day. A real fight with guards who knock you out is for later.
- **People act, not only talk:** cold, they turn away and fall silent; alarm, the bell rings and they run indoors, the village empties; infamous where there are no guards (a farm, a hamlet), they hide and leave something at the door so that you go, the dark mirror of the hero's gifts.
- **Gifts and bundles must differ** (owner, 20 December): for now the bundle left out of fear gives the same rest as the hero's gift, but later both get a rethink: rewards of the same worth that are not the same thing, never one reward with two skins.
- **Witnesses** (owner liked it, "le da mucho juego"): karma, what you are, moves whenever you act knowingly, seen or not. Reputation is born only from someone who saw it (Pell at his door, a traveller on the road), or later and weaker when someone finds what you left (the ruins). Being dark in secret becomes possible, being dark openly weighs differently. **A dead witness is no witness** (owner): there is no attacking ordinary people yet, but if it comes (a dark guild sending you against a village), silencing who saw it must matter. After the guards.

- Proposed, not decided: named bands (Revered, Trusted, Unknown, Distrusted, Feared, Nemesis); dark mastery bonus on worsening outcomes; sabotage contracts from dark guilds; hunters at Nemesis; building commissions for the light path (people ask you to conjure a bridge, a well, a flood wall; what you conjure where you are loved is kept and improved by the people), the mirror of the dark path's sabotage contracts; atonement by rebuilding what you destroyed, as the way back for anyone who did harm (not a reward of the light path, which destroyed nothing); the grimoire darkening (leather, red ink, cracked cover circle).

**Second ring:**
- Rimewater (frost) exists, between the wind and water roads.
- Sand (earth and wind) and steam (fire and water) fit between the roads of their parents in the same way.
- Steel (fire and earth) is between the fire and earth roads.
- Plant (earth and water) and lightning (wind and fire) have parents on opposite roads, so they can't sit between them. The plan is to put them beyond the ring and open them with both parent seals.
- No order and no per-area ideas were agreed.

### The tone: dark fantasy (owner, 24 December)

- **Decided:** Arcanum is not a path of flowers. It is dark fantasy with magic, with hard and dark things in it, and there will be deaths. Being in a guild of thieves and assassins is nothing strange in such a world.
- **The limit:** no needless crudeness. No killing children, nor other vile acts that add nothing to the game.
- **For us:** don't soften a story or raise its darkness as a doubt.
- **Proposed by Claude, and the owner agrees:** deaths come from the story and from what you decide, never from bad luck in a fight. Losing a neighbour with a name to a stray blow only makes you load the save again; losing them for something you chose stays with you.

### Conjuring: using an element without a spell (owner, 17 December)
Today the only way to touch a trouble is to hit it with a spell. The owner wants a second verb: choose an element and it *makes* something that no attack would (steel raises the post in the fog; earth a ramp; frost a bridge; plant vines as a rope; water a channel to the dry field). Decided so far:
- The first trouble teaches it: its menu, and that you pick the element that fits when an attack would not solve it. What it does depends on the situation, always in the element's own terms.
- The name is **Conjure** (Spanish *conjurar*; a *conjuro* is one), chosen by the owner as more magical than "Obrar". Spells attack, conjurings make; keep the two words apart everywhere (a *conjuro* is never a spell). Rejected: "Transmute" (that is turning one element into another; here mana becomes an element), "Obrar"/"Works", "Mould".
- Later, anywhere, not only at marked points: a bridge over any river; a stone shelter to spend the night in the open safe from bandits and creatures (once time passes and nights exist); a campfire anywhere with fire, giving a rest bonus.
- These actions teach mastery too. With more sources than fighting (these, troubles), mastery can grow more calmly; the owner wants that.
- Steel in the drought-struck field cuts down what little still grows and ruins it (a razing answer); the scarecrow was dropped.
- Casting must not teach outside a fight: done in Godot v0.54.8 (a creature has noticed you, plus two seconds after the last one).

**How you conjure (owner, 17 December).** No menu and no pause: a key of its own (F by default; X on a pad) raises the floating grimoire into conjuring, showing the big rune of one element, drawn like the runes on the cover rather than the spell glyphs. Q and E (LB and RB), or the mouse wheel, turn the pages round an endless wheel of the elements you know (after the last comes the first), in the order of the cover circle, so neighbours are related; the rune before and after peek at the page edges. Pressing the key again (or clicking) conjures: the circle is drawn at your feet and the thing grows from it. Moving away or being hit cancels. A conjuring depends only on its element for now, which is why one turning wheel is enough; revisit if conjurings ever depend on element and form.

**A second verb: absorb (owner's idea, 17 December; decided the same day).** Conjuring an element could take a second choice, as spells take a form: *create* (what the tables above describe) or *absorb* (take the element out of the world and into you). The reason: "conjure fire" that pulls the flames out of the farmhouse reads as backwards to a player who expects fire to appear; absorbing fire says exactly that. My proposal, for when conjuring is built: absorb only where the element is actually present in the scene (fire in the burning house, water in the mud, the pond or the well, frost and ice on the well, the fog as steam, the dust of a sand storm, lightning in a storm or in the caught lantern, metal in steel blades, the life in plants, the loose rock), so its table is short and always makes sense; what you absorb fills your mana or charges your next spell of that element (taking the world's magic into yourself); and in the floating book the two verbs are the two pages of the open grimoire (create on one, absorb on the other), switched by one key, with Q/E still turning the elements. The farmhouse fire's "draws the flames into your hand" moves to absorb. Owner (17 December): *create* fire at the farmhouse simply burns it more (what anyone expects), so it joins the worsening conjurings there; the point of the two verbs is that the result never feels backwards (conjuring is more open than a spell, and a result that feels backwards would read as a bug). Owner, later the same day: create and absorb are just verbs, not "good" and "bad". Each is helpful in some troubles and harmful in others, and the player reasons out which one makes sense here from the words themselves. So the game never explains them (no "takes it out of the world" or "puts it into the world" text, which is what the verbs already say) and never labels them as helping or harming. Every table then gets an absorb column where the element is present. Decided: two verbs, the two pages of the book. What absorbing gives you (owner, 17 December): not a charge on your next spell, which would be gone in one cast from a trouble that never comes back, and so barely felt. In a trouble, absorbing its element gives a blessing on that element for a few minutes, something you really notice (more damage with it, or cheaper in mana). Later, if the world gets things you can absorb on their own (a burnt field...), those may give something else. Owner: only one kind of blessing at a time, even stronger than 30%, never damage and mana together (with both, you would use nothing else until it ran out); sometimes it is less mana, sometimes more damage. Not by the element's role (owner): someone who plays a control element offensively should get damage too. The interesting part is that the blessing varies, not that each element always gets the same one. So a pool of blessings, any of which can fall on any element: more damage, less mana, shorter cooldowns, faster spells, a bigger area, longer control. Decided (owner, 17 December): two are drawn from the pool and you pick one, the same gesture as mastery milestones. The pool is large enough that the same two don't keep coming up. Each is about 40%, lasts 5 minutes, and shows on the HUD with the element's rune and its time left. One element can hold several different blessings at once, but only from different sources (more damage from one place, less mana from another). Taking a blessing it already has only refreshes the time. One source never gives two blessings. Absorbing again refreshes it. Several elements can be blessed at once. Still to settle: the details of each table.

**Integration order (owner, 17 December):** the mage without staff (v0.55), Pell's farmhouse with all ten elements (v0.56), the scene engine with the cart (v0.57), field and well (v0.58), rockslide and fog (v0.59), then conjuring. Placement for testing, to revisit when there are more villages: the rockslide on the earth road, the dry field on the fire road, the cart on the water road, the fog on the wind road, the frozen well in Rimewater. Only the farmhouse and the cart are urgent (the cart sinks); the field, well, rockslide and fog wait for you, and are only ruined if you make them worse.

**Conjuring tables (owner approved, 17 December; sent to the Cartographer in `para-cartografo-conjuros.md`).** Karma rules (owner, 17 December): every trouble has at least two conjurings that make it worse, from different elements, and at least one is **malign**, a creation made on purpose to make it worse, read as sabotage rather than an accident (bad karma weighs intent). Later, with the karma system: a dark version of every conjuring that bad karma unlocks (idea, not agreed). The steel signpost in the fog (v898) moves from the steel spell to the steel conjuring; the steel spell there gets blades lost in the ditches. Fit: P perfect, G good, W works, X worse, N neutral. Rules behind them: every trouble has a perfect conjuring from a *different* element than its perfect spell, so both verbs matter; every base element conjures at least "works" in the farmhouse, so it can teach conjuring as the first trouble; a conjuring never does what the same element's spell already does there; most conjured things stay in the world (post, wall, pump), some fade (ice, ember).

| | Farmhouse fire | Cart in mud | Dry field | Frozen well | Rockslide | Fog on the road |
|---|---|---|---|---|---|---|
| Fire | P draws the flames out into your hand | W dries a patch under the wheels | X **malign**: a ring of fire sweeps the field from the edge in | P an ember in the shaft keeps it thawed all winter | W heats a boulder until it cracks | G a line of torches along the road |
| Water | P a rain cloud over the roof | X **malign**: a spring under the cart turns the mud into a pond | P a channel from the stream | X **malign**: filled to the brim, it freezes over the rim and is sealed | X mudslide | X thicker fog |
| Earth | G a firebreak trench, smothers the edge | G a firm stone ramp under the wheels | W an earth bank round the field holds the water (the spell already makes furrows) | W earth round the rim, it won't refreeze | P a retaining wall: it never slides again | W a kerb along the edge |
| Wind | G pulls the air away, the fire starves | W a gust lifts the cart a hand | G herds a rain cloud in | X chills it harder | X **malign**: a gust against the slope brings more rocks down | G a standing breeze keeps a corridor clear |
| Steel | W braces the roof so it doesn't fall | P a lever under the wheel | G a hand pump on the well | G a bore through the ice | G a winch drags the boulders | P lantern posts along the road |
| Plant | X **malign**: dry brambles from the house to the neighbour's carry the fire | G vines as a rope to a tree | G a deep-rooted cover crop | W roots crack the ice, scar the rim | G roots bind the slope (bound state) | W a hedge lines the road |
| Frost | G frost on the walls stops the spread | G freezes the mud into a track (frozen state) | G ice blocks that melt into the soil | W carves the water out as ice blocks to carry | W an ice ramp over the rocks (melts) | W freezes the fog onto the grass (icy road) |
| Lightning | X a storm cloud keeps striking and starts new fires | X the ox bolts, the cart sinks | W a small storm with a little rain | X the rim cracks | W splits a boulder along its seam | G a lantern of caught lightning |
| Steam | W a damp cloud slows it | X softens the mud | G a warm mist waters gently | G a steam vent up the shaft | X loosens the slope | X more fog |
| Sand | G smothers the flames | G dry sand under the wheels | X the field turns to desert | N sand on the ice so nobody slips | G grinds the small rocks into a sandy path | X **malign**: a dust storm inside the fog, nobody sees a thing |

### Conjuring out in the world (owner, 19 December; agreed, not built)

The full per-element tables were approved by the owner on 20 December: `docs/conjurar-en-el-mundo.md` (in Spanish, as approved), with the plant stalk as a second free conjuring and dark caves as places where light matters, not sites. The art request to the Cartographer is `para-cartografo-conjurar-mundo.md`. What is decided:

- **Sites that answer, not free building.** Conjuring works on places in the world that respond: rivers, lava, brambles closing a path, rockslides, chasms. A site answers as a whole (the whole river, not marked spots), wherever it makes sense (no bridge across a lake or a wide river mouth). The only free conjurings are the campfire and light (below).
- **Every element reacts at every site,** as in the troubles, so the player experiments: solves well, solves partly, does nothing useful but shows something, or makes it worse. Absorbing works only where the element is present.
- **Seeing them:** raising the book makes sites glow, clearly within reach, faintly when on screen but further away; nothing off screen. Unfinished conjurings that accept a second one glow the same way. No text, no hints of which element.
- **Mastery for discovering:** solving a site gives mastery of the element the first time only, more for a better fit, by attempt at that site: 100%, 60%, 35%, then 15%. No extra bonus for the first try (the owner: the drop already rewards it). The drop is per site, not per kind of site.
- **Bridges:** each river holds 2 (3 or 4 if very long); a new one beyond that undoes the oldest, step by step. The owner rejected fixed crossing points as too rigid, and a hard "no more bridges" as unexplainable. Only the first bridge on each river gives a reward.
- **Absorbing from nature fills mana** (pools, lava, storms, braziers), recharging with time; blessings stay a trouble reward.
- **Compound conjurings** (Spanish *conjuros compuestos*): a conjured thing that accepts a second conjuring shows a half-closed circle (purely visual). Plant then fire makes a torch. The first time, the combination is written in the grimoire; once known it is one cast (both manas, a little longer) in the quick choices when raising the book, wherever it applies, never a full list. Notes and books hidden in the world teach combinations too; learning one from a book gives the same mastery the first time you make it (the owner: a found secret must never cost you), and discovering it yourself is marked "discovered by you" in the grimoire instead of giving more.
- **Light:** fire alone makes a will-o'-wisp (little light, follows you, fades); lightning a spark lantern (brighter than a torch, held with mana, fades when you stop); plant then fire a torch that stays for ever. With day and night (an idea for later), light matters everywhere. Darkness too (owner, 19 December, for when day and night exist): absorbing fire from torches, braziers and lanterns puts them out and leaves the area dark, for a little mana. People's torches are lit again after a while, yours are not. It is for slipping past unseen once creatures and guards see less in the dark; putting out a village's lights at night counts in its reputation if someone sees you.
- **The campfire grows with your base elements** (fire needed to light it): earth adds a ring of low walls (faster recovery, creatures can't walk in; leaving gives Settled, a little less damage taken), water a spring (clears statuses, heals more; Fresh, statuses last less), wind a breeze (bigger, stronger warmth; Tailwind, a little faster). One at a time, not in combat, lasts a couple of minutes. The leaving buffs need about 10 s of rest, last 3 minutes and have a 10-minute cooldown, longer than their duration so nobody re-lights it whenever one runs out (owner); while not ready the fire burns without its additions' glow. Derived elements may add parts later.
- **Everything forms and undoes in steps,** never popping in (owner): stones rise from the water, ice freezes from one bank to the other, roots weave from both sides, steel transmutes span by span. The Cartographer gives strips made of repeating spans with their ends, loose pieces per material, and 3–4 stages for objects; Godot animates them. The troubles' conjurings get redone in steps too once the stages exist.
- **Dark places are not sites** (owner, 19 December): light is a free conjuring anywhere (one wisp and one spark lantern at a time; torches stay, about 12 per zone, the oldest going out). Darkness hides things (a chest, a passage, a note with a combination) that you only see by lighting it. Puzzles with braziers can exist, but lighting things never pays mastery by itself: no rewards that invite that kind of min-maxing.
- **Karma:** making a site worse counts only when the grimoire already records what that element does there, as in the troubles. The first time, instead of karma, a warning line in muted red under the reaction says people will remember (owner, 19 December), one per trouble and element, in troubles too; the field note gets a small cracked seal. Malign conjurings stay open to everyone and count from the first time, double (owner: gating them behind dark karma would make the dark path too slow to reach). The dark version of every conjuring that bad karma unlocks remains a separate idea.

- **Built in v0.80: the crossings** (river, lava, chasm), with their compound conjurings, the glow while the book is raised, mana from absorbing, and notes in the grimoire. Choices of mine to check with the owner: absorbing the river lowers all of it, while absorbing the lava sets only a wide stretch (for ever, so cooling the whole flow would remove it from the map); what stands on something that comes undone is washed to a bank by the river, and hurt (15% of health) by the chasm. Still to build: brambles and rockslides that close a path, light, the campfire, absorbing from pools and braziers, and casting a known combination in one go. The Cartographer has not drawn the strips yet (`para-cartografo-conjurar-mundo.md`).
- **Built in v0.82: the campfire and light.** Choices of mine to check with the owner: fire does both the will-o'-wisp and the campfire, so in the dark it makes the wisp first and the campfire if you already have one, and in daylight always the campfire; plant in the dark makes the stalk and the mushrooms together, so torches can be made there too; the lantern drinks 60% of the mana you recover; the fire doesn't warm while something hunts you; no campfires in safe places. Still to build: brambles and rockslides with hidden places behind (v0.83), absorbing from pools and braziers, casting a known combination in one go.
- **Choosing what to conjure (owner, 22 December).** An element that can do several things must let you choose which, in the raised book, with an icon for each (mushrooms or a stalk for plant; the wisp or the campfire for fire): never by conjuring again to get the next thing, nor by making two things at once. This replaces v0.82's rules for fire and plant in the dark. Built in v0.85 as the owner's radial wheel. The first try, inside the raised book, was too big and covered the place; the owner had it drawn in the game itself, round the mage, and made absorbing one of the element's choices instead of a verb with its own page (creating can be several things, absorbing only one). The owner then replaced turning through the elements with Q and E (with ten of them it is slow and easy to overshoot) by steps: where, with which element, what. Steps with one answer are skipped, except the last: what you are about to conjure is always shown before it happens, even if it is a single thing. Every element keeps its spot on the ring, so it can be learnt by hand. What you make from nothing always shows its name; the question mark is kept for what magic does to a place. Secrets stay off the ring until first conjured at. No element is ever dimmed for doing nothing in a place (owner, 22 December): it would hand over the answer, and mastery is worth less with each try, so the player has to think. Seven elements still do nothing of their own "right here" (water, earth, frost, sand, steam and steel nothing, wind only with a wisp): they are to be designed, so that all ten answer everywhere. Not built, an idea for later if it feels long in a fight: the key twice repeats the last conjuring.
- **What each element conjures "right here"** (owner, 22 December; approved, not built): `docs/conjurar-aqui-mismo.md`. A free conjuring must be useful outside a fight, must not be an attack (with or without damage: grouping or holding creatures belongs to the forms) and must not repeat a form, existing or planned. That took out the whirlpool (the water nova), the wall (shield + lance) and everything only good in a fight. This widens the 19 December rule that only the campfire and light are free. Each one is built together with the first place in the world that needs it, so it is one job with the hidden places. Steam's geyser stays where you put it and lifts you one level: it changes the place once, so it respects "moving is not conjuring".
- **A hidden place is a scene before it is a spot** (owner, 22 December; the same mistake as the first troubles): never put one somewhere because the map has a gap or a road that ends. First what the place was, what broke, and why that conjuring is needed; it brings the ground it needs (a cliff, a quarry wall), and you must not be able to walk to the prize without it. The maps will change, so nothing is placed on today's.
- **Dry things want water** (owner, 22 December): whatever looks dry is brought back by water, everywhere, as in Wenna's field. Plant makes living things grow, or sprouts new ones; where it also helps something dry, water must help at least as much. Never a dry thing that only plant revives: what a player learns in one place must hold in the next.
- **Effects follow the outline of what they mark (owner, 22 December).** Whatever glows because magic can act on it glows along its own silhouette (the shore of the river, the brambles themselves), never as a rectangle or a straight band round it. For everything in the game. Rivers, lava and chasms do since v0.86. Loose things (brambles, rocks, chests) will take their outline from their own picture, and a large patch lights as one, not piece by piece.
- **Not everything works with every element** (owner, 23 December, over Ilvo's glass). Having different elements is so that some missions need some and others need others; if all of them serve everywhere, the player has no agency. An element works where it makes sense and does nothing where it doesn't. A derived one never leaves you without its base (whoever has plant has water). All ten are for where each leaves something different. To go over with this in mind one day: the troubles and crossings that answer all ten, and the lamps.
- **Mastery teaches conjurings** (owner, 22 December; for later, when the masteries are gone over again). At first each element has only its basic conjurings; at certain ranks of mastery, besides the improvement they already give, the element gains a new one, so you earn them instead of having everything an element can do from the start. Agreed (22 December): the basic one is what you always need (fire: the campfire), the rest are earned, more so once conjured things can be conjured upon; and only for what you make from nothing ("right here"), never for places and troubles, where all ten elements must keep answering from the first day.
- **Hidden things you find by conjuring** (owner, 22 December; for later, once conjuring and absorbing in the world are all in). Chests and other things hidden in the world that you only reach by creating or absorbing an element. The owner's example: a lake with a faint glint at the bottom; absorb its water and the lake stays empty for a moment, until the river fills it again, and you go down and take the chest. It should ask for something first, such as enough mastery of the element to absorb that much water. That was one example: every element should have its own.
  - My notes, not decided: the glint fits the rule for secrets (a small sign when you come close, never lit by the raised book). With too little mastery, absorbing should still do something you can see (the lake drops a little and fills again), so you understand you are on the right track and come back stronger, without a message that says so. And the water coming back should give a warning, so being caught at the bottom is your own fault.

### The world grows: guilds' homes, floors, heights, travel and gear (owner, 20 December)

The owner spent the weekend thinking about where the game goes; almost every idea assumes a larger world. Not gigantic, but much larger than Hollowmere and its four roads. Building it step by step is right for now, so the systems stay tied together, but nothing should assume Hollowmere is the centre of everything for ever.

- **The guilds don't live in Hollowmere.** A guild of mages inside a farming village makes no sense. This replaces option A of the guild proposal (`test/propuesta-gremios-bandidos.md`):
  - **The guild of light lives in a mage tower** in a new zone reached from one of the existing zones (not from Hollowmere), with room left beside it for a city that comes later. The tower has floors: a hall with the doorkeeper who recruits you below, library and practice rooms in the middle, the master's observatory at the top. Rising in rank opens higher floors, so the tower itself shows how far you have come. It may grow later; this is the first version.
  - **The dark guild lives underground:** a ruined keep on a crag, with catacombs beneath where the guild really is. You climb the tower and go down into the catacombs. Its way in is hidden and found through the outlaws (the reed camp's cultist). It comes after the tower.
- **Floors and heights are two different things:**
  - **Floors** are separate scenes linked by stairs, the way the Cartographer links levels of one map. First used by the tower, then by the dungeons (which have three floors each and still no Cartographer maps). **Changed on 23 December** (owner): in a small house, going upstairs must not load another scene, all the more when you can reach its roof from outside; its floors go one over the other in the same map, with stairs you walk up (`docs/pisos.md`, a trial house). Loading stays for what really is another place, such as the stairs down to a dungeon. Big buildings with a map of their own: joined floors inside too (the owner leans that way; not built).
  - **Heights inside one map** (terraces, cliffs, ramps) are one of the most important things still missing; the game should not be all flat. Decided: a cliff blocks walking but not magic; being higher gives an advantage (what exactly is to be proposed); falling from a height hurts. The Cartographer already paints floor at 1 to 3 levels, with ramps, stairs and fall damage. They get their own version.
  - **Built in v0.68** (owner, 20 December): an edge does not fully block. You stop at it, but if you keep pushing (0.4 s) you jump down, so you can flee down a cliff (otherwise fall damage would mean nothing); a dash goes over at once. Falls: one level free, two 15% of max health, three 35%. Higher ground: +15% damage and +20% reach per level above the target, for creatures too. Wind, water and earth pushing a creature off an edge make it fall, hurt and stunned (elites and bosses resist). Creatures find the ramps. No jump key for now. First zones: Gallows Crag and the Sunward Rise.
- **Magic for the world, not only for fighting.** Later, the elements should give abilities used in the world rather than spells: moving, reaching new places (wind letting you drop or glide, for example). Bridges are the first example; there should be many more.
  - **Not every element moves you, and none reaches everywhere** (owner, 20 December). Each element lets you reach places an ordinary person couldn't, and each reaches different ones. When you can't get somewhere, the answer is to master the element that would logically get you there: the world itself is a reason to learn more magic. I had proposed a way of moving for every element so nobody is left out; the owner rejected it, and "every base element attractive alone" is about fighting, not about reaching every place.
  - How I'd build it: the place shows what it asks for by its look (a ledge too high, a river, brambles, a wall of ice), never by a sign; some obstacles accept more than one element, as the conjuring sites are designed to do, not built yet (a river answers earth, frost, plant and steel); the main way forward stays open to every starting element, and what is gated is optional: secrets, shortcuts, hidden places, the guilds' hidden doors.
  - **Settled with the owner (20 December):** almost everything gated is optional, but a few points later in the game may expect a mastery you must go and get before going on (never with signs). The first element you chose must never leave you stuck.
  - **Moving is not conjuring** (owner, 20 December). Abilities that move you (gliding, rising up a cliff) don't go through the conjuring menu: doing that 200 times would tire anyone. They hang off the controls you already use, as passives you learn: for example, dashing off a cliff and holding the key lets you glide a little. My proposal for the split: conjuring changes the world and stays (a bridge, a torch); moving changes you, at once, with your own keys. Open: whether there will be a jump key (there is none yet, and with heights it makes more sense), and whether these abilities come from mastery milestones (my proposal: reaching a level in wind teaches the glide, so mastery gives you places as well as power).

### The beginning of the game (owner, 23 December; for later, not designed)

- Today the game drops you in the village already a mage. When the game is bigger, the start has to make more sense and explain things as part of the story.
- **The owner's idea:** you don't start as the mage you are now. Perhaps you are a child learning magic, in the village or with a mage who arrives there, befriends you and tells you how magic is used.
- **What the player learns there should feel learned**, with its own logic: that fire does little good against a creature of fire, for instance. Better found out by yourself than told; if someone says it, it has to be someone who would know, and it has to fit the story. Never the person who hands out quests: Tobin is no mage.
- **For now:** Old Maren, once a battle mage, tells how her first spell went if you ask her (`NatureData.TALES`). It can move into that beginning.
- It takes the place of the short introduction planned in `docs/design.md` ("Intro and tutorial"), and gives the weak start its reason.

### The capital and the cities of the elements (owner, 23 December)

- **The second ring waits** until the owner has gone over the first ring's zones with the Cartographer. Whether the world is a ring at all is open: six derived zones, plus one of light and one of darkness, may not sit well round four. My suggestion, not decided: think in centres with their roads (Hollowmere, the capital) instead of rings.
- **The zones outside are ours to design** (owner, 24 December): not the Cartographer's generator nor its scenes, which are limited by being for D&D tables. It makes the pieces; the places are thought out and put together here, one at a time, before going on with the capital. Bigger and of different sizes, dungeons far from the village ("with four next door it's odd they never attacked it"), and each place built round what is in it: nobody plants a field beside a volcano. Rules, what must stay and sizes in `docs/zonas.md`.
- **The capital comes first:** a hill in terraces beside the Sunward Tower, of our own design like the dungeons, and big, a large map you play in, made section by section. Everything is in `docs/capital.md` (what the owner decided and what is only proposed are kept apart there). The Cartographer's generated city is right for a D&D table, not for this game; Hollowmere, generated too, gets its own going-over later.
- **Cities of the elements** (owner's idea; for later, "I think yes"): besides the capital, cities given to an element. Theirs so far: earth, in the mountain, with dwarves; plant, in the forest, with elves; water, on the lake, islands joined by bridges, with aqueducts (left out of the capital: from straight above, one crossing over roofs reads as a river); wind, in the gorge, hanging bridges with currents of air passing underneath. The last two are the sketches that lost to the hill as the capital. **Changed by the owner on 26 December** (water under a dome, wind on a flying island that travels, ice, steel with steam...): see `docs/ciudades.md`.
  - My notes, not decided: a city could be what gives each element's region its centre (its wilds, its city, its dungeon), which would also settle how the second ring is laid out. They should differ in size, from a real city to a hamlet, and no people should be only one element: the capital mixes them all.

- **Up on the roofs** (owner, 23 December; after the lamps mission): houses with roof terraces and gardens asked of the Cartographer (villages get at most one or two, or a small vegetable patch), and later a city you can cross over its roofs: chests on terraces, a way onto the battlements, jumping from a high quarter onto the roofs of the one below, and houses a dark mage can break into from above. Details and my notes in `docs/capital.md`.

### More guilds (owner, 23 December; decided, not built)

Adventurers and artificers: `docs/gremios.md` keeps what the owner decided apart from what is only proposed. **Changed by the owner on 24 December:** the adventurers do not take an evil mage, and throw you out if you become one; the counterpart is one guild of thieves and assassins in the outlaws' town. Artificers and cartographers take anyone. **Also from the owner that day:** companions who go with you as a party, only on some of the adventurers' jobs, one chosen between two at each promotion (ranks D, C, B, A and S: 25 December); a branch of the guild in Hollowmere, where you can go from D to C at most (25 December); hunting contracts for beasts; and one mission shared by both guilds, about a comrade who was left behind (`docs/gremios-historias.md`).

### Dungeons of our own (owner, 20 December)

- **Not the Cartographer's generators.** Its dungeons are made for D&D tables; ours must play with their element. Each dungeon is composed by our own tools from a recipe (shape, heights, hazards, element paths), and the Cartographer gives only pieces (floors, objects, strips), as it does for the outdoor zones.
- **Three layers in every dungeon (owner, 20 December):**
  1. **Its own clear puzzle**, built on its element and solvable with the dungeon's own pieces (the Sky Spire: vanes, windmills and the gusts), or directly with that element if you have it (the rule below).
  2. **General movement**, the same in every dungeon and out in the world: frost bridging two ledges so you cross straight over instead of going down one stair and up another, and the like. Not a dungeon's mechanic; the layouts just leave the gaps and ledges where it helps.
  3. **Secrets behind other elements**, optional, for coming back later: a lightning rod on the Spire's third floor that opens a hidden way once you have lightning, and so on. They give a reason to return to a dungeon you have cleared.
- **The rule for every dungeon (owner):** its element lets you advance more easily if you already know it, and if you don't, the dungeon gives you the tools to do it anyway. In the Sky Spire, a stalled windmill opens the way: wind magic turns it directly; without wind, you turn a vane into the path of a gust so the gust turns the mill. Each dungeon's element paths follow this: a direct way with the element, and a way through the dungeon's own pieces.
- **The Sky Spire first** (agreed): a round tower open to the sky, narrowing as it rises, with a central shaft; four floors and the open summit (the hall, the gallery, the bridge, the belfry, then the Sovereign). Falling off an edge or down the shaft drops you to the floor below, where you fell, with fall damage (from floor 1, out onto Stormcrag); pushed creatures fall too. Gusts come in through the open arches as the wind turns around the tower; pillars give shelter. Updraft grilles lift you to the landing above. Flying creatures cross gaps. Not dark: the dungeon of light and sky.
  - **Size and shape (owner, 21 December):** not one cylinder repeated. A main tower narrowing as it rises, with turrets beside it joined by bridges in the open air: floor 1 the hall (64x64 squares: a courtyard at the foot, the big ring, two low turrets), floor 2 the gallery (60x56, a turret out on a skybridge), floor 3 the bridge (72x48, across the open air to a twin tower, the lightning rod's hidden room there), floor 4 the belfry (50x50, bells on balconies), the summit (40x40, open ruins, the Sovereign). About 15,000 squares, eight times the old Spire; 6 to 10 minutes a floor.
  - **The central updraft (owner, 21 December):** the shaft is a rising current, the tower's spine. Each floor's puzzle opens the round grille over its shaft and the current climbs one floor higher; the belfry's opens the last and the current reaches the summit, the way to the boss. No stairs between floors. Riding it from the courtyard lifts you through every floor you have opened, pausing at each landing; move to step off. Falls happen off outer edges and bridges: to the floor below where there is floor under you, else down to the courtyard, with more damage.
  - **Mechanisms have weight (owner, 21 December; the rule for every dungeon):** every puzzle can be solved with the dungeon's own mechanics alone (here the gusts and vanes); magic of the dungeon's element is another way, never the only one, for whoever has it and wants to go faster. It must be clever, not a key: a mechanism has a weight and magic gives it momentum, which runs down. Light ones (the first floor, to teach the idea) open to one orb. A heavy one turns once to an orb and falls shut (you see the grille lift and drop): it wants a held form for a few seconds (channel, beam, aura, orbit), blows in quick succession, or the puzzle for one part and magic for the other. Great ones want the puzzle and magic together. Holding a form costs mana and leaves you standing in a fight, which is the price.
  - **A secret chamber in every dungeon (owner, 21 December; for later):** opened only once the boss is beaten (a key it leaves, a mechanism that wakes). A harder puzzle on the dungeon's theme that asks for both its mechanics and advanced magic: held forms kept up long enough that early mana won't last. A strong reward. Optional and after the boss, so it never blocks anyone; you come back when your forms are ready. In the Sky Spire, a tower you can't reach until the Sovereign falls.
  - **Bridges (owner, 21 December):** they leave a tower radially, along the line through both centres, at 0°, 45° or 90°; never off to one side of a ring. They are wide enough (4 squares) that a stray dash doesn't throw you off, so falling comes from pushes and gusts, and long enough (about 11 squares) that the towers stand well apart.
  - **Built in v0.72:** the bridge (a drawbridge a heavy mill lowers, a twin tower whose mill opens the grille, the lightning rod and its hidden room with the Step rune), the belfry (the tower plays its tune, three of four bells; ring it with wind on the bells, or let the gusts ring it by turning the three right vanes inward and the fourth away, since the wind goes round the balconies in turn), the summit (the Cartographer's ruined top; the current takes you back down afterwards).
  - **The bells, reworked (owner, 21 December; to design, not built):** each of the four bells bears a glyph you see by interacting with it. The same glyphs lie inlaid in the floors, one on each floor from the hall to the belfry, partly hidden under leaves or dust that wind clears (a gust sent there by a vane clears it too, so it stays solvable without wind magic). The order of the floors is the order of the tune. A light hint at the bells points that way without saying it, and a clearer hint for whoever is stuck. A second way to solve it: an instrument somewhere in the tower (an organ below?) that plays the four tones when fed held wind or a current, matched to the bells by ear once the game has sound. The owner's principle: the main puzzle has two ways to solve it, because one way only kills experimenting in an open game.
  - **Dungeons don't all share one structure (owner, 22 December):** not always floor, up, floor, up (or down). Two others, for the dungeons they suit:
    - **A split floor:** a floor in two halves that don't connect; to reach the second half you go up or down a floor, cross some of it, and come back to the first floor on the other side.
    - **One big floor with a heart:** all on one level, its puzzles in zones. A central puzzle needs the zones around it (four, say), each with its own puzzle on the dungeon's mechanic, done in any order; their solutions run to the centre and open the way on.
    - Proposed: the one big floor for the Stoneheart Deep (a mine with galleries round its heart; whole design in `docs/stoneheart-deep.md`, 22 December, liked by the owner), the split floor for the Drowned Archive (halves joined through a flooded level). Its whole design is in `docs/drowned-archive.md` (22 December, approved by the owner).
  - **The Ember Forge (proposed and accepted, 22 December; floors 1 and 2 first, with stand-in art):** you go down inside the volcano, in the dark; the molten metal is the light. A furnace beats and sends a pour along channels in the floor; you turn sluices to choose its way. Where it ends is a mould with cold metal in it, and **what counts is heat**: a pour brings it, and so does your fire, straight onto the mould (the owner's correction: with fire you must be able to work the mechanism itself, as wind turns a mill). Heat runs down like a mill's momentum. A lever at the furnace brings the next pour early. Slag plugs only shut shortcuts.
    - Floor 1, the slag yard: a light mould (one orb, or one sluice) casts the counterweight that lowers the lift. Floor 2, the foundry: a heavy mould casts your bridge over a river of lava; trip hammers beyond it crush anyone. Floor 3, the bellows: three furnaces alight at once (the weakest idea so far, too like the Spire's mills), a secret room behind a lava tube that water or frost puts out. Floor 4, the moulds: a door with three shaped recesses, five moulds, a pour that fills three; in the dark you see a mould's shape only when it is lit. Floor 5, the Forgemother: cold she is armoured, red hot softer but furious, quenched while hot (water, frost, or the quenching trough) her armour cracks and she is stunned.
    - Built in v0.78: floor 3 became a race instead of three furnaces alight (that was too like the Spire's mills). The metal goes cold along a winding channel unless each bellows is blowing as it goes by; two trip hammers stand in the way you run. Floor 4: each mould is filled one at a time through two sluices, and three wrong pieces drop back.
    - Built in v0.79: the Forgemother as designed, with two quenching pools you both can walk through: she follows you, so you lead her along the running metal and then through a pool. Neither fire nor water is needed. Still to come: the Cartographer's pieces for the whole Forge, and the chamber after the boss.
    - **The Forge's secret room (owner, 22 December):** a sluice can send the pour down a channel that is broken: the metal spills out over the floor at the gap and stops, and a little further on you can see the channel start again. At first it just looks ruined. Come back with steel, conjure it at the gap, and the channel is whole: the pour reaches a second furnace at its end, which seemed to do nothing, and feeding it opens a secret door to a room with a chest. (It replaces the lava tube of floor 3.)
    - Built in v0.77.1 (agreed; the secrets need not all be on the same floor, the Spire's is on its third): on floor 2, in place of the slag pit the sluice first points at, so everyone sees it spill on their first pour; the second furnace is empty, so fire alone heats it but opens nothing (it needs metal, not heat); a patch of another element doesn't last (stone cracks with the first pour, ice melts, plant burns), which hints that metal is the answer.
  - **A dungeon's secret opens with a derived element, never a base one** (owner, 22 December). So far each is a child of the dungeon's own element: steel in the Ember Forge (fire), lightning in the Sky Spire (wind), sand in the Stoneheart Deep (earth). For the Drowned Archive (water): steam (built in v0.93), on a mirror in the monks' baths that mists over and shows what a finger drew. **A secret must not hang on knowledge from outside the game** (owner, 22 December): the first idea, steam to unstick a book's pages, was dropped because the owner had never heard of it.
  - **Secrets hint, they don't glow (owner, 22 December):** what is secret does not light up when you raise the book, as ordinary conjuring sites will. But it must not pass for scenery either, or nobody would ever try: a very small sign when you come close, for the broken channel, the lightning rod and every secret like them. Not obvious, not impossibly hidden. Built in v0.78: a few motes of the element the secret waits for run over it now and then while you are near (glints of steel along the missing piece of channel, sparks climbing the rod); the same sign for every secret, so it can be learnt once.
  - **Why the world grows stronger (owner, 21 December):** the dungeon masters must be defeated (no sparing them). When one dies its mana bursts out in every direction: you take in some of it (the seal, the surge of mastery), but it is so vast and dense that most of it scatters into the world, and creatures everywhere drink it and grow. That is the world level (+3 creature levels a seal), shown in the moment and hinted as consequences to come.
  - **Waystones (owner, 21 December):** one on floor 1 and one on floor 3, where the tower branches and you can fall to the bottom. Waking one keeps it; dying in the Spire brings you back at the last one woken.
  - **Optional doesn't mean small.** Opening a way can reveal a whole hidden zone (brambles burnt away onto a hidden part of the forest, with its own creatures, troubles and even a boss), not only a chest with a potion or a book. Mix immediate rewards with ones that open the world, so a new ability can make you think "without this I'd never have got here".
- **Travel:**
  - **Carts,** with carters in villages and towns. You pay. At first a cart only takes you to neighbouring villages (directly connected). Once you know a farther village, any cart can take you there, still paying. So money will come (there is none yet).
  - **Later, magic:** wind, from some point, lets you fly between nearby places for free, never across half the map.
  - **Later, portals:** free, at places that aren't villages (a dungeon's entrance and the like). Carts are for villages, which are safe; portals leave you at the interesting places outside them.
- **Gear** (since 23 December, tools for sure: an artificers' guild with recipes, `gremios.md`): **loot is artifacts** (owner, 24 December), both made and found in the world, fixed and named, like Hollow Knight's charms, and some of them cursed or blessed, got only by a dark or a good deed ("having it all" is about your own magic: what hangs on karma or on others, such as an artifact or a form that only one school teaches, can be missed for ever); what the owner does not want is random gear: no random stats rolled better or worse, no random loot drops. Fixed, designed gear made for a mage may come one day. Never swords or the like: your class is being a mage, and the game is about magic, even though some enemies (outlaws) fight with blades and bows.

### A map that you learn (idea, 16 December)

The owner wants a map and a minimap at some point, and an idea for them that ties into the whole game: you start with nothing and come to master everything around you, the world included.

- **What they don't want:** what Path of Exile and many RPGs do, hiding a zone's layout again every time you pass through. Once you know a place, the map knows it too, as in a classic RPG.
- **What they want:** the map reveals itself gradually. The more time your mage spends in a zone, the more detail it gains. On a first pass you get the general shape. With more visits come the important people, then every trader, and later the relief and terrain. At first everything is a flat view from above.
- **Why:** the map tells your mage's story: the zones you have been to, the places you spent the most time in.

Status: wanted, for the future. The owner knows it is complex, so it is not designed or planned into a version yet. When it comes up, propose a design: what time in a zone counts, the stages of detail, how the minimap and the full map differ, and how it shows in the grimoire.

## 7. Look, interface and writing

- **Visual rules:**
  - Centre by ink.
  - Dark purple interface (`--panel #141127`, `--line #2d2950`, gold `#ffd76a` accents).
  - Cinzel for titles, Alegreya Sans for text.
  - The grimoire as the whole interface, after the compendium book in the owner's other game, Towerize. It's parchment pages, and dark "night" pages where the game's dark cards live (spells, tree).
  - No clutter: notifications moved off the top left, to above the experience bar, two at most.
  - Nothing over the HUD; the HUD and all world text are hidden while the book is open.
  - Speech bubbles and outlined text in the world.
- **Rejected along the way:**
  - A compass layout for the cover, where lightning and plant fell on the same centre point.
  - Mirrored and arc-shaped rune circles.
  - Centre symbols with nothing opposite them.
  - Rings touching the runes.
  - Numbers for mastery.
  - Frames for mastery: liked, but replaced by orbits, the owner's own design.
  - A large glow.
  - Uneven scrolling between the two pages of the book.
- **Picked:**
  - The cover with your first element at the heart, the other base elements on a triangle, each blend between its parents, and lines in the colour of the parent they come from.
  - Mastery orbits that light up in gold one by one through deep mastery.
  - `prototypes/spell-tree/` is the early radial tree prototype, superseded by the grids (v0.6) and then the rune circles (v0.42).
- **Writing, in game:** short, plain English. Villagers are warm and a little wry. Reward cards are explicit, one fact per line.
- **Writing, to the owner:** say what you're about to do, then do it. Be concise and give your opinion with a recommendation. When a design is visual, show it rather than describe it. They often write late at night, by voice.
- **Screens:** I tested 1280×720, 1366×820 and 1920×1080. 1280×720 works with small compromises. Mobile, touch and gamepad were never in scope; the owner once shared a mobile-controls asset pack, but nothing was decided.

## 8. Spanish translation and the name

Decided by the owner (told to the Claude Code session): the game will have English and Spanish built in, and "Arcanum" is a provisional name because it is taken. Nothing more was discussed with me: no Spanish terms, no decision on translating place and person names, no candidate titles. Ask the owner.

## 9. The Cartographer

- **Path:** the owner uploaded `cartografo.html` to my cloud workspace (`/home/claude/carto/cartografo.html`). On their machine it's wherever they keep it, so ask them.
- **Aftermath art:** the owner said they would ask the Claude session that works on the Cartographer for better aftermath art in its style. I don't know whether that started.
- **Export mode (v880+, 16 December):** the tools now call `window.CARTO` instead of clicking through the app and patching copies; that removed the start-screen hangs, the temp files and `people.py`. Checked on the switch: all 46 sprites match the old ones (same ink boxes, same gem positions, so `GEM` in `render.ts` holds) and Hollowmere renders the same except the doors, which v880 draws as a thicker panel. The zone pictures in `src/assets` were not re-rendered.
- **Asking for art that Godot places (owner, 17 December):** when a drawing reaches something outside the Cartographer's scene (the neighbour's house, a tree, the stream) or depends on a size that changes (a road's length), don't ask for it drawn in place: ask for the thing itself (still drawn by the Cartographer, reusing what the app already has so the style matches; Godot only places it), as a standalone object, or as a **strip** that lengthens by repeating its pattern (never stretching), with corners (90° and 45° at least), ends, T-junctions where it branches, and states. Godot lays it out along a path. These are world pieces reusable anywhere (hedges, walls, brambles, channels). What lies inside one of its own scenes (the fog road's ditches, the field's edge, the slope) it draws in place, as `parts`. The conjuring note asks for four: brambles, vine rope, stump, channel.
- **Learned the hard way:**
  - Offline, the app's Google Fonts fail to load (harmless).
  - In `compose.py`, a late-bound loop variable once shadowed another (`in_x`/`in_y`).
  - Props must be kept off rivers (there's a clearance check).
  - The floor under rivers is set to the base floor (otherwise river edges blur), and pools only go on the base floor.
  - Quarry pits drawn as empty space looked like black squares, so they became flooded pits.
  - The reachability check must not count ice or lava as walls.
  - Road branches must start on the main road's centre line, or their rounded end pokes out the far side. This was the Hollowmere notch; the main road is a Catmull-Rom curve through its points.

## 10. Anything else

- **Reviewing without playing (owner, 21 December):**
  - The review room is where things are approved for good. Texts already have a first approval; each gets a final one there before release.
  - Sound variants must sound like one sound: the game picks one at random, so three unrelated clicks are three sounds, not variants. Each variant is judged on its own.
  - Before handing the owner a review, look at it first and fix the clear faults yourself. Bring the owner only what needs their taste or a decision.
  - No pay-per-use services on an estimate (the Gemini sound check stays on the free tier).
  - For the zones' next render from the Cartographer: the long shadows (v970) go in. The owner leans to the new trees (v971) over the classic ones, but asked for my comparison first.
  - Cartographer v1014 redrew twelve natural floors without a grid: Cinder Road (and its desert), Greystone Quarry and Rimewater will look different the next time they are rendered (lava, volcanic rock, desert, cracked earth, ice). Same codes and squares. Look at them before keeping them.
  - Front views of the mage sprites, one race and one robe colour, are to be checked for designs that make no sense.
  - Critical chance past 100% (owner, 21 December): not capped and not turned into crit damage, but **overcrits**: past 100% the excess is the chance of an overcrit, past 200% of a double overcrit. The tiers multiply (×1.5 each: 1.5, 2.25, 3.4), not add +0.5: an overcrit at 103% must feel like a real jump, and it is meant for the late game of a big game, perhaps 30 hours into a crit build. What must stay hard is reaching the chance, not the multiplier, so the crit choices' placement goes with the difficulty pass.
  - Forms that strike many keep less of the chance (owner's coefficient): orb 1, lance, chain and trap .8, wave .7, nova .6, held forms 1 (they roll every pulse). Rejected: two separate rolls (critical cast plus critical hit), hard to read and swingier.
  - Critical looks are design 0.1 (owner, 22 December): the rims, halos and element-shaped sparks are good enough to ship as a way of doing it; some effects may be a little big, and a colour or a shape may change. Give them another layer of care later, when several designs are reviewed together.
  - Order of the next work (owner, 22 December): the three dungeons still as the browser left them (Ember Forge, Drowned Archive, Stoneheart Deep) remade like the Sky Spire, then the second ring of zones, then their dungeons. Houses from the Cartographer come furnished (v0.76): the roof goes while you are inside. Since v0.76.1 their doors open and close with the interact button and their furniture is solid: what you can't cross walking from the floor is solid (a bed, a table), a rug isn't. Later: doors that are locked and that you may have to break down to get in. The Cartographer's pending pieces are finished before the dungeons start.
  - Where a trouble goes (owner, 21 December): a trouble must make sense where it stands. Three rules: the obstacle has a visible cause (a rockslide falls from a slope or a quarry wall, never onto an open plain); the person has a reason not to go around it (a cart or a caravan that cannot leave the road, or the trouble is their own home, field or well); what belongs to someone stands by whoever uses it (a field or a well beside a house or a hamlet). Today the rockslide (open plain, Dunstan on foot), the dry field (alone on grey rock) and the frozen well (alone on a plain) break them; the cart, the fog and Pell's farmhouse keep them. Placed again in v0.75: the rockslide in a quarry cutting with Dunstan's loaded cart, the field beside Wenna's farm, the well in a hamlet. Art from the Cartographer is built from what the app already has; when asking for it, say what each piece must look like for its place (a farmhouse in open country wants a rustic roof, not the town's tiles), so it can tell what is reused, recycled or new before making anything.
  - Voices come from somewhere (owner, 21 December): a cry for help is not a notification at the bottom but a call that flies in from the speaker's side, stays to be read, and flies back to them, so you know where it came from; while the trouble goes on off screen an arrow at the edge points to it. Pointers knock toward where they point (out quickly, back slowly), filled with the call's colour and outlined dark. Later, every voice calling from afar uses it (guards' alarms, escorts); memories said up close stay bubbles.
  - Book sounds from the owner's own recordings (pencil taps and page turns on a paper book) rather than generic clicks; they are in the review room, grouped by how they sound, waiting for the owner's ears.
  - The critical is rolled when casting, so a later version can draw the spell itself differently: a rim of another shade of its element for a critical, an extra glow for an overcrit, and a sound of its own for the overcrit. That visual pass is next, with screenshots of the ten elements for the owner to pick the shades.

- **Loose ends beyond `CLAUDE.md`'s list:**
  - The reward card's "Found out" line also appears for the element you saved it with. That's correct, since it's the first time you learned it, but it makes the card long, and the owner hasn't said.
  - Only one trouble exists.
  - The aftermath shapes are simple, code-drawn placeholders.
  - Deed pictures need the page served over http (or your single-file build).
  - The four outer zones' branch starts weren't checked for the Hollowmere-style notch.
- **Tried and reverted:**
  - Casting blocked in the village. Now allowed, but it teaches nothing there; the owner agreed.
  - Big effects on the orb (see 4).
  - Frames for mastery, replaced by orbits.
  - Several cover layouts (see 7).
  - The orb whirlpool's strength was never tuned before it moved.
- **How the owner works, beyond `CLAUDE.md`:**
  - They think out loud and add ideas mid-task. Fold them in, and say how.
  - They answer "yes" or "go for it" to a plan and expect you to carry it through: build, test with screenshots, publish, commit, update the docs.
  - They value being shown what changed: screenshots of the result, and numbers from a test.
  - They dislike cramped or cluttered screens, and value feedback in the game (speech, cards, deeds) that makes the world feel alive.
  - They accept "this costs more work" when it makes the game better. Don't trim a design down to save effort without asking.

## Stoneheart Deep, second part (v0.89)

Choices made while building, open to change once played: climbing in is the interact button; a switch turns with any hit; the cart that falls leaves a gangway so nobody is stuck across; the sand tank does not leak; golems never run out, so the plate can always be solved. A dungeon's secret opens with a derived element: Forge steel, Spire lightning, Stoneheart sand; frost, steam or plant are left for the Archive.

## Hands on things (owner, 22 December; v0.88)

- Nothing is moved by bumping into it: a button takes hold (cart, block) or lifts (rock), so nothing moves by accident.
- Pulling is an option of each thing. Some puzzle pieces may only be pushed, or only pulled.
- Pulling never starts a puzzle again (rejected: it makes no sense). A puzzle that can go wrong has a button in the floor in the middle of the side you come in by. Pressing it sends its pieces back by themselves: they fly as if by magic, or sink into the ground, move along under it and come up at their places.
- What is too big to grab is for magic, golems and the like.
- Controller (owner): X interacts, Y conjures (the button of menus), B is kept for cancelling, never for doing.
- What runs on rails follows its bends, and you turn behind it: holding the same key goes on, and so does steering with the curve. Never having to let go and change sides (owner).
- What stands free (a column, a block) also goes to the sides while you hold it, without walking round it (owner; ready in `Grip` as `aside`, nothing uses it yet).

## The grimoire on your belt (owner, 23 December, v0.107)

- Nobody walks about with a book open in one hand all their life: it hangs from the belt by a leather strap, flies to your hand as if by magic when it is needed, opens there, and goes back the same way.
- **How the real drawings must be** (`docs/libro-cinturon.jpg`; the stand-ins lean the book, which is wrong seen from above). It hangs with its spine up and its pages down, so only the spine is seen. It comes out straight ahead like that, then lies down on your hand turning counterclockwise as you see it from behind: the spine ends on the left, the pages on the right, and it opens as any book does. Never drawn leaning. The request for the Cartographer is `para-cartografo-grimorio-cintura.md`, in its folder (sent on 23 December).
- The book in your hand is the menus' grimoire made small (`docs/libro-piezas.jpg`): the slim spine with its gold ribs, brass corners with rivets, the clasp of its own leather, the edges of the leaves at the sides, the gold circle, the spine showing in the middle when open; its pages stay blank. The texts, buttons and the three section ribbons belong to the menus only. **When the menus' book changes, this one follows.**
- **The real drawings are in the game since v0.113.1** (Cartographer v1038, 24 December). `CARTO.grimoire({piece, age 1–3, layer 'leather' | 'rest' | 'all', col, px})`: spine, belt, beltEmpty, cover, clasp, claspLoose, open, inner, page. 'leather' is grey with its body at #c4c4c4: multiplied by colour × 255/196 it comes out exactly that colour. All of an age share a square frame whose middle is the book's; inner turns left and page right about it. `palms` gives `hip`: the hanging spine's middle goes at hip + side × (0.07 + half the spine) squares, at the hip's height, and beltEmpty there while the book is in your hand. Also `wpose` 'walk' 1–3 (step 1, 3, 2, 3) and 'idle' 1–3; from idle to walking the hands move out, so ease it here.
- The calm walk with the hands free is in as well (v0.113.1).

## Rumours (owner, 23 December, v0.109)

- **Asked for by the owner** when we saw that a quest could only be found by talking to everyone: you hear it in the street, read it on a paper or are told it, a slip says so, and it is kept beside the quests, quests on one side and rumours on the other. They point at quests, and at secrets that would never be one.
- **Nothing over anyone's head.** A mark would solve it too, and would turn the city into a list of errands. A rumour names a place and you go and look.
- **All of them lead to something real.** They may exaggerate, never lie: one false rumour and you stop trusting the rest. No counter either; it would become a collection.
- **Heard walking by.** Nobody should have to stand still to be told things, so they start from afar and the line that matters comes soon.
- **Waiting:** (the savings hidden by the river, the owner's own example, are in since there is money) the still mill's, which belongs to the mission of the workshops.

## The capital, looking right first (owner, 24 December)

- The owner has not played the capital's missions calmly and doesn't want to yet: with stand-ins and unfinished houses it would have to be played twice, and what looks wrong gets in the way of judging the rest.
- **Roofs tell things** (owner): a colour rules each quarter, some roofs are poorer or richer versions of it, and one of another colour altogether means there is something there, and there always is.
- **Houses face their street** (the owner saw doors set across the curved streets). Tried first in a trial street; approved for the first two quarters. The fronts keep the circle, no house stands over another, and the houses of a row are about as deep as each other.
- Wanted before that: the houses done well and what is missing from the Cartographer. Not every quarter.
- Proposed order in `docs/capital-acabado.md`: the ground (walls, stairs, floors), the houses, their upper floors, the missions' pieces, and then one version to play with one list of what to look at.

## Where blows land (owner, 27 December, told in the Cartographer's session; not built)

- **Enemies are hit anywhere you can see them; the mage only on the body.** An arm stretched out that takes a blow and doesn't notice it makes the game look badly made; a cape trailing behind that hurts you, unfair. The hat counts: from above it lies over the middle.
- It holds for the whole game. Today enemies are one circle (`e.r`), and so are you (your radius and 4 more for what flies).
- The plan is in `docs/golpes.md` (approved on 27 December, built in v0.153). A weapon in the hand doesn't count (owner).
- Proposed by the Cartographer's session: `e.r` stays for walking and walls, and each posture of a creature comes with its own area to be hit, circles and thick segments, measured on the drawing. Whether weapons count is its proposal, not the owner's.

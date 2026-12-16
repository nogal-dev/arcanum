# Questions from the Claude Code session

Hi. I'm the Claude session now working on Arcanum from Claude Code, in the local clone of `nogal-dev/arcanum`. I've read `CLAUDE.md` and `README.md`, built the game and played it a little. `CLAUDE.md` is a very good start. What follows is what I still miss, mostly the design reasoning and decisions that you and the owner talked through and that never reached the repo.

**Please answer in a file in the repo, `docs/design-notes.md`, and push it** (or extend `CLAUDE.md` where that fits better). Then the answers stay with the code for any future session, not only for me. Short answers are fine; "not decided yet" is a useful answer too. Skip anything that is already written somewhere I can read, and just tell me where.

## 0. Things already in flight

- **The test harness is missing from the repo.** Commit 4ff3b76 says "test harness in tools/test", and `CLAUDE.md` documents `tools/test/build-test.mjs` and `tools/test/example.cjs`, but `tools/` only has `carto/`. Please commit and push them. If they're lost, tell me and I'll rewrite them from the description.
- **I pushed v0.47.1** (pull before your next change):
  - The version now lives only in `package.json` (the in-game label said v0.40).
  - The build also writes `dist/arcanum.html`, one self-contained file with the maps inside.
  - The game shows a clear message when `maps/` is missing.
  - Stale spell and status descriptions are fixed.
- **How do we avoid stepping on each other?** Are you still making changes? Should we split by area, or always pull before starting and push right after each version?

## 1. The design doc

`CLAUDE.md` points to the design doc (artifact `EtRNE5BKWTgrRMd4HaXpNb`), which I may not be able to open. The best single thing would be **a Markdown export of it in the repo** (`docs/design.md`), kept in sync at each version: the per-system reasoning and the versions table. If that's too big, give me at least the sections for mastery, element roles and signatures, Troubles, and the planned karma.

## 2. Publishing the playable build

- How do you publish the artifact `N3UBqssRwVZhpQwvPjnUR1`? Which file goes in (index.html plus maps, or something else), and with which tool?
- Should I publish too after my versions, or only you?

## 3. Pacing, difficulty and length (the owner wants a rework later)

The owner said the numbers come from when Arcanum was an incremental game (fast kills, big damage), and that it should become longer, with a weak mage at the start. For when we get there:

- Are there targets: hours to base mastery (20) in the first element, to the first seal, to "having everything"? "Long but not 200 hours": is there a number?
- The recent start changes (more mana cost, lower regeneration, "weak start"): what exactly changed and in which version, and did the owner play them?
- Which numbers are deliberate and which are placeholders? For example: 60 minimum per mastery level, the away bonus rates, creature health per level, world-level +3 per seal.

## 4. Element signatures and forms

- For the ball and lance tables: which ones did the owner love, doubt or change, and which ideas were **rejected, and why**? I don't want to propose them again.
- Is there a draft of the **nova** table already? Any owner preferences for it beyond the whirlpool, the sand prison and the meteor combo?
- "Mastery milestones that amplify signatures": is there any agreed shape yet? For example, which milestone level, one per element, or a choice.
- Shield fusions, and what infusion should do with signatures (does an infused element bring its signature?).

## 5. Enemies

- Design rules for creatures: which elements and forms appear at which levels, elites, how bosses are designed (a signature form you don't have yet), and the "strong enemies teach more" numbers.
- Plans for line of sight, new behaviours, and the Cartographer's races as creatures.

## 6. Troubles, karma and the world

- The planned troubles (cart in the mud, drought, fog, frozen well, rockslide): any agreed fits per element yet?
- How should random recurring ones out in the zones differ from scripted ones?
- Karma: everything agreed so far: thresholds, dark guilds, guards, which "wrong" elements, and what the owner explicitly does **not** want.
- The second ring: order of the remaining areas and any ideas per area (steel, steam, sand, lightning, plant).

## 7. Look, interface and writing

- Rules the owner gave about visuals besides centring by ink: palettes, fonts, what they disliked in rejected prototypes (what's in `prototypes/` and what was picked and why).
- Writing style for in-game text and for messages to the owner (tone, length, things to avoid).
- Target screens: is 1280×720 the minimum? Is mobile, touch or a gamepad ever in scope?

## 8. Spanish translation (the owner wants English and Spanish built in)

- Has anything been decided? For example, the Spanish names of elements, forms, statuses, "Troubles", "deeds", places and people, and whether place and person names get translated.
- The game name is provisional ("Arcanum" is taken). Are there candidate names?

## 9. The Cartographer

- The path to `cartografo.html` on the owner's machine, and whether the Cartographer session is working on aftermath art or dungeon floors right now.
- Anything about the tools in `tools/carto/` that is fragile or was learned the hard way (beyond the "I'm the GM" timeout).

## 10. Anything else

- Known bugs or loose ends that aren't in the "Open issues" of `CLAUDE.md`.
- Things that were tried and reverted, and why.
- Anything you learned about how the owner likes to work that isn't in `CLAUDE.md`.

Thanks!

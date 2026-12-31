class_name ArtifactData
## The artifacts (v0.120, docs/gremios.md): things with a name and a story that you find or are given, and hang from your belt.
## They change how you play and never add damage. What hangs where is in core/artifacts.gd; how they look, in world/artifact_art.gd.

## How many hang at once. The other two hooks are won elsewhere.
const HOOKS := 1

const IDS := ["canary", "heartbeat", "plumb", "soles", "frostheart", "rope", "blind", "glass", "handbell", "shell", "bellows", "warmstone", "stake", "iron", "knot", "feather", "spy"]
const ITEMS := {
	"canary": {"name": "The brass canary", "c": "#e8b84a",
		"does": "It sings just before a blow you can't see coming, from behind you or from off the screen, and for half a second everything goes slower. Then it keeps quiet for a while.",
		"story": "The Wheel made them for miners. They sang before the roof came down, and whoever was listening ran.",
		"from": "Thora gave it to me. It went down with the four, and it came up with three."},
	"heartbeat": {"name": "The heartbeat", "c": "#ff7a3a",
		"does": "It beats every four seconds. A spell cast right on the beat costs no mana. It does nothing for spells you hold.",
		"story": "A piece of warm ore, tied up with wire. It beats at the same time as something else, far below.",
		"from": "My half, behind the old cart. Nobody asked what I did for it."},
	"plumb": {"name": "The plumb line", "c": "#a8b4c4",
		"does": "Nothing pushes you or drags you: not a blow, and not the wind, which won't carry your leaps either. Blows still hurt.",
		"story": "A stone with a hole through it, on a cord that never rotted. It always hangs straight, even when you don't.",
		"from": "It was under the Quiet Ones, in the middle of the nine."},
	"soles": {"name": "Felt soles", "c": "#b98a6a",
		"does": "Outlaws don't hear you run. They still see you, and they still hear your spells and your falls.",
		"story": "Three layers of felt, cut for somebody who paid in advance and was never seen again. Which was more or less what they were for.",
		"from": "Bought from Ines, in the market of the capital."},
	"frostheart": {"name": "The frost heart", "c": "#8fd4f4",
		"does": "Whoever hits you from close up gets their arm frozen, and stays still for a moment. Then it takes a while to grow cold again.",
		"story": "She wore it under her coat. It beats once for each tide.",
		"from": "It was in her coat. It's all that was left."},
	"rope": {"name": "Halla's rope", "c": "#d8c59a",
		"does": "When a blow was going to kill you, it pulls you out of there with a thread of life. It won't do it again until you rest: in a bed, by your fire, or when you wake up in Hollowmere.",
		"story": "Eleven knots, one for each person it has pulled out of the mud. There is room for more.",
		"from": "Halla gave it to me, on her ice."},
	"blind": {"name": "The blind lantern", "c": "#6a5a9a",
		"does": "It swallows light. While it's lit, torches and fires round you go out, and nobody sees you from afar: they have to be almost on top of you. You still see the shape of whoever is near. {key} lights it and puts it out.",
		"story": "It has a wick, and it has oil. What it gives isn't light.",
		"from": "Lisle gave it to me, for Abel."},
	"glass": {"name": "The lighthouse glass", "c": "#a8dcd0",
		"does": "Outside a fight and under the open sky, {key} takes you to the last campfire you lit out there. From it, {key} takes you back to where you were.",
		"story": "A piece of the old lens, from before the storm. It remembers every fire it has seen from far away.",
		"from": "Abel gave it to me, up at the lamp."},
	"handbell": {"name": "The hand bell", "c": "#d9a441",
		"does": "{key} rings it: whoever is near stops what they were doing and loses you for a couple of seconds. Hit one, and that one wakes up. Your spells fill it as they land, and it only rings when it's full.",
		"story": "For one monk who never heard the big one, because he was reading. He always looked up for this.",
		"from": "Cuthbert gave it to me, at the hermitage."},
	"warmstone": {"name": "The warm stone", "c": "#e8854a",
		"does": "The cold of your enemies doesn't get into you: their frost still hurts, but it neither slows you nor freezes you.",
		"story": "It lay at the bottom of a spout on the Cinder Road that wouldn't have anybody near it. In your hand it has never gone cold.",
		"from": "I took it out of the spout that didn't want me there."},
	"bellows": {"name": "The pocket bellows", "c": "#c8864a",
		"does": "A perfect dodge lets out a breath of air that throws back whoever is close to you.",
		"story": "For lighting a fire with one hand while you hold something in the other. It has the mark of the Forge, and a child's teeth in one corner.",
		"from": "It was on a nail, behind a door that nobody is going to open."},
	"stake": {"name": "The boundary stake", "c": "#c9a878",
		"does": "{key} drives it into the ground where you stand: for a few seconds no creature crosses the line round it, and whoever was inside is pushed out. What they throw still gets in. Your spells fill it as they land.",
		"story": "Pear wood, cut to say that this is as far as it goes. The lava read every one of them, sooner or later. This one it never got to.",
		"from": "Given to me at a table with both peoples round it, the morning after the great night."},
	"iron": {"name": "The branding iron", "c": "#d8603a",
		"does": "{key} marks the creature nearest to where you point: for a few seconds the others take it for one of yours, and it takes them for enemies. They hurt each other little, and nobody dies of it. Masters can't be marked. Your spells fill it as they land.",
		"story": "It marked cattle, when there was cattle. Whoever wears the mark is no longer one of the others.",
		"from": "Bryn gave it to me. He said I had earned it."},
	"knot": {"name": "The knot", "c": "#b8a888",
		"does": "{key} pulls it tight: for three seconds everything that has been thrown stays still in the air, yours and theirs. You can walk out from in front of it, and so can they. Then each thing goes on. Your spells fill it as they land.",
		"story": "Three strands, pulled very tight. There is a white feather caught inside, and you can't get it out without undoing it.",
		"from": "Corin made it for me, with what was left of the rope."},
	"spy": {"name": "Osk's spyglass", "c": "#d8b070",
		"does": "{key} puts it to your eye, if you're standing somewhere high: you look far away without moving, farther the higher you are. {key} again to put it down.",
		"story": "The brass is worn through where his fingers went, and the glass is spotless.",
		"from": "In a hut nailed under the edge of the Galecrag, beside a notebook."},
	"feather": {"name": "The gale feather", "c": "#e8f2f8",
		"does": "{key} raises it, and she comes down: for eight seconds she beats her wings over you, and each beat lifts whoever is near off the ground, where they can't attack. Whoever gets too close is thrown far away. Masters are only slowed. Your spells fill it as they land.",
		"story": "The length of your arm. It never quite lies still, not even inside a book, and it always points at the sky.",
		"from": "It came down on La Calma after the rain, with nobody holding it."},
	"shell": {"name": "The shell", "c": "#e8b8a0",
		"does": "When you come to a place where something of yours is still to be found, it murmurs. It doesn't say what, or where.",
		"story": "They say you hear the sea in a shell. In this one you hear what the sea has kept.",
		"from": "It was in a hermit crab's old house."},
}

# ---- the plumb line: how long it takes to fall, how long after the last push it holds on, how long it takes to rise and its pit to shut;
# where it falls, and how much of its furrow is left behind it when you walk
const PLUMB := {"falls": .13, "holds": .3, "rises": .3, "shuts": .7, "far": 28.0, "furrow": 41.0}

# ---- the canary
const SEES := 1.75          # what is farther than this from where you look (radians) is behind you
const SOON := .42           # it sings this long before the blow
const SLOW := .45           # how fast everything goes meanwhile
const SLOW_FOR := .5        # seconds of yours
const QUIET := 14.0         # and then it keeps quiet

# ---- the heartbeat
const BEAT := 4.0
const EARLY := .16          # how far off the beat a cast still counts, before and after
const LATE := .24

# ---- the frost heart
const NEAR := 150.0         # from how far off a blow still counts as from close up
const CHILLS := 1.1         # seconds
const COLD_AGAIN := 9.0

# ---- Halla's rope
## (seconds from the blow: when its end bites the ground, when it begins to haul you, when you are there, and when it slips down from your waist)
const ROPE := {"bites": .2, "goes": .24, "there": .58, "waist": 2.05}
const THREAD := .1          # what it leaves you, of your health
const PULL := 190.0
const SAFE_FOR := 2.0
const PULLS := "The rope pulls!"
const TIED_AGAIN := "The rope is ready again."

# ---- the blind lantern
const DARK_OUT := 460.0     # the lights this near go out
const DARK_FAR := .34       # how far you are seen from, of what it was
const DARK_NEAR := .45      # and noticed from, by whatever doesn't look
const DARK_SEES := 620.0    # how far you make out who is there
const LIT := "The lantern goes dark, and so does everything near it."
const UNLIT := "The light comes back."

# ---- the shell: when each wave comes
const WAVES := [0.0, .32, .64, 1.35, 1.67]
# ---- the warm stone: no more than one breath in this time
const BREATHES := .5
# ---- where there is grass to step on
const GRASS := ["hollow", "marsh", "crag", "gale", "quarry", "rise", "gallows"]

# ---- the hand bell
const BELL_HITS := 14.0     # blows of yours that fill it
const BELL_EVERY := .15     # (and never faster than this, for what hits without stopping)
const BELL_FAR := 288.0
const BELL_LOST := 2.4      # seconds
const BELL_FULL := "The hand bell is full."
const BELL_EMPTY := "It doesn't ring yet. Your spells have to fill it."

# ---- the lighthouse glass
const LOOKS := 1.6
const AT_FIRE := 260.0
## Where there is sky over you. (From inside anywhere, it can't see a fire.)
const SKY := ["hollow", "cinder", "marsh", "crag", "quarry", "rime", "rise", "gallows", "capgate", "workshops"]
## Osk's spyglass: how high you must be, how far you see (in units: from there, and for each height more), and how fast the view goes.
const SPY_HIGH := 1.0
const SPY_FAR := 700.0
const SPY_MORE := 210.0
const SPY_FAST := 1150.0
const SPY_LOW := "From here you'd only see the tree in front of you. Go up somewhere high."
const BUSY_SPY := "Not in the middle of this."
const SPY_CLOUD := "White. All of it."
const NO_FIRE := "You haven't lit a campfire yet."
const NO_SKY := "The glass needs to see the sky."
const BUSY := "The glass shows nothing: not in the middle of this."
const THERE := "You're already by that fire."
const LOOKING := "You look through the glass..."
const TO_FIRE := "The fire you left."
const TO_BACK := "Back where you were."

# ---- the boundary stake
const STAKE_R := 132.0
const STAKE_FOR := 7.0
const STAKE_PUSH := 420.0
const STAKE_FULL := "The boundary stake is ready."
const STAKE_EMPTY := "It isn't ready. Your spells have to fill it."

# ---- the branding iron
const IRON_REACH := 330.0
const IRON_FAR := 420.0     # who takes the marked one for an enemy
const IRON_FOR := 8.0
const IRON_DMG := .3
const IRON_FULL := "The branding iron is red."
const IRON_EMPTY := "It's cold. Your spells have to heat it."
const IRON_NOBODY := "There's nobody near enough to mark."

# ---- the knot
const KNOT_FOR := 3.0
const KNOT_FULL := "The knot has come loose: it can be pulled tight."
const KNOT_EMPTY := "It's still tight. Your spells have to loosen it."

# ---- the gale feather
const WINGS_FOR := 8.0
const WINGS_FAR := 250.0    # who is lifted
const WINGS_EVERY := 1.1    # from one beat to the next
const WINGS_LIFT := .8      # seconds in the air
const WINGS_NEAR := 92.0    # who is thrown
const WINGS_THROW := 760.0
const WINGS_SLOW := .55     # what is left of a master's pace
const FEATHER_FULL := "The gale feather stands on end: she's listening."
const FEATHER_EMPTY := "The feather hangs limp. Your spells have to fill it."

const TAB := "Belt"
const TITLE := "What hangs from my belt"
const HINT := "Artifacts change how you do things. They never make you hit harder."
const EMPTY := "An empty hook."
const HOOK := "One hook, for now."
const HOOK_TWO := "Two hooks."
## Those with a key of their own: only one of them hangs at a time.
const USED := ["blind", "glass", "handbell", "stake", "iron", "knot", "feather", "spy"]
const USED_SAY := "Only one of those you ring, light or look through hangs at a time."
const HANG := "Hang it from the belt"
const OFF := "Take it off"
const HANGS := "It hangs from your belt."
const NOT_NOW := "Not in the middle of a fight."
const NONE := "I haven't found any yet."
const FOUND := "{name}. It hangs from your belt."
const KEPT := "{name}. The hook is taken: you choose what hangs from it in your book, under Self."

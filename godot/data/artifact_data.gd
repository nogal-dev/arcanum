class_name ArtifactData
## The artifacts (v0.120, docs/gremios.md): things with a name and a story that you find or are given, and hang from your belt.
## They change how you play and never add damage. What hangs where is in core/artifacts.gd; how they look, in world/artifact_art.gd.

## How many hang at once. The other two hooks are won elsewhere.
const HOOKS := 1

const IDS := ["canary", "heartbeat", "plumb", "soles", "frostheart", "rope"]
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
		"does": "Falling doesn't hurt you, however high you jump from.",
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
}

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
const THREAD := .1          # what it leaves you, of your health
const PULL := 190.0
const SAFE_FOR := 2.0
const PULLS := "The rope pulls!"
const TIED_AGAIN := "The rope is ready again."

const TAB := "Belt"
const TITLE := "What hangs from my belt"
const HINT := "Artifacts change how you do things. They never make you hit harder."
const EMPTY := "An empty hook."
const HOOK := "One hook, for now."
const HANG := "Hang it from the belt"
const OFF := "Take it off"
const HANGS := "It hangs from your belt."
const NOT_NOW := "Not in the middle of a fight."
const NONE := "I haven't found any yet."
const FOUND := "{name}. It hangs from your belt."
const KEPT := "{name}. The hook is taken: you choose what hangs from it in your book, under Self."

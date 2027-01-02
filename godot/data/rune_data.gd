class_name RuneData
## Spell runes (v0.69), decided with the owner on 20 December. A rune is inscribed on one spell (an element and a form,
## fire orb), on that spell's page in the grimoire, and goes with it to any slot. Each rune is found once and sits on
## one spell at a time; moving it is free. It changes how a spell behaves in a way no mastery could, on any spell whose
## form it fits. Learned from the guilds' scholars: Artificer Brannoc of the Order teaches anyone not dark, Sorceress
## Ilsabet the Circle's members. Numbers and texts all here.

const ORDER := ["inversion", "seeking", "distance", "resonance", "trail", "step", "gemini"]

## name, what it does in the grimoire, and the forms it fits (on the others its slot shows as not fitting).
const RUNES := {
	"inversion": {"name": "Inversion", "desc": "Fast spells become slow, and vice versa.",
		"forms": ["orb", "lance", "nova", "chain", "wave", "trap", "channel", "orbit", "beam", "shield", "barrier", "aura", "ring", "armour"]},
	"seeking": {"name": "Seeking", "desc": "What it sends out turns toward the nearest enemy.",
		"forms": ["orb", "lance", "nova", "channel", "chain", "trap", "orbit", "wave", "beam", "shield", "barrier", "aura", "ring", "armour"]},
	"distance": {"name": "Distance", "desc": "Forms that start at you start where you aim instead.",
		"forms": ["orb", "lance", "nova", "channel", "chain", "trap", "aura", "wave", "orbit", "beam", "shield", "barrier", "ring", "armour"]},
	"resonance": {"name": "Resonance", "desc": "The spell sounds again a second later, where you aimed, at half strength. Its cooldown is 50% longer.",
		"forms": ["orb", "lance", "nova", "channel", "chain", "trap", "orbit", "wave", "beam", "shield", "barrier", "aura", "ring", "armour"]},
	"trail": {"name": "Trail", "desc": "Where the spell ends, it leaves its element on the ground for a while.",
		"forms": ["orb", "lance", "nova", "channel", "chain", "orbit", "wave", "trap", "beam", "shield", "barrier", "aura", "ring", "armour"]},
	"step": {"name": "Step", "desc": "Takes you to where the spell lands, if you can stand there. Once every 3 seconds.",
		"forms": ["orb", "lance", "nova", "channel", "chain", "trap", "orbit", "wave", "beam", "shield", "barrier", "aura", "ring", "armour"]},
	"gemini": {"name": "Gemini", "desc": "Casts two at once, each at 60%.",
		"forms": ["orb", "lance", "nova", "wave", "chain", "trap", "orbit", "beam", "channel", "shield", "barrier", "aura", "ring", "armour"]},
}
## What a rune does on a form where it does something of its own (docs/runas-formas.md), instead of the text above.
const ON := {
	"orb": {"distance": "It starts where you aim, up to 8 squares away, and flies its whole way from there. It gets there over rocks and walls."},
	"lance": {"distance": "It starts where you aim, up to 8 squares away, and goes its whole way from there. It gets there over rocks and walls."},
	"chain": {"distance": "It starts at the enemy you aim at, even with a wall in between.",
		"seeking": "It goes half as far again to find the next one, and round corners. First those it hasn't touched; then it comes back to them, or to the only one there is, until its jumps run out. Each further touch does less."},
	"wave": {"seeking": "It bends toward the nearest enemy as it goes, and then toward the next.",
		"step": "When it breaks, you appear beside the last one it hit. Once every 3 seconds."},
	"trap": {"distance": "You can set it twice as far away."},
	"beam": {
		"seeking": "It bends toward whoever is nearest your aim, and passes through them.",
		"distance": "It comes out of a circle that goes where you aim, up to 8 squares away, and goes on from there.",
		"resonance": "A second after you let go it repeats by itself, from the same place: the last 2 seconds of what you did, at half strength. It costs half the mana.",
		"trail": "Every second it leaves its element on the ground where it touches. Three patches at most.",
		"step": "When you let go, you appear beside the last one it was hitting. Once every 3 seconds."},
	"channel": {
		"seeking": "It hooks onto whoever is nearest your aim, follows them and goes round corners, each element in its own way. Some take on three or four at once. With sand, half a turn is enough: the two ends run on and close by themselves.",
		"distance": "It comes out of a circle that goes where you aim, up to 8 squares away, and goes on from there. Steam doesn't push you.",
		"resonance": "A second after you let go it repeats by itself, from the same place: the last 2 seconds of what you did, at half strength. It costs half the mana.",
		"trail": "Every second it leaves its element on the ground where it touches. Three patches at most.",
		"step": "When you let go, you appear beside the last one it was hitting. Once every 3 seconds."},
	"orbit": {
		"resonance": "A second after you let go it repeats by itself, from the same place, for as long as you held it, up to 2 seconds, at half strength. It costs half the mana.",
		"trail": "Every second it leaves its element on the ground where you tread. Three patches at most.",
		"step": "When you light it, you appear beside the enemy you aim at, up to 6 squares away. Once every 3 seconds."},
	"aura": {
		"seeking": "It leaves you and goes after the nearest enemy, up to 5 squares away. With nobody there it comes back to you.",
		"distance": "You light it where you aim, up to 8 squares away, and it stays there for as long as you hold it.",
		"resonance": "A second after you let go it repeats by itself, where you left it, for as long as you held it, up to 2 seconds, at half strength. It costs half the mana.",
		"trail": "Every second it leaves its element on the ground where you tread. Three patches at most.",
		"step": "When you light it, you appear beside the enemy you aim at, up to 6 squares away. Once every 3 seconds.",
		"gemini": "One round you and another 3 squares away, toward where you aim, each at 60%. Whoever is in both takes both."},
	"nova": {
		"seeking": "It goes after each enemy just outside it, up to half as far again and round a corner, and does to them what it does to those inside. With nobody on the other side, light's beams go and come back.",
		"step": "If it hits anyone, you appear at its edge, toward where you aim. Once every 3 seconds.",
		"gemini": "One round you and another 3 squares away, toward where you aim, each at 60%. Whoever is in both takes both."},
	"armour": {
		"seeking": "What it does to whoever strikes you up close it also does to whoever throws from up to 9 squares, and what it does by itself reaches half as far again. In darkness, each blow darkens the shadow of whoever struck.",
		"distance": "It goes on whoever fights beside you that you aim at, up to 8 squares away: what strikes them takes your mana. With nobody there, on you.",
		"resonance": "A second after you lose it, it comes back by itself for 4 seconds, at half strength and at no mana a second, as complete as it was.",
		"trail": "Each blow leaves its element on the ground, at the feet of whoever struck you, once every 2 seconds at most.",
		"step": "As you put it on you appear beside the enemy you aim at, up to 6 squares away. Once every 3 seconds.",
		"gemini": "What it does to others it does twice, each at 60%."},
	"ring": {
		"seeking": "Thrown, each one turns toward the nearest enemy.",
		"distance": "They go round the enemy you aim at, up to 8 squares away, and stop its blows as they leave. They don't cover you from the rest.",
		"resonance": "A second after the last one goes, one more comes out by itself, for 4 seconds and at half strength. Its cooldown is 50% longer.",
		"trail": "It leaves its element on the ground where one breaks: at the feet of whoever struck you, or where it lands. Three patches at most.",
		"step": "Thrown, if it hits anyone you appear beside them. Once every 3 seconds. The whirls of wind throw you toward where you aim, half as far again.",
		"gemini": "Each one you throw goes out double, a little apart, each at 60%."},
	"barrier": {
		"seeking": "When it opens it goes half as far again for whoever is there. The tortoise turns toward them.",
		"distance": "It rises where you aim, up to 8 squares away, over whoever is there, and shuts them out. It doesn't cover you unless you go in.",
		"resonance": "A second after it opens it rises again in the same place by itself, for two seconds and at half strength. Its cooldown is 50% longer.",
		"trail": "When it opens it leaves its element on the ground where it stood, and where the first two blows came from.",
		"step": "If you are outside when you open it, you appear where it stood. Once every 3 seconds.",
		"gemini": "One round you and another beside it, toward where you aim. Both open at once, each at 60%."},
	"shield": {
		"inversion": "It stays up for {a} s and takes {b} s to come back.",
		"seeking": "It turns to meet the blow, wherever it comes from. What it does to whoever attacks up close, it also does to whoever throws something at you, up to 9 squares away.",
		"distance": "You raise it in front of the enemy you aim at, and it stops their blow as it leaves, whoever it is for. It doesn't cover you.",
		"resonance": "A second later it rises again by itself, and leaves you free to cast. It gives back half, and is never a perfect block. Its cooldown is 50% longer.",
		"trail": "If it stops something, it leaves its element at the feet of whoever struck you, or where the shot ended.",
		"step": "If it stops something, you appear behind whoever attacked you. Once every 3 seconds.",
		"gemini": "One in front and another behind you. Both stop everything; what they do afterwards, at 60%."},
}
## Inversion on a shield: how long it stays up and how long it takes to come back, in seconds (.6 and 2 without it).
const FLIP_SHIELD := {"lightning": [1.2, 4.0], "wind": [1.05, 3.4], "light": [1.0, 3.2], "fire": [.85, 2.7], "steel": [.5, 1.6], "frost": [.5, 1.6], "steam": [.47, 1.5],
	"water": [.44, 1.35], "sand": [.44, 1.35], "plant": [.4, 1.2], "earth": [.35, 1.0], "dark": [.35, 1.0]}
## Distance on a shield: how near your aim they must be. Step on a shield: how far away they may be. Trail: how many patches from one shield.
const SHIELD_AIM := 110.0
const SHIELD_STEP := 9 * 48.0
const SHIELD_TRAILS := 3

## Rune slots on a spell by its form's mastery: one once you can inscribe, then more. Provisional (owner, 20 December):
## the game is bigger now, so there may be more, or some may open earlier.
const SLOTS_AT := [0, 30, 40]

## Inversion: what it multiplies each spell's speed by (owner, 30 December: by spell, not by element). It comes from how long
## each one really takes: the fast go as slow as the slow ones, and the other way round, up to FLIP_MOST, so that nothing
## is too quick to follow. Those in the middle got a push by hand, one way or the other, so that it always shows (nothing
## between .85 and 1.2). Traps all take the same whatever their element, so there it goes by its nature.
## Channels are nearly instant: what changes is how fast they close, open or spread (FLIP_SAYS).
const FLIP_MOST := [.4, 2.5]
const FLIP := {
	# (the orbs, from MagicData.ORB_SIG's speeds)
	"orb": {"wind": .43, "lightning": .59, "light": .8, "steel": .8, "fire": .85, "frost": .85, "water": 1.3, "sand": 1.3, "plant": 1.45, "steam": 1.45, "earth": 1.9, "dark": 2.35},
	"lance": {"lightning": .4, "light": .4, "steam": .4, "dark": .5, "wind": .57, "frost": .7, "plant": 1.3, "water": 1.3, "steel": 1.3, "earth": 1.4, "fire": 2.2, "sand": 2.5},
	"chain": {"lightning": .4, "light": .55, "wind": .6, "steam": .65, "steel": .7, "plant": 1.3, "fire": 1.5, "sand": 1.5, "dark": 1.6, "earth": 1.85, "water": 2.0, "frost": 2.1},
	"channel": {"lightning": .4, "light": .5, "wind": .6, "steam": .6, "fire": .7, "frost": 1.35, "water": 1.5, "sand": 1.5, "steel": 1.5, "dark": 1.6, "plant": 1.7, "earth": 2.1},
	# (how long a lap takes, and what grows; the damage a second is the same: Orbits._strong)
	"orbit": {"lightning": .5, "wind": .55, "fire": .6, "water": 1.45, "steel": 1.5, "dark": 1.5, "frost": 1.6, "sand": 1.6, "steam": 1.6, "light": 1.7, "plant": 1.8, "earth": 1.9},
	# (how long it takes to open: Novas)
	"nova": {"fire": .42, "wind": .42, "lightning": .6, "steel": .5, "plant": .42, "frost": .4, "sand": .42, "dark": .4, "water": 1.5, "steam": 2.5, "light": 1.9, "earth": 1.8},
	# (how fast it goes along the ground: WaveData)
	"wave": {"lightning": .4, "steel": .5, "wind": .55, "fire": .65, "dark": .7, "frost": .75, "light": .8, "water": 1.35, "earth": 1.4, "plant": 1.6, "sand": 1.9, "steam": 2.2},
	# (how fast it goes out, and what fills, grows or wears)
	"beam": {"lightning": .4, "light": .5, "sand": .55, "steam": .6, "wind": .65, "steel": .7, "fire": .8, "dark": 1.35, "water": 1.5, "frost": 1.7, "earth": 1.9, "plant": 2.1},
	# (how fast they go round you and fly once thrown; the fruits, how soon they ripen)
	"ring": {"lightning": .45, "steel": .5, "wind": .55, "fire": .75, "frost": .75, "light": .8, "sand": 1.3, "dark": 1.35, "earth": 1.5, "steam": 1.5, "plant": 1.6, "water": 1.8},
	# (how soon it is complete, and how often it does what it does by itself)
	"armour": {"lightning": .6, "wind": .65, "light": .7, "fire": .75, "steel": .8, "frost": 1.3, "steam": 1.35, "water": 1.4, "sand": 1.4, "plant": 1.5, "earth": 1.8, "dark": 2.0},
	# (how long it takes to rise, and what it does as it opens)
	"barrier": {"lightning": .4, "light": .4, "wind": .6, "sand": .7, "steel": .7, "water": .75, "plant": .8, "frost": 1.3, "fire": 1.6, "earth": 1.7, "dark": 1.9, "steam": 2.1},
	# (how soon it grows, turns, beats or bites; the damage a second is the same: Auras.pace)
	"aura": {"lightning": .4, "wind": .55, "light": .6, "steam": .6, "fire": .7, "steel": .75, "frost": 1.3, "dark": 1.35, "water": 1.4, "sand": 1.45, "plant": 1.5, "earth": 1.75},
	"": {"lightning": .4, "wind": .53, "light": .6, "fire": .75, "steel": 1.25, "frost": 1.25, "steam": 1.35, "water": 1.45, "sand": 1.45, "plant": 1.6, "earth": 2.1, "dark": 2.5},
}
## What the book says under it on each spell.
const FLIP_FAST := "This one goes {n}% faster."
const FLIP_SLOW := "This one goes {n}% slower."
const FLIP_SAYS := {
	"fire": "This one takes longer to close.", "water": "This one opens sooner.", "earth": "Its furrow runs twice as fast.",
	"wind": "Its tip follows you more slowly.", "lightning": "It leaves your hand slowly, and those near join in one by one.",
	"steel": "The drill goes through sooner.", "plant": "Its roots run faster.", "frost": "It freezes sooner.", "sand": "You draw faster.",
	"steam": "It takes longer to push you.", "light": "It leaves your hand slowly, and the flames join in one by one.", "dark": "Their shadow comes off sooner.",
}
## Seeking: lances and beams bend toward an enemy within this angle of your aim; chains reach further.
const SEEK_CONE := .44
const SEEK_REACH := 1.5
## A lance (v0.185, Seeker): the next one is within this of the last, and which elements bend their way (the others go in straight stretches). Some need them
## a little apart: steel for its circle, frost to turn, sand to come up and go in again.
const SEEK_NEXT := 192.0
const SEEK_BENDS := ["fire", "water", "wind", "plant", "steam"]
const SEEK_LEAST := {"steel": 80.0, "frost": 70.0, "sand": 110.0}
## An orb (v0.187, OrbSeeker): it sees them this near, within this of where it is going; and it never arrives later for going round: it makes up for it, up to
## `most` times as fast (frost shoots off, and darkness is dragged, faster still).
## Whoever is very near doesn't get the whole show: what stops first (frost, darkness) takes less (OrbSeeker.brief).
const SEEK_ORB := {"near": 220.0, "cone": 1.75, "most": 1.9, "chase": 2.5,
	"fire": {"turn": 13.0}, "water": {"turn": 5.5}, "sand": {"turn": 5.0}, "steam": {"turn": 7.0, "sway": 15.0},
	"earth": {"hop": 92.0, "first": 40.0, "land": .035},
	"wind": {"ring": 40.0, "laps": 25.0, "shuts": .15},
	"lightning": {"leg": 64.0, "aside": .55},
	"steel": {"turn": 9.0, "past": 62.0, "back": 7.5, "far": 260.0},
	"plant": {"throws": .12, "reel": 1.9},
	"frost": {"stops": .07, "turns": .17, "most": 2.7},
	"light": {"dash": .13, "rest": .06, "aside": .5, "looks": .1},
	"dark": {"arm": .26, "most": 3.4}}
const SEEK_ORB_SAYS := "Each orb goes after it in its own way."
const SEEK_LANCE := "This lance goes from one enemy to the next."
## Distance: how far away a form may start.
const FAR := 380.0
## Resonance: when, how strong, and how much longer the cooldown.
const ECHO_T := 1.0
const ECHO_K := .5
const ECHO_CD := 1.5
## Trail: what each element leaves on the ground (zones in Spells.ZONE_SIZE).
const TRAIL := {"fire": "embers", "water": "whirl", "earth": "stones", "wind": "gust", "lightning": "static", "steel": "blades",
	"plant": "seed", "frost": "ice", "steam": "steam", "sand": "dust", "light": "", "dark": "gloom"}
const STONES_TRIP := .5       # (loose stones: whoever steps on them trips, once)
const GLOOM_BLOW := 1.0       # (a pool of shadow: this long inside counts as one blow of darkness)
## Step: its own cooldown.
const STEP_CD := 3.0
## Gemini: how strong each, and how far apart (radians for a V, units for traps and parallel rays).
const TWIN_K := .6
const TWIN_A := .21
const TWIN_OFF := 55.0
const TWIN_NOVA := 3 * 48.0
## Seeking on a nova: how much farther than its edge it finds them (the rest in NovaData.SEEK).
const TONGUES := 1.5
## On what you hold (HeldRunes): how much of it Resonance repeats; how many patches Trail leaves; Step on an orbit: how far, and how near your aim they must be;
## Distance on a channel: how fast its circle follows your aim, and how far ahead of it goes what you draw or carry.
const ECHO_LONG := 2.0
const PATCHES := 3
const STEP_ORBIT := 6 * 48.0
const STEP_AIM := 90.0
const CIRCLE := 420.0
const AHEAD := {"sand": 70.0, "wind": 110.0, "earth": 150.0}

## The provisional chests (until the dungeons get their secrets): one rune each.
const CHESTS := [
	{"id": "forge", "zone": "forge2", "x": 1584, "y": 160, "rune": "trail"},  # the hidden room behind the second furnace (v0.77.1)
	{"id": "archive", "zone": "archive3", "x": 2256, "y": 288, "rune": "resonance"},  # behind the bookcase in the monks' baths (v0.93)
	{"id": "spire", "zone": "spire3", "x": 1776, "y": 576, "rune": "step"},  # the hidden room behind the rod (v0.72)
	{"id": "deep", "zone": "deep1", "x": 5232, "y": 2304, "rune": "inversion"},  # behind the sand counterweight's door (v0.89)
	{"id": "hawks", "zone": "crag", "x": 4205, "y": 2710, "rune": "seeking"},      # on the hawks' crag, where only the wind takes you (v0.148; it was on Gallows Crag)
	{"id": "keep", "zone": "gallows", "x": 1500, "y": 1700, "rune": "gemini"},
	{"id": "mesa", "zone": "cinder", "x": 7056, "y": 1210, "rune": "distance"},      # on the piece of the valley the lava never touched (v0.139)
]

## Texts.
const OPEN := "Press {key} to open"
const FOUND := "A rune: {name}."
const FOUND_UNREAD := "A stone with a rune on it. You can't read it yet: scholars of magic might."
const LEARNED := "You can inscribe runes now. Open a spell in the grimoire to inscribe one."
## Old Maren, when you carry a rune you can't read.
const MAREN := "A rune? That's beyond an old village teacher. Take it to the Sunward Tower: their artificer, Brannoc, reads such things. Even for those who don't wear their colours."
## The doorkeeper of the tower, and Brannoc coming down to the hall.
## Brannoc's errand and trial (v0.70), for those not in the Order: his chisels, taken by the quarry bandits (lying by
## their camp, CHISELS squares from its middle), then three seals in the tower's hall to strike in the order he lights
## them. Passing makes you proven: the Order asks PROVEN_KARMA less karma of you, to join and to keep its cloak.
const CHISELS := {"zone": "quarry", "dx": 1.5, "dy": 1.0}
const SEALS := [[300, 420], [480, 330], [660, 420]]
const SEAL_R := 26.0
const SEAL_SHOW := .9
const SEAL_TIME := 10.0
const PROVEN_KARMA := 10.0

const BRANNOC_ERRAND := "(The doorkeeper sends for him, and Brannoc comes down from his workshop, wiping his hands.) A rune, and you want it read. You don't wear our colours, so you'll do something for me first. Bandits on the quarry road took my chisels, the ones I cut runes with. Bring them back. Then show me you can aim: runes are no use in a careless hand."
const ERRAND_OK := "I'll bring them back"
const ERRAND_WAIT := "Brannoc is still waiting for his chisels. The quarry bandits, he said."
const CHISELS_TAKE := "Press {key} to take Brannoc's chisels"
const CHISELS_FOUND := "Brannoc's chisels. Take them back to the Sunward Tower."
const BRANNOC_TRIAL := "(Brannoc comes down again and turns the chisels over in his hands.) All there. Good. Now: three seals on the floor. I light them in an order; strike them in the same order before they fade. Any element, any form. Ready?"
const TRIAL_BEGIN := "Begin the trial"
const TRIAL_WATCH := "Watch the order."
const TRIAL_GO := "Now!"
const TRIAL_FAIL := "The seals go dark. Brannoc: \"Again, when you're ready.\""
const TRIAL_PASS := "Brannoc: \"A steady hand. Here, like this...\" You can inscribe runes now, and the Order counts you as proven."

const PORTER_ASK_SAID := "Welcome to the Sunward Tower. You look like someone carrying a question."
const PORTER_ASK := "I found a rune I can't read"
const BRANNOC_TEACH := "(The doorkeeper sends for him, and Brannoc comes down from his workshop, wiping his hands.) Let me see. Old, but sound. A rune is a shape that magic remembers: cut it into a spell and the spell keeps its shape. Here, like this... There. You can inscribe them now, on any spell in your grimoire. Bring me the next one you find."
const BRANNOC_LEARN := "Learn to inscribe"
const BRANNOC_DARK := "I don't teach the shapes of magic to those who use it as you do."
## Sorceress Ilsabet, for the Circle.
const ILSABET_TEACH := "A rune. They taught you nothing up there, did they? Give me your hand. Blood remembers shapes better than ink... There. Cut them into your spells as you like."
const ILSABET_LEARN := "Learn to inscribe"
## The grimoire.
const H_RUNES := "Runes"
const NO_SLOT := "Runes fill slots on a spell; this one has {n}. More open with {form} mastery {at}."
const PICK := "Inscribe a rune"
const NONE_FIT := "None of your runes fits this form."
const NOT_YET := "You carry {n} runes you can't read yet."
const ON_OTHER := "on {spell}"

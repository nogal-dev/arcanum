class_name RuneData
## Spell runes (v0.69), decided with the owner on 20 December. A rune is inscribed on one spell (an element and a form,
## fire orb), on that spell's page in the grimoire, and goes with it to any slot. Each rune is found once and sits on
## one spell at a time; moving it is free. It changes how a spell behaves in a way no mastery could, on any spell whose
## form it fits. Learned from the guilds' scholars: Artificer Brannoc of the Order teaches anyone not dark, Sorceress
## Ilsabet the Circle's members. Numbers and texts all here.

const ORDER := ["inversion", "seeking", "distance", "resonance", "trail", "step", "gemini"]

## name, what it does in the grimoire, and the forms it fits (on the others its slot shows as not fitting).
const RUNES := {
	"inversion": {"name": "Inversion", "desc": "Turns the element's pace around: the fastest elements become the slowest, and the slowest the fastest.",
		"forms": ["orb", "lance", "chain", "wave", "trap", "channel", "beam"]},
	"seeking": {"name": "Seeking", "desc": "What it sends out turns toward the nearest enemy.",
		"forms": ["orb", "chain", "trap", "orbit", "lance", "beam"]},
	"distance": {"name": "Distance", "desc": "Forms that start at you start where you aim instead.",
		"forms": ["nova", "aura", "wave", "orbit"]},
	"resonance": {"name": "Resonance", "desc": "The spell sounds again a second later, where you aimed, at half strength. Its cooldown is 50% longer.",
		"forms": ["orb", "lance", "nova", "chain", "trap", "wave"]},
	"trail": {"name": "Trail", "desc": "Where the spell ends, it leaves its element on the ground for a while.",
		"forms": ["orb", "lance", "chain", "nova", "wave", "trap"]},
	"step": {"name": "Step", "desc": "Takes you to where the spell lands, if you can stand there. Once every 3 seconds.",
		"forms": ["orb", "lance", "chain", "trap"]},
	"gemini": {"name": "Gemini", "desc": "Casts two at once, each at 60%.",
		"forms": ["orb", "lance", "wave", "chain", "trap", "orbit", "beam", "channel"]},
}

## Rune slots on a spell by its form's mastery: one once you can inscribe, then more. Provisional (owner, 20 December):
## the game is bigger now, so there may be more, or some may open earlier.
const SLOTS_AT := [0, 30, 40]

## Inversion: each element's pace (how fast its magic travels, as the game feels it), turned around between the slowest
## and the fastest: a spell's speed is multiplied by (slowest + fastest - pace) / pace.
const PACE := {"lightning": 1.6, "wind": 1.45, "fire": 1.1, "steel": 1.0, "frost": 1.0, "steam": .95, "water": .9, "sand": .9, "plant": .85, "earth": .72, "light": 1.0, "dark": .62}
## Seeking: lances and beams bend toward an enemy within this angle of your aim; chains reach further.
const SEEK_CONE := .44
const SEEK_REACH := 1.5
## Distance: how far away a form may start.
const FAR := 380.0
## Resonance: when, how strong, and how much longer the cooldown.
const ECHO_T := 1.0
const ECHO_K := .5
const ECHO_CD := 1.5
## Trail: what each element leaves on the ground (zones in Spells.ZONE_SIZE).
const TRAIL := {"fire": "embers", "water": "whirl", "earth": "mud", "wind": "gust", "lightning": "static", "steel": "blades",
	"plant": "seed", "frost": "ice", "steam": "steam", "sand": "dust", "light": "", "dark": ""}
## Step: its own cooldown.
const STEP_CD := 3.0
## Gemini: how strong each, and how far apart (radians for a V, units for traps and parallel rays).
const TWIN_K := .6
const TWIN_A := .21
const TWIN_OFF := 55.0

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

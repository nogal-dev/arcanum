class_name HallData
## The capital's big buildings, each a map of its own (docs/capital-edificios.md), and the workshops' commissions that are
## played inside them. The halls are drawn by tools/carto/halls.py; places are in squares (48 units) and match it.

const T := 48.0

## How near a gate offers you its building, and from how far its map begins to load behind the scenes (units).
const NEAR := 78.0
const LOAD_AT := 620.0
const ENTER := "Press {key} to enter: {place}"

# ---------------------------------------------------------------- the foundry: the bell (the orb's commission)

const QUEST := "bell"
const PIT := [13.5, 13.0]
const PIT_R := 3.0
const MOULD_R := 1.7   # the clay, in squares
const TABLE_R := 2.2   # the iron table it turns on, in squares
const BELL_R := 1.3
const STAVES := 12     # the clay comes off in twelve pieces
## Tam's capstan, which turns the table by its chain: where, how far out along its bar he pushes, and the drum the chain
## winds on (units).
const CAP := [18.1, 15.1]
const CAP_HOLD := 33.0
const CAP_DRUM := 27.0
## Three rounds: the pieces whose clay has cracked by then, how fast the table turns (degrees a second), and whether it
## changes its mind.
const ROUNDS := [
	{"weak": [0, 3, 6, 9], "turn": 0.0},
	{"weak": [1, 4, 7, 10], "turn": 20.0},
	{"weak": [2, 5, 8, 11], "turn": 32.0, "back": [3.0, 4.6]},
]
const NICKS := 3       # as many blows on bare bronze spoil the bell, and it is cast again
const SETTLE := .08    # seconds a throw has to arrive whole
const ONE_BLOW := .3   # seconds in which whatever else arrives is the same throw
const HOIST := 1.8     # seconds to lift it out
const RINGS := 4.5     # seconds it sings
const PITCH := .62
const TOLL := [70.0, 110.0]   # seconds between one toll and the next, once it hangs in the belfry

const FIRES := [[6.5, 5.5], [20.5, 5.5]]
## Where there is bronze to see: the two furnaces' mouths and the crucible [x, y, how wide from the middle].
const BATHS := [[6.5, 5.5, .95], [20.5, 5.5, .95], [13.5, 4.0, .56]]

const ASK := "You throw magic? Then look down there. A bell, nine days cooling, and its clay won't come off. With hammers we lose one in three. But an orb strikes one place, once, and leaves the rest alone. That is all this trade asks of a hand."
const TAKE := "I'll free it"
const HOW := "How is it done?"
const TOLD := "Where the clay has cracked, it glows: the bronze under it is still hot. Strike there and the piece falls. Strike sound clay and you waste your breath. Strike bare bronze and you nick my bell; three nicks and it goes back to the fire. Any element will do. Not any shape."
const GO := "Walk round it, take your time. Tam won't turn the table until you have the knack."
const WORKING := "The glowing cracks, and nothing else. Mind the bronze."
const SING_ASK := "There she is. Now do what I've been shouting at you not to do. One orb, on the bronze, of the element you like best. It keeps the voice of the first thing that strikes it."
const DONE_ASK := "Hear that? That one will outlive us both. Come, give me your hand. You throw well, but you throw with your shoulder. Look: it starts here."
const DONE_CLEAN := "Not one nick. My mother nicked her first four. Come, give me your hand. You throw well, but you throw with your shoulder. Look: it starts here."
const LEARN := "Learn from him (orb mastery, +{xp} experience)"
const LEARNED := "Ottar taught you to throw: your orb has grown."
const AFTER := ["They hung it in the belfry by the market. When it rings I stop the hammers, so I can hear it.", "You have a founder's hand. If magic ever bores you, there's a leather apron on that hook."]
const COLD := "I've heard what you do with that magic of yours. Not near my bells."
## What the first blow leaves in the bell's voice.
const VOICE := {
	"fire": "A warm voice. People will come home to that one.", "water": "Listen to it run. It never quite stops, does it?", "earth": "Deep. You feel it in the boots before the ears.",
	"wind": "Light as anything. They'll hear it on the Rise.", "lightning": "Ha! Bright enough to wake the watch.", "steel": "Clean as an edge. Now that is a founder's bell.",
	"frost": "Clear and cold, like the first morning of the snow.", "plant": "It opens slowly. I've never heard one do that.", "steam": "It hums after. As if it were still breathing.", "sand": "Dry, and very far away. I like it. I don't know why, but I like it.",
}

const BARKS := {
	"first": ["That's it! It falls by itself!"], "sound": ["That clay is sound. Look for the glow!"], "shape": ["Not like that! An orb: one blow, one place!"],
	"nick": ["My bell!", "The clay! The clay, not the bronze!"], "last_nick": ["One more like that and it goes back to the fire!"], "spoiled": ["That's three. Back to the fire with it. We start again!"],
	"early": ["Hands off my bell until we've talked!"], "clean": ["Not a scratch!"],
}
const LAD := {"turn": "Turning, master!", "fast": "Faster now! Mind, it changes its mind!", "back": ["Other way!", "And back!"]}
const RINGER := "The new bell? It rings by itself now and then. I haven't told Ottar. I think it likes the view."

const NOW := {
	"on": "An orb at each crack that glows, and none on the bare bronze.",
	"sing": "The bell is out. Throw one orb at it, of the element you like, and let it ring.",
	"ready": "The bell has a voice. Talk to Ottar in the foundry.",
}

class_name LampData
## The capital's first quest, "The lamps that go out" (v0.96; the design is in docs/capital-farolas.md). Numbers and
## words; what they do is in world/lamps.gd. Places are in squares of the west quarter's map.

const T := 48.0
const ZONE := "capgate"
const QUEST := "lamps"

const GRATE := [75.33, 37.05]
## The two dead lamps of the hidden court, Old Wick's, by their place on the map.
const COURT := [[71.84, 37.15], [79.48, 40.7]]
const WICKS := [60.12, 45.58]
## The fenced court, as a shape.
const YARD := [[71.91, 28.23], [77.81, 31.85], [83.65, 36.3], [80.75, 43.32], [80.41, 43.07], [75.57, 41.8], [75.54, 40.75], [69.73, 39.23], [67.96, 46], [65.36, 45.47], [67.75, 37.79]]

const REACH := 150.0          # how near a lamp answers a conjuring
const BURN := 3.2             # seconds a dead lamp burns before its light is drunk
const COLD := 7.0             # and before it takes light again
const TRAIL := 14.0           # squares its light runs before you lose it...
const TRAIL_PART := .74       # ...or this part of the way to the grate, if that is less
const NEEDED := 3
## How fast each element's light runs under the paving, pixels a second (lightning: at once).
const PACE := {"lightning": 9000.0, "wind": 520.0, "fire": 420.0, "water": 320.0, "steam": 300.0, "frost": 260.0, "sand": 240.0, "plant": 200.0, "steel": 175.0, "earth": 150.0}

## The night: what the dark leaves of the colours, and how far and how strong things shine.
const NIGHT := Color(.19, .23, .37)
const WARM := Color("#ffc47a")
const LAMP_REACH := 336.0
const YOURS := [250.0, .3]
## Lit windows: [x, y] squares.
const WINDOWS := [[40.8, 54.59], [29.51, 58.38], [16, 65.5], [70.56, 47.92], [73.3, 39.44]]
## Where the lamps stood up to v0.111, in the order they had, for games from then (Lamps._moved).
const STOOD := [[71.5, 34.5], [77.5, 37.5], [88.5, 34.5], [74.5, 27.5], [60.5, 19.5], [36.5, 109.5], [37.5, 96.5], [33.5, 72.5], [35.5, 49.5], [32.5, 36.5], [41.5, 26.5], [41.5, 12.5], [71.5, 105.5], [62.5, 96.5], [57.5, 71.5], [59.5, 46.5], [88.5, 97.5], [79.5, 87.5], [81.5, 75.5], [76.5, 63.5], [82.5, 51.5], [82.5, 39.5], [102.5, 90.5], [94.5, 80.5], [97.5, 67.5], [94.5, 55.5], [101.5, 45.5], [51.5, 127.5], [78.5, 125.5], [90.5, 130.5], [95.5, 114.5], [108.5, 106.5]]
## Who is still out at night; the rest are in bed.
const AWAKE := ["gate_sergeant", "tguard_n", "tguard_s", "innkeep", "lamplighter", "bell_ringer", "urchin"]
const ASH := "lamp_ash"
## Where Nit stands: holding Wick's ladder, beside the house you pass through, locked up.
const NIT_WICK := [60.72, 47.17]
const NIT_FREE := [71.62, 48.2]
const NIT_HELD := [25.02, 58.16]

## The sips and the Great Gulp: hunger with no body of its own, made of what leaked from the pipes. They take the
## element of the last light they drank.
const FOES := {
	"sip": {"id": "sip", "name": "Sip", "c": "#6a5a8a", "r": 14, "sp": 66, "hp": 34, "dmg": 9, "xp": 6, "sip": true, "attacks": [{"el": "water", "form": "nova", "cd": 2.6, "range": 72}, {"el": "water", "form": "orb", "cd": 2.6, "range": 240}]},
	"gulp": {"id": "gulp", "name": "The Great Gulp", "c": "#4a3a6a", "r": 34, "sp": 46, "hp": 420, "dmg": 13, "xp": 70, "sip": true, "attacks": [{"el": "water", "form": "orb", "cd": 1.7, "range": 340}, {"el": "water", "form": "nova", "cd": 3.0, "range": 140}, {"el": "water", "form": "trap", "cd": 2.6, "range": 380}]},
}
const WAKES := 2.6            # squares from the grate: nearer, they come up
const WAVES := [4, 5]
const HURRY := 1.7            # how much faster they go to a light than after you
const DRINKING := 2.0         # what they take while they drink
const GULP_SHUT := .5         # what the Great Gulp takes when it isn't
const FUEL := {"sip": .1, "gulp": .22, "alone": .05}  # of a lamp's light, a second
const BELCH := [165.0, 1.2, 1.3]  # the Great Gulp, when it has drunk a lamp dry: reach, warning, damage
const AWAY := 6.0             # seconds out of the court before they go back down

const KARMA := {"free": 3.0, "held": 0.0, "accused": -6.0, "done": 4.0, "drunk": -2.0}
const WORD := {"free": 5.0, "accused": 4.0, "truth": 14.0, "done": 16.0, "drunk": 5.0}
const MASTERY := 30.0
const BED_REST := 600.0

# ---------------------------------------------------------------- words

const LAMP := "Lamp"
const GRATE_LOOK := "Press {key} to look under the grate"
const STEPS := {
	"first": "Light the dead lamp beside Old Wick. Conjure at it: any element will do.",
	"more": "Light more dead lamps, and see which way their light goes. There is one down on the wall street, and one on the high terrace.",
	"cross": "All the trails run straight. Find the place where they cross.",
	"door": "Nit's way into the court: the house by the bell tower, and out of its back door.",
	"fight": "Light a lamp in the court, and strike them while they drink its light.",
	"look": "Look under the broken grate.",
	"back": "Tell Old Wick what was under the grate.",
	"off": "Old Wick will wait for you at his lamp. Tell him when you want to try again.",
}
const DAYLIGHT := "The light slips down into the ground. In the dark you might see where it goes."
const COLD_LINE := "Still cold"
const FIRST_RUN := "Something drank it. Did you see where it went?"
const HUM := "The grate hums. Something below has smelled your magic."
const RISE := "They come up for the light."
const TAUGHT := "They leave you for the light. Strike while they drink!"
const GULP_UP := "The bars bend. Something big is coming up."
const BACK_DOWN := "They sink back under the grate."
const WON := "The humming stops."
const WAKE_INN := "You wake up at the inn. Somebody carried you there."
const DRUNK := "You drink the lamp's light. It will never burn again."

const WICK_ASK := "See that? Out again. No wind, no rain, and out. Stay with me till dark, mage, and watch it happen. Your kind of fire may know something mine doesn't."
const WICK_AGAIN := "Shall we try again? It'll be dark soon enough."
const WICK_STAY := "I'll stay till dark"
const WICK_GO := "Go on. Any magic you like, they're made to take it."
const WICK_FIRST := "This one, right here beside me. Conjure at it, whatever you know best. The lamps take any magic: it's how they were made."
const WICK_MORE := "It went off under the street, straight as a rope. There's a dead lamp on the wall street, down the stairs, and another up on the high terrace. Light them, and watch which way it pulls."
const WICK_CROSS := "It all pulls to the same place, then. I never thought to look down. Forty years looking up."
const WICK_LATER := "Leave it for another night"
const WICK_LIT := "They're burning! The whole north side, all by themselves! What was down there?"
const WICK_SHOW := "Show him the pipe collar"
const WICK_STAMP := "That was no beast. That's a pipe cutter's work, and that's a workshop's stamp. Somebody tapped the spring to save a few coins, and what leaked out grew hungry. Show it to the sergeant. And thank you, mage."
const WICK_COLOR := {
	"fire": "My lamp burns like it did when I was young. Red as a forge.",
	"water": "My lamp burns blue now. People stop under it to cool their eyes.",
	"earth": "My lamp burns the colour of bread. It hasn't so much as flickered.",
	"wind": "My lamp never holds still now. The children say it's dancing.",
	"steel": "My lamp burns white and hard. You could shave by it.",
	"plant": "My lamp burns green, and there's moss on the post. I've decided to like it.",
	"frost": "My lamp burns cold now. There's ice on the ladder, but what a light!",
	"lightning": "My lamp crackles. I light my pipe from three steps away.",
	"steam": "My lamp burns with a halo round it, like a saint.",
	"sand": "My lamp burns gold. A merchant offered me money for it.",
}
const WICK_DRUNK := "There's a lamp that won't take any light now, not even mine. Something drank it to the bottom. You wouldn't know about that, would you?"

const NIT_LADDER := ["I hold the ladder. Wick says it's the most important job.", "I don't like the dark. That's why I stay near the lamps. And then they go out."]
const GUARD_SHOUT := "You there! Mage!"
const GUARD_ASKS := "This boy has stood by every lamp that has died tonight. Every single one. Give me one good reason not to lock him up."
const NIT_OPTS := {
	"free": "He holds the ladder. Look at where the light goes.",
	"held": "Say nothing",
	"accused": "It was him",
}
const GUARD_SAYS := {
	"free": "Under the street? Hm. Fine. But if another one goes out with him beside it, I'm coming back.",
	"held": "Nothing to say? Then he sleeps in the barracks tonight. Come along, boy.",
	"accused": "I knew it. The quarter will sleep better tonight. Come along, boy.",
}
const NIT_THANKS := "You stuck up for me! Nobody does that. Listen: there's a yard behind the bell tower with a grate that hums. You get in through the house beside the tower, out of the back door. Don't tell Wick I go there."
const NIT_TURN := "What is it, Nit?"
const NIT_HELD_LINE := "It wasn't me. I only hold the ladder. There's no lamp in here, did you see?"
const NIT_ACCUSED := "Why did you say it was me?"
const NIT_AFTER := {
	"": ["I walked home last night. In the middle of the street!"],
	"free": ["I walked home last night. In the middle of the street!", "Wick lets me go up the ladder now. Three steps."],
	"held": ["They let me out. The bed was all right. The dark wasn't."],
	"accused": ["You said it was me.", "Go away."],
}

const SERGEANT_HELD := "The boy stays in the barracks until somebody tells me why every lamp he stands by goes out."
const SERGEANT_VOUCH := "The Order vouches for him"
const SERGEANT_PROOF := "Tell her about the trails"
const SERGEANT_FREED := "All right. He goes home. And you, find me what is really doing this."
const SERGEANT_STAMP := "A workshop's stamp. We blamed the dark mages, and the folk across the avenue, and a child. And it was one of us, saving on water. {nit} The captain is taking the stakes off the workshops' avenue. You go through first."
const SERGEANT_NIT := {
	"": "", "free": "At least you spoke up for him.", "held": "The boy is home already. You could have said something.",
	"accused": "The boy is home already. He asked me why you said it was him.",
}
const SERGEANT_BYE := "I'll be ready"

const BERTA_BED := "The mage who gave us back the night! There's a bed at the back with your name on it, and it will never cost you a coin."
const BERTA_SLEEP := "Sleep until morning"
const BERTA_UP := "You've only just got up! Eat something, at least."
const SLEPT := "You slept well: double mastery and experience for {m} minutes."

const ASH_BEFORE := "Easy. We didn't do this. We like the dark, but ours, not this one: our own lamps are going dry down there as well. End it, and look hard at what it came out of. The Circle wants the name before the guard has it."
const ASH_AFTER := "Cut with a tool, then. Not us, and not the ones across the avenue. The Circle will remember who told it first."
const ASH_DOWN := "Down there?"
const ASH_HINT := "Did I say down there? Forget it. For now."

const GRATE_NAME := "The broken grate"
const GRATE_TEXT := "The bars are bent from below. Under them runs a pipe as thick as your arm, still dripping light. It didn't burst: it was cut, clean, with a tool. There is a stamp on its collar, a hammer inside a wheel."
const GRATE_TAKE := "Take the collar"

## What people say at night, and once it is over.
const NIGHT_LINES := {
	"gate_sergeant": ["Stay where there's light, mage. I can't be everywhere.", "Half my guard is walking the north streets with torches. The other half wishes it wasn't on that list."],
	"tguard_s": ["All quiet on this side. It's the north you want to worry about."],
	"tguard_n": ["I can hear the avenue, but I can't see it. I don't like that."],
	"innkeep": ["Nobody goes home alone tonight. They'd rather sleep on my tables.", "If you're going up there, take a light with you."],
	"bell_ringer": ["Listen. No, lower. The grate behind the tower, it hums. It hums louder every time a lamp dies."],
}
const AFTER_LINES := {
	"tguard_s": ["The stakes are gone. Straight on for the workshops, and mind the carts.", "You can hear the hammers from here, if the market keeps quiet. It never does."],
	"tguard_n": ["I can see both ends of the avenue. You have no idea how good that is."],
	"innkeep": ["They stay out late again. I've sold more beer in a night than in the whole month."],
	"bell_ringer": ["Not a hum. I slept through my own bell this morning."],
	"town_baker": ["I start before dawn. You've no idea what a lit street is worth at that hour."],
	"bookseller": ["People have begun to read outdoors, under the coloured lamps. I may put a bench there."],
	"fishwife": ["So it was somebody with a saw and a bill to pay! And we were all so sure it was mages."],
	"weigher": ["Someone in the workshops owes the spring a great deal of water. I am doing the sum."],
}

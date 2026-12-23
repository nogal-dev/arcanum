class_name ProofData
## The proving house and its commission, the shield's (docs/capital-pruebas.md): stop a battering ram in its moment, which is
## the perfect block of every fight. Places are in squares (48 units) and match tools/carto/halls.py.

const T := 48.0
const QUEST := "ram"

const SLAB := [14.0, 12.0]   # where you stand
const HALF := 46.0           # half the stone, in units: dragged off it, the round begins again
## The two rams: which way they come, how long and wide, where the chain comes off
## its winch, the pulley on the wall that turns it, and how far behind the head (at rest) the beams are that hold it up. Along its way a ram's head is measured from
## the middle of the stone: below 0, before it.
const RAMS := [
	{"dir": [1, 0], "long": 154.0, "wide": 40.0, "back": -335.0, "winch": [4.06, 8.62], "pulley": [3.24, 12], "beams": [40.0, 120.0]},
	{"dir": [0, 1], "long": 115.0, "wide": 36.0, "back": -290.0, "winch": [16.78, 4.08], "pulley": [14, 3.24], "beams": [30.0, 92.0]},
]
const GRAND := {"dir": [1, 0], "long": 205.0, "wide": 66.0, "back": -262.0}
const REST := -180.0         # its head when nothing pulls it
const REACH := 34.0          # its head stops this far before you
## The brass line lies where a head is PERFECT seconds from you: past it every ram goes at the same pace, whatever it weighs,
## so the line is always right.
const PACE := 460.0
const PERFECT := .24         # (the game's own is .2: a little more, to learn it by)
const LINE := -(REACH + PACE * PERFECT)

const WIND := 1.15           # the chain tightening, in three clicks
const HOLD := [.15, .5]
const FEINT := .45           # the chain lets go a hand, and holds
const SWING := .9            # its way back
const GAP := .35
## Seconds from letting go to the line.
const WEIGHTS := {"light": .5, "even": .75, "heavy": 1.15, "grand": 1.3}
## Three rounds: how many to stop in their moment, how many rams, and whether Stane has the lever. Then the Grandmother.
const ROUNDS := [
	{"n": 4, "rams": 1}, {"n": 5, "rams": 2}, {"n": 6, "rams": 2, "stane": true}, {"n": 1, "rams": 1, "stane": true, "grand": true},
]

## What stops a ram has a body (owner, 23 December: not everything works with everything); each stands its own way. drag: how far
## you slide if you were a little early; back: what you slide even in its moment; next: how soon the chain is pulled again
## (against 1); far: seconds more that it takes to come back; breaks: early, it shatters.
const SOLID := {
	"earth": {"drag": 34.0}, "steel": {"drag": 30.0, "next": .65}, "sand": {"drag": 12.0}, "frost": {"drag": 0.0, "breaks": true}, "plant": {"drag": 44.0, "back": 9.0, "far": .5},
}
const STRAW := [156.0, 176.0]   # how far you fly, by ram

const NEED := "I hit shields for a living, and there's one kind I've never had in here: the kind that isn't there until you want it. You don't know how to raise one yet? The old teacher in your valley shows it to those who throw well. Then come and see me."
const NEED_SOLID := "You raise shields, good. Of what? No, no. A ram is half a ton of oak, it goes through that like a draught. I need something with a body: earth would do, or steel, sand, ice, wood that grows. Come back with one of those."
const ASK := "You raise shields out of nothing, they tell me. Then stand on that stone and I'll hit you with a ram. It isn't personal. Nothing leaves this quarter with a stamp on it until I have hit it, and I've never been able to stamp one of yours."
const TAKE := "Hit me"
const HOW := "What do I have to do?"
const TOLD := "Stand on the stone and look at the brass line in the floor. When the head of the ram crosses it, up with the shield, not before. Then, it stops dead. A little early, you hold, but it drags you back, and off the stone it doesn't count. Much too early, there's no shield left when it comes, and you'll see what the straw is for. And with something that has a body: you don't stop half a ton with a warm breeze."
const WORKING := "On the stone. And look at the line, not at the ram."
const DONE_ASK := "Eleven years I've been looking for something that could stop her. {mark} I'll stand her head by the gate, so they can see it from the avenue. Come here. You raise it with your arm. Raise it with your feet."
const LEARN := "Learn from Stane (shield mastery, +{xp} experience)"
const LEARNED := "Stane taught you to stand: your shield has grown."
const AFTER := ["I've broken four hundred shields and one toe. The toe was the shield's fault.", "Bring me whatever you make at the Wheel before you use it. I'll hit it. If it lives, I'll stamp it.", "People stop at the gate and put their hand in the mark. It's bigger than their hand, every time."]
const PRACTISE := "I'd like to practise"
const COLD := "I know who you are. In here I'd hit you for free, and that wouldn't be a test."
## What your shield left on the Grandmother's head.
const MARK := {
	"earth": "Look at that, the stone is still in the iron.", "steel": "Straight across, as if you'd ruled it.", "sand": "It's as if the sea had been at it.",
	"frost": "It's still cold. It'll be cold for years.", "plant": "And something is growing in it. In iron!",
}

const BARKS := {
	"start": ["One at a time to begin with. Mind the line!"], "good": ["That one stopped!", "Dead still. Good!", "I felt that from here!"], "early": ["Too soon! It drags you!", "You're early. Wait for the line!"],
	"off": ["Off the stone! We start again."], "none": ["Up with it! The shield, up!"], "dropped": ["Far too soon, it was gone when she came!"], "soft": ["Straight through! Something with a body!"], "shatter": ["Ice! In its moment or not at all!"],
	"round": ["Good. Now from two sides. Look which chain tightens!", "Give me that lever. Let's see how you like it from me."], "grand": ["That's enough of the little ones. Lower the Grandmother!"], "aside": ["Don't step aside! It's you I'm testing!"],
	"split": ["She's... You've split her. You've split the Grandmother!"], "back": ["To the stone, when you're ready."], "practise": ["As many as you like. Off the stone when you've had enough."],
}
const STREAK := "{n} in a row"

const NOW := {
	"on": "On the stone of the proving house, raise your shield as the ram's head crosses the brass line.",
	"ready": "The Grandmother is split. Talk to Stane in the proving house.",
}

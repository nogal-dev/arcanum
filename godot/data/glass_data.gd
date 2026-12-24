class_name GlassData
## Ilvo's glassworks and its commission, the channel's (docs/capital-soplador.md): the glass of a lantern, kept at its point
## with your stream while it turns. Places are in squares (48 units) and match tools/carto/halls.py.

const T := 48.0
const QUEST := "glass"

## Where the glass begins on the pipe, and the row it turns on; and the pipe's other end, where Ilvo blows.
const START := 8.6
const ROW := 11.0
const PIPE := 5.5
const TUB := [14.5, 9.1]    # spring water: near it your mana comes back faster
const TUB_FAR := 9.0        # squares
const TUB_MANA := 1.6       # times what you recover by yourself, added
const TRAY := [13.7, 11.9]  # the tray of ashes where the two finished pieces wait
const WINDOW := [9.5, 4.1] # upstairs: the stand by the window
const PLACE := 92.0         # how near it you can leave the glass (units)

## What each element does to hot glass, as it would (owner, 23 December: not everything has to work with everything): how much
## heat a second it gives (or, below 0, takes away), and how much of that reaches the parts beside. The glass loses heat by
## itself, so it is heat you need; what cools is only for when you have given too much. The rest do nothing to glass.
const HEAT := {
	"fire": [.95, .3], "lightning": [1.45, .1], "steam": [.7, .65],
	"water": [-.8, .3], "frost": [-1.5, .15], "wind": [-.45, .8],
}

## A piece of glass is -1 stone cold, 0 at its point, 1 running. OK: how far from it still blows.
const OK := .42
## Three times: where each part of the glass ends along it (0 to 1), how fast each drifts away by itself (a second), and
## how long it takes to blow, in seconds at its point. In the last the pipe changes pace: slow, your stream bites harder.
const ROUNDS := [
	{"ends": [1.0], "drift": [.24], "blow": 6.0},
	{"ends": [.36, 1.0], "drift": [.2, .14], "blow": 9.0},
	{"ends": [.28, .72, 1.0], "drift": [.17, .12, .17], "blow": 13.0, "pace": [3.0, 5.0]},
]
const PACES := [[.5, 1.5], [1.0, 1.0], [1.8, .7]]   # how fast it turns, and what your stream does then
const TURN := 2.6           # radians a second, at its usual pace
const TOUCH := 1.3          # seconds of your stream, at the end, for it to keep your element
const SPOILED := 1.6        # seconds before there is a new gather on the pipe
## Its outline as it grows: how long (squares), and half how wide along it, in as many points as it takes.
const SHAPES := [
	[.8, [.12, .15, .20, .27, .32, .36, .36, .30, .11]],
	[1.3, [.12, .14, .19, .30, .43, .52, .54, .46, .18]],
	[1.7, [.12, .14, .18, .33, .54, .65, .64, .50, .26]],
	[1.9, [.29, .28, .3, .25, .38, .52, .6, .64, .665, .665, .64, .6, .525, .43, .315, .31, .385]],      # (the finished glass's own outline)
]

const NEED := "A lantern's glass wants a steady breath of magic, held for as long as it takes. A blow is no use to me. You don't know how to channel yet, do you? The old teacher in your valley does, they say, and she only shows it to those who come back with a seal. Come and see me then."
const NEED_HEAT := "You can channel, good, that's half of it. The other half is heat, and you haven't any. Fire would do, or lightning, or steam. Glass doesn't care for the rest. Come back when you have one of the three."
const ASK := "You can channel? Good. Then you can breathe with me. I'm blowing the glass of a lantern, and it has to turn all the while at one heat, no more and no less. The furnace gives me too much or nothing. I need a hand that knows when to stop."
const TAKE := "I'll keep it warm"
const HOW := "How will I know?"
const TOLD := "By its colour. Dark red, it's going cold, and it cracks. Orange, there it is, and I blow. White, it runs onto the floor. Fire, lightning and steam warm it. If you overdo it, let it rest, or calm it with water, wind or frost, and mind the frost. The others do nothing to it: glass isn't a garden. And stay near that tub. It's spring water, you'll breathe better."
const TOUCH_ASK := "There it is, and it's nobody's yet. Now yes, anything you like: touch it with your magic, once. It keeps the last thing that touches it, and that's the light your lantern will give."
const WORKING := "Look at the colour, not at me."
const LIFT_ASK := "I always blow two, because one always breaks. Take one upstairs, to the window. In your hands, and gently: it hasn't finished being glass."
const DONE_ASK := "I've been up to look. {voice} Do you know what you did? You stopped in time, over and over. Nobody ever praises that, and it's the whole trade."
const LEARN := "Learn from him (channel mastery, +{xp} experience)"
const LEARNED := "Ilvo taught you to hold and to let go: your channel has grown."
const AFTER := ["It stays in the window until the Wheel has a lantern for it. Glass likes to wait.", "The upstairs room is yours to look at. One of everything I've made that didn't break."]
const COLD := "I've heard about you. Glass breaks by itself, I don't need help."
## What each element leaves in the glass.
const VOICE := {
	"fire": "Amber, like the last hour of the afternoon.", "water": "It has a tide in it. Look, it moves when you do.", "earth": "There's gold in it, in flecks. I didn't put it there.",
	"wind": "Full of bubbles, and every one of them is a breath of yours.", "lightning": "There's a branch inside, and it isn't a crack. I checked twice.", "steel": "Straight as a rule. I've never made a line that straight.",
	"frost": "Crackled all through and whole all the same.", "plant": "It has a vein. A green one. I'd water it, if I were you.", "steam": "Cloudy, like a window in winter. It makes you want to write your name on it.", "sand": "It remembers what it was. So do we all.",
}

const BARKS := {
	"start": ["There. Now follow it."], "good": ["There, hold it there...", "That's it, that's it..."], "cold": ["It's going cold!", "Quick, it'll crack!"], "hot": ["Enough, enough, it's running!", "Let go! It's too hot!"],
	"crack": ["Crack. It happens. Another gather!"], "run": ["And there it goes, all over the floor. Another gather!"], "form": ["Not a blow, a breath! Hold it!"],
	"next": ["Good. Now it has a neck. Mind the neck!", "Now the mouth. And the pipe won't keep still!"], "nothing": ["That does nothing to glass. Heat, I need heat!"], "cool": ["It has no heat to spare yet!"],
	"touch": ["Stop! That's it, don't warm it any more. Now touch it with whatever you like: it will keep it."],
	"done": ["Now let go. That's the hard part."], "run_": ["Don't run with it! Don't run!"], "drop": ["That was one. There's the other."], "drop_more": ["And that's why I've started blowing three."],
}
const TURNER := {"slow": "Slower now!", "even": "Even!", "fast": "Faster now!"}
const NIT := ["Ilvo pays me in marbles. And in coppers.", "I'm here until the lamps need lighting. Then I run.", "If you look through this one, everything is orange. Look!"]
const NIT_SWEEPS := ["(He sweeps harder, and doesn't look up.)"]
const HERE := "{key}  Leave it by the window"
const NOT_HERE := "Upstairs, by the window"

const NOW := {
	"on": "Keep the glass at its point with your stream while it turns: dark red wants heat, white has too much.",
	"touch": "Touch the glass with your magic, with the element you like: that will be its light.",
	"lift": "Take one of the two glasses from the tray, and up to the window.",
	"carry": "Up the stairs and to the window, gently.",
	"ready": "Your glass is in the window. Talk to Ilvo downstairs.",
}

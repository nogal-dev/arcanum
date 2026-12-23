class_name KilnData
## Madda's kilns and their commission, the nova's (docs/capital-hornos.md): three wood kilns that breathe each at its own
## pace, and a gust that has to reach all three at once. Places are in squares (48 units) of the workshops' zone; the
## pictures are drawn by tools/carto/kilns.py, whose places and sizes match these.

const T := 48.0
const QUEST := "kilns"

const YARD := [43.8, 65.0, 15.0, 17.2]          # where a nova sends its gust, and where the camera takes in the three
const MIDDLE := [50.9, 73.7]
const RADIUS := 1.65                             # a dome's
## The three: the dome, its mouth, and how far the gust still has to go from the mouth to the fire (the old one's long
## throat). go: where Madda stands to light it again. The three mouths look at the same place, and it is the one to find:
## as far from one dome as from the others.
const KILNS := [
	{"at": [46.4, 68.2], "mouth": [47.497, 69.69], "in": .2, "go": [48.71, 69.6]},
	{"at": [55.7, 70.8], "mouth": [53.989, 71.505], "in": .2, "go": [54.3, 72.95]},
	{"at": [50.9, 79.2], "mouth": [50.328, 75.191], "in": 2.4, "go": [51.75, 74.95]},
]
const HOLE := 15.0                               # of the crown, in units; and half a mouth, and how deep it is seen
const HALF := 15.5
const DEEP := 17.0
const GRATES := [32.0, 54.0, 80.0, 102.0]        # the old one's throat has grates: how far they are from its mouth
const MADDA := [54.8, 76.2]
const RACKS := [["rack0", 57.4, 74.55], ["rack1", 45.1, 75.98]]
const PALLET := [53.7, 77.5]
## The closed houses round the yard (they are part of the map's picture): the gust doesn't go through them.
const WALLS := [[36.0, 60.0, 8.1, 10.9], [36.0, 70.85, 12.1, 4.3], [48.85, 60.0, 7.3, 9.15], [58.85, 69.8, 11.2, 4.35]]

## The gust: how fast it goes along the ground (units a second), how far, and how much later than the first the last kiln may
## get it and still breathe with the others (seconds).
const PACE := 288.0
const FAR := 9.4 * 48.0
const TOL := .15

## A breath: how long, and which part of it is drawing in. What each kiln keeps of its own until they breathe together.
const BREATH := 4.0
const IN := .42
const OWN := [3.4, 4.5, 5.4]
const FIRST := [.1, .55, .8]
const LEEWAY := .06                              # a gust this early or late is still taken in

## The rounds: which kilns are lit. In the last one the fire goes up three colours, and on every breath out each mouth
## throws a tongue of flame this long (squares; the old one's are shorter, its throat eats them).
const ROUNDS := [[0, 1], [0, 1, 2], [0, 1, 2]]
const IDLE := .55
const LONG := [1.7, 3.5, 4.4, 5.0]
const OLD := [.95, 2.05, 2.9, 3.4]
const WIDE := 17.0
const PUSH := 430.0
const HOT := [["#b83a0c", "#f07c26"], ["#ec6512", "#ffae3e"], ["#ffc01c", "#fff18e"], ["#d8e6ff", "#ffffff"]]
const LIGHT := ["#ff7a2a", "#ff9038", "#ffc05a", "#ffe2b4"]      # what each throws on the ground
const FLAME := 130.0                             # your nova's own ring ends here in the yard while there is work, however grown: what goes on is the gust
const FINISH := 6.4                              # seconds from the third gust until the tiles are out

const STOKE := ["fire", "lightning", "steam", "wind"]
## The others, and what they do to a lit kiln.
const NOT := {"water": "out", "frost": "out", "earth": "choke", "sand": "choke", "plant": "burn", "steel": "clang"}
const TINT := {"water": "#7cc4f0", "frost": "#d6f2ff", "earth": "#8a6a48", "sand": "#d9bd84", "plant": "#7fb24e", "steel": "#c2c8d4"}

const NEED := "Three kilns, and I only have the one pair of lungs. What I'm missing is a breath that goes every way at once. The old teacher in your valley shows people something like that, she calls it a nova. Come back when you have it."
const NEED_STOKE := "A nova, good. Of what? No. Not on a lit kiln, unless you want to go home without eyebrows. I need something that feeds a fire: more fire, lightning, hot steam, or plain wind, like a bellows. Come back with one of those."
const ASK := "Hear them? A wood fire breathes. It draws air in at the mouth and the flame hides, it lets it out and the flame looks out. And mine breathe each at its own pace, so out of every batch one lot comes out raw, another comes out black, and the rest crack. I blow into one, I run to the next, and by the time I get to the third, the first has gone off on its own again. Now, if somebody blew into all three at once..."
const TAKE := "I'll blow into all of them"
const HOW := "What do I have to do?"
const TOLD := "Let your nova go here, in the yard. The flame ends two steps from you, but the air it pushes goes on along the ground, and the ash shows you where it is. A kiln starts its breath again when that air gets to its fire. So stand where it gets to all of them at the same time. Mind the old one, it has a long throat, and the air still has to go down it. And where you have already blown, there's a round patch without ash, so you won't try the same place twice."
const WORKING := ["Find the place where your breath gets to both of them at once.", "All three now. The old one has a long throat, so give it a start: get closer to its mouth.", "From that same place. Blow when they draw in, and get off the flames when they let it out."]
const DONE_ASK := "Tap one. Go on. Hear that? It rings. Three kilns, and not one cracked. {mark} They're going up on the canteen's roof this very afternoon, Hollis has been getting rain in the soup since autumn. Now come here. You let it go from wherever you happen to be standing. Don't. First you choose your ground, and then you breathe."
const LEARN := "Learn from Madda (nova mastery, +{xp} experience)"
const LEARNED := "Madda taught you to choose your ground: your nova has grown."
const AFTER := ["They still breathe together. Some nights I stand in the middle, just to listen.", "I haven't thrown a tile away since. I've had to buy a bigger cart.", "I've put a little clay bowl aside for you, for the day you want a light to live in it. It has been through all three."]
const PRACTISE := "I'd like to blow again"
const COLD := "I know who you are. These kilns burn clay, and that's all they're going to burn."
## What your nova left in the tiles.
const MARK := {
	"fire": "And look at that red, like an ember nobody has told to go out.", "lightning": "And that thread of light inside the glaze, I have no idea how you did that.",
	"steam": "And that pearl on them, like breath on a window.", "wind": "And they weigh nothing, as if they'd rather be birds.",
}

## Which kiln she means, as she calls them.
const NAMES := ["The left one", "The right one", "The old one"]
const BARKS := {
	"start": ["Two to begin with. I've let the old one go to sleep."], "practise": ["Blow all you like. They enjoy it."],
	"good": ["Listen to that! The two of them, like one!"], "good2": ["All three! All three at once! Remember where you're standing!"],
	"round": ["Now the old one as well. Long throat: the air has to go all the way down.", "Now the big fire. From the same place, and blow when they draw in!"],
	"late": ["{kiln}, late. Get closer to its mouth!"], "early": ["{kiln} got it first. Get further from it!"],
	"hint": ["If you ask me: twice as close to the old one's mouth as to the other two."],
	"when": ["Not now, they're letting it out! When they draw in!"], "up": ["That's it! Look at that colour!", "Yellow! One more like that!"], "done": ["White! They're white! Stand back!"],
	"singed": ["Off the flames! There, now you've cooled them down."],
	"water": ["You've put it out! You have put my kiln out!"], "frost": ["Ice! In a kiln! You've put it out!"], "earth": ["That's right, choke it. Let's see it breathe now."], "sand": ["Sand in its mouth. Would you like some?"],
	"plant": ["It burned on the way. What did you expect?"], "steel": ["Very nice, you've rung the door. Nobody's cold in there."], "relit": ["There. Lit again. Don't do that to me."],
}

const NOW := {
	"ready": "Three kilns of tiles, and not one cracked. Talk to Madda in the kilns' yard.",
	"rounds": ["In the kilns' yard, find a place where your nova's gust reaches both kilns at once.", "Find the place where the gust reaches the three kilns at once. The old one has a long throat.", "From that same place, blow each time the three kilns draw in, three times. Keep off their flames."],
}

## The canteen's roof, before and after: what Hollis says of it.
const LEAKS := "See that cloth up on the roof? Under it there's a hole, and under the hole there's my soup. Madda swears the tiles are nearly done. She's been swearing since autumn."
const DRY := "Not a drop in the soup since the new tiles went up. Some of the regulars say it has lost flavour."

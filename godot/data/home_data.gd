class_name HomeData
## The floors above the capital's houses (v0.114, docs/capital-acabado.md): who lives there and what they say the first time
## you go up, what there is to look at, your room at the inn, and the bell you can ring. How it works is in world/homes.gd.
## Translations: i18n/homes.csv.

const T := 48.0
const ZONES := ["capgate", "workshops"]
## Whose each house is. (The house against the hill is nobody's: it is a way through.)
const WHO := {"inn": "innkeep", "cloth": "tailor", "home": "lamplighter", "bell": "bell_ringer", "books": "bookseller", "baker": "town_baker", "herbs": "herbalist",
	"cutler": "cutler", "weaver": "weaver", "joiner": "joiner"}

## The first time you go up.
const WELCOME := {
	"inn": "The rooms are up there. The locked one is mine. Don't take it badly.",
	"cloth": "Up you go. Mind the wheel. It bites.",
	"home": "Go up, go up! You can see all my lamps from the roof.",
	"bell": "Mind your head up there. You'll want to pull the rope. Everybody does.",
	"books": "The ones upstairs aren't for sale. Not that anybody has asked.",
	"baker": "Quietly, please. The dough is asleep.",
	"herbs": "Don't touch the jars. The ones with a date on them.",
	"cutler": "That's my house. Look if you want, and keep what you think of it to yourself.",
	"weaver": "Go on up. If you sit down, take the chair by the stairs. The other one is somebody's.",
	"joiner": "Don't lean on the rail. I made it myself, but don't lean on it.",
}

## Why a stair is shut to you.
const SHUT := {
	"hostile": "They won't have you upstairs. Not with what is said about you.",
	"night": "They're asleep upstairs.",
	"chain": "Brother Aum has hung a chain across the stairs.",
}

const LOOK := "Press {key} to look"
## What there is to see, in squares of its house. text: [[condition, words], ...], the last that holds. (Conditions: core/rumours.gd.)
const LOOKS := [
	{"id": "guest", "house": "inn", "lv": 1, "at": [5.5, 1.6], "text": [["", "Two beds, both slept in. Somebody left in a hurry, and left one boot."]]},
	{"id": "wheel", "house": "cloth", "lv": 1, "at": [5, 4.6], "text": [["", "A spinning wheel, and behind it a wedding dress on a stand, with years of dust on its shoulders. She hasn't said whose it was."]]},
	{"id": "smallbed", "house": "home", "lv": 1, "at": [1.5, 4], "text": [["", "A small bed, made. Nobody has slept in it for a long time."],
		["nit:free|nit:held", "Nit's bed. There are four candle ends under the pillow, from the shortest to the longest."],
		["nit:accused", "A small bed, made. Wick makes it every morning all the same. Nit sleeps at the foundry."]]},
	{"id": "lamps", "house": "home", "lv": 1, "at": [2, .8], "text": [["", "From here you can count every lamp in the quarter. And the ones that are out."],
		["done:lamps", "From here you can count every lamp in the quarter. He still does, every night."]]},
	{"id": "desk", "house": "bell", "lv": 1, "at": [2.4, 5.2], "text": [["", "The book of the bell. \"One for the gate. Two for the market. Three for fire.\" There was a fourth line. Somebody has scraped it off with a knife."]]},
	{"id": "copies", "house": "books", "lv": 1, "at": [2.6, 2], "text": [["", "The same page, copied out four times. Each copy says something a little different."]]},
	{"id": "dough", "house": "baker", "lv": 1, "at": [1, 4.7], "text": [["", "The dough rises against the oven's chimney, under a cloth. It must be the warmest bed in the city."]]},
	{"id": "jars", "house": "herbs", "lv": 1, "at": [3.5, 4.5], "text": [["", "Six jars of water from the fountain, each with its date, one a week. The first one is clear. The last one isn't."]]},
	{"id": "stone", "house": "cutler", "lv": 1, "at": [5.1, 1], "text": [["", "She sharpens out here, facing the wall, and the sparks go over it."],
		["end:truth", "There's a round mark on the floor, where her grindstone was."]]},
	{"id": "sheets", "house": "cutler", "lv": 1, "at": [2.6, 5], "text": [["end:truth", "Everything is under sheets. She even folded the corners."]]},
	{"id": "chairs", "house": "weaver", "lv": 1, "at": [3.4, 2.1], "text": [["", "Two chairs, face to face. On one of them the cushion is still plump."],
		["mill", "Two chairs, face to face. The other one is Osanna's, on Sundays."],
		["end:osanna", "Two chairs, face to face. On Osanna's there is a ball of wool, so that nobody sits there."],
		["end:fix", "Two chairs, face to face, and crumbs under both. It must have been Sunday."],
		["end:truth", "She has turned her chair to the wall. Osanna's is where it always was."]]},
	{"id": "planks", "house": "joiner", "lv": 1, "at": [3.6, .8], "text": [["", "Planks laid out to dry, each with a year written on it. He doesn't touch one until it has seven."]]},
]

# ---------------------------------------------------------------- your room at the inn
## The inn's doors, in the order of its zone file, and what the two locked ones say.
const DOORS := {"hers": 2, "yours": 3}
const HERS := "Berta's room"
const KEPT := "The room over the fireplace. Berta keeps it for somebody."
const BED := [9, 9.6]
const SLEEP := "Press {key} to sleep until morning"
const AWAKE := "I've only just got up."
## What arrives for you once each work is done, on the mantelpiece: [quest, picture, place, words].
const KEEPS := [
	["lamps", "tin", [6.32, 7.12], "Wick's old match tin. There's one match in it, and a note: \"In case I'm ever not there.\""],
	["bell", "bell", [6.32, 7.46], "A bell the size of a thimble, cast from what was left in the crucible. Ottar's mark is inside, where nobody will see it."],
	["glass", "drop", [6.32, 7.8], "A drop of glass with a bubble in it. Ilvo says the bubble is a mistake. He sent it anyway."],
	["ram", "splinter", [6.32, 8.14], "A splinter of the Grandmother's head. Stane has carved the day on it."],
	["wire", "coil", [6.32, 8.48], "A coil of copper wire, so fine that I only see it when I move."],
	["kilns", "tile", [6.32, 8.82], "A tile as small as a coin, with Madda's thumb pressed into it."],
]

# ---------------------------------------------------------------- the bell
const BELL := [2.05, 3.0]          # where it hangs, in squares of the tower's top
const BELL_R := .78                # its mouth, in squares
const PULL := "Press {key} to take the rope"
const ROPE_NAME := "The bell of the market"
const OLD := "An old bell, cracked from the lip to the shoulder. The rope has four knots in it. Three are worn smooth. The fourth isn't."
const OLD_RING := "Pull the rope"
const OLD_SAY := "It sounds like a pan falling down a well."
const NEW := "The bell I got out of its clay. The rope is the old one, with its four knots. Three are worn smooth. The fourth isn't."
const NEW_SPENT := "The bell I got out of its clay. The rope has three knots in it. There were four."
const TIMES := ["Once", "Twice", "Three times", "Four times"]
const LEAVE := "Leave it"
const GAP := 1.5                   # seconds between strokes
## Seconds played the quarters go on talking about it, by strokes (0: nothing).
const TALKED := [0.0, 240.0, 240.0, 700.0, 1500.0]
## How long the chain hangs across the stairs after three strokes, and what they think of you for it in each quarter.
const CHAIN := 900.0
const FALSE_ALARM := 9.0
## After four: how long the lamps burn with your colour, seconds played.
const FOUR := 1200.0
## The scene, in seconds from the last stroke: the hush, the first lamp, the last one, and the end of it.
const STILL := 1.6
const FIRST := 3.4
const LAST := 15.5
const OVER := 19.0
const FAR := .36                   # how far the view pulls back
const FOUR_SAY := "Every lamp in the quarter. Nobody has gone near them."
const THREE_SAY := "Three is for fire. There is no fire."

## People come running with buckets: how many, how fast, how far from the tower they start, how long they look about.
const RUNNERS := 11
const RUN := 150.0
const FROM := [520.0, 900.0]
const STAND := 7.0
const RUNNER_LOOKS := ["runner1", "runner5", "runner4", "runner6", "runner2", "runner7", "runner3"]
const ALARM := ["Where's the fire?", "I can't see any smoke!", "Who rang three?", "There's no fire. There's a mage up there."]

## What anyone says as you go by, by strokes. {el}: the bell's element.
const SAID := {
	1: ["One bell. Are they closing the gate?", "One for the gate. At this hour?", "The new bell. It sounds of {el}."],
	2: ["Two bells. The market's been open since morning.", "Two for the market. Somebody's late.", "The new bell. It sounds of {el}."],
	3: ["I ran four streets with a full bucket.", "Three bells and no fire. Very funny.", "Next time it burns, half of us won't come."],
	4: ["Four. You heard it too, didn't you?", "The lamps came on by themselves. Nobody lit them.", "My grandmother used to say the city would answer. She never said what."],
}
## And what two of them say to each other.
const TALK := {
	1: [["One bell. Is the gate shutting?", "It's the new one. Somebody's trying it out."]],
	2: [["Two bells? Has the market closed?", "It's open. Somebody up there can't count."]],
	3: [["Where was the fire?", "There wasn't one. A mage thought it would be funny."], ["My mother fell on the stairs, running with a bucket.", "Is she all right?"]],
	4: [["Four strokes. I counted them.", "Nobody rings four. Nobody knows what it's for."], ["Who lit the lamps?", "Nobody. They came on one behind the other, right round the hill."]],
}

## Those who have something to say about it. chained: while the chain hangs. The rest, once each, after four strokes.
const CHAINED := "Three is for fire. Three is only for fire. People ran here with buckets in their slippers. You'll go up again when I say so."
const CRACKED := "That bell cracked the winter my master died. They say Ottar has a new one down in the workshops, and can't get it out of its clay."
const FOURTH := {
	"bell_ringer": "Four. My master made me swear I'd never ring it, and he couldn't tell me why. His master had done the same to him. What did you see from up there?",
	"bookseller": "Four strokes, and then the lamps. I went straight up to look at my half of the plan. Four red marks beside the tower. I'd always taken them for a stain.",
	"lamplighter": "All of them at once, in your colour, and I hadn't left my chair. Forty years with that ladder. Nobody ever told me I could just ring.",
	"master": "From this window I could see which lamp answered first, and which one after it. It was not the order of the streets. I would rather you told nobody that you noticed.",
	"warlock": "Four. We have waited a long time for somebody to do that without being asked. No, I won't explain it. Look at the city from above some day, and ask yourself who draws one round.",
}
## Sefa, once you have seen her jars.
const JARS := "You saw my jars. I took them to the Wheel, and they told me water is water. It comes up from somewhere, doesn't it? And something down there is getting into it."
## Berta, once your room is ready.
const ROOM := "The mage who gave us back the night! There's a room upstairs, over the fireplace, and it's yours. It will never cost you a coin. Things keep arriving for you, by the way. I put them on the mantelpiece."

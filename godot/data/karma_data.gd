class_name KarmaData
## The numbers of karma and reputation (v0.54.9, karma 0.1). Karma is what you are: one axis from -100 (dark) to
## +100 (light), moved only by what you do knowingly. Reputation is what people know: word of each deed starts where
## you did it and spreads along the roads, zone by zone, as you play.

const RANGE := 100.0

## Karma for solving a trouble, by fit.
const SOLVE := {"perfect": 6.0, "good": 4.0, "works": 2.0}
## Karma lost per point of harm done knowingly (the field notes already said what that element does), and its cap per trouble.
const KNOWING_HARM := .25
const KNOWING_CAP := 12.0
## Burning it to the ground on purpose.
const RAZED := 15.0

## Light teaches the helping: solving a trouble gives this much more mastery at full light.
const LIGHT_SOLVE := .5
## Darkness teaches the harm: each point of harm done knowingly gives this much mastery in that element at full darkness.
const DARK_HARM := .6

## Word of a deed: how strong it starts where it happened.
const WORD_SOLVE := {"perfect": 20.0, "good": 15.0, "works": 10.0}
const WORD_PER_KARMA := 2.0
const WORD_RAZED := 40.0
## Word travels the roads the way people do, by cart and on foot: days per road, so a rumour takes a night or two,
## or more, to reach the next place. Until day and night exist, a day is DAY seconds of play.
const DAY := 1200.0
## Days for word to cross one road, unless ROADS says otherwise for that pair of zones (either order).
const ROAD_DAYS := 1.5
const ROADS := {}
## The graver the deed, the faster it travels: a deed of GRAVE strength goes twice as fast, a small one a little slower.
const GRAVE := 40.0
const SPEED := [.75, 2.0]
## Word doesn't arrive all at once: the first travellers bring it over this part of a day.
const ARRIVING := .5
## How much of it is left after each road.
const FALLOFF := .7

## What you are, from light to dark: [lowest karma, name, what it means].
const BANDS := [
	[60.0, "Radiant", "Light runs through your magic. Healing and helping come easily to you."],
	[20.0, "Bright", "You lean toward the light. People's thanks follow you."],
	[-20.0, "Balanced", "Neither light nor darkness has claimed you yet."],
	[-60.0, "Shadowed", "Darkness has started to answer you. Harm teaches you more than it should."],
	[-1000.0, "Dark", "Darkness runs through your magic. What you ruin, you learn from."],
]

## What a place thinks of you, from what it knows: [lowest standing (good word minus bad), id, name].
## Good word in stages too: they greet and thank you; then they remember you, and now and then someone gives you something
## for the road; then you are famous, known even in places you have never been, because the word got there first.
const STAGES := [
	[60.0, "famous", "You are famous here"],
	[30.0, "remembered", "They remember you"],
	[10.0, "greeted", "They greet you"],
	[-10.0, "unknown", "They don't know you"],
	[-35.0, "cold", "They keep away from you"],
	[-70.0, "guards", "The guards are after you"],
	[-1e9, "alarm", "They raise the alarm when you come"],
]

## What people say once word reaches them (any villager with idle lines).
const LINES := {
	"famous": ["You're the mage everyone talks about on the roads! It's an honour.", "The famous mage who goes about helping people! Here, of all places!"],
	"remembered": ["Folk still talk about what you did for us. Thank you, mage.", "You again! Every time you come by, things go better."],
	"greeted": ["Ah, the helpful mage. Good to see you.", "Good day, mage. Thank you for your help."],
	"cold": ["I've heard what you did. Keep walking.", "I've nothing to say to you, mage.", "Go and bother someone else."],
	"guards": ["Stay away from me! Guards!", "You're not welcome here. Harl! Harl, it's that mage!"],
	"alarm": ["Get inside, everyone! It's the mage!", "Lock the doors! It's that one!"],
}
const GUARD_LINES := {
	"cold": ["I'm keeping an eye on you, mage. One step wrong.", "Word's come about you. Behave yourself here."],
	"guards": ["You. Out of this village, now, before I make you.", "I know what you've done. Leave, or I'll call the others."],
	"alarm": ["That's the one! To arms!", "Ring the bell! The mage is back!"],
}
## Once they remember you, now and then someone gives you something for the road: a hot meal, rest at the inn.
## GIFT_REST seconds of rested time (double mastery and experience), at most once a day from each person.
const GIFT_CHANCE := .25
const GIFT_REST := 300.0
const GIFT_LINES := ["Here, take this for the road. A hot meal, on me.", "You'll eat with us tonight, I insist. You've earned it."]
const TOBIN_COLD := "I've heard what you've been doing out there. I have no work for the likes of you."
const MAREN_COLD := "Magic is a gift, and you have been using it to ruin people's lives. Find another teacher."
const GUARD := "harl"

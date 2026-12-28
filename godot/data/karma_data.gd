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
## or more, to reach the next place. A day is DAY seconds of play, from one sunrise to the next (v0.172: twice what it was).
const DAY := DaytimeData.DAY
## Days for word to cross one road, unless ROADS says otherwise for that pair of zones (either order).
const ROAD_DAYS := .75
const ROADS := {}
## The graver the deed, the faster it travels: a deed of GRAVE strength goes twice as fast, a small one a little slower.
const GRAVE := 40.0
const SPEED := [.75, 2.0]
## Word doesn't arrive all at once: the first travellers bring it over this part of a day.
const ARRIVING := .25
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

## Who a deed touched, and whom each place belongs to (a zone's "faction", FOLK when it has none). What a place
## thinks of a deed depends on whom it was done to: to its own people or friends it counts as it is; to its enemies,
## harm pleases and help makes it wary; to anyone else it only adds fame. Relations: {faction: {other: weight}},
## 1 a friend, -1 an enemy, missing 0; a faction is always its own friend. For now there is only the folk of the roads.
const FOLK := "roads"
const FACTIONS := {"roads": {"outlaws": -.5}, "outlaws": {"roads": -.5}}

## What a place knows of you: fame (how much word has reached it, good and bad together) and opinion (what it thinks
## of it, from -1 to +1: the good share minus the bad). Good and bad never cancel out: knowing both is being wary.
const FAME := [
	[60.0, "famous", "Famous"],
	[25.0, "known", "Known"],
	[8.0, "heard", "Heard of"],
	[0.0, "unknown", "Unknown"],
]
const OPINION := [
	[.4, "liked", "Well liked"],
	[-.4, "wary", "Wary"],
	[-1e9, "hated", "Hated"],
]
## What a place does, from both: GRID[fame][opinion] = [id, what it means]; unknown has one answer.
const UNKNOWN := ["unknown", "They don't know you"]
const GRID := {
	"heard": {"liked": ["greeted", "They greet you"], "wary": ["eyed", "They eye you warily"], "hated": ["cold", "They keep away from you"]},
	"known": {"liked": ["remembered", "They remember you"], "wary": ["watched", "They keep an eye on you"], "hated": ["guards", "The guards are after you"]},
	"famous": {"liked": ["famous", "You are famous here"], "wary": ["feared", "They fear you and need you"], "hated": ["alarm", "They raise the alarm when you come"]},
}
## Places that turn you away.
const HOSTILE := ["cold", "guards", "alarm"]

## What people say once word reaches them (any villager with idle lines).
const LINES := {
	"famous": ["You're the mage everyone talks about on the roads! It's an honour.", "The famous mage who goes about helping people! Here, of all places!"],
	"eyed": ["So you're the mage. I've heard good things, and bad ones.", "Pell says you saved him. Others say otherwise."],
	"watched": ["We know what you can do, mage. Both ways.", "Help us or burn us, which is it today?"],
	"feared": ["We need you, mage. Gods help us, we need you.", "Everyone knows your name. Nobody knows what you'll do next."],
	"remembered": ["Folk still talk about what you did for us. Thank you, mage.", "You again! Every time you come by, things go better."],
	"greeted": ["Ah, the helpful mage. Good to see you.", "Good day, mage. Thank you for your help."],
	"cold": ["I've heard what you did. Keep walking.", "I've nothing to say to you, mage.", "Go and bother someone else."],
	"guards": ["Stay away from me! Guards!", "You're not welcome here. Harl! Harl, it's that mage!"],
	"alarm": ["Get inside, everyone! It's the mage!", "Lock the doors! It's that one!"],
}
const GUARD_LINES := {
	"eyed": ["I've heard both stories about you. Don't make me pick one."],
	"watched": ["I've heard both stories about you. Don't make me pick one."],
	"feared": ["I'd rather have you with us than against us. Remember that."],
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
const TOBIN_WARY := "I've work, if you can be trusted with it. Can you?"
const MAREN_WARY := "Magic can mend or ruin. I'll teach you, and hope you choose well."
const WARY := ["eyed", "watched", "feared"]
const GUARD := "harl"

## How villagers carry themselves, by what their place thinks of you (v0.63.1). They have no walking poses yet, so they
## slide. Distances in pixels, speeds in pixels a second.
const NEAR := 260.0  # they notice you
const WATCH := 500.0  # watching you: they follow you with their eyes from further away
const STEP := 26.0
const SLIDE := 70.0
const RUN := 260.0
## A short word over their head as you come near, at most once every BARK_GAP seconds each, for BARK_SECS.
const BARK_GAP := 30.0
const BARK_SECS := 2.5
const BARKS := {
	"liked": ["Good day, mage!", "It's the mage!"],
	"famous": ["Look, everyone, it's the mage!", "You came back!"],
	"wary": ["Hm.", "Keep an eye on that one."],
	"hated": ["Not you again.", "…"],
}
## The alarm: the bell rings from the Hall of the Seven and everyone runs indoors, through their own door.
const ALARM := "The bell rings: everyone indoors!"
const ALARM_RUN := ["Inside, quick!", "Lock the door!"]
const BELL := [1968, 620]
const BELL_AFTER := 2.5
const HOMES := {"tobin": [1968, 482], "maren": [1968, 482], "ysolde": [1656, 1392], "bram": [1656, 1392], "pell": [485, 1600]}
## The guards (v0.64.1): where they are after you, the guard comes to you and warns you once; stay GUARD_GRACE
## seconds more, or cast a spell, and he walks you out by the nearest way, and the place won't let you in for a day.
## (After ESCORT_LONG seconds on the way he simply puts you out.)
const GUARD_GRACE := 20.0
const ESCORT_LONG := 25.0
const GUARD_WARN := "Last warning, mage. Turn round and walk."
const GUARD_ESCORT := "That's it. You're leaving."
const ESCORT_TOAST := "{name} walks you out of {place}. You can't come back until tomorrow."
const BARRED := "They won't let you into {place} until tomorrow."

## Infamous where there are no guards: they flee when you come this near and leave a bundle where they stood.
const FLEE := 400.0
const FLEE_LINE := "Take it and go!"
const BUNDLE := "An abandoned bundle"
const BUNDLE_TOAST := "{name} left you something so that you go: double mastery and experience for {m} minutes."

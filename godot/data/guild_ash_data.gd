class_name AshData
## The dark guild (v0.67): the Circle of Ash, in the catacombs under the ruined keep on Gallows Crag, a hidden zone south
## of Saltmarsh. The mirror of the Sunward Order (GuildData, same names for the same things): the tower is climbed and
## seen from afar, the catacombs go down and are found. Its people from the Cartographer v927+ (tools/carto/people.cjs ...
## ash). Like the Order, a base for now: places, ranks and contracts will grow with the world.

const ID := "ash"
const NAME := "The Circle of Ash"
## Dark karma counts here: a rank's karma is how far below zero you are (SIGN -1).
const SIGN := -1
## Karma needed to be taken in (KarmaData's "Shadowed"), and over which the Circle is cold with you ("Bright").
const JOIN_AT := -20.0
const COLD_AT := 20.0
## The sprite ending for its cloaks ("-ash1" to "-ash3"), from the Cartographer when they come.
const CLOAK_ID := "ash"
## The zone, and the key of the hidden way in from Saltmarsh (Save.d.ways): known from the Contact's letter, or from a
## cultist you spared.
const ZONE := "gallows"
const WAY := "gallows"
## The keep's site in the zone's layout; the reeds (Cartographer v940) on the way, in Saltmarsh, just short of the exit.
const SITE := "keep"
const REEDS_ZONE := "marsh"
const REEDS_AT := [864, 8925]

## The ranks: the deepest floor each opens (0 the ossuary, 1 the hall of rites, 2 the sanctum), and what it takes.
const RANKS := [
	{"name": "Initiate", "floor": 1, "contracts": 0, "karma": -20.0},
	{"name": "Adept", "floor": 2, "contracts": 2, "karma": -35.0},
	{"name": "Lord or Lady of Ash", "floor": 2, "contracts": 3, "karma": -60.0},
]
## Who takes you in, and who gives the Circle's contracts (WorldData.QUESTS with "contract": true and this giver).
const PORTER := "contact"
const GIVER := "warlock"
## Karma for each contract done (harm done on purpose), on top of its experience.
const CONTRACT_KARMA := -2.0
## The rival camp (a_debt): the outlaws of this camp owe the Circle. Break it and finish its chief.
const DEBT_CAMP := "quarry"
## A place that fears you (a_fear): these stages of its view of you count (KarmaData.GRID).
const FEAR := ["feared", "alarm"]

## Who lives in the catacombs (the ids are their spots in the Cartographer's layout, when it comes).
const PEOPLE := ["contact", "dark_apprentice", "necromancer", "warlock", "blood_sorcerer", "illusionist", "summoner", "archmage", "blade"]

## The Contact finds you out in the world once your karma is dark enough, and leaves you a letter (once).
const LETTER := "A stranger in a wide hat falls into step beside you. \"People are starting to fear your name. Good. There are others like you. South of Saltmarsh, past the reeds, there is a way only those who know it can see.\" A sealed letter is in your hand, and the stranger is gone."
const LETTER_TAKE := "Take the letter"
const WAY_FOUND := "You know the hidden way south of Saltmarsh."
## A cultist you spared tells you where they come from.
const CULTIST_HINT := "You let me live? Then hear this: south of the reeds there is a way. The Circle waits at the end of it."

## The Contact, in the ossuary: the Circle's doorkeeper.
const PORTER_OPEN := "Lost? This is no place for the curious. Come back when your name makes people lock their doors."
const PORTER_ASK := "So you found the way. The Circle has watched what you do, and it likes it. Will you join the Circle of Ash?"
const PORTER_COLD := "You stink of the light. Turn around while you still can."
const PORTER_BACK := "Back again, {rank}. The dead keep your place."
const JOIN := "Join the Circle"
const NOT_YET := "Not yet"
const JOINED := "You joined the Circle of Ash as an Initiate. The hall of rites, below, is open to you."

## The Warlock and the contracts.
const WORK := "The Circle doesn't pay for prayers. It pays for results. Here is work."
const WORK_NONE := "Nothing for now. Go and make some noise; work finds those who are feared."
const WORK_DONE := "Done, and done well. The Circle remembers who is useful."
const DEBT_FAIL := "The Circle wanted this one dead. It won't count."
const NOT_MEMBER := "I don't give work to strangers. Speak to the Contact first."

## Rising in rank.
const RANK_UP := "You've made yourself useful. From today you are an {rank}. The sanctum is open to you."
const RANK_MASTER := "From today you are a Lord or Lady of Ash. The Archmage will see you in the sanctum."
const GM_FIRST := "So you are what they whisper about. Power is not given, it is taken. You have taken well."
const GM := "archmage"

## The cloak, taken while your karma has risen above the Circle's (JOIN_AT), given back when it falls again.
const CLOAK_TAKEN := "You've gone soft. Leave the cloak here until you remember who you are."
const CLOAK_BACK := "The Circle gives you back your cloak."
const CLOAK := "The Circle's cloak"
const CLOAK_KEPT := "The Circle keeps it while your karma is above -20."

## Going deeper than you may.
const STAIRS_SHUT := "The Contact bars the stairs: below is for the Circle."
const STAIRS_RANK := "The deeper halls are for those of higher rank in the Circle."

## One guild at a time: what each says to a member of the other, and leaving your own.
const OTHER := "You wear the Order's colours. Take them off for good, and then we can talk."
const LEAVE := "Leave the Circle"
const LEAVE_ASK := "Leave? The Circle lets you go, once. You will lose your rank and your cloak. Are you sure?"
const LEAVE_YES := "Yes, I'm leaving"
const LEFT := "You left the Circle of Ash."

## What the others say (one line each for now).
const LINES := {
	"dark_apprentice": "Don't look at me like that. Everyone starts somewhere. I started here.",
	"necromancer": "The dead are patient. They tell you everything, if you know how to ask.",
	"blood_sorcerer": "Every spell costs something. I just choose who pays.",
	"illusionist": "Was I here a moment ago? Are you sure?",
	"summoner": "The Circle has many friends. Most of them were never born.",
	"archmage": "Light and dark both burn. Only one of them admits it.",
	"blade": "Walk carefully. The Circle has long memories and short tempers.",
}

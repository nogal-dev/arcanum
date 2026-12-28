class_name PurseData
## Money (0.1): what it is called, where it comes from and what it buys. How it works is in core/purse.gd.
##
## The rules (owner, 25 and 26 December): amounts are fixed, never at random. Creatures carry no money, unless theirs is a kind
## that steals or likes what shines (goblins one day; the hawks' nest now). Money never buys damage, mastery or runes. A new
## quest pays with a row in PAY, and a new chest is a row in CHESTS; nothing else has to be touched.

## What the coin is called. Provisional (the owner may change it): it is written here and nowhere else.
const ONE := "1 crown"
const MANY := "{n} crowns"
const COIN := "#ffcf5a"

const PAID := "Paid: {c}."
const FOUND := "Found: {c}."
const NOW := "You have {c}."

## What each quest pays when it is done; by how it ended, for those that end in several ways ("": any other).
const PAY := {
	"q1": 20, "q2": 40, "q3": 60, "q4": 100,
	"badge": 30, "lamps": 100, "bell": 60, "glass": 60, "ram": 60, "wire": 60, "kilns": 60, "hush": 100,
	"c_rope": 50, "c_pack": 50, "c_page": 50, "a_ashes": 70, "a_debt": 70, "a_fear": 70,
	# the quarry has little to pay with until it cuts stone again; Rook's friends have more
	"mouths": 20, "door": {"": 40, "deal": 150}, "pile": 100, "three": 100, "sill": 120,
	"sinking": 50, "reeds": 50, "witch": 60, "beacon": {"": 80, "sold": 0, "lost": 0}, "knell": 60, "surge": 90, "hermit": 70, "flow": {"": 20, "razed": 0}, "herd": {"": 30, "joss": 0}, "spout": 40, "mirror": 30, "kite": 30, "sled": 0, "nest": {"": 60, "sold": 150}, "storm": {"": 80, "late": 0}, "smoke": 45, "drop": {"": 40, "dead": 0}, "first": {"": 50, "dead": 0}, "missing": {"": 60, "dead": 20, "sold": 0, "let": 0, "late": 0}, "props": {"": 40, "part": 25}, "wallwork": 40, "pasture": 40, "spill": {"": 90, "gone": 0}, "wheel": 100,      # (the crew's pay, in the box behind the anchor)
}

## What those you got out of trouble offer you, once, the next time you talk. You can say no.
const THANKS := {
	"farmfire": [20, "It isn't much. But there's a roof over it, and that's your doing. Take it."],
	"cartmud": [30, "Salt pays badly, and late. But it pays. This is yours."],
	"dryfield": [10, "Ten. It's what the first sack brought. Please."],
	"frozenwell": [20, "We passed a hat round the well. Don't count it in front of them."],
	"fogroad": [40, "I had this put by for new mirrors. The hawks can wait."],
}
const TAKE := "Take it ({c})"
const REFUSE := "Keep it. You need it more"
const REFUSED := "They won't forget that."
const REFUSE_KARMA := 1.5
const REFUSE_WORD := 5.0

## Chests with money in them. look: "chest", "bag" or "nest". when: a rumour's condition that has to hold for it to be there;
## camp: there once that camp is broken (at: in squares of its scene). The rest, in game units.
const CHESTS := [
	{"id": "river", "zone": "rime", "x": 4138, "y": 3965, "coins": 80, "look": "chest", "when": "rime:ice"},       # Halvard's savings, under the foot of the wall (v0.167)
	{"id": "rock", "zone": "rise", "x": 600, "y": 1752, "coins": 50, "look": "chest"},        # what somebody left on the flat rock
	{"id": "nest", "zone": "crag", "x": 4310, "y": 2640, "coins": 50, "look": "nest"},        # what the hawks take, on a crag nobody can walk to (v0.148)
	{"id": "carter", "zone": "crag", "x": 4925, "y": 210, "coins": 90, "look": "chest", "when": "gale:snow"},      # the other half of what he was owed
	{"id": "lookout", "zone": "gallows", "x": 600, "y": 1080, "coins": 40, "look": "chest"},
	{"id": "ashen", "zone": "cinder", "x": 8960, "y": 600, "coins": 25, "look": "bag"},      # a road that goes nowhere any more
	{"id": "hanged", "zone": "gallows", "x": 2560, "y": 1980, "coins": 30, "look": "bag"},
	{"id": "pines", "zone": "rise", "x": 2690, "y": 2075, "coins": 20, "look": "bag"},
	{"id": "forge_m", "zone": "forgeboss", "x": 1056, "y": 1250, "coins": 60, "look": "chest", "when": "seal:embers"},
	{"id": "spire_m", "zone": "spireboss", "x": 2475, "y": 2600, "coins": 60, "look": "chest", "when": "seal:gales"},
	{"id": "deep_m", "zone": "deepboss", "x": 1104, "y": 1560, "coins": 60, "look": "chest", "when": "seal:stone"},
	{"id": "archive_m", "zone": "archiveboss", "x": 1056, "y": 1300, "coins": 60, "look": "chest", "when": "seal:tides"},
	{"id": "camp_quarry", "zone": "quarry", "camp": true, "at": [6.9, 6.9], "coins": 40, "look": "chest"},
	{"id": "camp_marsh", "zone": "marsh", "camp": true, "at": [6.9, 3.1], "coins": 40, "look": "chest"},
]
const OPEN := {"chest": "Press {key} to open", "bag": "Press {key} to pick it up", "nest": "Press {key} to look inside"}

# ---------------------------------------------------------------- potions

## Fixed amounts, so that one bought in a village isn't enough for ever. life: over secs. The best you carry goes first.
## One more kind is meant to come, from a real alchemist, far away: 180 in 1.5 seconds, 100 mana, 80 crowns.
const POTIONS := {
	"watered": {"life": 25.0, "secs": 5.0, "mana": 20.0, "price": 10, "names": {"life": "Watered health potion", "mana": "Watered mana potion"}},
	"ash": {"life": 25.0, "secs": 5.0, "mana": 20.0, "price": 10, "names": {"life": "The Circle's health potion", "mana": "The Circle's mana potion"}},
	"herbal": {"life": 80.0, "secs": 3.0, "mana": 50.0, "price": 30, "names": {"life": "Herbalist's health potion", "mana": "Herbalist's mana potion"}},
}
const TINT := {"life": "#e0465a", "mana": "#4a8cf0"}
const CARRY := 3              # of each, whatever their kind
## The flask (v0.169): once you have it, one more of each.
const FLASK := "Flask with two bellies: one more potion of each kind"
const FLASK_SAID := "My mother's. One belly for the red and one for the blue, and don't mix them. I did, once."
const WAIT := 10.0            # between one drink and the next, shared
const FULL := {"life": "You can't carry any more health potions.", "mana": "You can't carry any more mana potions."}
const NO_NEED := {"life": "You aren't hurt.", "mana": "Your mana is full."}
const NONE := {"life": "You have no health potions.", "mana": "You have no mana potions."}
const CARRIED := "Potions: {a} of health, {b} of mana."

# ---------------------------------------------------------------- who sells

## goods: kinds of potion. stock: how many they have at most, of both together; they get more once a day of play (none: as many
## as you like). things: artifacts, with their price. Whoever fears you sells you nothing; where you are liked, it is cheaper.
const SELLERS := {
	"ysolde": {"goods": ["watered"], "stock": 3, "say": "Odo leaves me a few when he passes. Don't ask me how much of it is water.",
		"out": "None left. When the caravan comes through again, I'll have more."},
	"herbalist": {"goods": ["herbal"], "flask": 250, "say": "I make these myself, and I sleep well at night. What do you need?"},
	"blood_sorcerer": {"goods": ["ash"], "stock": 3, "say": "It works. Don't ask what the red is.", "out": "Gone. These things take time, and somebody's patience."},
	# (only at night, behind the store: v0.172)
	"fence": {"goods": ["herbal"], "stock": 2, "price": 1.5, "say": "They fell off a cart. Carts do that. It's more than in the capital, and the capital is a long way off.",
		"out": "That was all that fell. Come back tomorrow night, carts being what they are."},
	"tailor": {"goods": [], "things": {"soles": 300}, "say": "Felt, three layers, to stitch on under your boots. A gentleman ordered them and never came back for them. He was a very quiet gentleman.",
		"out": "The felt ones? You have them. I only made the one pair."},
}
const LIKED := .8
const SHUT := ["feared"]      # and wherever Karma.hostile
## Odo's caravan is where Ysolde's come from: what became of it in the fog (its trouble, saved or lost).
const ODO := "fogroad"
const ODO_SAVED := {"stock": 5, "price": .8, "say": "Odo sends these, and he says to charge you less. He still talks about the fog."}
const ODO_LOST := {"stock": 2, "say": "Hardly any get here now. Odo's caravan isn't what it was."}

const ASK := "What do you sell?"
const LINE := "{name} · {c}"
const LEFT := "({n} left)"
const NO_MONEY := "That isn't enough, I'm afraid."
const DONE := "That's all"
const BOUGHT := "Anything else?"

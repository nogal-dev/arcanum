class_name TreasureData
## Treasures (v0.167, docs/tesoros.md): things you find that are neither gold, nor potion, nor artifact. You sell them or keep them, and nothing here
## says what they are for. looks: what you see. later: [a rumour's condition, what you have found out], written under it once it holds. buy: who gives
## money for it and how much, with what they say; whoever buys and isn't there says no in their own way.

const TITLE := "Treasures"
const HINT := "Things you have found. They do nothing for you."
const NONE := "You haven't found anything worth keeping yet."
const FOUND := "{name}. It is with your treasures, in the book."
const BACK := 1.25                    # what it costs to have it back
const STAYS := 2.0                    # days a buyer still has it

const ITEMS := {
	"knife": {"name": "A rusty pocket knife", "c": "#c08a5a", "from": "Stuck in the big tree of the glass wood, at Rimewater.",
		"looks": "The handle is of horn, with a letter burnt into it: E. There is still bark in the hinge.",
		"later": [["rime:knife", "It is Eskil's. Yrsa borrowed it the morning of the water."]],
		"buy": {"odo": [2, "That? Two crowns, and I'm doing you a favour. The blade's more rust than knife."], "weigher": [2, "It weighs what it weighs. Two crowns, for the horn."], "fence": [1, "One. I'd be ashamed to be seen with it, and nobody sees me."]}},
	"whistle": {"name": "A bone whistle", "c": "#e8dcc0", "from": "Hung from a giant's pick, in the frozen waterfall of Rimewater.",
		"looks": "The length of your arm, and made from a single bone. You have to use both cheeks. It gives a note so low that you feel it in your teeth before you hear it.",
		"later": [],
		"buy": {"odo": [40, "Forty. ... What animal is that from? No, don't tell me. I sleep out in the open."], "weigher": [60, "Sixty. I have weighed ivory, and I have weighed whale. This is neither. Where did you say you'd found it?"], "fence": [30, "Thirty, and I don't ask. If you want to be asked, go to the capital."]}},
	"letter": {"name": "A letter from Halvard", "c": "#e9dfc6", "from": "With some savings, under the wall of ice at Rimewater.",
		"looks": "\"Hala: this is for the capital. A year's lodging, and the school for your magic. Don't thank me and don't argue. I'm telling you at supper on Sunday, and I want to see your face. Your father.\"",
		"later": [["rime:halla", "It is for Halla. The water came before Sunday."]],
		"buy": {}},
	"splinter": {"name": "A splinter of ice that beats", "c": "#9fe6ff", "from": "Out of the chest of the one that beat, in Rimewater.",
		"looks": "The size of your hand, blue, and it doesn't melt. Every six seconds it gives a small knock, like somebody at a door who doesn't want to be a nuisance.", "later": [],
		"buy": {"weigher": [35, "Thirty-five. It moved on the scales. I'd rather it hadn't."], "fence": [20, "Twenty. Does it do that all night?"]}},
}
const BUYS := {"odo": "Would you buy something I've found?", "weigher": "What would you give me for this?", "fence": "I have something to sell"}
const NO := {"odo": "I can't sell that to anybody. Keep it.", "weigher": "Paper weighs nothing. That stays with you.", "fence": "That has a name on it. I don't touch names."}
const WHICH := {"odo": "Let's see what you've got.", "weigher": "On the scales. One thing at a time.", "fence": "Quick, and keep it low."}
const SELL := "Sell it ({c})"
const KEEP := "No, I'll keep it."
const SOLD := {"odo": "Done. It's with the mirrors.", "weigher": "Written down. If you think better of it, come back soon. I don't keep things.", "fence": "What thing? I didn't see any thing."}
const WANT := "I want it back: {name} ({c})"
const HERE := {"odo": "Changed your mind? It happens to me with half the cart.", "weigher": "I had it wrapped already. The wrapping is what you're paying for.", "fence": "You're lucky it hasn't been lost again."}
const POOR := "That isn't enough, I'm afraid."

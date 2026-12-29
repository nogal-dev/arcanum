class_name EscortWords
## What is said on the road with a cart (v0.174; the game is world/escort.gd). The papers themselves are in AdventurerWords.

const WHO := {      # (AdventurerData.OUTSIDE)
	"bertil": {"id": "bertil", "name": "Bertil", "role": "Miller", "c": "#e0d8c4", "portrait": "bertil", "x": 0, "y": 0},
	"hazel": {"id": "hazel", "name": "Hazel", "role": "Sells oil", "c": "#e0a070", "portrait": "hazel", "x": 0, "y": 0},
	"tobbe": {"id": "tobbe", "name": "Tobbe", "role": "Draper", "c": "#d08090", "portrait": "tobbe", "x": 0, "y": 0},
}
const MEET := {
	"bertil": "From the guild? Good. They come out of the rocks, take a sack and run. They don't eat it. They roll in it. If you hit one it lets go, and if you don't, I bake with what's left.",
	"hazel": "Six barrels of oil and I'm the one sitting in front. The lizards spit. If one catches, you have a few breaths before the next one does: water, frost or sand, or you pull it off the cart with your hands. And mind your own fire.",
	"tobbe": "I sell in the travellers' field, when there's anything left to sell. Each gust takes me a bolt. I can't stop, or it takes them all, so I drive and you run.",
	"calm": "The wind has gone, and I thought: at last. It turns out the hawks were only waiting for it to stop. They like the red ones best.",
}
const LESS := {      # (you left them on the road, and they came back)
	"bertil": "I turned round. A cart of flour and nobody beside it is a present. There are {n} left. Shall we try again?",
	"hazel": "I looked round and there was nobody, so I came back. {n} barrels. Are you staying this time?",
	"tobbe": "You went off. I went back. I have {n} left, and I know every one of them by name.",
}
const GO := "Let's go"
const SAY := {
	"bertil": {"go": ["Gee up. No, up. That way."], "wait": ["I'm not going on without you!", "Hey! I'm here!"], "stop": ["Whoa. There they are."], "took": ["My sack!", "There goes another!"],
		"back": ["That one's lighter. Never mind."], "lost": ["That one's gone. They'll be white to the ears."], "end": ["There. Smell that? That's the row, with bread in the oven."], "none": ["An empty cart. I could have done that by myself."]},
	"hazel": {"go": ["Slowly. We don't want them knocking."], "wait": ["I'm not moving with this lot and nobody near!", "Where are you going?!"], "stop": ["Lizards. Don't let them get near the barrels."], "took": ["It's caught! It's caught!", "Fire! Behind me!"],
		"back": ["Out. Good. Don't tell me how close it was."], "lost": ["There goes that one. I felt it in my hat."], "end": ["We're here, and so are my eyebrows. That's Tansy's fire over there."], "none": ["Well. They'll have seen us coming, at least."]},
	"tobbe": {"go": ["Hold on to your hat. I hold on to mine."], "wait": ["Don't leave me up here with the wind!", "I'm waiting!"], "stop": ["Hawks!"], "took": ["The red one! No, the other one!", "It's off! Over there!"],
		"back": ["A bit of mud. I'll sell it as brown."], "lost": ["Goodbye. I'd had that one two years."], "end": ["My pitch. Look at it. Nobody here yet, which means nobody has better cloth."], "none": ["I'll sell the cart. It's a good cart."]},
}
const P := {"cart": "[{key}] Talk to {name}", "burn": "[{key}] Pull it off the cart"}
const DONE := "{n} of six got there. Odile will pay you."
const NOTHING := "Nothing got there."
const PICKED := "Take it back to the cart"
const COLD := "Six bolts, good ones, to my pitch in the travellers' field. There's no wind left to blame. Now it's the hawks, and they like the red ones best."

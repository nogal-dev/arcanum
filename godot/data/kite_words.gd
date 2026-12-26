class_name KiteWords
## What is said in La Calma and in "The kite" (v0.144).

const STEPS := {
	"asked": "Wren has a kite and a ball of string, on the far side of the chasm. When it blows, the kite comes over: get under it and catch the string.",
	"held": "You have the string. Tie it to the old post.",
	"rope": "Pull the rope over with the string, and hold still while it blows.",
	"hawser": "With the rope, the hawser. Hold still while it blows.",
	"boards": "Keep the hawsers tight while Ansgar and Brill lay the boards.",
	"done": "There's a bridge over the chasm again.",
}

const P_ANSWER := "{key}  Shout back"
const P_CATCH := "{key}  Catch the string"
const P_TIE := "{key}  Tie it to the post"
const P_PULL := "{key}  Take hold of the rope"
const P_LET := "{key}  Let go"
const P_SOUP := "{key}  Have some soup"
const P_REST := "{key}  Lie down in the net"
const P_LOOK := "{key}  Look"
const PULL := "Pull back"
const STILL := "It's blowing: hold still"

const W_HEY := "You! Can you catch things?"
const W_YES := "I've been waiting three weeks for somebody with hands! When it blows, it comes over to you. Get under it!"
const W_MISS := ["In the bush! Wait, I'll pull it off.", "Under it! You have to be under it!", "That was good. For a first go. It isn't your first go.", "My little cousin catches better, and she's two."]
const W_BURN := "That was my best one! ... Wait. I've got four."
const W_LOST := "You've let go of it!"
const W_CAUGHT := "You've got it! Don't let go! To the post!"
const W_TIED := "ANSGAR! BRILL! SOMEBODY'S CAUGHT IT!"
const W_ROPE := "Now the rope! It weighs more! Pull when it's not blowing!"
const W_HAWSER := "The hawser! That's the fat one!"
const W_BOARDS := "And now the boards. Keep it tight, or Brill goes swimming."
const A_COMING := "Eleven years telling that girl nobody was coming."
const B_LOOK := "Behind you! Something's coming up the slope!"
const B_AGAIN := "Clear! Take hold again!"
const W_FIRST := "First! I'm the first! I was first over!"
const SLIP := "It slips through your hands."

## Wren, on her side of the chasm, when you have got there without a bridge.
const O_NORTH := "You got over without a bridge? Then you're no use to me on this side. I need hands on that one. I throw the kite, you catch it, and the rest is rope."
const O_NORTH2 := "The other side! It doesn't count if I throw it to somebody standing next to me."
const Q_KITE := "I'll go round and catch it"

const BYE := "Farewell"
const Q_UP := "What is there above the village?"

## Who lives in La Calma: [what they say, one after another]. ask: [question, answer].
const FOLK := {
	"wren": {"say": ["I've been down to the meadow and back twice today. I counted the boards. Twenty-nine.", "It was me who built that bridge. Well, I threw the string.", "I've never lost at anything. Ask anybody. Ask me."],
		"ask": [["How long had the bridge been down?", "Since before I was born. They always said they'd do it in the spring. There've been eleven springs."]], "up": "Nothing. Don't go up. ... They tell me the same."},
	"hesper": {"say": ["Sit down, if you're staying. If you're going, go before it blows.", "It's this week's. Mind, it's hot.", "I've lived up here for seventy years, and I still don't look down."],
		"ask": [["Who is the basket for?", "For somebody who works a long way up. He forgets to eat."]], "up": "Weather. ... Go and have some soup."},
	"corin": {"say": ["Three strands, always. Two cut each other, and four don't know where to go.", "Nobody has ever fallen off one of mine. I go round them all every morning, before the girls are up.", "They sleep right through the night, both of them. My father never did, not even when it was all over."],
		"ask": [["What was he afraid of?", "He never said. He tied me to the bed with one of his ropes until I was four. ... It doesn't matter now. It's quiet."]], "up": "There's nothing up there. Don't go up. I mean it kindly."},
	"mirrie": {"say": ["Father says we're the highest people in the world. Isa says birds are higher.", "Do you know what Dagny told me? That water used to fall from above. From above!", "In the afternoon there's a bang. Father says it's a rock. Every day a rock?"],
		"ask": [["And what do you think it is?", "I think somebody's knocking."]], "up": "We're not allowed. So I don't know. But I asked."},
	"isa": {"say": ["I'm six.", "I saw a bird that wasn't there. The flags moved.", "My net's the best one. It's got a hole for my foot."],
		"ask": [["What did the bird do?", "It looked at my spoon."]], "up": "Ssh."},
	"dagny": {"say": ["You could smell it before it came. Like a cellar with the door open. I haven't smelt that for forty years.", "They called it The Eyrie, this village. Then one day they started calling it La Calma, and nobody asked me.", "They lower their voices when I talk. I'm old, I'm not contagious."],
		"ask": [["Where did the rain go?", "It never stayed. It followed the bird. A big one, that you didn't see: you saw the clouds turn round and go after it. East, over the ash, and farther, as far as where there's only sand. They must be thirsty over there."]], "up": "Forty autumns ago I'd have told you. Now there's a whole village that sleeps well because nobody does."},
	"tove": {"say": ["Red for the west, blue for the plaza. If you get lost in the cloud, look for a flag.", "I dye it with what grows between the rocks. It stinks for two days, and then it lasts for ten years.", "It's never spoiled by the wet. There isn't any wet."],
		"ask": [["Where do you get the water?", "From the cloud. We hang nets in it at night and wring them out in the morning. My mother used to say that hers came by itself."]], "up": "Snow. And you don't dye with snow."},
	"ansgar": {"say": ["I tie the roofs down every autumn. Every autumn I ask myself what for. And I tie them.", "A good bridge. It'll outlast the three of us. Not Wren, she'll outlast the bridge.", "My father tied twice as many knots as I do. I've never undone one of his."],
		"ask": [["What are those nets for?", "They broke the wind. You strung them between the crags and it arrived with its teeth out. Now they break nothing. The children sleep in them."]], "up": "The roofs. Above that, nothing of mine."},
	"brill": {"say": ["I work the big basket. If it's heavier than me it goes up slowly, and if it's lighter it goes up singing.", "The soup's on all day. It isn't good. It's hot.", "Since there's been a bridge, they ask me for things from Hollowmere. Yesterday, a cat."],
		"ask": [["Do you get many visitors?", "You. The last one came over the old bridge, and took it down with him."]], "up": "I lift a basket to the last bridge once a week. I don't ask and it doesn't weigh much."},
}
## Those who talk about the bridge do it only once it is up; till then:
const BEFORE := {
	"ansgar": "The bridge? The hawsers have been coiled there for eleven years. What we've never had is anybody on the other side.",
	"brill": "You came over the chasm on your own? Then you're the first visitor in eleven years. Have some soup.",
}
## Wren in Hollowmere, now that she can come down.
const W_DOWN := ["There's a well, and it doesn't even come from the cloud. It just comes UP.", "Bram says he saw a bird made of wind. I believe him. I told him I'd see it first.", "It's so flat. How do you know when you're home?"]
## Odo, when he has climbed up to sell.
const O_UP := "Eight houses, and nobody'd sold them a thing for eleven years! I've run out of buttons. Mirrors, no. Nobody here wants to look up."

const SOUP := "Goat, onion, and something that grows between the rocks. For {m} minutes you learn and gain twice as much."
const FULL := "You've already had a bowl today. Your spoon stands up in it."
const SLEPT := "It rocks by itself. You sleep as if nobody had ever been afraid here."
const NETS := "A net of thick rope, with iron rings at its corners, big enough to stop a cart. Somebody has put a cushion in it."
const BASKETS := "A row of baskets, dozens of them, the oldest ones gone grey. They've all got a cloth over them, and nobody has touched what's inside. This week's is steaming."
const WALL := "Names, cut one under another. Each autumn, one or two; some years, a whole family."
const WALL2 := "The last one is from forty autumns ago. The rest of the wall is smooth, and somebody keeps it swept."

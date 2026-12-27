class_name NestWords
## What is said in "The nest" (v0.145).

const STEPS := {
	"door": "There's an anchor's chain through the rings of the Spire's door. It goes up to the nest, and somebody is pulling at the other end.",
	"up": "Hesper's husband went up to the nest forty years ago, with a chain, for one night. You have his basket. Take it to him.",
	"hand": "He's dead, and he still hasn't let go. Open his hand.",
	"chain": "The chain has caught in a crack, and she's looking at you. Open the shackle, or drive the anchor into the rock. It can wait.",
	"loose": "Open the shackle on her leg, by hand or with magic. When it blows, she pulls.",
	"nail": "Drive the anchor into the rock where the chain has caught.",
	"trap": "Leave a crown on the ground, step back, and wait. Until the net falls, you can still shout.",
	"tell": "Hesper is still keeping a basket warm. Nobody has told her.",
	"done": "It's settled, up in the nest.",
}

const NAME := "Ivo"
const P_LOOK := "{key}  Look"
const P_CALL := "{key}  Call him by his name"
const P_PUT := "{key}  Put the basket down"
const P_HAND := "{key}  Open his hand"
const P_STONES := "{key}  Cover him with stones"
const P_CHAIN := "{key}  The chain"
const P_OPEN := "{key}  Hold: open the shackle"
const P_NAIL := "{key}  Hold: drive the anchor in"
const P_CROWN := "{key}  Leave a crown on the ground"
const P_SHOUT := "{key}  Shout"
const STEP_BACK := "Step back, and wait"
const HOLD_ON := "She's pulling: hold on"

# ---- up there
const I_WHO := "Down with you. There's nothing here. Go down!"
const I_HOLD := ["Hold...", "Not tonight. Not tonight either.", "She's got to be held. Somebody's got to..."]
const I_SEES := ["You've got two hands. Then you'll take it from me? ... No. No, you won't.", "They're asleep down there. I can hear that they're asleep."]
const I_NAMED := ["...", "It's a long time since that was anybody.", "Is it morning yet?"]
const I_BASKET := "It's Hesper's. ... Mind where you tread."
const I_DEAD := "One night. It was going to be... one night."
const SNAP := "The chain goes tight!"
const HANDFUL := "His hands are full: now!"

const HAND := "Forty years have closed it, and it takes both of yours. He had his ring in there, under the chain, so as not to wear it out. Inside it says Hesper."
const FREED := "The chain runs out of his hand, and catches in a crack of the rock."
const STONES := "You put stones over him, one by one, as they do in La Calma. She doesn't pull while you do it."
const GRAVE := "Ivo. He came up for one night."
const BIRD := {
	"": "She fills half the nest. Under the grey there's some white left. Every time she pulls, the whole mountain hears it.",
	"open": "She isn't pulling any more. She has lowered her head to where you are, and she's looking at you with one eye the size of a plate.",
	"loose": "She has her leg folded under her for the first time in forty years. She opens her wings, and shuts them. There isn't enough wind down here to lift her: it would have to come from the Spire.",
	"nailed": "She has looked at the iron, and at you. Then she has begun to pull again, at the same time as always.",
	"sold": "She was listening. She has been listening all day.",
	"sold2": "She hardly lifts her head. The snow doesn't melt where it falls on her.",
	"sold3": "She doesn't move. There's no air up here, not even hers.",
}
const NOT_IRON := "That does nothing to iron."

# ---- the chain
const C_NAME := "The chain"
const C_TEXT := "The end of it has caught in a crack. It will hold for today, and perhaps till the snow comes. She has stopped pulling, and she's waiting to see what you do."
const C_TEXT_ON := "The end of it is still caught in the crack. She's still waiting."
const C_TEXT_NAILED := "The anchor goes in up to its arms. She pulls, and it doesn't move."
const C_LOOSE := "I'm going to open the shackle"
const C_NAIL := "I'm going to drive the anchor into the rock"
const C_LATER := "Not today"
const C_WARN := "The air already comes up out of the Spire. If you open it, she'll fly, and the rain will come with her, on a village that hasn't tied down a roof in forty years."
const C_WARN_YES := "Open it all the same"
const OPENED := "The shackle opens. She doesn't fly: she draws her leg in, and looks at it."
const NAILED := "The anchor goes in. The next time she pulls, only the chain creaks."
const DOOR_FREE := "The chain is slack now, and comes out of the rings of the Spire's door."
const DOOR := "A chain, each link as thick as your arm, goes through the rings of the door and up to the nest. While somebody holds it up there, this doesn't open."

# ---- Hesper
const Q_BASKETS := "There are forty years of baskets by that bridge"
const Q_GO := "Go on"
const H_ONE := "... You've counted them. Nobody counts them. Sit down. Every autumn the storm came with the bird, and took somebody. You've seen the wall. My sister's on it, and her two boys. The year it took the Tanners, all five of them, my husband went to the coast and came back with an anchor's chain. Three weeks he was, dragging it."
const H_TWO := "They got the shackle on her while she slept. And then somebody had to hold the other end, until they'd thought what to do with it. He was the strongest. It was going to be one night. I took his supper up."
const H_THREE := "In the morning it wasn't raining. Nor the next day. And nobody ever thought what to do with it. ... For a while he came to the edge, to eat. Then he stopped knowing me. I leave it on the last bridge now, and I don't look up. He's called Ivo. Take him today's. It's hot."
const Q_BEEN := "I've been up there"
const H_BEEN := "I know. She pulled crooked this morning. ... Say it quickly."
const Q_TRUTH := "He's dead. (Give her the ring)"
const Q_LIE := "There was nobody up there"
const Q_NOTYET := "Not now"
const H_TRUTH := "It's thinner. ... He took it off so as not to wear it out. He was like that. Thank you for coming down to tell me. Leave me the basket."
const H_TRUTH_NEW := "It's thinner. ... He was called Ivo. He went up with a chain, so that it would stop taking people, and it was going to be one night. Forty autumns. I took his supper up. ... Thank you for coming down to tell me."
const H_LIE := "Nobody. ... Then he'll have been round the other side. He always liked to walk while he ate. I'll take it up tomorrow, then."
const Q_LATE := "I lied to you. He's dead. (Give her the ring)"
const H_LATE := "I know. The basket hasn't weighed the same since. ... How many have you let me carry up? No, don't count them for me. Give me that."
const BASKET := "Today's basket. It's hot, and it smells of onion."

# ---- Corin
const Q_CRACK := "The chain has caught in a crack"
const R_WAIT := "You've been up. You don't have to tell me, I felt it in the bridge: this morning it pulled crooked. ... It was my father who went with Ivo to buy that chain. I've made the ropes for the baskets ever since he couldn't."
const R_ASK := "Then it holds for today. And when it doesn't? ... There's the little one. Don't look at me like that, I've seen how she goes round you. She trusts you. Bring her, and it's over: the big one won't last without her. My daughters needn't know what thunder is."
const R_NOBIRD := "Then it holds for today. ... There's a little one. She steals mirrors, down in the meadow. If she ever comes to your hand, come and see me. That's all I'll say."
const R_AGAIN := "I'm still here. I've made two spans of it while you were thinking."
const Q_YES := "All right. I'll call her"
const Q_NO := "No"
const Q_THINK := "I have to think about it"
const R_NO := "No. ... All right. You've heard it from me once, and you won't hear it twice. Do what you have to do up there."
const R_YES := "Something that shines, on the ground, over there where it's flat. Then you step back, as you always do. I'll do the rest. ... It's a good net. It's soft."
const R_YES2 := "Over there, where it's flat. Something that shines."
const Q_BACK := "I've changed my mind"
const R_SCARED := "Right. ... Right. Then you'll be the one who tells them what thunder is."
const R_COMES := "Don't move."
const R_GOT := "There. There, now. It's over."
const R_SOLD := "She didn't suffer. She didn't notice a thing. ... Come and see me tomorrow. I'm making you something."
const R_KNOT := "Here. It's what was left of the rope. I've tied in it what I know about keeping things still. ... The girls slept right through."
const R_LOOSE := "You've opened it. ... I've got two girls asleep under a roof I tied for a wind that never came. Tell me which of them I wake first."
const R_NAILED := "It's in the rock? Not in anybody's hands? ... Forty years, and nobody thought of it. Come and eat. Tonight, all of us. Brill's killing the goat."
const Q_EAT := "I'll come"
const DINNER := "They all eat at one long table, and nobody asks you what it was like. Hesper has laid one place too many. You sleep as they do. For {m} minutes you learn and gain twice as much."
const PAID_SOLD := "Corin puts a purse in your hand. All eight houses have put something in."

## What each of them says once it is settled, before their usual things, and by what you did.
const AFTER := {
	"loose": {
		"hesper": ["She used to come over the roofs with the sun behind her. I'd forgotten that. That you could see the sun through her.", "I've put my basket away. I may need it for something else."],
		"dagny": ["Is it true? That she's only waiting for the wind? ... I'm eighty-three. Tell her to hurry.", "I've put a bucket outside. They laughed at me. I've left it there."],
		"mirrie": ["It doesn't bang any more. Has it gone? Or has somebody opened the door?"],
		"wren": ["You let it GO? How big is it? Bigger than the plaza? I want to see it before anybody."],
		"ansgar": ["For the first time in my life I'm tying roofs down and I know what for.", "Four of them won't stand it. I know which four."],
		"brill": ["They look at me as if I'd known. I lift the baskets, I don't smell them."],
		"tove": ["I've brought the flags in. Then I've put them out again. I want to see which way they go."],
		"isa": ["Father was awake all night. I know because I was too."],
		"corin": ["I'm doubling the ropes. All of them. Hand me that end."],
	},
	"nailed": {
		"hesper": ["A piece of iron. Forty years, and it could be done with a piece of iron.", "It still bangs every afternoon. I still look up."],
		"dagny": ["It smelt of nothing again this morning. I've gone out to check.", "They've made you soup, haven't they? They make it for anybody who leaves things as they were."],
		"mirrie": ["It's still knocking. Why doesn't anybody open?"],
		"wren": ["Everybody says it's fixed. What was broken?"],
		"ansgar": ["Good anchor. I went up to the edge to listen to it. It doesn't give."],
		"brill": ["I don't lift that basket any more. I still go to the winch on the day."],
		"tove": ["I slept. I'm not going to tell you I didn't."],
		"isa": ["Bang! It's always after my nap."],
		"corin": ["The girls sleep. I've gone back to three strands. Thank you."],
	},
	"sold": {
		"hesper": ["It's quiet. He'd have liked it, Ivo. ... No. No, I don't think he would."],
		"dagny": ["It's gone out, hasn't it? Don't tell me it hasn't. I had a smell left, just one, in one corner of the shutters. This morning it wasn't there.", "They must be thirsty over there. They'll be thirsty for ever now."],
		"mirrie": ["Have you seen the bird that wasn't there? She used to look in at our window. I've left her my spoon, and she hasn't taken it."],
		"wren": ["The kite won't go up. I've run with it round the whole plaza. It just drags."],
		"ansgar": ["I've untied one of my father's knots. There's no hurry any more."],
		"brill": ["The basket doesn't sing. It goes up, and that's all."],
		"tove": ["The flags hang. I've ironed them, and they hang the same. Nobody has asked me why."],
		"isa": ["Father brought home a sack. It was empty."],
		"corin": ["They sleep right through. Both of them. ... I don't, much."],
	},
}
## While the wind isn't dead yet, those who only notice it later.
const NOT_YET := ["wren", "brill", "tove", "dagny"]
## Hesper, between one thing and another.
const H_WAITS := ["You've got his basket. It'll go cold.", "Third bridge, and then always up. Go before it blows."]
const H_TOLD := ["I've hung the basket on the door. It looked lost on the ground.", "I set the table for two again last night. I'll get used to it in about forty years."]
const H_LIED := ["He forgets to eat. He's always been like that.", "It was still full this morning. He'll be busy."]

const BASKETS_COLD := "None of them is steaming. The last one isn't here: it's hanging on her door, empty."
const DOOR_BASKET := "The last basket, empty and clean, hung on her door by its handle."
const BYE := "Farewell"

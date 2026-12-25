class_name SillWords
## What is said in "One single stone" (v0.121). Translations in i18n/quarry.csv (test/words121.py writes both).

const STEPS := {
	"ask": "Tell them at Greystone Quarry: one single stone for the west gate, four paces by two and a half, without a crack.",
	"choose": "Cut a stone with Jory, find one among the old blocks, or bring down a Quiet One.",
	"cracked": "Jory's stone has a crack across it. Decide whether it goes to the capital like that, or get another.",
	"sent": "The stone is on its way to the capital. See it in its place, in the west gate.",
	"pay": "The stone is in the west gate. Sergeant Aldith wants a word.",
}

# ---- the gate, before
const A_ASK := "Look down. ... No, there, where you've just stepped. That's the sill, and it's in two pieces. Every cart that comes in drops a wheel in it, and every carter tells me about it. They say Greystone is cutting again, and that you had something to do with it."
const Q_WHAT := "What do you need?"
const A_WHAT := "One stone. Not two, not four that fit nicely: one. Four paces by two and a half, and not a crack in it, because over a crack it lasts a winter. Two walls hang from it. If it goes, the gate goes after it."
const Q_TAKE := "I'll tell them."
const Q_LATER := "Not now."
const A_TAKE := "Tell them the city pays. And tell them it's for the west gate, not for some councillor's stairs. That usually helps."
const A_YET := ["There goes another wheel. That's eleven today.", "Any word from Greystone? I've got a gate with a broken tooth."]
const A_COMING := "They came last night with a cart, twelve oxen and a lot of shouting. Go and look at it. Then come and tell me it's straight."
const SEE_OLD := "One stone, split across the middle. The two halves lean toward each other, and the ruts run into the gap."

# ---- Thora, or Jory if she wants nothing to do with you
const Q_STONE := "The capital wants a stone. One."
const T_THREE := "Four by two and a half, in one piece. ... Do you know when they last asked us for a thing like that? I was Jory's age. There are three ways, and I only like two of them."
const J_THREE := "She won't talk to you. But the stone is for the gate, she says, and the gate hasn't lied to anybody. So you've got me. ... There are three ways. She only likes two of them, and so do I."
const Q_WAYS := "Which are they?"
const T_WAYS := "Cut it. There's a good bed on the step, just over the pit, and Jory has been round it for a month like a dog round a table. Or find it: the capital left some big ones by the long bend, ordered and never fetched. Each has its number and its mark. An arch is for a gate and a wave is for a bridge. A cross means somebody listened to it, and didn't like it."
const Q_THIRD := "And the one you don't like?"
const T_THIRD := "The Quiet Ones. Best stone on the hill, anybody can see that. Anybody can see it, and there they still are. Berit and Ansel went up as soon as they heard what the capital wanted. They've taken a chair."
const T_THIRD_ONE := "The Quiet Ones. Best stone on the hill, anybody can see that. Anybody can see it, and there they still are. Berit went up as soon as she heard what the capital wanted. By herself. She's taken a chair."
const Q_HEAR := "How do you listen to a stone?"
const T_HEAR := "You hit it. The good one sings. And you hit it at one end and at the other, because a stone can sing at the door and be rotten in the kitchen. If you're hard of hearing, look at the dust. On a good stone it dances."
const T_YET := ["Well? Which one is going to have half a city walking on it?", "Cut it or find it. The other way doesn't exist."]

# ---- cutting it: nine wedges
const J_READY := "Nine wedges. I drove them myself. Now they have to drink, all the same, because the crack runs to the one that has drunk most. If one swells and the next one doesn't, the stone goes sideways. Water, steam or frost. And if you haven't any of that, there's a barrel. ... And they'll come. They always come when stone creaks."
const Q_CUT := "Let's cut it."
const Q_NOT_YET := "Not yet."
const J_ALONE := "There's nobody but me to throw stones. So don't let them get too close, all right?"
const BARREL := "{key}  Fill the bucket"
const POUR := "{key}  Wet the wedges"
const V_START := "All the same! All the same!"
const V_CREAK := ["It's pulling! Wet the others!", "It's going to that side!", "Not that one! That one's had enough!"]
const V_COME := ["Here they come!", "They've heard it!", "Keep them off the stone!"]
const V_LOOSE := "Listen... Listen! It's come away! It's come away whole!"
const V_SPLIT := "No. No, no, no..."
const J_LOOSE := "Four paces by two and a half. And not a hair on it. I've been over it with my hand three times. ... I've put my mark on it, in the corner. A small one. Thora said I could. She said that whoever cuts it, signs it."
const J_LOOSE_COLD := "Four paces by two and a half. And not a hair on it. I've been over it with my hand three times. ... I've put my mark on it, in the corner. A small one. I didn't ask anybody."
const Q_SEND := "Send it."
const J_SPLIT := "It goes from one side to the other. ... From above you can hardly see it. If you rub dust into it, you can't see it at all. I'm only saying. I don't know why I'm saying it."
const Q_ANYWAY := "Rub dust into it, and send it."
const Q_LEAVE := "Leave it. We'll get another."
const J_ANYWAY := "... All right. I won't put my mark on that one."
const J_LEAVE := "Good. ... Good. It'll do for a bench. Dunstan's always complaining there's nowhere to sit, down in the trench."

# ---- finding it: the ones the capital never fetched
const KNOCK := "{key}  Knock on it"
const SOUND := {
	"sings": "It sings, long and clear. The dust jumps all over it.",
	"half": "It sings, but it stops short, as if somebody had put a hand on it.",
	"dry": "A dry knock, and nothing more. The dust doesn't move.",
}
const M_HERE := ["Six, there are. I counted them every day for twenty years, and nobody came. Hit them. When you know which one, give me its number and I'll chalk it. I won't tell you what I think. If I'm wrong, let it be you.", "GIVE THEM A GOOD ONE! At both ends! Then tell me the number and I'll chalk it. I'm no use for this. I'm a bit deaf, they say.", "I've got the chalk. You hit them, you listen, and you tell me the number. My father used to do it with his eyes shut."]
const Q_NUMBER := "Number {n}."
const Q_LISTEN := "I'm still listening."
const M_SURE := "{n}. An arch, and no cross. ... Sure? Once it's on the cart, it's on the cart."
const M_CROSS := "The {n} has a cross on it. Whoever put it there isn't here for you to argue with."
const M_WAVE := "The {n} is for a bridge. Look at it sideways: it's a hand too narrow, and it's cut on a slant."
const Q_SURE := "Sure."
const Q_AGAIN := "Let me listen again."
const M_CHALK := "There. ... Twenty years waiting, and it leaves tonight."

# ---- the Quiet Ones
const B_NO := "There were nine. My grandmother counted them, and hers before that. You aren't taking one away for carts to drive over."
const Q_BEST := "It's the best stone on the hill."
const B_BEST := "That's right. And do you suppose nobody has noticed, in all this time? People who cut stone for a living? They noticed. And they went and cut somewhere else."
const Q_ASIDE := "Step aside."
const Q_ASIDE_ONE := "Step aside."
const B_ASIDE := "No."
const A_ASIDE := "She's said no. I say it too. That makes two, and we're old, and it'll have to be you who does it."
const Q_SHOVE := "Move them with magic."
const Q_SHOVE_ONE := "Move her with magic."
const Q_PEACE := "Leave them in peace."
const Q_PEACE_ONE := "Leave her in peace."
const B_PEACE := "Good. Go and see Jory, he's got a bed picked out. And bring me up something hot if you come back this way, it's cold here."
const V_SHOVED := "Ansel! ... Ansel, give me your hand."
const V_SHOVED_ONE := "I had a chair up here. ... It doesn't matter."
const FELL := "{key}  Bring it down"
const FELLING := ["It gives a little, all in one piece, like a tooth.", "Something under the ground gives too.", "It lies down slowly. Nobody has touched it."]
const EYES := "You'd say the others were looking the other way before."
const CARTED := "Nobody from the row will load it. At dusk a cart comes from the capital, with people you don't know."
const HOLE := "A hole, and the grass flattened toward the road."
const RING_SHUT := "In the middle of the ring there is only grass. If there were steps here, there aren't any now."
const LONE := "It isn't following anybody any more. It has its back to the ring."
const GAP := "Two holes, now. There is nothing left here to close."

# ---- the gate, afterwards
const LAID := {
	"cut": "One stone, from wall to wall. In the corner, very small, somebody has cut a wedge and a J.",
	"found": "One stone, from wall to wall. The number is still on it, in red, and half worn away.",
	"quiet": "A dark stone, without one straight edge. It has a spiral on it, and moss that nobody has been able to scrape off.",
	"cracked": "One stone, from wall to wall. If you know where to look, there is a line across it, as thin as a hair, full of dust.",
}
const MOVED := ["It is a hand further out than last time.", "It has gone a bit further. Toward the road. Toward home."]
const BROKE := "It has split along the line. The two halves are already leaning toward each other."
const A_PAY := {
	"cut": "Straight. One piece. I've jumped on it, and don't tell anybody. There's a J in the corner, did you see? The carters are asking who J is.",
	"found": "Straight. One piece. And with a number on it. Rusk came down from the yard as soon as he heard, and he hasn't moved from there since. Ask him. He won't tell me.",
	"quiet": "I've never seen stone like it. Two chisels, we've broken on it, trying to get that thing off its face. The horses don't like stepping on it. But it's one piece, and I asked for one piece.",
	"cracked": "Straight. One piece. ... You're looking at it a lot. Is there something wrong with it?",
}
const Q_PAY := "Nothing. Take the reward (+{xp} experience)"
const A_AFTER := {
	"cut": ["Forty carts today, and not one word. I don't know what to do with the silence.", "A boy turned up yesterday, white to the ears, and stood looking at the corner of that stone for an hour. I didn't ask. He was smiling."],
	"found": ["Forty carts today, and not one word. I don't know what to do with the silence.", "They tell me it had been cut for this gate all along. Twenty years late. I've known slower orders."],
	"quiet": ["The gate won't shut. The stone is in the way. It wasn't in the way on the day we laid it.", "We put it back with eight men and a lever. In the morning it was further out. Nobody on the night watch saw a thing. They always say the same: they'd looked away for a moment.", "I've stopped measuring it. I put a man here at night with a lamp, and I ask him not to turn his back on it."],
	"cracked": ["It creaks. The heavy carts make it creak. New stone does that, doesn't it?"],
}
const A_BROKE := "It broke. On an ordinary day, under a cart of cabbages. There was old dust in the crack, right down to the bottom. ... You knew. I vouched for that stone, and for Greystone. Now they say in the market that the stone from up there isn't what it used to be."
const A_BROKE_UNKNOWN := "It broke. On an ordinary day, under a cart of cabbages. It was cracked inside, from before. ... I vouched for that stone, and for Greystone. Now they say in the market that the stone from up there isn't what it used to be."
const A_BROKE_AFTER := ["Eleven wheels today. We're back where we were.", "They've ordered the next one from somewhere else."]

# ---- Rusk, who drives the coaches
const R_FOUND := "{n}. I was nineteen. It was my first load: go up to Greystone, bring back number {n}, don't drop it. I got as far as the last bend, and they were all coming down. On foot, with blankets. One of them said to me: turn round, lad. ... I turned round. I never told anybody I hadn't even asked them what had happened."
const Q_FOUND := "It got here."
const R_HERE := "It got here. ... I've driven over it six times this morning. Empty, both ways. The sergeant thinks I'm drunk."
const R_AFTER := "I go round by the west gate now, even when it's out of my way."

# ---- the row, afterwards
const AFTER := {
	"cut": {
		"jory": ["A J. In the capital. Under everybody's feet. My mother always said I'd end up on the ground.", "I went to see it. I didn't tell anyone it was mine. Well. I told one."],
		"thora": ["I've put it in the book. Sill, west gate, one piece. Cut by: Jory. I wrote the name slowly."],
		"dunstan": ["Nine wedges, and it came away like a loaf from a tin. I taught him that. Some of it."],
	},
	"found": {
		"merrin": ["Five. There are five now. I counted twice, for the pleasure of it."],
		"thora": ["I've crossed out a line in the book that had been open since I was a girl. Ordered. Cut. Fetched."],
		"jory": ["I'd have cut you one. ... It's a good stone, that one. I'd have cut you one, though."],
	},
	"quiet": {
		"berit": ["I still go up. I count them, and it doesn't come out.", "I've nothing to say to you. You didn't have anything to say to me either."],
		"ansel": ["My back's all right. It's not my back."],
		"thora": ["Three last night, at the barrier. We'd gone weeks without one. I'm not saying it's for that. I'm saying since when.", "The capital sent its own cart for it. None of ours loaded that stone. I want you to know that."],
		"jory": ["I had the wedges in. All nine. You only had to say."],
		"roald": ["THEY'RE BACK! At night! Like before!"],
		"gerda": ["The sheep won't go near that ring now. They used to sleep there."],
	},
	"cracked": {
		"jory": ["I know what was under the dust. I dream about a cart."],
		"thora": ["They say it creaks. Tell me it's the wheels."],
	},
	"broke": {
		"thora": ["Two orders, cancelled. They don't say why. They don't have to."],
		"jory": ["It was my stone. It doesn't have my mark on it, but it was my stone."],
		"merrin": ["Nineteen blocks went out this month. This week, none. I'd rather not count."],
	},
}
const J_BENCH := "Dunstan sits on it every evening. He says it's the best bench he's ever had. I look at the crack."
const J_NOT_MINE := "I saw where they broke it. That one I didn't cut. I've looked at it a lot of times, to make sure."
const M_WRONG := "That one had a cross coming, and nobody put it on. I heard it when they loaded it."

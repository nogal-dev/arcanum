class_name AshSecretWords
## Every word of the Cinder Road's last three secrets (v0.139).

const Q_ON := "Go on"
const BYE := "Goodbye."

# ---- the valley as it was
const BANK_NAME := "The old bank"
const P_LOOK := "{key}  Look"
const P_BANK := "{key}  Pull at the crust"
const BANK_LOOK := "An old crust, no thicker than a door. On this side, the bed of the lava. On the other, the ground goes down to the ravine."
const BANK_COLD := "It gives, but there is nothing behind it that could come through. Not today."
const BANK_GOES := "The bank gives way. An arm of the lava turns aside and goes down into the ravine."
const BANK_LESS := "What goes in there doesn't go down the valley."
const FILLED := "The ravine is full, from edge to edge. When it goes black, it will be a way across."
const MESA_TITLE := "The valley as it was"
const MESA := "Grass. The lava always went by on both sides."
const BENCH := "Three names cut into the bench, and a fourth that got no further than its first letter."
const P_APPLE := "{key}  Pick an apple"
const APPLE := "An apple. It's small, and it's a little crooked. Somebody down there would like to see it."
const APPLE_HAVE := "You already have one. The rest are for whoever comes next."
const APPLE_MORE := "They are sour, and then they aren't."

const P_CRACK := "{key}  Pull the stones away"
const CRACK_OPEN := "The last stone comes away, and with it a handful of grass."
const P_UP := "{key}  Climb out"
const P_DOWN := "{key}  Climb down into the crack"

const Q_APPLE := "I've brought you this."
const W_APPLE := "It's an apple. ... Where was there an apple?"
const W_APPLE2 := "My grandmother used to describe them to us the way you describe somebody who has died. Small, crooked, sour first and then not. I thought she was making them better than they were."
const W_APPLE3 := "She eats it standing, slowly, the core as well, and keeps five pips in her hand. \"These go in the ground today. I won't see them any bigger than I am. That's what they're for.\""
const Q_EAT := "(You wait)"
const HOLD := {
	"bess": "Let me hold it. ... By our door there was one. You had to be quick, or the wasps. ... Take it to Wenna. She knows what to do with it, I'd only eat it.",
	"aldous": "We used to steal those. All of us from the first shift. ... The farmer knew. He'd leave a basket at the end of the row, so we wouldn't break the branches. Take it to the girl at the farm.",
	"tansy": "Is that a real one? Don't let the goats see it. ... Wenna. Give it to Wenna. I'd plant it in ash.",
}
## Before you have been there: what shows from afar.
const HINTS := {
	"nell": "There's a green bit on the other side, with a bench. I've seen it from the road. Dad says that if she'd ever gone down that ravine, now there'd be a way across.",
	"bess": "The end of our orchard is still there, behind the ravine. You can see it's green. She went by on both sides and never touched it, the only polite thing she's ever done.",
	"joss": "The goats look at that green bit across the ravine all day. I tell them it isn't for them.",
}
const AFTER_APPLE := {
	"wenna": ["Two of the five have come up. I go and look at them more often than I'd tell you.", "They won't give apples until Nell is my age. I've told her where to stand."],
	"nell": ["Mum talks to the pots. She says she doesn't."],
	"bess": ["I tried the leaf. It's one of ours."],
}

# ---- the stubborn tree
const TREE_LOOK := "The only one for half a mile, and it's green. On its west side a root comes out of the ground, dry as rope, goes in again, and comes out a bit further on."
const TREE_DONE := "It isn't alone any more. From here you can see five, one behind another."
const ROOT_NAME := "The dry root"
const P_ROOT := "{key}  Look at the root"
const ROOT_LOOK := "Dry, but it bends without breaking. It hasn't given up yet."
const ROOT_FAR := "Dry right through. So is the stretch before it, the one nearer to the tree."
const ROOT_TELL := {
	"fire": "That's all it needed.",
	"frost": "The ice sits on it. It would be water, if it were in any hurry.",
	"other": "It has had enough stones and enough wind. What it hasn't had is a drink.",
}
const ROOT_WAKES := ["The root swells and goes dark. A bit further off, something is pushing up through the ash.", "It has taken it all. There is another shoot.", "You can hear it drink.", "It's nearly at the grass."]
const ROOT_LAST := "The last one drinks, and it isn't your water it's pulling at any more."
const SPRING_UP := "Under the cracked mud something gives way, and the old spring comes up."
const SPRING_LOOK := "Cold, clear, and in no hurry. It comes from a long way down."
const WET := "The ground is wet here. It smokes, and slows."

const P_BUCKET_FILL := "{key}  Fill the bucket"
const P_BUCKET_POUR := "{key}  Pour it out over the root"
const WELL_DRY := "The bucket comes up with mud."

const W_SPRING := "The well has gone up. Eleven paces, and it had never been above twenty. I let the rope down three times, because I didn't believe it."
const W_SPRING2 := "And there are trees, all in a line, on that side where there's never been anything. ... I don't know what you did. Take this. It was for digging the well deeper, and it doesn't need it."
const Q_TAKE := "Thanks"
const AFTER_SPRING := {
	"wenna": ["Ten paces, this morning.", "The grandmother drove stakes in dry ground all her life, a hundred steps from all that water."],
	"wat": ["I've stopped counting the buckets."],
	"nell": ["Five trees! I've given them names. The last one is called Odger."],
	"odger": ["That tree was here when I was a boy. I used to tell it that it was wasting its time."],
}

# ---- the spout that won't have you near
const SHY_NAME := "The spout that won't have you near"
const SHY_TELL := {
	"seen": "At the bottom of the hole there's something that shines.",
	"water": "It falls on hot rock. Now there's more steam.",
	"steam": "It had plenty already.",
	"sand": "It covers it, and with the next blow all the sand flies out.",
	"fire": "It was boiling before you came.",
	"lightning": "The water swallows it and goes on.",
	"wind": "If its own steam can't throw it out, yours can't either.",
	"frost": "The hole goes white. It won't last, but it doesn't burn.",
	"absorb": "You take its breath away. It will only be for a moment.",
	"earth": "A column of rock comes up from below and brings it out.",
	"steel": "A cylinder of steel comes up from below and brings it out.",
	"plant": "The roots go down, feel about, and come up with something held tight.",
}
const P_REACH := "{key}  Reach in"
const P_STONE := "{key}  Pick up the stone"
const STONE := "A stone the size of an egg, and it's warm. Behind you the spout stops to think, and from then on it keeps time like the others."
const O_SHY := "That one by the edge doesn't like company. It's boiled without a rest since I was a boy, and only it knows why."
const O_AFTER := ["So that was it. Sixty years telling everybody it had a bad temper, and it had a stone in it.", "It keeps time now, the one by the edge. I've had to learn them all again."]

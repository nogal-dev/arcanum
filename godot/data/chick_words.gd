class_name ChickWords
## What is said and shown in "The mirror" (v0.143). {name}: what you called her.

const STEPS := {
	"seen": "Something took a mirror from Odo's cart, and it wasn't a hawk. It likes what shines. Leave it something, and step back.",
	"hand": "It doesn't run from you any more. Go up to it slowly.",
	"friend": "{name} goes ahead and waits for you. There are mirrors up on the rocks, and she wants each one to look at the next.  {n}/5",
	"alone": "The five mirrors look at each other. Find {name}.",
	"done": "The light goes through the cloud, and {name} is looking up at where it ends.",
}

const TAKEN := "Not another one! The hawks! They've had another mirror!"
const O_SEEN := ["Did you see it? Four mirrors, now! Those hawks are going to ruin me.", "Whoever it is, they only want what shines. I've a box of brass buttons they haven't looked at. Too dull, I suppose. Or they haven't found it."]
const Q_HAWK := "That was no hawk"
const O_HAWK := "White, and as big as you? ... The boy in the village says he saw a bird made of wind. I told him that wind isn't made of anything. Well. If you get near it, don't run. Leave it something that shines and step back: that's how I made friends with the mule."
const O_BUTTONS := "You've nothing on you that shines? Here, take a few buttons. If it likes them, tell it I'd rather have my mirrors."
const O_FRIEND := ["{name}? You've given it a name? Then it's yours, and so is the bill.", "I saw my shaving mirror up on a rock. It's pointing at the hill. Leave it there, I look better without it."]
const O_DONE := ["There's light going up through the cloud, straight as a rope. Are those my mirrors? ... Leave them, then. I've never had them so well placed.", "All these years cursing the hawks. I'll have to apologise to them."]
const BYE := "Farewell"

const TELL := {
	"runs": "You've frightened it.",
	"hurt": "It's gone, high up. It won't trust you so soon.",
	"back": "Step back a little.",
	"takes": "It looks at it. It looks at you. And it's gone with it.",
	"stays": "It has taken it, and it hasn't left.",
	"named": "{name} goes round you once, and the grass goes with her.",
	"branch": "The branch is off.",
	"up": "Back on its rock.",
	"wiped": "You wipe it with your sleeve. It can see again.",
	"set": "The light falls on the next one.",
	"last": "The light goes into the cloud, and stops there.",
	"wants": "The five of them look at each other. {name} is looking at the sun.",
	"lit": "The cloud has opened, and it stays open.",
	"thud": "From up there, a dull blow, like thunder. There was no lightning.",
	"pet": ["{name} pushes her head into your hand. It's like holding a draught.", "{name} doesn't look at you. She's listening.", "{name} blows your hood off, and pretends it wasn't her."],
}
const ASK := "What will you call her?"

const P_LEAVE := "{key}  Leave a crown on the ground"
const P_BUTTON := "{key}  Leave a button on the ground"
const P_HAND := "{key}  Hold out your hand"
const P_PET := "{key}  Stroke her"
const P_TURN := "{key}  Turn the mirror"
const P_LET := "{key}  Let go"
const P_BRANCH := "{key}  Pull the branch off"
const P_WIPE := "{key}  Wipe the glass"
const P_LIFT := "Pick up the mirror"
const P_BACK := "{key}  Put it back on its rock"
const HINT := "Move, to lead the light"

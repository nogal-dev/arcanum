class_name QuarryWords
## What is said at Greystone Quarry (v0.117). Translations in i18n/quarry.csv.

const NAME := "Three mouths"
const STEPS := {
	"mouths": "Close the three mouths the quarry's creatures come out of: a rock with wedges over the east one, a crane over the west one, a gallery on rotten props behind the north one. {n} of 3.",
	"down": "The three mouths are shut. Tell Thora when you are ready to take the barrier down to the pit.",
	"march": "Take the carts down to the head of the pit's ramp.",
	"held": "The barrier stands at the head of the pit's ramp. Thora wants a word.",
}
const PUSH := "{key}  Push the cart"
const WHEEL := "{key}  Take the wheel"
const LEVER := "{key}  Let the block go"
const CLOSED := {"whole": "The mouth is shut.", "half": "The mouth is half shut. Something still gets through."}
const CHIPS := "It chips. It would come down in pieces."
const NOTHING := "It does nothing to dry oak."
const COOLS := "The rock goes quiet. What lived on its warmth is leaving."
const BACK := "You wake behind the barrier. They carried you up."

const FALLS := ["Ah!", "I'm hit!", "My leg!", "Down! I'm down!"]
const UP := ["I'm up. I'm up.", "It's only blood.", "Where's my cap?"]
const FEAR := ["You've brought them here!", "Not here, not here...", "Get them away from us!", "Close the gate!"]
const FIGHT := ["On the head, Jory!", "Again! All together!", "It cracked! It cracked!", "Mind the carts!"]

# ---- on the way down
const GO := "Slowly. If one runs away with you, let it go."
const FAR := "Wait for the mage!"
const RUMBLE := ["Do you hear that?", "On the rails! Up on the rails!", "They're going down. They want the heat. We're in the way!"]
const FREEZE := ["Oh no. Oh no.", "Don't move. Don't move.", "I can't. I can't."]
const STARE := ["Berit!", "Berit, don't look at it!"]
const LEAVE_HER := "Leave her alone!"
const LOOKED := "It looked at me."
const HANDS := "Well? You've all got hands!"
const AFTER := ["They're gone. Did you see them go?", "I hit one. I hit a stone with a stone.", "Take the carts. Before I start thinking."]
const LOST_CART := "The cart! Leave it! Leave it!"
const RETREAT := "Back! Everybody back up!"

# ---- Thora
const T_COLD := "You brought the hill down on our road. I have nothing to say to you."
const T_FIRST := "Dunstan says it was you who cleared the trench. Then you've seen the rest: fifty paces of blocks and stakes, and eight of us to hold it. We haven't cut a stone in a year."
const T_FIRST_LOST := "You're the one who tried, down in the trench. Well. Trying is more than we get. There's fifty paces of barrier here and eight of us to hold it."
const T_FIRST_BY := "You didn't come by the road, so you've seen them. Fifty paces of blocks and stakes, and eight of us to hold it. We haven't cut a stone in a year."
const T_ALREADY := "And something else. It's gone quiet down there on one side, and nobody here did it. So it was you."
const Q_WHY := "What do they want up here?"
const T_WHY := "Heat. They're stone, and stone gets cold. The mine lets it out through three mouths, down on the second step, and they climb out to lie in it. We've never got behind one of them to shut it. None of us goes down there now."
const Q_HOW := "Tell me again how."
const Q_LEAD := "Lead on."
const HOSTILE := "Not another step. We've enough down there without you."
const Q_DO := "I'll shut them."
const T_HOW := "Over the east one there's a cracked rock, and Jory's wedges are still in it. Dry oak: it wants water. Over the west one, a crane with its block still hanging. The outlaws have made it their porch. The north one is an old gallery on five props, all rotten. Take the deepest first, and don't be the last thing in there."
const Q_LATER := "Not now."
const Q_BYE := "Goodbye."
const T_LEFT := {3: "Three mouths, and you've two hands. I'd take the east one first; Jory will tell you about his wedges whether you ask or not.", 2: "One. I slept two hours in a row. There are two more.", 1: "One left. The rest of them are packing like people before a flood."}
const T_READY := "Three. Berit cried, and would like me to say she didn't. Now listen. Up here it's fifty paces. If we set the barrier at the head of the pit's ramp, it's ten. Three carts of block and stake, and the whole of the second step to cross."
const T_READY_HALF := "They aren't all shut well, and we'll hear about that on the way. It can't be helped."
const T_READY_AGAIN := "We've loaded what's left. It's worse stone and older stakes, and they know the way now. So do we."
const Q_GO := "Let's go down."
const Q_ME := "What do I do?"
const T_ME := "Berit and Ansel will take the last cart. They're slow, and they won't say so. If you push it yourself, you can't cast anything. If you don't, you've got your hands free. Decide on the road."
const T_WAIT := "Whenever you say. We've waited a year."
const T_HELD := {3: "Ten paces. I could hold this with my sister and a broom.", 2: "Ten paces, and one of them is Dunstan's front door. He says he never liked it.", 1: "Ten paces, if you count the holes. Somebody will have to sit by them every night."}
const T_REWARD := "It isn't much. It's what a year behind a barrier leaves you. But the doors in the row are open, and there's always something on the fire. Go in. Any of them."
const Q_TAKE := "Take the reward (+{xp} experience)"
const T_AFTER := ["Nothing has tried it yet. They look at it, and they go back down.", "Jory wants to throw one at the pool, to see what happens. I've told him what happens.", "I look down there every evening. I couldn't tell you what for."]
const T_FETCH := "Thora says why are you doing it. She said it louder than that."
const J_FETCH_BYE := "All right. I'll tell her. ... She'll want to see you, I think. She didn't say so."
const Q_MINE := "It was me who dropped the hill on your road."
const Q_WAY := "They were in my way."
const T_FETCHED := "Nobody asked you to. I want that said. ... There's one left."

# ---- Jory
const J_FIRST := ["I'm not shaking. It's the cold.", "I put those wedges in. Seven days, it took me. The day after, we ran.", "Dry oak, and then water. That's all it is. The stone does the rest."]
const Q_JORY := "Come and wet your wedges with me."
const J_COME := "Me? ... I'll get the buckets. We go by Aila's gate. They're on top of the rock, the wedges, not under it."
const J_TOP := "They're up there. On top. I can't reach them from down here."
const J_WITH := "I'm behind you. I'm right behind you. Don't go fast."
const J_WORK := ["One.", "Two. Is that one looking at us?", "Three.", "Four! It's creaking! Listen!", "Five! Run! Run!"]
const J_HURT := "I'm going back! I'm sorry! I'm going back!"
const J_WHOLE := "In one piece! Did you see it? In one piece!"
const J_HALF := "You broke it. ... No, it's fine. It's shut. More or less."
const J_THREW := ["I threw it, and it looked at me. It LOOKED at me.", "My arm still shakes. I've decided it's a good arm.", "Roald says on the head. They haven't got a head. I aim where it would be."]

# ---- the others, before and after
const LINES := {
	"berit": [["There were nine smokes in this row. Count them now.", "I make soup. Somebody has to do something useful behind a wall.", "They don't hate us, you know. It's worse. They don't notice us."],
		["It stood as near as you are now. And that boy, with arms like two sticks...", "I've hung the washing out. Outside! All of it!", "Don't thank me for the soup. It's the same soup."]],
	"ansel": [["Berit sleeps and I listen. Then we change places, and both of us pretend.", "You can hear them at dusk, when the rock cools. It ticks, and then something moves.", "At my age you don't run. You choose where to sit."],
		["I slept until the sun was on the wall. Berit thought I had died.", "Threw four. Hit one. My father would have hit none.", "If you see the old quarry, there's a block of mine there, half cut. I never went back for it."]],
	"roald": [["I've got a pick. I know what a pick is for, and it isn't that.", "Twenty years hitting stone. Not once did it hit me back.", "If they come through here, I'll shout. That's what I'm for. I shout well."],
		["Got one in the face yesterday. They've no face, but I know what I hit.", "There's good block down there in the pit. Marked and all. It makes me ill to look at it.", "I still shout. Now it's words."]],
	"merrin": [["Eleven last night. I count them. I don't tell the others.", "They come up when the rock cools. You could set a clock by it, if you wanted a clock like that.", "Don't lean on that one. It's holding up the rest."],
		["None last night. I counted twice.", "I used to count them so I could sleep. Now I count sheep, like people do.", "Thora put me on the end. The end's the good place: you can see everybody."]],
	"aila": [["I've a knife for the rope and a place to run to. That's my plan. What's yours?", "This side is the quiet one. That's why they gave it to me. I hate the quiet one.", "They'll get in one day. I only hope it isn't washing day."],
		["My arm is killing me. It's wonderful.", "I threw the knife away. Well. I put it in a drawer.", "They come up to the stakes, and we all stand up at once. You should see it."]],
	"dunstan": [["Forty years cutting. The hill always wins. It just isn't in a hurry.", "Go carefully down there. I mean at the bottom. I mean the mine.", "Thora gives the orders. It's better that way."],
		["It's a good place for a barrier. You can see the mine from here. ... You can see it all day.", "Forty years, and I'd never thrown a stone at one. You think about that, at night.", "The hill always wins. It was a slow week for it, that's all."]],
}
const D_DOOR := "That's my front door, third from the end. There's a blanket in mine now. Draughty, a blanket."
const D_LEAD := "Come up with me. Thora will want to see who it was. She won't say so."
const D_COME := "This way. Mind the edge."
const D_HERE := "That's her. Let her talk; it's quicker."
const BOWL := "Something hot: double mastery and experience for {m} minutes."
const EAT := "Press {key} to take a bowl"
const FULL := "You couldn't eat another."
const BARRED := "Barred from inside"
## What there is to see in each house: [[condition, words], ...], the last that holds. "whole": the wedges did it; "door": one or two carts.
const LOOKS := {
	"dunstan": [["", "Four hooks for lamps beside the door, and not one lamp. Somebody dusts the hooks."]],
	"old": [["", "Two plates out, two cups. At the back of the cupboard there are eighteen more, from when the whole row ate together."]],
	"thora": [["", "The barrier, drawn over and over. Every line is nearer the road than the one before it. The last one isn't."]],
	"jory": [["", "Five wedges of dry oak, one of them half cut. On the wall, a circle in chalk, and a great many marks outside it."],
		["whole", "A wedge swollen to twice its size, on a clean cloth. He went back for it. On the wall, a circle in chalk, and a great many marks outside it."]],
}

class_name PorterWords
## Every word of "The door from inside" (v0.138).

const BYE := "Goodbye."
const Q_ON := "Go on"
const Q_FORGE := "And the Forge?"
const Q_COME := "Come up with me."
const Q_GO := "I'll go"
const Q_PIECE := "I've brought you this."
const Q_TAKE := "Take it  (+{xp} xp)"
const Q_WHY := "Why did you make it?"
const Q_DIG := "I'll tell them"
const Q_WHERE := "Where's the wheel?"

# ---- Aldous, before
const A_HINT := "The Guardian? Leave him be till she's gone down. With the lake where it is, whoever got past him would be going to his death. When it's over, I'll come up with you."
const A_FORGE_OUT := "She's gone down. I saw it from the road: the sill's dry. ... He'll still be in front of it. Nobody has told him otherwise."
const A_FORGE_OUT2 := "He won't know you. Hold him, tire him, whatever it is that you do. And when he can't get up, stop. I want to be the one to tell him."
const A_FORGE_IN := "So the sill's dry. Then you can go in. If he lets you, and he won't. ... You'll have to break him."
const A_FORGE_IN2 := "Bring me a piece. Any piece. I'd like to have it here."
const A_FORGE_BROKEN := "The sill's dry, and there's nobody in front of it any more. I went up. I sat with him a while. ... He was never clever. He was there every night, that's all."
const A_WHY := "People went back in. For a tool, for a coat. For somebody. The first four nights I stood there myself and pushed them away. On the fifth I cast one that doesn't get tired."
const A_WHEEL := "And now that you can go in: there's a wheel, in the last hall, on the valley side. It shuts that door. Five turns. I've known where it is for sixty years, and there was always a lake on top of it."
const A_WAIT := ["The last hall, on the valley side. Five turns, and don't let go halfway: it runs back.", "It'll be stiff. Everything of ours was stiff.", "If you hear her go quiet out here, that's me being quiet too."]
const A_WAIT_HIM := ["He's up there. Hold him, and stop when I tell you.", "I walk slowly. Start without me, I'll be behind you."]
const A_WAIT_PIECE := ["Any piece. It needn't be a good one.", "He had a rivet on the left side that never sat straight. If you see it."]

# ---- the fight, with him behind you
const C_STAY := "I'll stay here. Go on."
const C_STOP := "That's enough! Let me."
const C_ME := "It's me. ... You've rusted, too."
const C_DONE := "That's it. They can go in now."
const C_AFTER := "He always did what he was told. It was me who never told him."
const KNEELS := "It has no strength left to get up. Aldous is coming."
const STANDS := "The Guardian steps aside. It is the Forge's doorkeeper from now on."
const LETS_BE := "It lets you be, and goes back to its door."

# ---- with a piece
const SCRAP := "What is left of it is still in front of the door."
const PIECE := "A plate, with a rivet that doesn't sit straight."
const A_PIECE := "That's the left side. Look at that rivet. I was going to change it, and then I thought: who's going to see it."
const A_PIECE2 := "Here, by the stove. That way he's still at a door."

# ---- the wheel that gives a hand and no more
const BLOCKED := "It gives a hand's width, and pushes back. The lake has nowhere else to go."
const BLOCKED_DEAL := "It gives a hand's width, and pushes back. The drain is still blocked, and those who would have dug it are gone."
const A_BLOCKED_OUT := "It pushed back? ... Of course. The drain. If you shut one side with the other blocked, she drowns the whole Forge. I should have told you. I was hoping it wasn't so."
const A_BLOCKED_IN := "It pushed back? ... The drain. If you shut one side with the other blocked, she drowns the whole Forge. It has to be dug, and it takes hands."
const A_DIG := "She's low now, the stone will only be warm. Tell them, down there. They've seen what she does: this time they'll come. And say that it was your idea. Nobody will ask how you knew."
const A_DIG_WAIT := ["At the bottom of the range, past the river. They've gone with bars.", "One stone. The long one. The rest is only leaning on it."]
const D_BEGINS := [["joss", "It's this one, isn't it? The one that holds up the others."], ["wat", "If we'd come before..."], ["tansy", "We didn't. Push."]]
const D_SAY := {
	"wat": ["It's moving. It's moving?", "A bit more!"],
	"joss": ["My hands smell of iron.", "Again!"],
	"tansy": ["Lower down.", "All together, not one by one."],
	"bryn": ["I should have been here that night.", "Put me where it's worst."]}
const D_FOES := "The knocking has woken what was sleeping under the stone."
const D_OPEN := "The long stone goes over. What was behind it finds its way down the other side."
const D_LAST := [["tansy", "Listen to it go. ... It was one stone."], ["joss", "One stone."]]

# ---- the wheel that turns
const CLACK := ["One.", "Two.", "Three.", "Four."]
const SLIPPED := "You let go halfway, and it runs back."
const SHUT := "The door comes down on its sill. Outside, all along the valley, something goes quiet."

# ---- and Aldous, after
const A_SHUT_OUT := "I heard it. I was looking at her, and she went dull from here to there, like when you breathe on a glass. ... Sixty years I've been hearing her, and now I can hear a goat."
const A_SHUT_IN := "She's gone quiet. I got up. I thought I'd gone deaf. ... No. It's quiet."
const A_SHUT2 := "I opened it and you've shut it. Between the two of us we've done one day's work. Here: a foreman pays at the end of the day."
const A_DONE_OUT := ["I tell him who goes in and who comes out. He doesn't need it. He likes it.", "It could be lit again. Not by me. Somebody will come who asks where the bellows are.", "The ones on the other side of the range must have noticed by now. I'd like to see their faces."]
const A_DONE_IN := ["So quiet. I'm not used to it. I drop nails so as to hear something.", "He's there, by the stove. I say good night to him.", "They tell me you can walk across her now. I crossed her every day, on the bridge, with my dinner in a cloth."]
const DONE := "The river of lava has gone out."

# ---- the others, with the river out
const AFTER := {
	"wenna": ["I've driven this year's stake. Farther back. ... You don't know how strange it is, to walk that way with the mallet.", "My grandmother never drove one farther back. I looked at them all, to see."],
	"wat": ["I crossed it. The river. On foot, with my hands in my pockets.", "At night it's so dark on that side. We had never needed curtains."],
	"nell": ["I've been to the other side and back! It's all like dough.", "There's a hole near here that breathes. If you shout into it, it answers from very far off."],
	"bess": ["They've dug out a house. The Marrows'. There was a hat on the hook.", "I know which one was mine. I've told them not to begin with that one."],
	"bryn": ["There's land there now. Black, but land.", "I've asked for the third house, when they get to it. To dig, not to keep."],
	"tansy": ["No fresh ash. We'll have to live off what there is. There's enough for three lives.", "We've begun on the houses. Nobody asked us to. You can't have a roof under your feet every day and not think about it."],
	"joss": ["The goats went over it before anybody. They're like that.", "It's warm still, if you lie down in the middle. Don't tell Tansy I lie down in the middle."],
	"odger": ["Bess and I were the last ones who knew where the street was. We've drawn it for them with a stick.", "I put my ear to the ground, out of habit. Nothing. Like a neighbour who's moved out."]}

# ---- things you look at
const P_SCRAP := "{key}  Take a piece"
const P_LOOK := "{key}  Look"
const P_WHEEL := "{key}  Hold to turn the wheel"
const P_KNOCK := "{key}  Knock on it"
const P_LEVER := "{key}  Lean on the bar with them"
const P_DOWN := "{key}  Climb down into the hole"
const P_UP := "{key}  Climb out"
const KNOCKS := ["It opens both arms, slowly, as if they weighed more than you.", "It looks at you, and at the door, and at you.", "It knocks back. Once."]
const LOOK_SCRAP := "It fell facing outwards."
const LOOK_HOUSE := "They have dug one of them out, down to the doorstep. Inside, a hat on its hook, and a broom somebody has just leaned there."
const LOOKS := {
	"lines": "Lines all along the wall, one above another. It ran full, then by half, and then only along the floor.",
	"drops": "It dripped from the roof while it cooled. Every drop is still halfway down.",
	"stake": "A stake, burnt to a stub, carried here from who knows what year. It has 31 notches.",
	"leaf": "There's light up there, through a crack no wider than your arm, and it's green."}
const TITLE := "The empty tunnel"

const STEPS := {
	"him": "Go up to the Forge and hold the Guardian until it can't get up. Aldous will be behind you.",
	"him_in": "The Guardian won't let anybody in. Aldous has asked you for a piece of it.",
	"take": "Pick up a piece of the Guardian, in front of the Forge.",
	"piece": "Take the piece to Aldous.",
	"wheel": "Shut the valley's door, with the wheel in the last hall of the Ember Forge.",
	"blocked": "The wheel pushes back. Ask Aldous why.",
	"dig": "They are digging out the drain, at the foot of the range beyond the river. Give them a hand.  {n}%",
	"again": "The drain is clear. Now the wheel should turn.",
	"tell": "The valley's door is shut. Tell Aldous."}

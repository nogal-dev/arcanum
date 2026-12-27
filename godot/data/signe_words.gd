class_name SigneWords
## What is said in "Three and one" (v0.120), and by what the hill keeps. Translations in i18n/quarry.csv.

const STEPS := {
	"ask": "Find out what became of Signe. Thora has been told for twenty years that nobody knows.",
	"tag": "You have Signe's tag and her lamp. Decide who you tell, and what.",
	"heart": "The other thing Thora asked for: that what beats under the mine goes quiet.",
	"pay": "The ground has stopped shaking. Thora wants a word.",
	"door": "Thora is waiting at the door of the covered gallery.",
}

# ---- Thora asks
const T_ASK := "Two things, and I'm done asking. What's down there has to go quiet. It doesn't let me sleep, and it doesn't let the stone sleep either. ... And the other. Four went down to raise the weights, that day. Three came up. The one who didn't was my sister. Signe. Dunstan says he doesn't know. He's been saying it for twenty years."
const T_ASK_QUIET := "The ground has stopped. I woke up and it was morning; I'd forgotten that could happen. That's one thing I don't have to ask you for. The other I do. Four went down to raise the weights, that day. Three came up. The one who didn't was my sister. Signe. Dunstan says he doesn't know. He's been saying it for twenty years."
const Q_TAKE := "I'll find out."
const Q_WHO := "Who were the four?"
const T_WHO := "Signe, Dunstan, Ansel and Rook. Yes, that Rook. A weight each. When all four are up, the slab comes down, and then you run. There was nothing more to it."
const T_CANARY := "Take this. It was in Rook's crate. It went down with the four of them, for the roof: it sings before the blow comes. That day it sang, and three of them heard it."
const T_LOOK := "Start with the board by the way in. Four hooks. I hung it myself."
const T_YET := ["Anything? ... No. I can see it isn't.", "She was the quick one of the two of us. That's what I don't understand.", "There were two ways out, that day. The big one, and one on the north side, for when you're in a hurry. The falls took that one."]

# ---- what you tell her
const Q_UP := "Her counterweight was up. She did her part."
const T_UP := "Up. ... Up, and she had time to chalk her name. She always signed everything. ... It isn't much. It's more than I had this morning."
const Q_TELL := "She was behind a door, in the covered gallery. Barred from outside."
const T_TELL := "From outside."
const Q_LAMPS := "There are three lamps. The last one, beside the door, is Dunstan's."
const T_LAMPS := "... Did she take long?"
const Q_FOUR := "Four days. She marked them."
const T_FOUR := "She'd have been knocking. Three and one, three and one. That's how you say there's people inside. ... He was up here. We were all up here, telling each other nobody knew. ... Give me the tag. And go and have something hot. I've got to talk to somebody."
const Q_LAMP := "I found her lamp."
const T_LAMP := "That's hers. That dent is mine: I dropped it. She didn't speak to me for a week. ... Where was she?"
const Q_QUICK := "Below. It was over at once."
const T_QUICK := "At once. ... Twenty years I've been thinking it was slow. ... Thank you. I'm going to hang it by the door."
const Q_NOT_YET := "Not yet."

# ---- Dunstan
const Q_TAG := "(Put Signe's tag in his hand)"
const D_TAG := "... Where was it? No. I know where it was. ... I heard her. Three and one, three and one. And I heard what was coming behind her. I put the bar on and I ran. I've told myself it wasn't her. Twenty years. ... Was it quick?"
const Q_TRUTH := "Four days. She marked them on the door."
const D_TRUTH := "Four. ... I was up here. I was up here, eating soup. ... Leave me the tag. Tomorrow I'll tell it. Me, with everybody there."
const Q_LIE := "Yes."
const D_LIE := "... Good. ... That's good. Leave me the tag. Tomorrow I'll tell it. Me, with everybody there."
const D_SOON := "Tomorrow. I said tomorrow."

# ---- Rook, on his rope
const Q_THREE := "What do three knocks and one mean?"
const R_THREE := "There's people in here. Any miner knows that. ... I know where she is. I know who put the bar on. It's a good story. It's worth one knot."
const Q_CUT := "(Cut the rope)"
const R_TELL := "The covered gallery. High step, north side, where two falls cut it off. You get in from above, if your knees are good. There's a door. My lamp hangs in there, and Ansel's. The last one is Dunstan's. ... I went back to that mine for the ore. He never went back at all."
const Q_NO := "You stay where you are."

# ---- the board, the chalk, the gallery
const LOOK := "{key}  Look"
const RULE := "GOING DOWN, TAKE YOURS. COMING UP, HANG IT."
const TAGS := {
	"signe": "There's nothing on the hook. In the wood there's a pale round mark, the size of a tag.",
	"signe_back": "There's a tag on it now. Somebody has polished it.",
	"dunstan": "Dunstan's hangs with its face to the wood.",
	"dunstan_out": "Dunstan's has been turned round. It faces out, like the others.",
	"ansel": "Ansel's has one edge worn thin, from turning it between his fingers.",
	"rook": "Rook's hangs crooked. He didn't stop to see to it."}
const CHALK := "In chalk, beside the counterweight: SIGNE. UP. And a line under it, pressed hard."
const IN := "{key}  Go into the gallery"
const LAMPS := {
	"ansel": "A miner's lamp on a nail, out for twenty years. ANSEL, on the handle.",
	"rook": "The second lamp. ROOK. The nail is in crooked: he was in a hurry.",
	"dunstan": "The last lamp. DUNSTAN. It hangs right beside the door. Whoever hung it had already shut it.",
}
const BAR := "{key}  Lift the bar"
const BARRED := "The bar is on this side."
const MARKS := "Hammer marks in the wood, always the same: three together, and one. Dozens, as high as somebody sitting can reach. To one side, four scratches in a row."
const SHE := "She is sitting against the rock, facing the door, with a hammer across her knees and the fourth lamp beside her. The tag round her neck says SIGNE."
const TAKE := "{key}  Take her tag and her lamp"
const TAKEN := "Signe's tag, and her lamp."
const NOBODY := "They have taken her out of here. The marks are still on the door."
const GRAVE := "SIGNE. Cut deep, by somebody who took their time. Beside the name, three strokes and one."
const CRATE := "A crate of ore with my name on it, in red chalk. It is cold, and it doesn't beat."
const LAMP := "Signe's lamp, lit."
const EMPTY := "The bed is made and the fire is out. He has taken his bowl and his pick. On the hooks by the door there is still no lamp."

# ---- once it is told: who, then what each says
const AFTER := {
	"thora": {
		"thora": ["We buried her by the trench. I cut the stone myself.", "We're one fewer at the barrier. We manage.", "I'd rather know. Write that down in that book of yours: I'd rather know."],
		"dunstan": ["She didn't shout. I'd have liked her to shout.", "This one's been finished with for two hundred years, and look at it. It's got ivy. It's got over it.", "Somebody leaves me a pot by the ramp in the evenings. I don't ask."],
		"roald": ["The pot always comes out too big. Somebody has to eat it.", "I go for a walk in the evenings. With a pot. Is there a law against it?"],
		"ansel": ["I was the first out. I counted two behind me, and I thought: there's one still to come. ... I've been counting ever since."],
		"jory": ["Dunstan's door is open and there's nobody in. Everybody knows why, and nobody tells me."],
		"merrin": ["Twenty years I've eaten at the same table as him."],
		"aila": ["I'm not saying he did right. I'm saying I wasn't there."],
		"berit": ["I washed his shirts yesterday. It was out of habit. ... I hung them out all the same."],
	},
	"dunstan": {
		"thora": ["He told it himself, with everybody there. I didn't answer him.", "Three steps. He works three steps from me. I've measured them.", "We carried her out between us, he and I. Not a word, the whole way."],
		"dunstan": ["She hasn't sent me away. I keep waiting for it.", "I've put my lamp on its hook. By the door, at home. It was time."],
		"roald": ["Now nobody wants to sit between those two. It's always me."],
		"ansel": ["I was the first out. I counted two behind me, and I thought: there's one still to come. ... I've been counting ever since."],
		"jory": ["He told it standing up, with his cap in his hand. Nobody knew where to look. I looked at the cap."],
		"merrin": ["I'd never seen him without his cap."],
		"aila": ["It takes more to say it than to go down there. I think so."],
		"berit": ["They came to supper, both of them. At opposite ends. But they came."],
	},
	"lamp": {
		"thora": ["I light it every night. It's silly. She knew the way.", "At once, you said. I sleep better."],
		"dunstan": ["You've been in there. I can see it in the way you look at me.", "You haven't told her. ... I don't know whether to thank you.", "She lights it, and I see it from my window. Every night."],
		"jory": ["There's a lamp at Thora's now. She doesn't let me blow it out."],
	},
	"none": {
		"thora": ["Up, and signed. That's Signe all over.", "They're clearing the falls in the north. Slowly. There's no hurry any more."],
		"dunstan": ["What are they clearing the north for? There's nothing there."],
	},
}
const D_HILL := "The hill did nothing. ... I used to say it always wins. The hill did nothing."
const D_NIGHT := "Quick, you said. I tell it to myself at night."

# ---- they clear the north, and there is a door
const T_CLEARED := "They've cleared the falls in the north. I went in by myself. I put my hand on the marks."
const T_WAITS := "Mage. Stop there. ... They've cleared the falls in the north. There's a door, barred from outside, with three lamps by it. And on the inside there are marks. Three and one. And four scratches."
const Q_SPARE := "I wanted to spare you."
const Q_SILENT := "(Say nothing)"
const T_TOO := {
	"lamp": "At once, you told me. ... Four days. He knew it, and you knew it, and I lit a lamp every night like a fool. ... You too.",
	"dunstan": "He told me it was quick. He wasn't lying: that's what you'd told him. ... Four days. That was the one thing neither of us had to be spared. ... You too.",
}
const T_GO := "The road is everybody's. The row isn't."
const COLD := {
	"thora": "(She looks at you, and goes on with what she was doing.)",
	"dunstan": "Don't stand here with me. You'll only make it worse for yourself.",
	"jory": "I'm not allowed to talk to you. ... I'm sorry.",
	"roald": "Mind the cart.",
	"merrin": "(She turns her back on you.)",
	"aila": "The wagon works. That's all I've got to tell you.",
	"ansel": "I kept quiet for twenty years. You had one day to do better.",
	"berit": "There's no bowl for you today.",
	"hedda": "They say not to.",
	"wilmot": "I've only just got here. I don't want any trouble.",
}
const SHUT := "Barred. There is somebody in there, and they aren't going to open."
const T_GUIDE := "They've cleared the falls in the north, and there's a door. Barred from outside. ... I haven't opened it. I want you there."
const Q_COME := "Let's go."
const G_OPEN := "Ansel. Rook. ... And that one is Dunstan's. ... Open it. I can't."
const G_SEE := "Signe. ... Three and one. Can you see it? Three and one. And four days. ... He was up here. We were all up here. ... Come on. Help me with her."
const Q_HELP := "(Help her)"

# ---- and the ground goes quiet
const T_QUIET := "The ground has stopped. Roald put a bowl of water on the floor, and nothing. Flat. ... We've gone down for the veins. The first crate is here beside me, with your name on it. There's a guild in the capital with a wheel over the door. They'll know what it's good for. I only know how to dig it out."
const T_STILL := ["It's still beating. Under the slab, at the bottom of the mine."]

# ---- the stone that walks
const LONE := "A standing stone, all by itself. Behind it the grass is torn up in a line that goes a long way north."
const NEARER := "It was further away."
const PUSHED := "Something pushes you over. When you look, there is nothing there."
const GAP := "Eight stones in a ring, and a hole where another one stood."
const CLOSED := "The ninth goes into its place. In the middle of the ring, the ground sinks."
const DOWN := "{key}  Go down"
const WALL := "Nine stones, cut into the rock before anybody had iron. In the middle of them there is something with veins. They have their backs to it, and they are leaning."
const HANG := "{key}  Take it down"

# ---- Gerda and Clover
const G_FIRST := "Eleven, twelve... and that wretched Clover. Always lost somewhere. Last time I saw her she was heading north, along the rim of the pit."
const G_BYE := "I'll keep an eye out."
const G_LINES := ["Quarrymen look down. Somebody has to look at the rest.", "They like you, the sheep. It doesn't mean anything. They like Dunstan too."]
const Q_CLOVER := "Clover was below, in the high step, by an old gallery."
const G_CLOVER := "So that's where she goes. In by a gap she fits and I don't. ... She came back on her own last night, stinking of old stone. Here, cheese. And I'll tell you something, since you're one for walking. There's a ring of stones to the north-west. My grandmother used to count nine. I count eight. The other one is a long way south of it, by itself. I don't turn my back on that one."
const CLOVER := "{key}  Clover"
const FOUND := "She looks at you, chewing. Behind her, between two rocks, comes a smell of old stone and lamp oil."
const CHEESE := "Cheese from Gerda: double mastery and experience for {m} minutes."

# ---- the islet, the block
const CHEST := "{key}  Open the chest"
const BLOCK := "A great block with a row of oak wedges in it, dry as bone. Somebody meant to come back."
const OPENS := "The block opens like a book. Inside, from edge to edge, there is a shell. There was a sea here once."
const SHELL := "A shell as wide as a cartwheel, one half on each side. Nobody had ever seen it."
const BACK_SAY := "Behind that fall there is only rock."
const T_GUIDE_OPEN := "They've cleared the falls in the north, and there's a door. It was barred from outside. The bar is on the ground, and the dust on it is new. ... Somebody has been in there before us, and hasn't told me. ... I want you there."

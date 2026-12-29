class_name MissingWords
## What is said in "One is missing" (v0.157). Who says it and when is in MissingTalk.

const BYE := "Goodbye."
const Q_ON := "Go on."
const P_CUT := "Press {key} to look into the cut"
const P_SLED := "Press {key} to stop the sled"
const P_LADS := "Press {key} to talk to them"
const P_OPEN := "Press {key} to uncover him"
const P_BLOCK := "Take hold of the block: {key}"

const STEPS := {
	"told": "Look for him where nobody sweeps: in Ragna's ice, north of the village.",
	"found": "Ask Ragna who was in the block. She works outside the cut.",
	"race": "Catch the sled. It is going down the river on the ice, east of the lake, to where the ice ends.",
	"stopped": "The sled has stopped on the river, east of the lake. Go to it.",
	"push": "Take the block back to the lake's north shore, below the village. By hand, or with wind, water or earth.",
	"home": "Uncover him just after a beat, so that there is time.",
	"out": "Wait for the ice to melt.",
	"woken": "Talk to whoever is beside him.",
	"alive": "Torvald is out. He had only gone back for his scarf.",
	"dead": "Torvald came back to his village, and didn't wake.",
	"sold": "The block went to the capital, and you were paid for not having seen it.",
	"let": "The block went to the capital. You let it go by.",
	"late": "The block went to the capital. You didn't get there in time."}

const CRY := "It doesn't add up! Come here!"
const L_1 := "Thirteen beds, I said. So last night I took a lamp and went along the wall to see who each one was for. One by one."
const L_1_DEAD := "After what happened I wanted to know how many are still waiting. So last night I took a lamp and went along the wall. One by one."
const L_2 := "Four still at the front. Seven behind, if you hold the lamp low. And Halvard, right at the top, near the light. That's twelve."
const L_3 := "Fourteen went in and one has come out. There should be thirteen. I counted three times."
const Q_WHO := "Who is missing?"
const L_WHO := "Torvald. Sunniva's father. She was born the year after, she never saw him. Her mother always told her he was in there, but too far in to be seen."
const Q_WHERE := "Where haven't you looked?"
const L_WHERE := "We only sweep this side. The ice goes on round to the north, to where Ragna cuts. That's hers, she pays for it. Nobody goes there with a lamp."
const Q_GO := "I'll look."
const L_WAIT := ["Twelve. I've counted them again.", "I haven't said anything to Sunniva. What would I say to her?"]
const L_FOUND := ["Sawn out? With him inside? ... Ask Ragna. And I sold her the timber for that sled."]

const CUT_START := "All her cuts are as long as an arm. Except one."
const CUT_SPOTS := {
	"small": "Clean blocks, as long as an arm. That's what she sells.",
	"long": "This one is as long as a man. The saw went all the way round, without a slip.",
	"marks": "The saw marks are still sharp. It has beaten very few times since then.",
	"scarf": "At the edge there is something red. The end of a scarf, sawn through. It comes away in your hand."}
const H_LOOK := "look"

const R_COUNT := ["Someone missing? Count again. In this cold everybody counts badly.", "I only cut ice."]
const R_1 := "... Where did you get that?"
const Q_CUT := "In your cut. Who was in the block?"
const R_2 := "A dead man, I thought. They all said so. There's a gentleman in the capital who pays for rare things, for his cellar. He gave me half in advance, and I spent it on saws."
const Q_BELL := "You heard the bell. They're alive."
const R_3 := "I heard it. I said nothing, and I sent the sled off early. It's on the river by now. Where the ice ends there's a cart waiting."
const Q_FISH := "There's a fish swimming in a bucket by the wall. I took it out of that same ice."
const Q_SEEN := {"solveig": "Solveig walked past your door.", "yrsa": "Yrsa laughs all day long. You've heard her.", "carter": "Hemming asked you what you sell."}
const Q_HER := "This is Sunniva. He's her father."
const Q_HER_ALONE := "That scarf is Sunniva's stitch. He's her father."
const S_HER := "My mother knitted that. I'm twenty-nine years old. I've never heard his voice."
const Q_OUT := "Get out of here, before I tell them."
const Q_SHARE := "And what is my part?"
const R_DEAD := "You've already got one out, and what did you have? Somebody to bury. That's what he is. I'm sorry, but it is."
const R_WHITE := "... It swims. ... I've slept next to that block. I put my lamp on it."
const R_WHITE_SEEN := "... Yes. I saw that. I've been telling myself for days that it was somebody else's business. I put my lamp on that block."
const R_WHITE_HER := "... I didn't know he had anybody. I didn't ask. I put my lamp on that block."
const R_HORN := "Two blasts and they stop, wherever they are. Go. My two lads will do what you tell them. I'm coming to the shore with the saws."
const Q_RUN := "Leave."
const R_OUT := "I'm going. I've got my saws and half the money, and you've got a river to run along. You won't catch them."
const R_SHARE := "... Sixty crowns. You haven't been in my cut, and there's no scarf. We're neither of us bad people, are we?"
const Q_TAKE_IT := "Take the sixty crowns. (He goes to the capital.)"
const Q_BACK := "No. Talk about the sled."
const R_AFTER_SOLD := ["It got there with its corners on. He's delighted with it.", "We don't need to say hello, you and I."]
const R_AFTER_LET := ["They told me you let them go by. I'd expected something else from you. I think I'd hoped for it."]
const R_WAIT := ["Two blasts. They'll have stopped on the river. Go on, I'm coming with the saws."]
const R_AFTER := ["I've given the gentleman his half back. I'll be cutting ice until I'm sixty. Good. For props, this time.", "I cut one arm at a time, and I hold a lamp behind it first."]

const S_SHOW := "Do you know this stitch?"
const S_1 := "It's mine. ... No. It's my mother's. I got it from her. Where was it?"
const Q_WAS := "In the ice, on Ragna's side. Somebody has sawn out the block."
const S_2 := "She told me he was too far in to be seen. Every day of my life I've said good morning to the wrong wall."
const S_3 := "I'm going with you to see Ragna. I want her to say it to my face."
const S_WITH := ["You talk. If I start, I won't stop."]
const S_RUN := ["What are you doing here? Run!"]
const S_NONE := ["Leif has been out all night with a lamp. He won't look at me, and he won't tell me why."]

const H_1 := "Ragna's ice. It's going to the capital, and we're late."
const H_1_STOP := "Two blasts, that was. What's happened?"
const Q_ALIVE := "There's a man in there, and he's alive."
const H_2 := "... We've seen it. There's a small light in there, every time it beats. Einar said it was the sun."
const Q_LEAVE_IT := "Leave the block here."
const H_GONE := "Here it is. We were never on this river."
const H_HELP := "Tell us where to, then. There's a bucket. We'll wet it for you and take the other end."
const Q_SHORE := "Back to the village."
const Q_PASS := "Carry on. I've seen nothing. (He goes to the capital.)"

const THIN := "The ice is getting thin. Wait for the beat, or wet it."
const BARE := "His face is out! He can't breathe in there!"
const FLOATING := "It's floating. It won't move until the beat."
const LEAD := "The ice is opening! The beat will close it."
const WHOLE := "The beat has covered him again."
const DIMMER := "His light is dimmer."
const ENDED := "His light has gone out."
const HOME := "It's on the shore. They've all come down."
const TOO_LATE := "It has beaten too soon! He was waking up in there!"
const GONE_BY := "The ice ends here. They've put him on the cart, and the cart has gone."
const WAITING := ["Easy. Easy with his arm.", "Is he breathing? Is he?", "Another blanket!"]
const COME := "Now! Straight after a beat!"

const T_1 := "Ingrid! I've got it! ... Where's Ingrid? I told her I was only going back for the scarf."
const S_A := "She told me you were too far in to be seen."
const T_2 := "And who are you? You've got her nose. Has she got a sister?"
const S_B := "I was born the year after."
const T_3 := "... She hadn't told me. That night she said: \"Come back quickly, I've got something to tell you.\" And I went for the scarf."
const S_C := "It's cut. I'll finish it for you. I know the stitch."
const D_1 := "He's younger than me. He has my nose. ... It was the other way round, wasn't it?"
const D_2 := "He went back for a scarf. She never knitted another one. She taught me the stitch, and she never told me why she didn't use it."
const D_L := "Eskil and I will see to him. Go with her."
const L_END := "That's the count, then. Nobody missing."
const Q_TAKE := "Take it (+{xp} experience)"
const Q_LEAVE := "Leave."
const Q_SORRY := "I'm sorry."

## If they took him away: she asks, and what you answer.
const S_ASK := "Leif's told me. About the count. That there was a cut in the ice, as long as a man. ... Did you catch it?"
const Q_LATE := "No. I didn't get there in time."
const Q_LET := "I had it in front of me, and I let it go."
const Q_LIE := "There was nobody in there. Only a scarf."
const S_LATE := "Then he's somewhere. That's more than I had yesterday. In the capital, you say? I've never been to the capital."
const S_LET := "... You had him in front of you. ... Go away. I don't want to see you in this street again."
const S_LIE := "Only a scarf. ... Well. Give it to me, then. That's mine."
const S_AFTER := {"late": ["A gentleman with a cellar. How many can there be?", "I'm saving up for the coach. And I'm knitting the other half of the scarf."],
	"let": ["..."], "lie": ["I've put the end of the scarf on the shelf. It's odd. It's been sawn, that. Not torn."]}
const L_AFTER_LET := ["Twelve beds. And Ragna's hut is empty: we threw her out. We'd have liked to throw somebody else out too.", "Sunniva doesn't come out."]
const L_AFTER_LATE := ["Twelve in the ice, and one in a cellar. We threw Ragna out. It didn't make me feel any better.", "If you go to the capital, look down."]
const L_AFTER_LIE := ["Only a scarf, you say. ... I counted three times."]
const L_AFTER_ONE := "Twelve in the ice, one out here and one of Eskil's graves. It adds up. I wish it added up some other way."

const AFTER := {
	"alive": {
		"torvald": ["She's older than I am, and she's my daughter. I'm getting used to it by the morning, and at night I lose it again.", "Ingrid never used that stitch again? ... It was a good stitch.", "I went back for a scarf. Remember that, the next time you forget something."],
		"sunniva": ["He sings in the mornings. Nobody had told me that he sings.", "I've joined the two halves. You can see the join. I like it that way."],
		"leif": ["Twelve in the ice and two out here. Now it adds up.", "He's asked me for a hammer. He was a carpenter too. I've got a rival who's thirty years behind."],
		"gro": ["Torvald! I danced at his wedding. He asked me whether my knees still hurt. My knees."],
		"ilse": ["Sunniva used to say good morning to the wall beside me. She doesn't come any more. She's got him at breakfast."],
		"eskil": ["I had a grave for him, too. I've planted onions in it."]},
	"dead": {
		"sunniva": ["Now I know where he is. It isn't nothing.", "I've finished the scarf. It's on him."],
		"leif": ["Twelve. It adds up now. I wish it didn't."],
		"gro": ["I danced at his wedding. Ingrid was so happy that she stepped on everybody's feet."],
		"ilse": ["At least he's home. The other thing would have been worse. I tell myself that."],
		"eskil": ["Beside Ingrid. She had kept him the place. She paid me for it, years ago, and I never asked her why."]}}

## The notes, as you find them out.
const N_COUNT := "Leif has counted twelve in the ice. There should be thirteen."
const N_WHO := "The one missing is Torvald, Sunniva's father. She never knew him."
const N_CUT := "On Ragna's side there is a cut as long as a man, and the end of a red scarf in it."
const N_STITCH := "Sunniva knows the stitch: it is her mother's."
const N_KNEW := "Ragna sold him to a gentleman in the capital, for his cellar. When she found out that they live, she hurried the sled."
const N_ICE := "In the open the ice round him melts. The beat covers him again, all the better if he is wet."
const N_CELLAR := "In a cellar in the capital there is a man in a block of ice, alive."

class_name AdventurerWords
## What is said and written in the adventurers' guild (v0.168).

## The papers: title, what it says, who signs it, where.
const PAPERS := {
	"hole": ["Stone things at the drinking hole", "Five of them, sat round the water in the old hollow, east of the houses. My sheep won't go down. They're not doing anything. They just don't move, and then they do.", "G., shepherd", "Greystone Quarry"],
	"willows": ["Trouble in the willows", "I cut willow for baskets, by the road to the salt. Something calls the water up out of the ground there, and it has had my knife and one of my shoes.", "The basket maker", "Saltmarsh"],
	"stakes": ["They burn the carts by the stakes", "Lizards. If you slow down to look at the stakes they spit at the canvas. I have lost two canvases. I have stopped looking at the stakes.", "A carter", "Cinder Road"],
	"horses": ["Hawks at my horses", "On the old paved road, halfway up. They go for the eyes. A coach without horses is a shed.", "Rusk, coachman", "Galecrag"],
	"wheels": ["Frozen wheels", "They wait where the road goes into the snow, and freeze your wheels to the ground. Then they come and look at you. We got the wagon out. Not the cheese.", "A company of traders", "Rimewater"],
	"sight": ["In sight of my wall", "On the bend below the tower road. I can see them from the gate. They can see me. I can't leave the gate, and they know it.", "Sergeant Aldith", "The Sunward Rise"],
	"flasks": ["Six flasks, to Hollowmere", "For Ysolde, at the inn. Blown thin, so they weigh nothing and stand nothing. One blow, one flask. You're paid by the flask.", "Ilvo's glassworks", "Hollowmere"],
	"lampglass": ["Six lamp glasses, to Rimewater", "For Leif, the carpenter. He goes about the ice at night with a lamp and no glass on it. You're paid by what gets there whole.", "Jessup, tools", "Rimewater"],
	"eggs": ["Six goose eggs, to the Saltmarsh", "For Sanna, in the village on stilts. They're warm, and I want them to stay warm. Don't get hit with them on you.", "Dorrit, of the market", "Saltmarsh"],
	"hive": ["A hive, with bees, to Hollowmere", "For old Maren. Her bees died and she won't say why. They sleep if you walk. They don't if you run.", "Sefa, herbalist", "Hollowmere"],
	"flour": ["Flour, to the quarry", "Six sacks every fortnight, and every fortnight I get there with four. They come out of the rocks, about so high, take one each and run. It isn't even to eat.", "Bertil, miller", "Greystone Quarry"],
	"oil": ["Lamp oil, up the Cinder Road", "Six barrels for the ash gatherers. Barrels of oil, lizards that spit fire, and me sitting in front. I don't need anybody brave. I need somebody with water, or quick hands.", "Hazel, carter", "Cinder Road"],
	"cloth": ["Cloth, through the wind", "Six bolts, good ones, to my pitch in the travellers' field. Last time I got there with two, and there is a scarecrow up there better dressed than me.", "Tobbe, draper", "Galecrag"],
	"corwen": ["Corwen is lost again", "He went out to draw a map. He has a bag of ink and no sense of where he is. If you hear somebody shouting that he isn't lost, that's him. Bring him to the road.", "O., for the guild", ""],
	"agda": ["Agda goes out at night", "She waits for the boats, on the old jetty behind the last houses. There haven't been any boats for forty years. Everybody has told her so, and it hasn't helped. Bring her home before the cold gets into her.", "Ysolde", "Hollowmere"],
	"fitch": ["Our good friend Fitch", "Thin, wears a cap, and gets hiccups when he's nervous. He owes us nothing at all and we only want to see him. Take him to the guild and we'll do the rest.", "Two friends of his", ""],
	"osgood": ["Osgood, again", "My brother collects plants. The ones he likes grow where nobody can get to, and he gets to them. It's getting back that he can't do. Make him a way out, please.", "Orla, his sister", ""],
	"hay": ["In my hay, asleep", "Damp hay gets warm, and there's a lizard that has found out. I want it out and I want the hay. Wet it and it goes stiff and you can carry it, for a while. The cage and two buckets are in the meadow. Alive: the guild wants it for the pit.", "Wat, at Wenna's farm", "Cinder Road"],
	"fold": ["One sheep too many", "I count them at night and there's one over. It's the one made of stone. When it has thrown its fist at you it just stands there until it grows another, and then you can push it. Mind my sheep. Alive: the guild wants it for the pit.", "Gerda, shepherd", "Greystone Quarry"],
	"trough": ["Something in the trough", "My horses won't drink. It's a drop as big as a dog, with a fish in it, and it spits. It'll follow you, but on dry ground there's less of it at every step: keep it where it's wet. There's a tub. Alive: the guild wants it for the pit.", "The coachman by the travellers' field", "Saltmarsh"],
	"wenzel": ["Wenzel, rank D", "Went up for hawks' eggs by the frozen gully with Garrod, eleven days ago. Garrod came back. Wenzel's chair is by the window.", "The master of the house", "Galecrag"],
	"roswitha": ["My wife is lost", "Roswitha. A wool hat in any weather, and one arm badly set. She isn't well and doesn't know what she says. She was seen on the road to the salt. I only want to be told where she is.", "A. Thole, chandler", "Saltmarsh"],
	"ember": ["A live coal", "The brazier at the gate has gone out, and it was always lit from the ash gatherers' fire. From theirs, not from any fire. Don't run with it.", "Harl, at the gate", "Hollowmere"],
	"iceblock": ["Ice, for a fever", "I have a carter upstairs who is burning up. The well's water isn't cold enough. A block from the ice quarry, already paid for, and don't dawdle: it won't wait for you.", "Ysolde", "Hollowmere"],
	"iron": ["The iron salamander", "It sat on my campfire and I broke my axe on it. It wasn't that size, nor made of that. It came along the bank of the river of lava.", "A charcoal burner", "Cinder Road"],
	"beats": ["The one that beats", "I went to look at my snares and my wet gloves froze on my hands. Then it stopped. Then again. It has a light in its chest. It had been eating the blocks at the ice quarry.", "Anders, who lays snares", "Rimewater"],
	"heap": ["The Heap", "Big as a barn, in the marsh, coming in from the mud. I threw a stone at it and it opened round the stone and shut again. Rank C or don't bother.", "Seen by Lisbet", "Saltmarsh"],
	"sickles": ["Something that cuts", "Two of mine this month, waiting for the coach at night, up on the Galecrag. They fall over, and when they get up there's a cut on the leg, clean as a razor's. It doesn't bleed and it smells of herbs. Nobody has seen who does it.", "The coachman by the travellers' field", "Galecrag"],
	"deaf": ["The Deaf One", "Stone, long, under the quarry. It doesn't see and it doesn't hear, and it knows where you put your feet. For whoever wants to go up to C. Not alone.", "The master of the house", "Greystone Quarry"],
	"spikes": ["The one that throws its arms", "By the diggers' old road, with lizards. It throws both arms at you, and then stands there while they grow back. It's in that while that you have to be brave. I wasn't.", "A digger", "Cinder Road"],
	"woodcut": ["No wood this month", "North of the village on stilts. Arrows of ice out of the willows, and when you run from the arrows the ground opens its mouth. I have told Sanna we'll burn the chairs.", "The woodcutter", "Saltmarsh"],
	"ledge": ["The wet ledge", "Where the path goes into the cloud. They come round behind you, and it's narrow. One of ours went for herbs and came back without the basket and without the herbs.", "The people of La Calma", "Galecrag"],
	"nails": ["To whoever takes the nails", "I count them. Every night. I am missing eleven.", "O.", ""],
	"boot": ["Found: one boot", "Left foot. In the second pit cell. There is still some foot. Ask at the counter.", "O.", ""],
	"jar": ["The green jar on the shelf", "is not a drink. For the last time.", "O.", ""],
	"chair": ["The chairs by the window", "are taken. You know whose they are. Sit somewhere else.", "", ""],
	"song": ["Wanted: whoever sings", "at the third bell of the night under my window. I don't want him to stop. I want him to learn another one.", "Berta, at the inn", ""],
}

const SHORT := {      # for the journal and the card on the screen: what you have to do now
	"hole": "Clear the drinking hole in the old hollow of the quarry", "willows": "Clear the willows by the salt road, in the marsh",
	"stakes": "Clear the row of stakes on the Cinder Road", "horses": "Clear the old paved road in the Galecrag's long valley",
	"wheels": "Clear the road where the snow begins, in Rimewater", "sight": "Clear the bend in the road below the capital's gate",
	"flasks": "Take the flasks to Ysolde, in Hollowmere", "lampglass": "Take the lamp glasses to Leif, in Rimewater",
	"eggs": "Take the eggs to Sanna, in the marsh", "hive": "Take the hive to Maren, in Hollowmere",
	"flour": "Go with Bertil's cart, from where the road comes into the quarry", "oil": "Go with Hazel's cart, from where the Cinder Road begins",
	"cloth": "Go with Tobbe's cart, from where the road comes into the Galecrag",
	"hay": "Take the salamander out of Wat's haystack, alive, at Wenna's farm", "fold": "Take the stone sprite from among Gerda's sheep, alive, in the quarry",
	"trough": "Take the drop out of the coachman's trough, alive, in the marsh",
	"wenzel": "Look for Wenzel by the frozen gully, in the Galecrag", "roswitha": "Look for Roswitha on the road to the salt, in the marsh",
	"spikes": "Clear the black field by the diggers' old road, on the Cinder Road", "woodcut": "Clear the willows north of the village on stilts, in the marsh",
	"ledge": "Clear the wet ledge where the Galecrag's path goes into the cloud",
}
const SHORT_RISE := "Tell the master of the house"
const RISE_NOT_YET := "He wants four papers paid before this one."

# ---------------------------------------------------------------- up to rank C (v0.171)
const Q_RISE := "The Deaf One: it's done"
const M_RISE := {"dead": "Three went out, and I've counted three coming in. That's the part I pay for. The rest, Gorm has told me, and it took him four words. {c}. Give me that D.",
	"alive": "Brida says you let her go. Gorm says so too, and doesn't look sorry. The paper said to be rid of her, and she's rid of. {c}, not a crown more, and don't pin that on my beam. Give me that D."}
const Q_C := "Take the C"
const M_GROUP := "C, the three of you. Now listen, because I say it once. Nobody at C goes out alone and comes back for long. You've been out with both. Ask one of them, at the table, and mean it: a group is who comes back for you. The other one won't be sulking, they've had offers."
const M_CHOOSE := "Brida or Gorm. I can't choose for you. I've got my own ghosts to choose for."
const NOTE_CHOOSE := "Brida or Gorm: I have to ask one of them, at their table in the hall."
const M_HAVE := ["Two at that table, and one stool to spare. Leave it there. It'll fill up.", "Odile says you've been counting the stools. So do I. Everybody's."]
const O_RISE := "That one isn't mine. He pays it himself, out of the good box."

const BRIDA := ["If it comes at you, you get behind me. If it comes at me, you do whatever it is you do.", "Seven years with this shield. It has had four handles.", "I don't talk about where I'm from. You can stop asking it with your face."]
const GORM := ["I count them. Beasts, only.", "I'm not slow. I arrive once.", "People move their chair when I sit. The chair makes no difference."]
const OFF := {"brida": "I've read it too. Take it off the nail and we'll be there before you: the high step, north of the rail.", "gorm": "If you take that paper, I'm on it. He said so."}
const JOIN := {"brida": "I was waiting to see which of us you'd come to. If I say yes, it's yes. I don't leave people on the road, and I'll ask the same of you.",
	"gorm": "Me. ... You've seen what I do. You haven't asked where I learnt it. If you want it like that, then yes."}
const Q_JOIN_ME := "Come with me. For good."
const Q_SURE := "For good means the days I'm paid and the days I'm not. Ask me again."
const Q_YES_GROUP := "Come with me."
const NAME := "What is your group called?"
const NAMED := {"brida": "{name}. ... It'll do. I've fought under worse.", "gorm": "{name}. Somebody will have to write it. I'll hold the board."}
const OTHER := {"brida": "Gorm's a good one. Don't let him carry everything. I've gone in with four brothers from the high street: they've never had anybody to stand behind.", "gorm": "You picked right. She'd have said the same of me, louder. I'm with Lisbet's cousins now. They're small. They stand behind me."}
const NOT_NOW := {"brida": "I saw what happens to your people. No.", "gorm": "There was an empty chair at your table. I don't sit in those. I used to be the reason for them."}
const DEAD_ONE := {"brida": ["You did well to say it to him out loud. He needs that, somebody saying it."], "gorm": ["Forty-one with yours. She was tired already. It counts the same."]}
const LEFT_ONE := {"brida": ["I keep thinking of her going off. What does something like that run away from?"], "gorm": ["Forty. It could have been forty-one. I slept."]}
const FREE_DAY := "One day · free. It's my turn."
const FREE_IN := "The next one for nothing is in {t}."
const RENAME := "Let's change the group's name."
const BASTIAN := ["I sew. I don't fight. If I'm fighting, something has gone wrong with everybody else.", "The one with nine fingers brought me the tenth in a handkerchief. It was too late. I kept the handkerchief.", "Wash it, keep it shut, and don't show it to Hobb. He pokes them."]
const LOW := "You wear a D. I'm not allowed to go out under anybody lower than me, and I'm not sure I'd want to."
const RISEN := "Rank C"
const GROUP_LINE := "Your group"
const ROLE_C := "Adventurer, rank C"
const CORWEN_WHERE := {
	"quarry": "Look for Corwen in the pine wood west of the quarry's houses", "marsh": "Look for Corwen where the marsh's willows meet the snow",
	"cinder": "Look for Corwen south of the buried village", "crag": "Look for Corwen in the Galecrag's long valley, off the paved road",
}
const CORWEN_LAST := {
	"quarry": "He was drawing the pine wood west of the quarry's houses.", "marsh": "He was going to find out where the willows end and the snow begins.",
	"cinder": "He said there was nothing drawn south of the buried village.", "crag": "He was following the old paved road up the long valley, and thought the bends unnecessary.",
}
const SHORT_RAG := "Untie the red rag from its stake"
const SHORT_BACK := "Take it to Odile, at the adventurers' guild"
const SHORT_LEAD := "Take Corwen to the road"
const NONE := "I carry no papers from the board"

const TAKEN := "Paper taken: {name}."
const FULL := "Three papers at once, no more. It's the rule of the house."
const NO_RANK := "Only for those with a badge."
const RANK_C := "For rank C. You can read it."
const ONE_PARCEL := "You already have a parcel on your back."
const U_READ := "Read it"
const U_TAKE := "Tear it off"
const PAY := "Pays {c}"
const PAY_EACH := "Pays up to {c}"
const RANK := "rank {r}"
const FOLDED := "Folded and sealed. Only rank {r} opens it."

const PAY_HUNT := "Pays {c}. Alive, less."
const P := {"board": "[{key}] Look at the board", "gate": "[{key}] Raise the gate", "rag": "[{key}] Untie the rag", "corwen": "[{key}] Talk to Corwen", "roswitha": "[{key}] Talk to her", "wenzel": "[{key}] Look closer"}

# ---------------------------------------------------------------- the trial
const NOW_TALK := "Go down to the pit, under the guild's hall. The master is waiting"
const NOW_PIT := "Raise two of the three gates in the pit, and deal with what comes out. The ground in front of each says something"
const NOW_BADGE := "Talk to the master, in the pit"
const NOTE_TOLD := "Three gates. He wants what is behind two of them, and I choose which."
const NOTES := ["In front of the first, soot, and the marks of two bellies dragged along the ground.", "In front of the middle one, the flags are broken where it put its feet. Two of the bars are new.", "In front of the third it's wet, and there are no footprints."]
const NOTE_LEFT := "It was about the third gate: knowing which one to leave shut."

const M_DARK := "No. It isn't the magic, we've had mages. It's that I look at you and count my people. Go and be somebody else for a while, and come back."
const M_FIRST := "Looking for work, or for the inn? The inn is next door, with the singing. This is where people go out from, and where I count them when they come in."
const M_WHAT := "People write down what they can't deal with, and pin it to that board. We go. We're not the tower and we're not the guard: nobody sends us. You need a badge, that's all, and a badge you get downstairs."
const M_RULES := "There is one. You come back with whoever you left with. The rest, Odile will shout at you as you break them."
const M_ARM := "It's in the Galecrag, with a ring on it. If you ever find it, I'd like the ring back."
const Q_JOIN := "I want a badge."
const Q_WHAT := "What do you do here?"
const Q_RULES := "Are there rules?"
const Q_ARM := "What happened to your finger?"
const M_ASK := "Then come down to the pit. Three gates. I want what's behind two of them, dead, and I don't care which two. Look at the ground before you choose. I mean that."
const Q_YES := "Let's go down."
const M_WAIT := "Two gates. Take your time. They're not going anywhere, and neither am I."
const M_TURN := ["Go on.", "The ground. Look at the ground."]
const M_BIG := "That one?! ... All right. All right. Keep moving!"
const M_ONE := "That's one. Another."
const M_TWO := "That'll do! Come here."
const M_FALL := "I shut it again. Drink something. When you want to, they're still there."
const M_LEFT := "You left the middle one shut. That was the trial. Hitting things, anybody can do; I've buried plenty who could. This is yours. D, like everybody. Upstairs there's a board. Start small."
const M_OPENED := "You opened the middle one. And you're alive, so I have to give you this, because I said two gates and I keep my word. But I've been to the funerals of people who did what you've just done. D. Start small. Smaller than you'd like."
const Q_BADGE := "Take the badge"
const M_AFTER := ["Two came back this morning. Two had left. Good day.", "They all ask about the finger. Nobody asks about the ring.", "Upstairs is for rank B. There's a table and a better fire, that's all. Don't tell them.", "Read a paper twice. The second time, read what it doesn't say."]
const M_WINDOW := "One more chair by the window that's nobody's. I'll have it moved to the fire."

# ---------------------------------------------------------------- Odile
const O_NEW := "No badge, no paper. You can read them, reading is free. The badge is his business, the old man by the fire."
const O_DARK := "The board isn't for you any more. He told me to say it, and I'd have said it anyway."
const O_HI := ["Three papers at most, and one parcel. I tidy it every morning and by noon it's a henhouse.", "If one is missing, somebody else has it. They don't wait for you.", "Bring me the rag. No rag, no money. You wouldn't believe what people tell me."]
const Q_PAPER := "{name}: it's done"
const Q_BACK := "Give back a paper"
const Q_THIS := "This one: {name}"
const O_BACK := "It goes back on its nail. The nail I had already straightened, thank you."
const O_WHICH := "Which one?"
const O_CLEAR := "The rag. Good. {c}, and sign there. A cross will do."
const O_CARRY := "All of it whole. {c}. Now I'll have to find something to complain about."
const O_SOME := "{n} of six. {c}, then. The rest you can explain to the road."
const O_NOTHING := "None. Not one. No money, and I'll write to them myself, because you'd spill the ink."
const O_BEES := "The bees got there? And you? {c}. Put vinegar on that."
const O_CORWEN := "He came by. He says you were lost and he found you. {c}."
const O_CORWEN_DEAD := "Corwen? ... He always came back. That was the joke. ... There's no pay for this one. You wouldn't want it."
const O_WENZEL := "That's his badge. ... Give it here. It goes on the beam, with the others. How was it?"
const Q_CUT := "The rope was cut."
const Q_FELL := "He fell."
const O_CUT := "Cut. ... Say it again, lower. ... No. I'll tell the old man myself. Here, {c}. Go and have a drink, and don't look round when he comes over."
const O_FELL := "The gully. It's always the gully. {c}. Garrod will want to know."
const Q_ROS_TOLD := "She's raking salt in the marsh, by the huts."
const Q_ROS_HID := "I didn't find her."
const O_ROS := "The chandler's wife. He has been in three times. He has already paid, he's in a hurry. Well?"
const O_ROS_TOLD := "I'll send word to him. {c}. ... Did she look unwell to you?"
const O_ROS_HID := "No. Well, the marsh is big. I'll give him his money back. He'll want to shout at somebody, and I've got the afternoon free."
const Q_FINE := "All right"

# ---------------------------------------------------------------- the others in the hall
const HOBB := ["Shield first, face second. I got it wrong once. You can see where.", "You're the mage? Good. I like standing in front of people who throw fire. No, really. It keeps my back warm.", "Read the ground. Everybody reads the paper."]
const HOBB_OUT := "He said Wenzel had turned back. He sat there and said it, every day, with his soup. I passed him the bread."
const LISBET := ["I shoot at what somebody else has already hit. It isn't laziness. It's manners.", "I drew the Heap. Everybody laughs at the drawing. Nobody has gone.", "Hobb snores with his eyes open. Useful, on watch."]
const LISBET_HID := "You were in the marsh. You didn't find anybody. ... She's my sister. He broke her arm on a feast day, with people at the table. Take this. I'm not asking you."
const LISBET_HID_AFTER := "She writes. She says her hands sting and she sleeps all night."
const LISBET_TOLD := "She's my sister. They found her in the salt channel, face down. He paid on time, did he? Don't speak to me."
const LISBET_COLD := "(She turns her chair round.)"
const Q_TAKE := "Take the thirty"
const Q_KEEP := "Keep it. She'll need it."
const GARROD := ["Wenzel? He turned back at the second step. Cold feet. I went on alone.", "The eggs? Broke. All of them. Bad day all round."]
const GARROD_ROPE := "You found him, then. ... You'll have looked at the rope. He was pulling me off the ledge, do you understand? Both of us, or one. There's sixty here. It isn't for you to lie. It's for you not to talk."
const Q_SIXTY := "Take the sixty"
const Q_NO := "No."
const GARROD_PAID := "Good. That's how it is up there. You'll see for yourself one day, with somebody else at the end of the rope."
const GARROD_NO := "Then say it, or don't. I hear it every night anyway."
const GARROD_BOUGHT := ["(He lifts his mug to you, and doesn't look at you.)", "Nice weather. No wind."]
const Q_TELL := "Wenzel's rope was cut."
const M_CUT := "I know. I looked at Garrod's knife the day he came back, and then I looked at the floor. I've been waiting for somebody to say it ever since. He'll be gone by tonight, without the badge. It should have been me."

# ---------------------------------------------------------------- outside
const RAG_QUIET := "It's quiet here now. The rag on the stake is the proof: untie it."
const RAG_DONE := "You have the rag. Odile will pay you for it."
const RAG_BUSY := "Not with those things looking at you."
const BROKE := "One broken: {n} left"
const BROKE_ALL := "There's nothing whole left in the parcel."
const HUM := "The hive hums"
const LOUD := "The hive is awake!"
const LEFT := "Hand it over"
const GIVEN := "Delivered. Odile will pay you."
const TO := {
	"ysolde": ["Flasks! Thin ones, look at that, you can see my fingers. I'd been pouring it into a boot. A clean one.", "Well. The ones that got here are lovely."],
	"leif": ["Glass. For the lamp. Do you know how many times the wind has put it out, right when I'd got to the eleventh?", "It'll do. I only have two hands."],
	"sanna": ["Leave them by the stove. No, not there. There. ... They're warm. You carried them under your cloak, didn't you.", "Those that are left, by the stove. A goose lays again. I tell myself that about other things."],
	"maren": ["Put them down by the wall, in the sun. Slowly. ... Mine died the winter I tried to teach them. You can't teach them. They already know.", ""],
}
const NOTHING_LEFT := "It's an empty box with a noise in it. Go on, give it here. It isn't the first."

const C_CALLS := ["Over here! I'm not lost!", "Hello? I know exactly where I am!", "If anybody is there, I'm north! Or thereabouts!"]
const C_MEET := [
	"Ah. You'll be from the guild. I'm not lost. I'm where the map isn't yet. But since you're going to the road, I'll go with you, so that you don't lose your way.",
	"You again! Or was it somebody else? I had it all drawn, and then I turned the sheet round. Which way is the road? I know which way. I'm asking whether you know.",
	"Look: this is the road, this is me, and this is a stain. Or this is me and that's the road. Lead on. I'll check that you do it right.",
	"I have been thinking that the world is badly made and my maps are well made. Shall we go? Slowly, I'm drawing you."]
const C_GO := "This way."
const C_FOLLOW := ["Is that a creature or a bush? I'd put bush.", "Left. No, the other left.", "I'd marked this as a lake."]
const C_ROAD := ["The road! Exactly where I'd put it. More or less.", "See? You just needed somebody to follow you."]
const C_DEAD := "Corwen has died."

const W_LOOK := "He is sitting against the rock, under the snow the gully lets fall. His badge says E. WENZEL, D. He still has the rope round his waist, a couple of paces of it. The end isn't frayed. It's a clean cut."
const W_TAKE := "Take his badge"
const W_LEAVE := "Leave him for now"
const W_DONE := "You cover him with stones, and take the badge back with you."

const R_MEET := "If you're buying salt, that's the two inside. ... You're not buying salt. ... He's put up a paper, hasn't he? \"She isn't well.\" He was saying that before he broke my arm, too. What does he pay?"
const Q_R_FORTY := "Forty."
const R_FORTY := "Forty. He sold the candles for my mother's funeral dearer than that. ... I've got a bed here, and they pay me by the sack. I'm not going to beg you. Say what you like."
const Q_R_NOBODY := "I haven't found anybody."
const Q_R_THINK := "I'll think about it."
const R_THANKS := "Then you'd better go before I see you. ... Thank you."

const NOTE_ROPE := "Wenzel's rope was cut clean. Garrod says he had turned back."
const NOTE_ROPE_OUT := "Garrod cut Wenzel's rope. He no longer has a badge."
const NOTE_ROPE_KEPT := "Garrod cut Wenzel's rope, and paid me not to say so."
const NOTE_ROS := "Roswitha isn't lost. It was her husband who broke her arm."
const NOTE_ROS_TOLD := "I told her husband where Roswitha was. She turned up in the salt channel."

const RANK_LINE := "Adventurers' guild"
const F1 := [["The house", "house"], ["The trial", "trial"], ["The badge", "badge"], ["The board", "board"], ["To clear", "clear"], ["The flasks", "carry"], ["The hive", "hive"], ["Corwen", "corwen"], ["Flour", "flour"], ["Lamp oil", "oil"], ["Cloth", "cloth"], ["Agda", "agda"], ["Fitch", "fitch"], ["Osgood, on the island", "osgood"], ["Osgood, in the crack", "osgood2"], ["Osgood, on the rock", "osgood3"], ["The haystack", "hay"], ["The stone sheep", "fold"], ["The trough", "trough"], ["Wenzel", "wenzel"], ["The Deaf One", "deaf"], ["Her end", "deaf_end"], ["Rank C", "rise"], ["Choosing", "choose"], ["Your group", "group"], ["Papers of rank C", "high"], ["The rope", "rope"], ["Roswitha", "roswitha"], ["Roswitha, told", "told"], ["The iron salamander", "iron"], ["The one that beats", "beats"], ["The Heap", "heap"], ["The three sickles", "sickles"], ["The three, at night", "three"], ["They come to heal you", "tended"], ["The live coal", "ember"], ["The block of ice", "iceblock"]]

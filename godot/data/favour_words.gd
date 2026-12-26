class_name FavourWords
## What is said in "The wall" and "The pasture" (v0.136). Who says it and when: world/favour_talk.gd and world/favour.gd.

const BYE := "Leave"
const Q_ON := "Go on"
const Q_NOT := "Not now"
const Q_HOW := "How?"

# ---------------------------------------------------------------- the two favours

const WALL_ASK := "This one stopped because you were here. And you won't always be here."
const WALL_ASK2 := "I want a wall that does it by itself. Across the gap, where the bed goes through ours. Wat has stretched a string. ... If you've got your hands full with those people's goats, tell me now. I'm not going to stand in line."
const WALL_HOW := "With whatever it is you do. Or with ours: there's a heap of stones, and there's Wat's back. ... The ash people would know. They've lived next to it for sixty years. But I'd sooner cut my hand off."
const Q_WALL := "You'll have your wall"
const PASTURE_ASK := "Come here. Put your hand on her ribs. ... Their pasture's under the lava. What's left is grey, and they eat it, and they cough all night."
const PASTURE_ASK2 := "The last of the green is over there, by the farmer's wall. Joss has them on it. Do something about it. ... And if that woman's got you carrying stones for her, go and carry them. We don't come second."
const PASTURE_HOW := "Wash it. Or make it new, you people can do that. ... Or you wait until it's dark, and take them down to where it's fat, and nobody knows till morning. ... Hay they've got to spare, down there. They can eat it themselves."
const Q_PASTURE := "They'll have grass"
const OTHER := {"wall": "Tansy will have to see to her goats without you.", "pasture": "Wenna will have to see to her wall without you."}

const WALL_WAIT := ["Along the string, from one end to the other. Six stretches.", "The stones are in the heap, this side of the gap. Wat will come as soon as he sees you bend down.", "I know who'd know. You needn't tell me who'd know."]
const PASTURE_WAIT := ["Joss is with them. West of here, before the farmer's wall.", "They're coughing. I can hear them from here.", "I'm not asking those people for anything. I've got a mother who did, once."]
const Q_NIGHT := "Tonight, then. To the farm's meadow"
const T_NIGHT := "He's got a dog, the farmer. He sleeps by the house, and he hears a goat put her foot down. If he lifts his head, you stand still, and they'll stand still. ... I haven't told you anything."
const Q_GO := "When it gets dark"

# ---------------------------------------------------------------- going to ask the others

const Q_ASK_WALL := "Wenna wants a wall. You'd know how"
const ASK_WALL := "For them? ... That winter my mother knocked on that door with my brother on her back. They opened it, so as to say no."
const ASK_WALL2 := "Not for them. For you. ... And you can tell her this from me: you don't stop it. Nobody stops it. You turn it aside, and it goes by, and it even seems content."
const Q_ASK_HAY := "Tansy's goats are sick. You've got hay"
const ASK_HAY := "For them? ... They walked out of there on their own two feet, and we came out with nothing. My grandmother carried a door on her back, because the door was all there was."
const ASK_HAY2 := "Not for them. For you. ... We've got more hay than we can eat. Don't you tell them I said that. Wat, the cart!"
const ASK_HAY_LETTER := "For them? ... She wrote it down, you know. That she'd told them there wasn't a roof. She didn't know how to write that part. ... Then it's for her. Wat, the cart!"
const WHO := {"camp": "And who are you, to ask us for that? You haven't so much as bent down for one of our stones.", "farm": "And who are you, to ask us for that? We don't know you."}
const Q_COME := "Come with me"
const AGAIN := "We turned round when you weren't there. Say the word."

# ---------------------------------------------------------------- the wall, on your own or with the family

const P_STONE := "{key}  Take a stone"
const P_PUT := "{key}  Put it on the wall"
const HERE := "The string"
const TELL := {
	"earth": "It comes up along the string, as if it had been waiting.",
	"steel": "A plate of steel, from side to side. It won't be trodden down.",
	"sand": "It heaps up quickly. A foot on it, and it runs.",
	"frost": "Ice, as high as your chest. The ground under it is warm.",
	"fire": "There's nothing there to burn.", "water": "It runs off along the bed.", "wind": "It takes the dust off the stones.",
	"lightning": "A black mark on the ground.", "steam": "It hides the string for a moment.",
	"plant": "A hedge. It would be the first thing to burn."}
const TROD := "They're treading it down!"
const WAT_COMES := "Wait, wait, not on your own. Nell! The small ones, for in between."
const HAND := {"wat": ["That one's a door. Turn it round.", "My back is not made for this. I said so last time.", "Straight. She'll come and look at it with one eye.", "One on two, two on one. That's all there is to it."],
	"nell": ["This one's got a fern in it. Dead.", "I've got one shaped like a heart. Or a kidney.", "Does it have to be straight? The lava isn't."]}
const RAISED := "It's up, from one end to the other. Tell Wenna."

const DONE_MAGIC := "It's like glass. ... And when it comes, will it still be there? And the one after that? Don't answer. It's a wall. Thank you."
const DONE_HAND := "Straight as a string. My grandfather would have found something wrong with it, and gone home happy. ... Let it come."
const Q_TAKE := "Take it (+{xp} experience)"

# ---------------------------------------------------------------- the pasture, on your own

const HERE_GRASS := "The grey grass"
const GRASS := {
	"water": "The ash runs off, and there's green under it.", "steam": "It comes off in drops, slowly.",
	"wind": "It flies. And it comes down on the next bit.", "plant": "New grass, through the ash.",
	"fire": "Now it's all ash.", "earth": "You bury it. That's no good to a goat.", "sand": "That isn't an improvement.",
	"frost": "It goes white. It's still grey underneath.", "steel": "They don't eat that. The old one tries.", "lightning": "It smokes a little."}
const ASH := "Ash is coming down again."
const J_GRASS := ["They smell it before they eat it. Then they eat it anyway.", "All of it at once, or they go to the bad bit. They always go to the bad bit.", "It comes down every so often. You get used to the taste, my gran says."]
const EATING := "All of it's clean. Look at them go."
const FED := "They've eaten. Tell Tansy."
const DONE_WASHED := "They're not coughing. ... How long, four days? Five? It'll be grey by market day. ... No, no. Four days is four days. Thank you."

# ---------------------------------------------------------------- the night

const NIGHT := "The dog sleeps by the house"
const NIGHT_SAY := "They come after you if you walk. If you run, they lose you, and call."
const EAR := "He has lifted an ear."
const GROWL := "He's growling in his sleep. Or not in his sleep."
const BARKS := "He's awake!"
const LEAVE := "Someone's missing."
const EAT := "They put their heads down, all of them at once."
const NIGHT_BACK := "You start again from the camp. The night is long."
const CAUGHT := [["wenna", "Who's there? ... Whose are those?"], ["wenna", "No. Don't tell me. I know whose they are."], ["wenna", "That was my field. You watered that field."], ["wenna", "Let them finish. It's all the same now."]]
const DAWN := "Morning. They come up the hill on their own, as round as barrels."
const DONE_NIGHT := "Look at the bellies on them. ... And they had the shoots as well, didn't they? I can smell it on them. ... I said I hadn't told you anything, and I haven't."
const DONE_CAUGHT := "She saw you? ... Then she already knows what we are. She's been saying it for sixty years. Now it's true. ... They've eaten. Thank you."
const COLD := {"wenna": ["There were hoofs all over it this morning. And one pair of boots.", "Not today."], "wat": ["I'd rather not, today.", "She's sowing again. On her knees. Don't let her see you."],
	"nell": ["I heard them. I thought it was a dream, so I stayed to see how it ended.", "Mum says I'm not to talk to you till it comes up again."], "bess": ["In Vegahonda, if somebody's goat got in, they'd bring it back with a cheese.", "Off with you, child. It'll pass."],
	"bryn": ["You see? You see what they're like? ... And you, with them.", "I'm not saying anything. I'm only counting."]}

# ---------------------------------------------------------------- working together

const TITLE := {"wall": "Two rows", "hay": "Two rows"}
const P_LOAD := {"wall": "{key}  Take a black stone", "hay": "{key}  Take a bale"}
const P_GIVE := {"wall": "{key}  Give it to Wat", "hay": "{key}  Give it to Joss"}
const START := {
	"wall": [["tansy", "Slantwise. From up there to down there."], ["wenna", "Tell her that walls go straight."], ["tansy", "Tell her that that's why hers don't last."], ["wat", "...You heard. Bring me one."]],
	"hay": [["wenna", "Tell them where they want it."], ["tansy", "Tell her that by the pen."], ["wat", "...You heard. The bales are on the cart."]]}
const SAID := {
	"wall": [
		[["joss", "That's already been through the fire. It won't crack."], ["wat", "Tell him ours don't either."]],
		[["wenna", "Ask them if they always leave gaps that wide."], ["tansy", "Tell her it likes to breathe."]],
		[["odger", "Low down it wants the big ones."], ["bess", "...He was always one for telling people where to put things."]],
		[["nell", "Why don't you just tell each other?"], ["wat", "Nell."], ["joss", "What's that, coming down the bed?"]]],
	"hay": [
		[["wat", "It's from last summer. It's dry. Tell him it's dry."], ["joss", "I can see it's dry."]],
		[["tansy", "Ask her what she wants for it."], ["wenna", "Tell her that what comes out of the goats. With the ash, there's no better soil."]],
		[["odger", "It smells like the lower meadow."], ["bess", "...It is from the lower meadow."]],
		[["nell", "Why don't you just tell each other?"], ["wat", "Nell."], ["joss", "What's that, behind the cart?"]]]}
const FIGHT := [["joss", "Farmer! Behind you!"], ["wenna", "Get away from that woman!"], ["wat", "Up, boy, up. I've got you."], ["tansy", "Leave him, he's ours! ... He's anybody's!"], ["odger", "Stand together, you fools!"]]
const AFTER_FIGHT := [["wat", "...You've got a good arm."], ["joss", "You throw like you're sowing."], ["odger", "(He puts two fingers in his mouth and whistles: two short, one long.)"], ["", ""], ["bess", "(From the other row, the same whistle comes back.)"], ["odger", "Bess?"], ["bess", "You took your time, Odger."]]
const CHAIN := [["joss", "Here."], ["wat", "Give it here."], ["tansy", "To the left. More. There."], ["wenna", "There?"], ["tansy", "There."], ["nell", "Nobody's asking you to carry anything any more, had you noticed?"]]
const BREAD := {"wall": [["wenna", "There's bread. It's yesterday's. There's enough if nobody's greedy."], ["tansy", "We've got cheese."]], "hay": [["tansy", "There's cheese. Sit down, all of you, you're frightening them."], ["wenna", "I've brought bread. It's yesterday's."]]}
const P_BREAD := "{key}  Sit down and eat"
const ATE := "You eat with them. For a good while nobody says anything, and it isn't like before."
const DONE_TOGETHER := "You went off before the bread. ... They stayed until it was dark. All of them. Somebody even laughed."
const LEFT := "You left, and each row went its own way."
const ROUND := {
	"wenna": ["Slantwise. ... Sixty years, going straight.", "She's got my grandmother's way of cutting bread. I don't know where she got it from."],
	"tansy": ["It's good bread. Don't tell her. ... No. Tell her.", "My mother stood right there, that winter. I'll tell her about today, anyway."],
	"wat": ["I haven't had to turn a single one round.", "He says he'll show me the springs. I've lived here twenty years."],
	"joss": ["She's asked me what the goats are called. Nobody ever asks that.", "He called me son. He didn't notice."],
	"odger": ["There were eight of us in that bed, jumping from stone to stone. There are two left. Look at her.", "I wasn't whistling to the goats. I've never been whistling to the goats."],
	"bess": ["He's got old. I told him so. He said the same.", "Forty years, half an hour's walk away. ... Don't you ever do that, child."],
	"nell": ["They sleep in the houses they move! I want one.", "The old one let me touch her horns."],
	"bryn": ["Well, well. All of them, sitting on the ground. ... I'm glad. I am.", "It's only that somebody ought to count the sheaves, when they've gone."],
	"aldous": ["..."]}

# ---------------------------------------------------------------- how it stays

const AFTER := {
	"magic": {"wenna": ["It's still there. I go and look at it, mornings.", "I touch it with one finger. I don't know what I think it's going to do."], "wat": ["I'd have made it lower. But I'd still be making it."], "nell": ["If you lick it, it doesn't taste of anything."]},
	"hand": {"wenna": ["Straight as a string.", "Let it come. ... I say it, and then I look over there."], "wat": ["I can't lift my arm over my head. It was worth it.", "I dream about it. It's always a stone short."], "nell": ["There's one with my name on it. I'm not telling you which."]},
	"washed": {"tansy": ["Grey again. Four days, I told you.", "We'll take them up past the spouts. It's two hours. They'll manage."], "joss": ["They still go to the bit you cleaned, to look for it."]},
	"night": {"tansy": ["They keep looking down the hill.", "We don't talk about it. They got fat on their own."], "joss": ["The old one won't eat our grass any more. She's got ideas."]}}
const WITHOUT := {"wenna": ["I'll make the wall myself. A stone a day. I've got the string.", "How are the goats? ... I'm only asking."], "tansy": ["We manage. Joss takes them up past the spouts, two hours there and two back.", "And her wall? Straight, I'll bet."]}
const TOGETHER := {
	"wenna": ["They come down on market days. I put out one more plate. Then I put out five.", "If it cracks again, they whistle from up there. We'll hear it before we feel it."],
	"wat": ["I've sown with their muck. You wouldn't believe what's coming up. I don't believe it.", "He's teaching me to walk on ash. It's all in the knees."],
	"nell": ["The goats sleep under the pear trees! The old one snores.", "I've been in the tent with stripes. It smells of smoke and of feet."],
	"bess": ["He comes on Tuesdays. He says that he's come to see the goats.", "We've been through all eight of them, one by one. It took us three evenings."],
	"bryn": ["Good people. I always said so. ... They do come very often.", "There's a lot of us to eat off this field all of a sudden, isn't there?"],
	"tansy": ["Her door sticks. I noticed. Nobody shuts it any more, so it sticks.", "The goats are down there. I lie awake, with no coughing. It's too quiet."],
	"joss": ["I go down to see them every day. The goats.", "Wat says I could have the corner by the well. For a house, he says. One that doesn't move."],
	"odger": ["Tuesdays I go down. My knee knows the way.", "She remembers all their names. I'd only kept six."]}

# ---------------------------------------------------------------- the foreman

const Q_DOWN := "Come down. They want to hear it from you"
const A_WON := "Both of them? ... At the same fire? ... Sixty years I've been thinking what I'd say. I've got nothing. ... Give me your arm."
const A_OUT := "Both of them, at the same fire. ... I'll get my stick."
const A_NOT := "They don't even talk to one another, and you want them to talk to me. ... All right. You'll see."
const MEETING := [["aldous", "I'm Aldous. I was the foreman."], ["aldous", "I opened the door. I didn't send word down here first. There was time, and I didn't send word."], ["wenna", "..."], ["tansy", "..."], ["odger", "My father walked out through that door."],
	["wat", "And her grandfather's field went under it."], ["wenna", "My grandmother wrote it to you. That the land can be ploughed again. She never sent it."], ["aldous", "I counted them as they went by me. Two hundred and eleven. I've never been able to stop counting."], ["", ""], ["bess", "Well. Now we've got somebody to ask."], ["bess", "Sit down, man. You're letting the cold in."]]
const NO_LETTER := "And I plough it. Every spring. It gives what it gives."
const QUARREL := [["aldous", "I'm Aldous. I was the foreman."], ["wenna", "You. ... You opened it on us."], ["tansy", "He got two hundred people out! Where were you people?"], ["wenna", "Underneath!"], ["tansy", "You had a roof that winter!"], ["wenna", "And you had a father!"], ["aldous", "I told you."]]
const QUARREL_END := "They go off, each to their own side. Aldous climbs back up to his chimney, slowly."
const MET := {"aldous": ["They asked me what the ground sounded like. Nobody had asked me that.", "They've given me a blanket each. I'm too hot. I'm not going to say anything."],
	"wenna": ["Two hundred and eleven. I didn't know the number. I'd always said \"them\"."], "tansy": ["My mother was one of the ones he counted."], "bess": ["Now we've got somebody to ask. I've got a list."], "odger": ["He's smaller than I remembered. Everything is."]}
const A_QUARREL := ["I told you. ... Go on, try to get the two of them to the same fire. Then come and get me."]

const STEPS := {
	"wall": "Wenna wants a wall across the gap, where the old bed goes through hers. With magic, stone by stone, or with somebody who knows about lava ({n} of 6 stretches).",
	"pasture": "Tansy's goats are sick from eating grass with ash on it. They're west of the camp, with Joss. It can be cleaned, or they can be taken where it's green, or somebody with hay to spare could be asked.",
	"night": "To the farm's meadow, without waking the dog. If he stirs, stand still.",
	"tell_wall": "The wall is up. Tell Wenna.", "tell_pasture": "The goats have eaten. Tell Tansy.",
	"work": "They don't speak to each other: everything has to go through you ({n} of {m}).", "fight": "Creatures! Both rows are in the way.", "chain": "They don't need you any more.", "bread": "Sit down and eat with them."}

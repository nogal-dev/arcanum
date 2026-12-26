class_name SpillWords
## Every word of "The great night" (v0.137). It can't be stopped. What isn't said on the day comes out at night.

const TITLE := "The great night"
const TITLE_DRAIN := "The drain"
const BYE := "Leave"
const Q_ON := "Go on"
const Q_NOT := "Not yet"

# ---- Aldous, when you say so
const Q_TIME := "It's time. For her"
const A_HALF := "You've left something half done out there. Finish it. After tonight there may be nowhere to finish it."
const A_TIME := "She's full to the lip. I've been hearing her turn over for three nights. ... Ready? You're not going to stop her. Nobody does. She comes out where the river bends, and further down the valley there's a fork: one way goes to the farm, the other to the tents."
const A_TIME2 := "There's an iron blade in the fork, with a wheel. We put it there. It shuts one way or the other. ... And up where she comes out, if you cool her she grows a skin, and stops. Until she breaks it. It's time for people to get their things out, if somebody has woken them."
const A_NEITHER := "And neither?"
const A_NO := "Neither, no. You choose what is lost, the same as I did. ... Unless somebody clears the drain. But it takes many hands, and they'd have to know each other's names."
const A_YES := "Neither, there's a way. The drain. I know which stone it is, I've been thinking about it for sixty years. With both lots of them digging, and me to say where. ... She'll be coming down the valley meanwhile. You'd have to be in two places."
const Q_TONIGHT := "Tonight, then"
const Q_DRAIN := "All of us, to the drain"
const Q_EACH := "Each to their own house"

# ---- Bryn, the day before
const R_CALL := "Hey! A word, if you've got a moment."
const R_FIRST := "I was hoping you'd come by. ... They say it's going to be a big one. Everybody's asking you for things, aren't they? I only want one, and it isn't even any work."
const R_ASK := "The tents. They're on land that was my father's. He left it to me and I've never sown a single row in it. ... When it comes, send it over there. And don't tell them. Nothing's going to happen to them. They'll just leave."
const R_WARN := "If you tell them, they'll take the poles down and put them up again a bit further along. Sixty years they've been doing that. ... Without telling them. It's all I ask."
const Q_YES := "That way, and not a word"
const Q_NO := "No"
const Q_LETTER := "Read this first"
const R_YES := "You're a friend. I mean it. ... I've got something from my father, and some money put by. It'll be yours."
const R_NO := "Well. I had to ask. ... Don't tell Wenna, will you? It was only talk."
const R_BAR := "He opened that door as well, then. My father. From the inside. ... I'll be there tonight. I'll bring a bar."
const R_WAITS := "When it gets dark. That way, and not a word."
const R_SHY := ["Nice day. For now.", "Don't mind me. I talk and talk."]

# ---- the night
const BEGINS := "The river has come out of its bed."
const HERE_NECK := "The lava, where it comes out"
const HERE_FORK := "The fork"
const HERE_ROCK := "The rock"
const HELD_SAY := "It goes black, and it stops."
const OVER := "It comes higher than the banks tonight. It just goes over."
const AGAIN := "It hasn't got a skin yet."
const BREAKS := "It breaks its skin, and comes on!"
const WHISTLE := "Up at the springs, something is whistling: it's about to break."
const TELL := {"steel": "It melts before it lands.", "lightning": "Sparks, and nothing else.", "fire": "It likes that.", "wind": "It glows brighter.", "plant": "It flares up, and it's gone.",
	"steam": "It doesn't even notice."}
const FORK_TELL := {"earth": "A bank across that way.", "sand": "It heaps up across that way.", "water": "It soaks into the ash.", "frost": "It melts: the ground's hot.", "steel": "There's a blade here already.", "lightning": "It runs down the wheel.",
	"fire": "Nothing here to burn.", "wind": "The ash flies.", "plant": "It dries up as it grows.", "steam": "Warm mist."}
const COOLED := "It hisses. They can get their hands on it."
const ROCK_TELL := {"earth": "That's what it has too much of.", "sand": "It runs into the cracks.", "steel": "It rings. They look at you.", "lightning": "It jumps to the bars! Not that.", "fire": "Hotter still. Not that.", "wind": "It gives them some air.",
	"plant": "Its roots burn."}
const P_WHEEL := "{key}  Turn the blade"
const P_HEAP := "{key}  Throw the heap down"
const P_BELL := "{key}  Ring the bell"
const P_HORN := "{key}  Blow the horn"
const P_HIDE := "{key}  Take a wet hide"
const P_LAY := "{key}  Lay it on the stone"
const TURNED := {"farm": "Now it'll go toward the farm.", "camp": "Now it'll go toward the tents."}
const TAKES := {"farm": "It has taken the way to the farm.", "camp": "It has taken the way to the tents."}
const LATE := "The blade is under it. There's no changing it now."
const WOKEN := {"farm": "The bell! There's light in the house.", "camp": "The horn! They come out of the tents."}
const SAVED := {"seeds": "They've got the seed out.", "chest": "They've got the grandmother's chest out.", "hives": "They've got the hives out.", "door": "They've taken the door off, with the children's marks on it.",
	"glass": "They've got the glass out.", "sieves": "They've got the sieves out.", "sledges": "They've got the sledges out.", "tents": "They've taken down the striped tent."}
const WALL := {"magic": "The wall slows it. It won't be for long.", "hand": "It piles up behind the straight wall.", "black": "The black wall is turning it. It holds!"}
const WALL_GOES := {"magic": "It goes through the wall as if it weren't there.", "hand": "It goes over the top, and the wall goes with it.", "black": "It's too much even for the black wall."}
const RINGS := {"farm": "That's the farm's bell. It's getting there!", "camp": "That's the camp's horn. It's getting there!"}
const NEARLY := "It's on top of them!"
const NIGHT_BACK := "You wake up by the road. It hasn't waited."
const NOT_NOW := "Not tonight."
const DOOR_SHUT := "The lava is lapping at the sill, and it's still rising. Until it has gone somewhere, nobody goes in. Down in the valley there must be somebody who knows when."

const FARM_SAY := {
	"wenna": ["The seed first! We can build another house!", "Not the table, Wat! Leave the table!", "Nell, where's Nell? ... With me. Stay with me."],
	"wat": ["It's coming here. It's really coming here.", "The door as well. I'm not leaving that door.", "I can carry two. I can carry two!"],
	"nell": ["The bees are angry!", "I've got the cat. We haven't got a cat. I've got a cat."],
	"bess": ["Again. ... Well. This time I'm wearing shoes.", "Leave me that chest, I know what's in it."],
}
const CAMP_SAY := {
	"tansy": ["Up! Everybody up! You know how it's done!", "The glass, Joss! It's all we've got to sell!", "Sixty years next to it, and it still comes at night."],
	"joss": ["The goats have gone already. They knew.", "One more trip. One more!", "Who's got the lantern?"],
	"odger": ["I heard it. I was only waiting for somebody else to hear it.", "Mind the striped one. My mother sewed it."],
}
const B_FORK := "That way. And not a word, eh?"
const B_NECK := ["Tell me when! I'll throw it!", "He'd have liked you. My father. I think.", "It holds longer with stone on it!"]

const LOST := {
	"farm": [["wenna", "That's my kitchen. ... That was my kitchen."], ["bess", "Don't look at it, child. It doesn't look at you."]],
	"camp": [["tansy", "Count. Everybody count."], ["odger", "Three. And the goats. We're all here."]],
	"farm_late": [["wenna", "Out! Out as you are!"], ["wat", "Wenna, the seed ... "], ["wenna", "As you are!"]],
	"camp_late": [["odger", "Up! It's whistling! It's coming!"], ["tansy", "Run. Leave it. Leave it all and run."]],
	"dead": [["joss", "Where's Odger? ... Where's Odger?"], ["tansy", "He went back. For the kid."], ["tansy", "...Joss. Come here. Don't look."]],
	"dead_sieve": [["joss", "Where's Odger? ... Where's Odger?"], ["tansy", "He went back. For his mother's tent."], ["tansy", "...Joss. Come here. Don't look."]],
}

# ---- the drain
const D_BEGINS := [["aldous", "That one. The long one, on its side. Everything else is leaning on it."], ["wat", "It's hot!"], ["tansy", "Of course it's hot. Wet the hides."], ["aldous", "Cool her where she's red, and they'll go twice as fast."]]
const D_SAY := {
	"wat": ["Together! And ... now!", "Whose foot is that?", "I felt it move. I felt it!"],
	"joss": ["It gives, it gives!", "Mind your head, farmer.", "My gran would laugh at us."],
	"wenna": ["Harder! It's my house down there!", "And theirs. All right. And theirs.", "Somebody wet this!"],
	"tansy": ["Don't hit it. Lean on it.", "Left side, Wenna. The left!", "Breathe through the cloth."],
	"bryn": ["He'll have held a bar like this one.", "I'm all right. Keep going."],
	"aldous": ["Lower. Lower down. There.", "I can hear her behind it.", "Sixty years. One stone."],
}
const D_LOST := "They hear the bell stop. They let go of the bars."
const D_AWAY := "They go on digging, but slower, and with nobody to cover them."
const D_FOES := "Creatures! They're coming up the road!"
const D_HALF := "It's half out. You can hear it, on the other side."
const D_OPEN := "The stone goes. And behind it, everything."
const D_FALLS := "Down in the valley, the light is going out."
const D_LAST := [["aldous", "Listen. ... She's going down the other side."], ["tansy", "There used to be people on the other side who had a use for it."], ["wenna", "Is it over? ... Is that it?"], ["aldous", "That's it. That was all it was."]]
const D_LAST_LATE := [["aldous", "She's going down the other side. ... Too late for some."], ["wenna", "Whose is it, that light?"]]
const DIED := "{name} won't be getting up."
const THEY_SEE := {"wenna": "No. No, no, no.", "wat": "Get up. Come on. Get up.", "tansy": "Leave them. Dig. We'll cry afterwards.", "joss": "They're not moving!"}

# ---- the morning after
const DAWN := {"drain": "Morning. Both houses are there.", "camp": "Morning. Where the tents were, it's black.", "farm": "Morning. Where the house was, it's black.", "gone": "Morning. Nobody rang anything."}
const Q_TAKE := "Take it (+{xp} experience)"

const M_DRAIN := {
	"wenna": ["We brought the table out. It didn't seem right to eat it in anybody's house.", "This one was my grandmother's. The last but one. ... We won't be cutting any more. Take it: where you drive it in, that's as far as it goes."],
	"tansy": ["She asked me to pass her the salt. Just like that. Pass me the salt.", "We're putting up a shed on the line. Half and half. They're already arguing about the door."],
	"wat": ["I've sung. I don't sing.", "My hands won't close. Look. They won't close!"],
	"joss": ["That farmer can dig.", "I thought it would be louder, when it went."],
	"nell": ["I rang the bell. Me! Bess held the rope, but I rang it."],
	"bess": ["He still can't sing. Eight years old or sixty-eight.", "We sat and watched it stop. It's a funny thing to watch."],
	"odger": ["I told her: there's room on this bench. She said: there always was.", "Listen. ... Nothing. Isn't that something?"],
	"bryn": ["I held up my end. Ask anybody.", "It's hot, a bar. He never told me it got so hot."],
	"aldous": ["They've given me a plate with my name on it. Scratched on, with a nail. One of mine.", "Two hundred and eleven. And last night nobody. I can stop at last."],
}
const STAKE_ELSE := "This was hers, or her grandmother's. The last but one. We won't be cutting any more. Take it: where you drive it in, that's as far as it goes."
const M_LATE := {
	"tansy": ["You were up there. You saw it coming. ... You knew where we were.", "What we're wearing. That's what we got out."],
	"joss": ["We woke up because it was hot."],
	"wenna": ["You were up there. You saw it coming. ... And you didn't come.", "What we're wearing. That's what we got out."],
	"wat": ["I had time to look at the seed. To look at it."],
}
## (what nobody says to you if you didn't tell them)
const THANKFUL := ["You rang it. I'll give you that. ... And you turned the wheel. I'll give you that as well.", "You warned us. Yes. You warned us. ... Give me a while."]
const M_DEAD := "We dug one more place, by the wall. {name}'s."
const M_CAMP := {
	"tansy": ["You rang it. I'll give you that. ... And you turned the wheel. I'll give you that as well.", "We've put it up here. It's the same tent. It isn't the same.", "Somebody had to lose theirs. It's always us who are used to it."],
	"joss": ["We've still got {n} things. I've counted them more than once.", "It went right over the fire. We'd only just lit it."],
	"odger": ["That's three times I've seen it, now. I'm getting used to the smell.", "I'd have liked it to be nobody."],
	"wenna": ["I saw the light turn. I saw which way. ... And I was glad, God forgive me.", "We've sent them bread. She sent the basket back, clean."],
	"wat": ["It could have been us. It's all I think about. It could have been us."],
	"nell": ["Where will they sleep?"],
	"bess": ["My turn to have a roof. I don't like it any better this way."],
	"bryn": ["Shame about the tents. ... They'll be off, I suppose."],
	"aldous": ["So you had to choose too. ... Sit down. You don't have to say anything."],
}
const M_CAMP_DEAL := "We'd said not a word. ... Forget it. I never asked you anything."
const M_FARM := {
	"wenna": ["You warned us. Yes. You warned us. ... Give me a while.", "There's a black stone where I was born. I went to see it. It's still warm.", "We'll sow further back. She says ash is good for it. She's lending me her hoe."],
	"wat": ["They've made room for us. In the striped one. I hit my head every morning.", "We got {n} things out. I go through them at night."],
	"nell": ["I sleep in a tent!", "They let me hold the kid. When Mum's not looking, I'm all right."],
	"bess": ["That's two. If there's a third I'm not getting up for it.", "He's found me a chair. An ash gatherer, with a chair."],
	"tansy": ["Sixty years they've owed us a night under a roof. ... Well. They can have ours.", "She can't tie a knot. I've told her so. She's learning."],
	"joss": ["That was a good house. We used to look at it from up here."],
	"odger": ["She's here. Bess. She's three tents along. I hadn't thought it would be like this."],
	"bryn": ["Everything on the other side, then. My father's land hasn't got a scratch on it. ... Funny."],
	"aldous": ["So you had to choose too. ... Sit down. You don't have to say anything."],
}
const M_GONE := {
	"wenna": ["Nobody rang. How is it that nobody rang? ... They'd have heard us, if we'd shouted.", "They went by here at first light. She didn't look at the house. She looked at me."],
	"wat": ["I helped them load. There wasn't much to load.", "He was very old, Bryn says. As if that were a reason."],
	"nell": ["Is Odger the one who whistled?"],
	"bryn": ["He was very old.", "I'm putting up a fence. You'll have to come and see it.", "Good morning, friend!"],
	"aldous": ["..."],
}
const M_GONE_WOKE := {"wenna": ["Nobody rang. The whistle woke them, up at the springs. If it hadn't been for that ... ", "They went by here at first light, with what they had on."]}
const M_GONE_FRIENDS := "They ate at this table. And nobody went to tell them. ... Where were you?"
const M_TANSY_LOOK := "Tansy went by you on the road, without stopping. \"You were up there.\""
const BESS_WHISTLES := "(She whistles: two short, one long. She waits. She whistles again.)"
const A_NEVER := "(He has his back to you. He's counting something, under his breath.)"

const R_PAY := "There. Didn't I say so? They've gone. ... This was my father's: he marked the cattle with it. And this is what I had put by. You've earned it."
const Q_IRON := "Take it"
const Q_KEEP := "Keep it"
const R_KEEP := "As you like. ... You did it anyway, though."
const Q_ODGER := "Odger is dead"
const R_ODGER := "I heard. ... He was very old."

# ---- the journal
const STEPS := {
	"ask": "Aldous knows when it will come. Tell him when you're ready.",
	"up": "Hold it where it comes out, turn the blade in the fork, wake them.",
	"wake": "It's going toward {who}, and they're asleep. Wake them.",
	"goes": "It's going toward {who}. They've got {n} of 4 things out. Every time you hold it, they have longer.",
	"dig": "Cover those who dig and keep the stone cool ({n} of 100). If the bell or the horn sounds, run down and hold the lava.",
	"wenna": "It's over. They're all at one table, by the wall, and there's something there for you.",
	"iron": "It's over. Bryn has something for you.",
}
const WHO := {"farm": "the farm", "camp": "the tents"}

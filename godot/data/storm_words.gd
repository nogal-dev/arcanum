class_name StormWords
## What is said in "The storm" (v0.146).

const STEPS := {
	"table": "Tell them all together, at La Calma's long table: she'll fly as soon as the Sky Spire's current comes out at its top. They won't take your word for it. Two things that aren't words.",
	"one": "One thing isn't enough for them. Find another, and take it to the long table.",
	"work": "Before she flies: nets {nets}/5, roofs and bridges {ties}/7, the old cave {cave}.",
	"shut": "still shut",
	"open": "with something in it",
	"clean": "all ready",
	"spire": "La Calma is ready. When the Sky Spire's current comes out at its top, she'll fly.",
	"spire_": "La Calma is as ready as you have left it. When the Sky Spire's current comes out at its top, she'll fly.",
	"loose": "La Calma is ready. Go up and open the shackle.",
	"night": "Hold on till it's over.",
	"run": "Get them out, house by house, over the bridge to the south.",
	"done": "It has rained on La Calma.",
}

const BYE := "Farewell"
const P_LOOK := "{key}  Look"
const P_TABLE := "{key}  Sit down with them"
const P_SOIL := "{key}  Take a handful of the field"
const P_PULL := "{key}  Hold: haul the net up"
const P_TIE := "{key}  Hold: pull the rope taut"
const P_AGAIN := "{key}  Hold: tie it again"
const P_DIG := "{key}  Hold: take the stones away"
const P_DOWN := "{key}  Go down"
const P_UP := "{key}  Go up"
const P_FIX := "{key}  Hold: make the rope fast"
const P_KNOCK := "{key}  Bang on the door"
const P_ROPE := "{key}  Hold: take the rope with him"
const P_TELL := "{key}  Tell her he's dead"
const P_CALL := "{key}  Call her"
const P_IN := "{key}  Go in"

# ---------------------------------------------------------------- the table

const D_FIRST := "So it's true. You've opened it. ... They won't believe you, you know. I've been saying it for forty years, and I'm the grandmother who smells things. Words don't work here. Put something on that table that isn't words. Two things: with one they'll tell you that you're frightened."
const D_FIRST_2 := "Ask Hesper, if she knows. She's the one they can't talk back to. And somebody's going thirsty over there, down in the ash: bring me a fistful of their earth. ... And there were pictures. My grandmother painted them, inside the mountain, where the three bowls are. I was too small to be let in."
const Q_WHAT := "What sort of thing?"

const T_NAME := "The long table"
const T_NONE := "They've all come out, because it's soup, and because it's you. They look at you, and at your empty hands. Nobody says anything."
const T_ONE := "It's still in the middle of the table. Nobody has cleared it away, and nobody is looking at it."
const T_ALL := "They've all come out, and sat down. There's room in the middle of the table."
const Q_IVO := "(Look at Hesper)"
const Q_SOIL := "(Put the handful of earth on the table)"
const Q_WENNA := "(Wenna sits down)"
const Q_PAINT := "I've been in the room behind the three bowls"
const Q_LATER := "Another time"
const Q_WAIT := "(Let them talk)"
const Q_ELSE := "It was something else"
const CHAIN_WAIT := "Not yet: the village first"
const T_MORE := "Nobody has got up. They're waiting to see whether there's anything else."

const SAY_IVO := ["hesper", "Ivo's dead. ... Sit down, Corin. He's been dead to all of us for forty years, and I'm the only one who went on cooking for him. It was one night. He held it for one night, and we slept so well that nobody ever went up to tell him it was morning. That chain is open now. So tell me what needs tying down."]
const SAY_SOIL := ["dagny", "Grey. Give it here. ... It doesn't smell of anything. That's a field, that is? That's what a field looks like when we sleep well? Pass it round. No, with your hand. Touch it."]
const SAY_WENNA := ["wenna", "I'm Wenna. That's my field. I've brought some so you can see it. ... I'm not here to shout. I didn't know there was anybody up here, and you didn't know there was anybody down there. My grandmother used to say that the rain came round that mountain with a bird in front. I thought it was a thing you tell children."]
const SAY_PAINT := ["dagny", "With green all along the bottom? And everybody with their arms up, and a very big hand in one corner? That's my grandmother's hand. She had them like shovels. ... They're dancing. Do you hear, all of you? They weren't running away from it. They were dancing."]

const NOT_ENOUGH := ["ansgar", "It's easy to let go of something that isn't going to fall on you. ... I'm not saying no. I'm saying that's one thing, and I've got eight roofs."]
const ENOUGH := ["corin", "... All right. All right! My girls sleep under a roof I tied for a wind that didn't exist. If it's coming, let it find it well tied."]
const ENOUGH_2 := ["ansgar", "The nets have to go up again, all five. The roofs, and the bridges with them. And the cave has to be opened, the one under the wall. My father walled it up himself. He said we'd never need it."]
const ALL_THREE := ["brill", "You go for the nets and the cave. The roofs and the bridges are ours. No, leave it: I've been looking at those knots for eleven years with nothing to do."]
const CONVINCED := "La Calma is going to get ready."
const VILLAGE_TIES := "They've tied down the roofs and the bridges themselves, tonight, all of them."

## Wenna, in her field.
const W_ASK := "I need a handful of your field"
const W_HELLO := "You've got a face as if you'd come to ask me for something."
const W_GIVES := "Of this? Take a cartload. ... For whom? People who live above the clouds. And they've got the rain. Right. Tell them it used to be black, this. Tell them it stuck to your boots."
const W_COMES := "People who live above the clouds, and it was them who had the rain. ... No. You don't take them the field. I'll take it. There's a bridge, you say? Then I'll go on ahead. I want to see their faces, and I want them to see mine."
const SOIL := "A handful of Wenna's field: grey, and it weighs nothing."
const WENNA_GOES := "Wenna has set off for La Calma. She'll be at the table."

# ---------------------------------------------------------------- the work

const N_UP := "It's up. Now to see whether it holds."
const N_HOLDS := "It swells, and it holds."
const N_FALLS := "It blows, and it all comes down!"
const N_BRACED := "The posts won't move now, whatever blows."
const N_WAIT := "Haul between one gust and the next"
const T_TAUT := "Let go when it's taut"
const T_SLIPS := "Too tight: it slips out."
const T_DANCES := "It dances about: that one was badly tied."
const T_HOLDS := "It doesn't move. That one's well tied."
const NOT_STONE := "That doesn't shift a stone."
const DUG := "Behind the stones there are steps, going down, and the air that comes up is forty years old."
const CLEAN := "There's nothing left in here but benches."
const CAVE_ROOM := "Benches cut into the rock, with the edges worn round by people sitting still. There are lines scratched by them, in fives."
const CAPES := "A row of pegs, low down, and on each a child's cape, waxed, with a name sewn in the collar. ORLA. TILL. EDDA. ASK. The last one is the smallest. HESPER."
const ALL_READY := "That's all of it. La Calma is ready."
const A_NET := ["Heave!", "Now, before she blows!", "I'd forgotten how much these weigh.", "My father did this with one hand. That's what he said."]
const A_FELL := ["Again. Come on.", "She's quicker than we are."]
const A_GOOD := ["Look at that belly on it!", "She's got her teeth out now.", "That one'll do."]

const SAYS := {
	"table": {
		"hesper": ["Call them to the table. They come if there's soup."],
		"dagny": ["Something that isn't words. Two of them."],
		"brill": ["If it's going to rain, somebody ought to tell me what to do with the pot."],
		"tove": ["They say you want us all at the table. Is it bad?"],
		"ansgar": ["I won't untie one knot, nor tie one, because somebody tells me to. Show me."],
		"corin": ["I'll sit down. I'm not saying I'll listen."],
	},
	"work": {
		"hesper": ["I've lent them my scissors. Forty years without cutting anything but onions.", "The smallest cape is mine. Tell them not to laugh."],
		"dagny": ["I'm not going to the cave. ... I am going to the cave. But I'm going last.", "This morning it smelt of something. I'm not saying what, in case it hears me."],
		"brill": ["In a storm the big basket has to be wound right up, or it goes through the winch-house. My grandfather's rule. I've never known what it was for."],
		"tove": ["Nobody is going to sleep in a hammock tonight. Isa cried. Then she helped to carry it."],
		"ansgar": ["Pull till it's taut and not a hair more. When it blows you'll see which ones you've done badly, and so will everybody."],
		"corin": ["I go round them all twice now. In the morning, and when the girls think I'm asleep."],
		"mirrie": ["Father says that water is going to fall. From above! I'm going to stay awake. How long does it last?"],
		"wren": ["I tied one! Ansgar tied it again, but I tied it first."],
		"isa": ["If it bangs I'm going to bang back."],
	},
}

# ---------------------------------------------------------------- the basins

const B_DRY := "A bowl cut in the rock, as wide as your arms. There's old snow at the bottom, grey, that has never got round to melting. A lip has been cut on one side, and a groove goes down from it."
const B_LOWER := "Another bowl, dry. The groove comes down to it from above, and goes on."
const B_LAST := "The last one. It isn't fixed: it stands on a stone that could go down, if the bowl weighed more."
const B_FULL := "It's full to the brim, and it isn't still."
const B_DOOR := "There's a bird cut into the rock, very large, and round it a line too straight for a crack."
const B_NOTHING := "It leaves the bowl as it was."
const B_OVER := "It runs over the lip, and down."
const B_OPEN := "The last bowl sinks a hand's breadth, and in the rock the bird moves aside."
const B_RAIN := "The rain has filled it by itself. It's what it was for."
const B_PAINT := "The whole wall is painted. A bird from one side to the other, white, and behind her the clouds, in a line, like sheep. Under them it's raining. Under the rain it's all green, as far as the painting goes."
const B_PAINT2 := "And lower down, people. Small, with their arms up. You think they're running away, until you see that one is playing a drum. In the corner, a hand, as big as a shovel."
const B_SEEN := "La Calma painted this. There was a time when they loved her."
const P_READ := "Look closer"

# ---------------------------------------------------------------- she flies

const CURRENT := "The current comes out at the top of the Spire, with nothing in its way."
const FALLS := "She lets herself fall."
const FLIES := "SHE FLIES"

# ---------------------------------------------------------------- the storm

const TITLE := "The first storm"
const ROPE := "Ansgar ties a rope round your waist. \"If you go over, we'll haul you up. If you go over a lot, we'll talk.\""
const HOW := "It comes in blows. A net that holds keeps what's behind it; one with a rope loose won't stand the next."
const LOOSE := "A rope has come off the net by {place}!"
const WHERE := ["the plaza", "Dagny's", "Corin's", "Tove's", "Hesper's"]
const HOLDS := "It holds!"
const TORN := "The net by {place} is torn away!"
const ROOF := "It takes a roof."
const FIXED := "It's fast again."
const FALLEN := "They haul you up."
const ROPE_END := "The rope goes taut: it doesn't reach any farther."
const NOT_NOW := "Not in the middle of this."
const AGAIN := "They haul you up onto the plaza. It goes on blowing."
const AGAIN_RUN := "You get up. She has only just flown over."
const M_HESPER := "\"Hesper isn't here! She went for the basket!\""
const M_CORIN := "\"Father's outside! He said he was only going to look at a knot!\""
const H_OUT := ["He'll be soaked. He hasn't got his cape.", "Don't take my arm. I have to leave it where he can see it."]
const H_TOLD := "... Say it again. No. Don't say it again. ... Give me your hand, I can't see the bridge."
const H_HAND := "Don't let go of me when it blows."
const C_OUT := ["It's giving. It's giving! I tied it, I'm not going to let go of it!", "Go away. The girls have to come back over here."]
const C_LET := "It's holding. ... It was holding by itself. Since when has it been holding by itself?"
const C_HAND := "I'm coming. I'm coming. Don't let me look down."
const STAY := "Stay beside them when it blows"
const SAFE := {"hesper": "Brill moves up to make room for her. Nobody says anything about the basket.", "corin": "Isa hits him, twice, and then won't let go of his leg."}
const DIES := {"hesper": "The last bridge goes from under Hesper, with the basket.", "corin": "The bridge goes, and Corin with it. He hasn't let go."}
const SWEPT := {"hesper": "It blows, and Hesper isn't there any more.", "corin": "It blows, and Corin isn't there any more."}
const LULL := "The wind drops, all at once."

## With nobody warned.
const RUN_TITLE := "Nobody has told them"
const RUN_HOW := "Bang on the doors. They'll run for the south bridge by themselves."
const RUN_OUT := {"tove": "What is that? What IS that?", "corin": "Girls! Up! Don't look, hold on to me!", "wren": "Is it her? Is it HER?", "dagny": "Leave me the shutters open. I want to... all right, I'm going, I'm going.", "ansgar": "My roofs! ... Which way?", "brill": "The pot! Forget the pot. Run!", "hesper": "I know. I heard him let go."}
const RUN_HOUSE := "A house goes, whole."
const RUN_HURT := "Somebody was still inside."
const RUN_BRIDGE := "A bridge goes behind you!"
const RUN_STAYS := "Leave me. He'll be coming down hungry."

const LIGHT := "Late in the day the sky opens underneath, and the sun comes in low, below the cloud. It goes on raining."
const KIDS := {"isa": "It's wet!", "mirrie": "It falls. It falls from ABOVE, Dagny!", "wren": "I felt it first. It got me here, on the nose, before anybody."}
const D_RAIN := "There. That. That's what it smelt of."
const C_RAIN := "They're not afraid. ... Look at them. They're not afraid at all."
const LATE_RAIN := {"ansgar": "Three. There are three left.", "corin": "You knew. You opened it, and you didn't tell us.", "dagny": "It smells just as I said. I'd rather have been wrong.", "mirrie": "Is this the thing that Father was afraid of?"}
const DONE_READY := "They stand there with their hands out, all of them, and nobody goes in."
const DONE_LATE := "They stand there with what they have on."

## What each of them says afterwards.
const AFTER := {
	"ready": {
		"hesper": ["I went out into it without my cape. Seventy years old. Don't tell anybody.", "He'd have complained about the noise. And then he'd have stood in the door looking at it, just like me."],
		"dagny": ["Did you smell it? Did you all smell it? Forty years telling you!", "They come and ask me things now. When it'll stop. How should I know? It stops when it wants to."],
		"brill": ["The soup had water in it that I hadn't put there. It was better.", "I wound the basket right up. So that was what it was for."],
		"tove": ["The colours have run. All of them, down the wall. I'm going to leave it like that.", "The flags fly the other way now. East."],
		"ansgar": ["They held. Every one that we did properly held. My father would have looked at the knots, not at the sky.", "Now I know what for."],
		"corin": ["Isa slept through half of it. I carried her back over the bridge and it was singing, that bridge.", "I was wrong about one thing. It isn't the thunder that keeps you awake, it's waiting for it."],
		"mirrie": ["It makes holes in the ground, very small ones, and then it fills them up.", "When does it do it again?"],
		"wren": ["I was the first person it rained on. In forty years! It's going on the wall."],
		"isa": ["I banged back."],
	},
	"late": {
		"hesper": ["Mine's still up. I don't know what I've done to deserve that.", "You came and told me about him. Couldn't you have told them about her?"],
		"dagny": ["I wanted it to come. I'd have given anything. Not this.", "They don't lower their voices any more. They just stop talking."],
		"brill": ["I've got the pot. It rolled as far as the bridge."],
		"tove": ["I got out with what I had on. Thirty years of colours, and I'm wearing grey."],
		"ansgar": ["Five. I tied them every autumn, and nobody told me that this was the one.", "Hand me that beam. No, leave it."],
		"corin": ["The girls didn't have their shoes on. I'll always remember that. ... There's nothing I want to buy from you, or sell you."],
		"mirrie": ["We're sleeping at Brill's. All of us. Isa kicks."],
		"wren": ["The kite went. The good one. I didn't even throw it."],
		"isa": ["I don't like it. I like it a bit."],
	},
}
const GONE_HESPER := {"dagny": "They've cut a name on the wall. It's the first in forty years. It says HESPER, and under it, so there's room, IVO.", "brill": "I still go to the winch on her day. There's nothing to lift."}
const GONE_CORIN := {"mirrie": "He said he was only going to look at a knot.", "isa": "The bridge is still there. Father isn't.", "ansgar": "I went to look at it. It was well tied. It was very well tied, that's the thing."}

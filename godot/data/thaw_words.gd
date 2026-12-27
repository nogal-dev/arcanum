class_name ThawWords
## "The first one" (v0.156): everything that is said. Placeholders in {braces}.

const STEPS := {"": "They are all at the belfry, arguing. Speak to Ilse.", "met": "One of them has to be the first. Look into the wall and begin with whoever you choose.",
	"chosen": "Open the ice round them, before it closes again.", "out": "The block is out. Wait.", "woken": "Speak to the one who has woken.", "dead": "The first one didn't wake.", "alive": "The first one is awake.", "lost": "Speak to them."}

# the notes
const N_WHO := "One of them has to be the first, and nobody has ever done it. If it goes wrong, they die."
const N_WHO_IN := {"solveig": "I began with Solveig, because Ilse asked me to.", "yrsa": "I began with Yrsa, because Eskil wanted it over.", "carter": "I began with the carter, because nobody had asked for him."}
const N_FACE := "The fish woke as soon as its head was out, with the rest of it still in the ice. The face should come last."
const N_WET := "What is wet is the first thing to freeze again. No water just before the beat."
const N_CRACK := "There is an old crack in the ice beside Solveig. A blow would run along it."
const N_WALL := "The wall has groaned where they came out of. Leif says nobody else until it is propped."

const P_GO := "[{key}] Go on opening the ice"
const P_BLOCK := "[{key}] Look"
const P_GRAVE := "[{key}] Look"
const CRY := "You! Over here, by the belfry!"

# the meeting
const Q_ON := "Go on."
const BYE := "Goodbye."
const I_CALL := "We've been at it since yesterday. If they're alive, they have to come out. And one of them has to be the first."
const I_CALL_LATE := "I haven't forgiven you. But nobody else here has looked in there with their eyes open, and one of them has to be the first."
const I_FIRST := "Nobody has ever done it. Whoever goes first is who we learn on. So I'll say it before I lose my nerve: my mother."
const I_WHY := "She's the nearest to the outside, a hand's width in. There's an old crack beside her. I don't know whether that's good or bad."
const E_FIRST := "Yrsa. If she wakes, she wakes. And if she doesn't, I'll have somebody to bury at last. She's the deepest, I know. I've measured it often enough."
const L_FIRST := "Somebody has to say it. The carter. Nobody here knows his name. If it goes wrong, nobody cries."
const A_FIRST := "I've swept him since you came. I'd cry a little."
const I_YOU := "And there we've been stuck. It'll be your hands in the ice, so you say who. We'll stand behind whoever it is."
const Q_HOW := "How is it done?"
const Q_THINK := "I'll choose at the wall."
const I_HOW := "All round them, like cutting a door. When nothing holds the block, we pull. Not too wide: there are few of us, and that wall has my house under it."
const I_HOW2 := "And the face last. Your fish woke as soon as its head was out. I don't want her to wake with the rest of her still in there."
const I_WATER := "If you've nothing better in your hands, there's the well. Its water is warmer than anything else in this village, and we can pass it along in buckets."
const I_WAIT := ["Whoever you say. I've told you what I want, and I won't tell you twice.", "Not the face first. Promise me that.", "We've got the buckets ready."]
const OTHERS := {
	"eskil": ["If it's Yrsa, stay away from the arm. She talks with it. She talked.", "I've left the seventh grave open. Just in case. That's my trade."],
	"leif": ["I didn't like saying it. But I've said it.", "Steel, if you have it. A clean cut, and it can thaw out here in its own time.", "No hammering near Ilse's mother. That crack goes a long way in."],
	"gro": ["Fire's quick. I've burnt a lot of fish that way.", "I've put soup on. For whoever it is."],
	"anders": ["Osmund can wait. He was never the first at anything.", "The carter must have a name. I've been trying some out while I sweep."],
	"sunniva": ["What do you say to someone who's been thirty years without hearing anybody?", "Don't pour right before it beats. I've lost two buckets that way, stuck to my gloves."]}
const BUSY := ["Look at the ice, not at me!", "Mind the beat!", "The next bucket's coming."]

# from the front
const H_BEGIN := "Begin with this one"
const NOT_YET := "Nobody has put this name forward. Not for the first."
const H_POUR := "Pour the bucket"
const H_OPEN := "Hold to open the ice"
const H_BLOW := "Strike"
const H_PAILS := "Use the buckets"
const LOOKS := {"solveig": "She is a hand's width in. On her right, an old crack goes up the wall.", "yrsa": "It is like looking down a well. She is at the bottom, laughing.", "carter": "An arm's length in. His watch goes on, one second with each beat."}
const ALIGHT := "There is a light in there, very small, where the heart would be."
const NOTHING := "That doesn't open the ice."
const IN_HAND := {"steam": "Steam: slow and even.", "fire": "Fire: quick. It burns whoever is close.", "steel": "Steel: a thin cut, and a clean one.", "lightning": "Lightning: it splits the ice, and whatever is near.", "earth": "Earth: it breaks a lot at once. Keep well away from them.", "water": "Warm water, as much as you want."}
const TOO_NEAR := "Too close. The cold is going out of the cloth."
const BURNT := "It has burnt. The light has gone down."
const CUT := "The blade has touched flesh. The light has gone down."
const CRACKED := "The crack has run all the way in. The light has gone down."
const RAN := "The blow has run along the old crack, up to her arm. The light has gone down."
const AWAKE := "The eyelids moved. The rest is still in the ice."
const CHOKED := "The mouth opened, and there was ice in it. The light has gone down."
const REFROZE := "What was wet has frozen again."
const HEAVY := "It is loose, but it is too big for so few arms. Closer."
const LOOSE := "It gives. Leif gets the bar in, and everybody pulls."
const GONE := "The light has gone out."

# the block, out here
const WAITING := ["Nobody touch it.", "It's dripping.", "Come on. Come on."]
const WAKES := {"solveig": ["...the belfry! All of you, up to the belfry! Don't look back!", "Ilse, up! ... Have you seen my girl? She's nine. She was right here."],
	"yrsa": ["...and the goat says: \"Leave him, father, he only came in to get warm!\"", "Oh, come on. It wasn't that bad. ... Why have you all got so old?"],
	"carter": ["...ten past four. I'm late.", "Whose is all this snow?"]}
const LIES := {"solveig": "Her hand has come down. It's the first time I've seen it down.", "yrsa": "She's still laughing. Look at her.", "carter": "His watch is still going. Every second, now."}

# when they have woken
const S_1 := "I pushed her ahead of me. She's got short legs, but she runs. Did she get up there?"
const S_I1 := "She got up there. She did just what you told her."
const S_2 := "Good. That's good. ... You've got her eyes. Are you family?"
const S_I2 := "Yes. Come inside. It's a long story, and I want you sitting down."
const Y_1 := "I had my coat off and my hand up, and the whole table waiting. And nobody's laughed. What's the matter with you all?"
const Y_E1 := "How... how did it start? The one about the goat."
const Y_2 := "Who's this old man? Why is he crying? It's only a joke."
const Y_E2 := "Leave her. Not today. Tell her I'm the gravedigger. That's true."
const C_1 := "Hemming. I've a load for Hollowmere, and they pay me by the day. Where's my cart?"
const C_A1 := "Hemming. ... I'd never have got it. Come and eat something, Hemming. The load can wait a bit longer."
const C_2 := "Why does everybody keep looking at my watch?"
const HURT := {"solveig": "I can't feel this hand. It'll come back, won't it?", "yrsa": "I can't lift my arm. That's half the joke gone.", "carter": "Two of my fingers won't close. Those are the ones for the reins."}
const I_END := "They know now. All of them. There are thirteen left, and nobody here is going to call them dead again."
const I_END_SOLVEIG := "I'm eight years older than her. I don't know how I'm going to tell her. Take this. And let me be, today."
const L_WALL := "One thing. When the block came out, that wall groaned. It's a tooth less. Nobody else comes out until we've propped it."
# when they haven't
const D_ILSE := "I put her name first. Me. She'd have gone on in there another thirty years, with her hand up."
const D_ILSE2 := "Don't say anything. I asked you to. I know I asked you to."
const D_ESKIL := "Now I have somebody to bury. I said that's what I wanted."
const D_ESKIL2 := "She was in the middle of a joke, and I've just killed her so as not to wait any longer."
const D_LEIF := "I said nobody would cry."
const D_ANDERS := "I've stopped the watch. It didn't seem right for it to go on. I'll dig with Eskil."
const Q_SORRY := "I'm sorry."
const Q_LEAVE := "Leave."
const Q_TAKE := "Take it (+{xp} experience)"
const GRAVE_IS := {"solveig": "\"Solveig. She got them up there.\"", "yrsa": "\"Yrsa.\" Under it, somebody has begun to carve a joke, and left it.", "carter": "There is no name. There is a watch, hung from the post, stopped."}

## Afterwards: what each says of how it went. Whoever is missing here has nothing new.
const AFTER := {
	"solveig": {
		"solveig": ["She wants to comb my hair. I let her. She has more grey ones than my mother had.", "I told her to go up and not look back. She says she looked back every day for thirty years."],
		"ilse": ["She calls me \"madam\" when she forgets. Then she remembers, and it's worse.", "I went for water this morning and there was nobody in the wall to say good morning to. She was in the kitchen."],
		"eskil": ["I've seen her cross the street. I had to sit down.", "Yrsa's deeper. I know. I'll wait. It turns out I can wait."],
		"leif": ["I'm looking for timber to prop that wall. There isn't any. There's only ice.", "Thirteen beds."],
		"gro": ["She asked me for my recipe for bread. It's hers. She taught it to me."],
		"anders": ["She asked after Osmund. I said he was behind her. It's true."],
		"sunniva": ["I've given her my mother's blanket. They knew each other. I had to tell her that, too."],
		"ragna": ["I saw her walk past. ... How many did you say there were in there?"]},
	"yrsa": {
		"yrsa": ["That old man brings me firewood every day and goes off without a word. Do you know what's wrong with him?", "The one about the goat needs its beginning. Without it, it's nothing."],
		"eskil": ["She doesn't know me. I'm sixty-five, and I've got her in my house, thirty-two years old. No. Don't tell her.", "I'd forgotten that she snores."],
		"ilse": ["She laughs all day. I'd forgotten what it sounded like in this street.", "I look at my mother and I think: you're nearer than she was."],
		"leif": ["If we got her out, we can get them all out. Once that wall's propped.", "Thirteen beds."],
		"gro": ["She told me the one about the goat. It's dreadful. Tell her to tell it to you."],
		"anders": ["Eskil has filled in a grave. An empty one, I mean. He's got five."],
		"sunniva": ["She's younger than me now. She used to... No, I wasn't born. I keep getting it wrong."],
		"ragna": ["The one who's laughing. I'd cut within three paces of her. ... Three paces."]},
	"carter": {
		"hemming": ["Two sacks of seed and a crate of lamp glass, for Hollowmere. They'll be wondering.", "I ask what day it is, and they all look at the floor."],
		"ilse": ["We chose him because he was nobody's. He's called Hemming, and he has a sister. I can't look him in the face.", "Now that we know how... She'll have to wait until the wall's propped. She's good at that. So am I."],
		"eskil": ["He took off his hat to me when he heard what my trade was. Nobody does that any more."],
		"leif": ["I've apologised to him. He asked what for, and I told him. He laughed. I'd rather he hadn't.", "Thirteen beds."],
		"gro": ["He's had four bowls. Thirty years without supper."],
		"anders": ["Hemming. I'd got as far as Henning. I was close."],
		"sunniva": ["He showed me his watch. It's right twice a day, he says, and today it's been right the whole day."],
		"ragna": ["He asked me what I sell. I said ice. He thought it was funny."]}}
const AFTER_DEAD := {
	"solveig": {
		"ilse": ["I still go that way with the buckets. There's a hole where she was.", "She'd got them all up there. All of us. And then I asked for her first."],
		"eskil": ["I did it properly. It's what I know how to do.", "Nobody digs a grave for thirty years without knowing it'll be used. I'd let myself forget."]},
	"yrsa": {
		"ilse": ["He doesn't come out. I leave the water at his door.", "It wasn't the ice. It was us, in a hurry."],
		"eskil": ["That's one. She'd have said it was about time I did some work.", "She was warm. When we got her out she was still warm."]},
	"carter": {
		"ilse": ["I've been through his pockets for a name. A list of deliveries, and a button.", "We chose him because he didn't matter. That's what we did."],
		"eskil": ["There's one in, and I don't know what to write.", "I'd have liked somebody to be able to tell me what he was called."]}}
const DEAD_ALL := {
	"leif": ["Nobody else. Not until we know how. And that wall groaned when the block came out.", "I've put the buckets away."],
	"gro": ["The soup's still there. Nobody's touched it."],
	"anders": ["I've gone back to sweeping. It's all I can do that doesn't hurt anybody."],
	"sunniva": ["Were they asleep? Do you think they noticed?"],
	"ragna": ["I heard. ... I'm sorry. And I thought they were all dead already, you see. That's what I thought."]}

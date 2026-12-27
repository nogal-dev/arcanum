class_name DropWords
## "A drop" (v0.155): everything that is said. Placeholders in {braces}.

const STEPS := {"": "Look into the wall of ice.", "asked": "Find out whether the people in the ice are alive. Ilse is waiting by the wall.",
	"sure": "They are alive. Ilse is waiting by the belfry.", "rung": "They are all at the belfry. Speak to Ilse.",
	"some": "Ilse knows. Some of the others don't want to.", "all": "The whole village knows they are alive.", "dead": "I told them they were dead.", "late": "I told Ilse the truth, late."}

# the notes, in pencil and then in ink
const N_DROP := "The wall has started to drip. Ilse says it is the first time in thirty years."
const N_ALIVE := "They aren't dead."
const N_HAND := "Ilse drew her mother twenty years ago. Does the drawing still match?"
const N_HAND_IN := "Solveig's hand has moved in twenty years."
const N_WATCH := "The carter has an open watch in his hand. Nobody ever swept his ice, so nobody ever saw it."
const N_WATCH_IN := "With each beat, one second."
const N_FISH := "Gro says one of the lake's fish jumped in the pan once."
const N_FISH_IN := "The fish was alive."
const N_LIE := "I know what I saw in there, and I said the opposite."

const P_WALL := "[{key}] Look into the ice"
const P_BELL := "[{key}] Ring the bell"
const P_STRIKE := "[{key}] Break the ice round the fish"
const P_GRAVE := "[{key}] Look"
const P_PAIL := "[{key}] Put it in the bucket"
const P_DOWN := "[{key}] Put the fish down"

const CRY := "You! Do you have good eyes?"
const GRAVE := "It's empty. So is the next one."
const FISH_NO := "That does nothing to the ice."
const FISH_SHUTS := "The beat has closed the ice again."
const FISH_OUT := "A fish, in a block of ice as big as a loaf."
const FISH_IN := "It sinks to the bottom of the bucket and doesn't move."
const FISH_UP := "The bucket has splashed."
const FISH_BACK := "The beat goes by, and the fish is still again."

# from the front
const H_RUB := "Hold to rub"
const H_PAPER := "Take out the drawing"
const H_LAY := "Lay it here"
const H_POINT := "Point at what doesn't match"
const H_WATCH := "Look at the watch"
const LOOK := "Snow, and under it cloudy ice. There is somebody in there."
const NOTHING := "The ice doesn't change."
const CLEARED := "The ice clears."
const PEOPLE := {
	"solveig": "A woman with one hand up. Her hair is still flying.",
	"yrsa": "Very deep, a woman laughing. She was telling somebody something.",
	"carter": "A man in a wide hat, with an open watch in his hand. The snow on his ice was thirty years thick.",
	"osmund": "A man with a shovel, looking back over his shoulder.",
	"marte": "A woman with a hen under her arm. The hen looks more surprised than she does."}
const NOT_HERE := "The lines don't fall on anything."
const LAID := "Bun, shawl, apron: line upon line. Nearly all of it."
const FITS := "That matches."
const MOVED := "The hand. On the paper it is closed and lower down. Now it is open."
const WATCHING := "It says nearly ten past four. The second hand is still."
const TICKED := "One second. With the beat, and only with the beat."
const TICKED_ON := "Another."

# Ilse
const Q_ON := "Go on."
const BYE := "Goodbye."
const Q_YES := "I do. What's wrong?"
const Q_LOOK := "I'll look."
const Q_WHO := "Who are they?"
const Q_HOW := "What happened?"
const I_FIRST := "A drop fell on my face. From there, from the wall. I put the buckets down and I haven't been able to pick them up."
const I_FIRST2 := "Twice a day for thirty years I've gone past it, and it has never dripped. Look into it for me. I've been looking so long that I see what I want to."
const I_WHO := "Fourteen. My mother is the one with her hand up. Solveig. I was nine, and I was on the other side of that hand."
const I_HOW := "The glacier let go of its water all at once, and the cold caught it as it fell. It took half the village. It never reached the ground."
const I_WAIT := ["Rub it with your sleeve. The snow comes off first, and then the cloud, if you insist.", "Warm water clears it at once. We've never had any to spare.", "Tell me what you see. Not what you think I'd like."]
const Q_SEEN := "I've seen your mother."
const I_PAPER := "I drew her when I was nineteen, to have something I could take home. I traced her, nearly, with the paper on the ice. Take it. See whether I drew well."
const Q_HAND := "Her hand has moved."
const I_HAND := "No. I drew it closed because it was closed. I spent a whole afternoon on those fingers."
const Q_WATCH := "The carter's watch is going."
const I_WATCH := "What watch? Nobody sweeps the carter. He was only passing through. A second for each beat... So in there it isn't thirty years."
const Q_FISH := "There's a fish in your bucket."
const I_FISH := "I heard it. I've been standing here telling myself that it was my foot."
const I_ONE := "One thing can be a mistake. I've made that one before. Bring me another."
const I_SURE := "Then they're alive. Say it, please. No, not to me. To everybody, at the belfry, before I start not believing it."
const Q_BELL := "Let's go."
const I_RING := "You ring it. If I do, they'll think it's a fire."
const I_MORE := "If you want to be surer before they come, I'll wait. I'm good at that."
const I_TELL := "They're all here. Even Eskil. Tell them what you told me."
const Q_ALIVE := "They're alive. All of them."
const Q_DEAD := "They're dead. I'm sorry."

const E_TELL_ALL := "Thirty years it has cost me to bury her. Don't dig her up."
const G_TELL_ALL := "Eskil. The hand, the watch and the fish. What more do you want, for her to write to you?"
const E_TELL_ALL2 := "She was telling me a joke. I never heard how it ended."
const I_END_ALL := "I'm going to sit with my mother for a while. Take this: we keep it for whoever brings good news, and it's been in the drawer since before I was born."
const E_TELL_SOME := "A hand, a fish, a clock, whatever it was. Thirty years it has cost me to bury her. Don't dig her up."
const G_TELL_SOME := "I'd like to believe it. I'd like it so much that I don't trust it."
const I_END_SOME := "Leave them. I believe you, and that makes two of us. Take this, we keep it for whoever brings good news."
const I_END_DEAD := "But the hand... You told me... No. No, you're right. You'd know."
const E_END_DEAD := "Thank you. Somebody had to say it."
const Q_TAKE := "Take it (+{xp} experience)"
const Q_LEAVE := "Leave."

const I_AFTER := {
	"some": ["I've told her about the well, and about the prices. She doesn't answer, but now I wait a little in case she does.", "Anders came to look. He didn't say anything. He swept the carter, though."],
	"all": ["There's a stool by the wall now. Nobody says whose it is.", "I've told her about you. I left out that you had never held a broom.", "It has dripped again. We all came out to look."],
	"dead": ["I go round by the other street now. It's longer.", "I've put the drawing away. Thank you for telling me."],
	"late": ["I'm not angry any more. I go past her every day, and that's what matters.", "A week. I went a week without saying good morning to her."]}
const Q_SORRY := "I lied to you. They're alive."
const I_SORRY := "I took the long way round so as not to see her. Every day. Because of you."
const I_SORRY2 := "Go away. And thank you. But go away."

# the others: before, and by how it ended
const FOLK := {
	"eskil": {
		"": ["Fourteen graves. I've dug six. The ground is hard, and nobody is in a hurry.", "I'm the gravedigger. You'd think that in thirty years I'd have had some work.", "Mine is the one who's laughing. Yrsa. Don't look at her too long, it's catching."],
		"some": ["I'm digging the seventh. Don't talk to me about hands.", "If they're alive, what have I been doing for thirty years? No. Leave it."],
		"all": ["I've asked her how the joke ended. I'll wait. She was never in a hurry to finish them.", "I haven't dug today. I don't know what to do with my hands."],
		"dead": ["Now it can end. I'll have fourteen by the spring.", "You did well. It's worse not to know."],
		"late": ["I've heard what you told her. First one thing and then the other. I'll go on digging."]},
	"gro": {
		"": ["The lake's fish are good, if you don't mind chewing. One jumped in the pan once. We said it was the fat.", "You get used to it. That's the worst I can say of it.", "The lad made that snowman. It's thirty years old. Nothing melts here."],
		"some": ["I keep looking at the pan.", "I've eaten a lot of those fish, you know."],
		"all": ["I don't eat fish any more. I'll say no more about it.", "I've aired Marte's room. The hen's place, too."],
		"dead": ["We all knew. But it's different when somebody says it.", "I've lit a candle for each. Fourteen is a lot of candles."],
		"late": ["So they are alive now. Make up your mind, will you?"]},
	"anders": {
		"": ["I sweep my brother's ice. Osmund, the one with the shovel. He'd laugh to see me with a broom.", "The carter? Nobody sweeps him. He wasn't ours. I suppose he was somebody's."],
		"some": ["I swept the carter this morning. It had been on my mind.", "Osmund is looking at something behind him. I've never known what."],
		"all": ["I'm older than my older brother. When he comes out I'm going to tell him what to do.", "I swept all five, and then the ones behind. You can hardly see them. They're there."],
		"dead": ["I've put the broom away. What for?"],
		"late": ["I've taken the broom out again. Don't make me put it away twice."]},
	"sunniva": {
		"": ["I was born the year after. For me they've always been there, like the mountain.", "Every so often it beats. You'll feel it in your teeth. Don't be wet when it does."],
		"some": ["I said good morning to them today. Out loud. I felt a fool.", "Leif says it's true. Leif says a lot of things."],
		"all": ["If they come out, somebody will have to tell them how long it's been. I'm not doing it.", "I'm knitting. We're going to be short of blankets."],
		"dead": ["It's quieter. We used to talk to them, you know. Not any more."],
		"late": ["First dead and then alive. My mother would have shown you the door."]},
	"leif": {
		"": ["Ragna pays well for the ice. It never melts. She doesn't ask why, and neither do we.", "Eskil wants us to stop sweeping. Ilse wants us to sweep more. I sweep a little."],
		"some": ["I believe you. I've never liked how that fish looked at me.", "Eskil isn't speaking to Ilse. In a village of twelve you notice."],
		"all": ["Fourteen beds. I'm a carpenter, so nobody has had to ask me.", "And how do you get someone out of there? Because I've thought about it, and I don't sleep."],
		"dead": ["Then there's nothing to wait for. I've been thinking of leaving."],
		"late": ["You've got Ilse smiling again, so I'll say nothing."]},
	"ragna": {
		"": ["The best ice in the world. I took a block to the capital in midsummer and it got there with its corners on.", "I'm not from here. They wait, I saw. We get on.", "Do you want ice? I'll do you a price. No? Everybody says no the first time."],
		"some": ["I heard the bell. Alive? Well. I cut on this side, they're on that one.", "People say a lot of things about the ice when it's cold."],
		"all": ["They looked at me strangely this morning, all of them. I've only ever cut ice.", "A watch that ticks in there? I'd pay for that watch."],
		"dead": ["I'm sorry for them. Still, it's better to know. And business is business."],
		"late": ["First one thing and then the other. You'd do well selling ice."]}}

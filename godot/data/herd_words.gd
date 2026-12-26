class_name HerdWords
## What is said in "The goats on the rock" (v0.134), and in the ash gatherers' camp. Who says it and when: world/camp_talk.gd and world/herd.gd.

const BYE := "Leave"
const Q_ON := "Go on"

# ---- Tansy, who gives the orders in the camp

const T_ASK := "If you've come to look at the poor people, look quickly. ... You're a mage. You've got the hands for it. Listen, then."
const T_ASK2 := "Six goats. That's what we are, six goats and five tents. Joss took them up to the rock past the bridge, where there's still some moss. He should have been back yesterday. I can see the red from here, and it isn't where it was."
const Q_GO := "I'll go and look"
const Q_ASH := "What do you do with the ash?"
const T_ASH := "We sieve it. What the fire leaves, the soap makers want, and the glass makers, and whoever has a field that isn't here. Down there they call us crows. Then they buy it from us at Hollowmere's fair, and it's very good."
const T_WAIT := ["Past the bridge, to the south. A grey rock, on its own. If it still is.", "I'd go myself. There are five tents looking at me to see if I run."]
const T_BACK := {
	"all": "Six. And the little one! ... I've counted them three times. Sit down. No, sit down: here nobody who has done that stands up.",
	"some": "{n} are missing. ... No, don't explain. I've seen Joss's hands. You brought out what there was to bring out.",
	"joss": "Joss is back. Good. ... And with what do I feed him now? We lived off them. Milk, cheese, the wool. Did nobody tell you that?"}
const T_BACK2 := {
	"all": "Take it, it isn't much. And the little one's yours, or you're his. He's been looking for you since he came in.",
	"some": "Take it. We pay what we owe, even if they say otherwise down there.",
	"joss": "I won't thank you. He will: he's young, and he thinks that a life is worth more than six goats. It is. But you can't milk it."}
const Q_TAKE := "Take care of them  (+{xp} xp)"
const Q_SILENT := "Say nothing  (+{xp} xp)"
const T_AFTER := {
	"all": ["The old one lets me milk her again. She didn't let anybody, before.", "Down at the farm they had hives. We had goats. Between us there was a wall, and look what it was for.", "If you need a bed of ash, you know where we are. It's warm, at least."],
	"walked": ["The day the river went out they walked off that rock by themselves, one behind another, as if it were nothing. Six.", "All that lava, and in the end nobody had to do anything. Don't tell Joss that."],
	"some": ["The pen's too big now. I haven't the heart to make it smaller.", "They give less milk. It's the fright. Or they count too."],
	"joss": ["We've sold a tent.", "The pen makes good firewood. Look at it that way.", "Ask Odger. I've work to do."]}

# ---- Joss

const CALL := "Here! It came up in the night! It's all round us!"
const WARNS := ["It's eating the edge!", "There's hardly any rock left!", "It's coming up! It's coming up!"]
const DRIVES := ["Come on! One by one!", "Hup! Hup! Don't look down!", "That's it, pretty, that's it."]
const SLIP := "They're slipping! Push them from behind!"
const BALKS := "They've heard it creak! They won't step on it any more!"
const STAYS := "She won't come! It's the old one! Her kid's down that crack!"
const JUMPS := "I can't wait any longer!"
const J_ROCK := ["They were eating so quietly. I sat down for a moment. Only a moment.", "They won't tread on anything that moves, or creaks, or shines. They're not stupid.", "There's an old iron thing on the bank, over there, from the Forge. If somebody pushed it!"]
const J_OUT := "The old one's still up there. She keeps looking back: she has her kid in the crack. If you brought it out, she'd come behind you, I know her. ... I can't, my hands are burnt."
const J_OUT2 := "There are still some up there! We can't go now!"
const Q_LEAVE := "There's nothing more we can do"
const Q_BACK := "I'm going back"
const J_BACK := {
	"all": "All six! And him! Did you see how she looked at you? She's never looked at me like that.",
	"some": "I had names for them. I won't tell you which.",
	"joss": "Thank you. Really. ... I don't know how I'm going to tell her."}
const J_AFTER := {
	"all": ["He sleeps on my blanket, and at the slightest noise he looks to see if it's you.", "I don't sit down any more. Not even for a moment."],
	"walked": ["I'd been looking at them from the bank for weeks. And then they just came.", "The old one came last, looking back. I don't know what she'd left there."],
	"some": ["At night I count them, and I always get it wrong.", "Tansy hasn't said anything to me. That's worse."],
	"joss": ["I'm learning to sieve ash. It gets into everything.", "I dream that they're eating so quietly."]}

const LOST := "The rock goes under. There was nothing left on it that made a sound."
const LEFT := "Behind you, the lava closed over the rock."
const DONE := {"all": "Six goats and a kid, on black ground, looking for something to eat.", "some": "They look back at the lava. They're waiting for the rest.", "joss": "Joss sits down on the ground and looks at the lava."}
const FALLS := "It took her."
const SINKING := "What you made is going under. Quick!"
const KID_OUT := "It kicks, and wants to get down."
const P_PUSH := "{key}  Push the old walkway"
const PLANKED := "The walkway drops onto the rock's edge and stays."

const STEPS := {
	"asked": "Tansy's six goats were grazing on a rock south of the bridge, with Joss. He should have been back yesterday.",
	"runs": "The lava has closed round the rock, and it is rising. Make a way for them ({n} of 6 out); there is an old iron walkway on the bank.",
	"old": "The old goat won't leave her kid, stuck in the crack ({n} of 6 out). Bring it out in your arms.",
	"back": "Tell Tansy, at the ash gatherers' camp."}

# ---- Odger, when it isn't about the spouts

const O_BESS := ["Is Bess still alive? Down at the farm. ... Good. Don't tell her that I asked.", "I was born where that chimney smokes. You went down five steps to the square. Now you'd go down with a spade."]

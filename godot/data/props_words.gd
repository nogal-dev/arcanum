class_name PropsWords
## Everything that is said in "Props" (v0.165). Who says it, and when, is in PropsTalk.

const BYE := "Goodbye."
const Q_ON := "Go on."
const Q_LEAVE := "Leave."
const Q_TAKE := "Take it (+{xp} experience)"
const P_STRIKE := "[{key}] Break the ice in the box"
const P_BLOCK := "Take hold of the block: {key}"
const CRY := "It has moved! Come and see this!"
const CRY_SET := "It has leaned on them! Come here!"
const HERE := "Leif's box"

const STEPS := {
	"told": "Fill Leif's boxes with water and keep them whole until the beat: at the end of the street, on the lake at the foot of the wall, and in the ice quarry's cut.",
	"set": "The wall has leaned on its props. Talk to Leif.",
	"whole": "The wall of ice stands on three props.",
	"part": "The wall of ice is propped, but not everywhere."}
const LEFT := "Still to do: {list}."
const PLACES := {"street": "the end of the street", "lake": "the lake", "cut": "the quarry"}

# Leif begins
const L_1 := "I drove a nail into the ground in front of that wall, touching it. The nail's under the ice now. A finger's width, in one night."
const L_2 := "Everybody who comes out leaves a hollow, and it's standing on its hollows. And there are eight of them behind, where nobody gets from out here. Somebody will have to go in for them. Not into that. Not while it's loose."
const Q_FRONT := "And the four in front?"
const L_3 := "Last of all. They're what the rest is leaning on. Ilse knows. I told her myself."
const Q_TIMBER := "What do you prop it with?"
const L_4 := "There isn't a beam in the whole valley. So I thought: what have we got too much of? Water, and cold. You fill a box before the beat, and what comes out is a pillar that ten men couldn't lift."
const Q_BOARDS := "And the boards for the boxes?"
const L_5 := "The beds. The ones I'd made for them. I've taken three apart. I think they'd sooner sleep on the floor and get out."
const L_6 := "One's here, at the end of the street. One's on the lake, against the ice. And one's in the cut, in the quarry: that one has to be filled with blocks, and water between them. And watch over them until it beats. The ones from the ice go to loose water, and knock my boards about."
const L_7 := "One more thing. If it goes, it goes down the street. There's a ledge over the quarry, up the steps, higher than all that ice. I've told them. They say yes, and put the soup on. You tell them."
const Q_GO := "I'll see to it."
const L_WAIT := ["Before the beat it's water. After it, it's a wall. That's all there is to know.", "I've left the bedheads whole. In case I can put them back together."]
const L_WAIT_CUT := ["Get the blocks in, and I'll see to the water. I've brought Ragna's old pot.", "She'd have done this in a morning. Well. We threw her out, and here I am with a pot."]
const Q_ENOUGH := "This will have to do."
const L_SURE := ["With one? I'd be sleeping in my boots.", "Two. It'd hold on two sides and not on the third. Whoever goes in there would hear it."]
const Q_SURE := "It will do."
const Q_NOT := "No. I'll go on."

# round the boxes
const POURED := "It's full. Now it has to stay full until the beat."
const FROZE := "It's a pillar."
const HALF := "It has frozen as far up as there was water."
const KNOCKED := "They're at the boards! It's coming out!"
const OPEN := "It runs out at the open end. The blocks go in first."
const HOLE := "The water's coming up by itself."
const SEATED := "It's in."
const NOTHING := "Boards. That does nothing here."
const GROANS := "The wall has leaned on the three of them. And it has stopped."
const PAILS := ["Mind your feet!", "Another one!", "Don't spill it!", "My hands!"]

const R_HELP := ["Two are in, sawn to size. Push me the third, and I'll do the water.", "I cut a hundred of these to sell them. This one's free.", "It's odd, putting them back."]
const R_DONE := ["That's the best thing I've ever done with a saw, and nobody's going to buy it.", "It holds. I've put my ear to it."]

# the ledge
const Q_UP := "You should go up to the ledge."
const ASK := {
	"ilse": "The ledge. And who takes the water round? And who says good morning to them?",
	"gro": "Up there? With what kitchen? I've got a pot on here for whoever comes out.",
	"anders": "I've swept that ice for thirty years. If I miss three days, you can't see Osmund's face any more.",
	"sunniva_alive": "It's him who won't. He says he'll only be a moment, that there's no hurry. He said that the last time.",
	"sunniva_dead": "I've got the two of them together at last, down there with Eskil. And you want me to go.",
	"sunniva_far": "And if he comes back, and there's nobody in the house?",
	"sunniva_lie": "He's still in there somewhere, too far in to be seen. I'm not going to be the one who leaves."}
const Q_YES := {
	"ilse": "From up there you see them all at once.",
	"gro": "Take the pot up with you. They'll go where it smells.",
	"anders": "What would Osmund tell you?",
	"sunniva_alive": "Then go up together, and nobody goes back for anything.",
	"sunniva_dead": "They would want you to take your time in joining them.",
	"sunniva_far": "Tie the scarf to the door. He'd know the stitch.",
	"sunniva_lie": "From up there you can see further in than from anywhere."}
const Q_NO := {
	"ilse": "If it falls, it won't ask about the water.",
	"gro": "It's only a pot.",
	"anders": "He won't mind a bit of snow.",
	"sunniva_alive": "He's a grown man.",
	"sunniva_dead": "They won't notice.",
	"sunniva_far": "He isn't coming back.",
	"sunniva_lie": "Then stay."}
const GOES := {
	"ilse": "All at once? ... I've only ever seen them one by one, going past. All right. I'll take the buckets.",
	"gro": "Now that is an argument. You could have started there. I'll need somebody for the other handle.",
	"anders": "To get out from under, you fool. He'd say it shouting. ... All right. I'm taking the broom.",
	"sunniva_alive": "Not even for the scarf. I'll tie it on him.",
	"sunniva_dead": "... My mother would have put it worse. I'll take my needles.",
	"sunniva_far": "He would, wouldn't he? It's her stitch. ... I'll use a good knot.",
	"sunniva_lie": "Can you? ... Then I'll take a chair up."}
const STAYS := {
	"ilse": "It didn't ask the last time either, and here I am. I'm staying.",
	"gro": "Only a pot. Out of my kitchen.",
	"anders": "I'd mind. Leave me the broom.",
	"sunniva_alive": "He's twenty-seven. He's younger than I am. We're staying.",
	"sunniva_dead": "I'd notice. I'm staying.",
	"sunniva_far": "You'd know, I suppose. I'm staying.",
	"sunniva_lie": "I'm staying."}
const S_LET := "Don't you tell me where I'd be safe."
const Q_UP_ESKIL := "And you? Are you going up?"
const E_NO := "I've got my graves down here. I'm not climbing any steps. If it comes, it comes: it's owed me one for thirty years."
const E_NO_YRSA := "She can go. She has to. I'm staying at my door. If it comes, it comes: it's owed me one for thirty years."
const Q_BELL := "Then sit where you can hear the bell."
const E_BELL := "That I can do."
const Q_ESKIL := "Eskil."
const E_DONT := "Don't."
const PACKING := ["I'm on my way. Let me tie this up."]

const BUSY := {
	"ilse": ["I've carried this water all my life. It had never been any use for anything but drinking.", "Not in front of my mother's place. Leif measured it so that it wouldn't be."],
	"gro": ["Soup, floors and now walls. There's nothing you can't do with a bucket.", "My back's thirty years older than the last time I ran from that wall."],
	"anders": ["All my life sweeping the ice off, and now I'm making more.", "Osmund's just there, behind us. He'd say we're doing it wrong."],
	"sunniva": ["My mittens have frozen to the handle. I'll knit some more.", "It moved last night. I felt it through the bed."]}
const DONE := {
	"ilse": ["It doesn't creak at night any more. I hadn't noticed how much I listened to it.", "The four in front come out last. I've told my mother... I've told them all that it won't be long."],
	"gro": ["We've made a wall out of buckets. I tell everybody, and there's nobody to tell.", "Eight more bowls. I've counted."],
	"anders": ["I sweep the props too. They're ours.", "Osmund last of all, says Leif. He was never the first at anything."],
	"sunniva": ["I go past and touch it. It's cold, and it doesn't move. That's all I ask of it."]}
const DONE_PART := {
	"ilse": ["It still creaks, on one side. I lie there waiting for it."],
	"gro": ["Leif sleeps with his boots on. I've stopped asking."],
	"anders": ["I sweep faster on that side."],
	"sunniva": ["It moved again last night. Less. But it moved."]}
const L_DONE := ["It has to set, the new ice with the old. Let it beat a good many times before anybody goes in there.", "Not a finger's width. I've put another nail in, and I can still see it."]
const L_DONE_PART := ["It has moved again. Half a finger. There's a box still standing out there, if you've a mind to.", "It creaks. Whoever goes in will have to listen to it."]
const E_DONE := ["I'm staying where I am. I'm not in anybody's way.", "They've got a view, up there. I've got a door."]
const UP_THERE := {
	"ilse": ["All of them at once. I'd never seen that they're all looking the same way.", "It's further to the well. But it's all downhill with the empty ones."],
	"gro": ["It smells the same up here. That's all a kitchen is.", "They came up by themselves. I only took the lid off."],
	"anders": ["You can't sweep it from up here. You can look at it, though. I'd never just looked at it.", "I go down in the mornings, I do his face, and I come up again. Don't tell Leif."],
	"sunniva": ["The wind gets in at the neck. I'm knitting as fast as I can.", "You can see the whole street from here. It's so short."],
	"leif": ["Three beds in pieces, and I'm sleeping on a rock. My mother said I should have been a baker."],
	"solveig": ["I got them up the belfry that night, one by one. This has better steps."],
	"yrsa": ["The old man won't come up. He says he's got something to see to. At his age, what?"],
	"hemming": ["A fine place to leave a cart, if there were a way to get one up. I've been thinking about it."],
	"torvald": ["Nobody goes back for anything. She made me say it twice."]}

# and at the end
const L_SET := "Did you feel that? It has leaned on them, and it's stopped. It's the first time in a month I can't hear it."
const L_SET_2 := "Now it has to set, the new ice with the old. And then somebody goes in for the eight. I look round, and I see a cook, a knitter and a carpenter. And you."
const L_PART := {"1": "One. Well. It's one more than there was. I'll sleep in my boots.", "2": "Two. It holds where it's held. On the other side, whoever goes in will hear it creak, and I wouldn't stand under it."}
const L_UP_ALL := "And they've gone up, all of them. A month I've been telling them. What did you say to them? ... No. Don't tell me."
const L_UP_SOME := "Some have gone up and some haven't. If it falls, that's what I'll count."
const L_UP_NONE := "They're all still down here. If it falls, it falls on everybody. You could talk to them."
const L_PAY := "They've passed the hat round. For the boards, they say. But the boards were mine."

# the notes
const N_WALL := "The wall of ice has moved a finger's width. Before anybody goes in, it has to be propped in three places."
const N_WATER := "Leif's boxes are filled with water, and the beat makes pillars of it. Frost does it at once."
const N_TREAD := "The ones from the ice go to water that hasn't frozen yet, and knock it out of the box."
const N_EIGHT := "Behind the front ones there are eight more people, where nobody gets from outside."
const N_FRONT := "The four in front will be the last to come out: the rest is leaning on them."
const N_LEDGE := "If it falls, it falls down the street. Over the quarry there is a ledge higher than the ice."
const N_LEDGE_ALL := "They have all gone up to the ledge, except Eskil."
const N_PART := "The wall still moves where it has no prop."

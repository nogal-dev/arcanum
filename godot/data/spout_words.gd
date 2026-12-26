class_name SpoutWords
## What is said in "The big one" (v0.134). Who says it and when: world/spout.gd and world/camp_talk.gd.

const BYE := "Leave"
const Q_ON := "Go on"

const O_FIRST := "Don't stand there. ... No, there. One step back. Now."
const O_ASK := "I've been listening to them all my life, and they've never told me a lie. The big one hasn't blown for a month. The little ones have never blown so much. It isn't dead: it's leaking."
const O_ASK2 := "Stop the four little ones and it'll have to come back up through the middle, where it belongs. We've had no hot water since. You don't know what that is, at my age, with this ash."
const Q_HOW := "What do I stop them with?"
const Q_DO := "I'll see to it"
const O_HOW := "With something that weighs. There are stones lying about, you put your arms round them. Earth, iron, a good root. Ice, no: it laughs at it. Sand, I'd like to see that. ... And never while it's blowing. It says when: it bubbles first."
const O_BACK := ["{n} stopped. Can you hear the others? They're angry now.", "It bubbles, it blows, it's quiet. While it's quiet, you. It isn't hard. It's fast."]
const O_NONE := "Four of them, on the lower step. The fifth one, the one that never stops, leave alone. It isn't like the others."

const O_WAIT := "Wait! Before you stop that one, come here!"
const O_THREE := "When I was a boy, in Vegahonda, there was one we never stopped. Not because it was hard. It whistled. When the lava was going to move, it whistled, long before you could see anything. ... The night it mattered it was stopped. Somebody had put a stone in it, so that people could sleep."
const O_THREE2 := "If you leave that one open, the water comes warm, and no more than that. But it'll whistle. If you stop it, we'll have the big one, whole. Hot water, right up to here. ... Don't ask me. I'm an old man and I dream about that bath."
const Q_LEAVE := "Leave it open"
const Q_THINK := "I'll think about it"

const O_HOT := ["Listen to it. ... Whole. As if it had never been away.", "I've been in the tub till my fingers went like raisins. Tansy had to throw me out.", "It carries you, if you stand by it. I did it as a boy. As a boy, I said."]
const O_WHISTLE := ["Warm. Well. Warm's not cold.", "It hasn't whistled. That's what I like about it.", "If you hear it, don't look where it's whistling. Look at the mountain."]

const CAPPED := {"stone": "The stone goes in to the shoulder, and it stays.", "earth": "The earth closes over it. You can feel it push from below.", "steel": "The iron grips the edge. It rings, and holds.", "plant": "The roots knot in its throat, tighter and tighter."}
const LEFT := {3: "Three more. The others are blowing harder.", 2: "Two more. They hardly rest now.", 1: "One. It hardly stops to breathe."}
const TELL := {"blows": "It throws it back at you. Wait until it's quiet.", "sand": "The sand flies off with the next breath.", "frost": "It freezes over. It won't last.", "ice_out": "It spits the ice out.",
	"fire": "It couldn't be hotter.", "water": "It drinks it, and gives it back boiling.", "wind": "It blows harder than you.", "lightning": "A flash in the steam. It goes on.", "steam": "More of the same."}
const GREAT := "Under your feet, something turns over. Then the big one comes up, whole."
const WHISTLE := "The big one comes up, half as high as it was. The little one goes on, and between breaths it hums."

const P_CAP := "{key}  Stop it with the stone"
const P_WAIT := "Wait until it's quiet"
const P_TUB := "{key}  Get into the water"
const P_TUB_COLD := "The water has to heat up again"
const BATH := {"hot": "Hot water, up to your chin. You come out new.", "whistle": "The water's warm. It's something."}
const HERE := "The spring's mouth"

const STEPS := {
	"asked": "The big spout has gone still, because it leaks out by four small mouths ({n} of 4 stopped). Stop them while they are quiet: with a loose stone, earth, steel or roots.",
	"three": "One mouth left. Stop it and the big spout comes back whole; or tell Odger to leave it open, and it will whistle when the lava moves."}

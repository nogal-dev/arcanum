class_name SmokeWords
## Every word of "The smoke" (v0.135). Aldous was the foreman of the Forge; he is the one who opened the door.

const P_DOWN := "{key}  Climb down, beside the smoke"
const P_UP := "{key}  Climb out"
const P_COUNT := "{key}  Look at the rings"
const P_LOOK := "{key}  Look"
const P_READ := "{key}  Read what is under the stone"
const P_PULL := "{key}  Take hold of the cupboard"
const P_DIG := "{key}  Take away the ash with your hands"
const P_NAIL := "{key}  Take what hangs on the nail"

const BYE := "Goodbye."
const Q_ON := "Go on"
const Q_DOOR := "What door?"
const Q_SMOKE := "I saw smoke."
const Q_NOISE := "Why did it come up?"
const Q_DRAIN := "Where did the drain go?"
const Q_WHY := "Why do you live down here?"
const Q_DO := "What can I do?"
const Q_COUNT := "I'll go and count them"
const Q_ONE := "One."
const Q_TWO := "Two."
const Q_THREE := "Three."
const Q_KNOW := "Do they know you're here?"
const Q_WAGES := "Take it  (+{xp} xp)"

const A_FIRST := "You've taken sixty years. ... Or haven't you come about the door?"
const A_SMOKE := "Everybody sees it. Nobody comes down. In the mornings I put damp wood on, so that it shows more. ... Don't ask me what for."
const A_NIGHT := "The big one, at the Forge, the one that gives onto the valley. I was the foreman. That night the lake came up and the drain blocked, and I had two hundred people inside and only one other way for her to go. I pulled the lever. ... They walked out. By the time the last one was on the road, she was in the village."
const A_ASK := "I hear you up there, all of you, going from here to there. You're the first with feet that stop."
const A_NOISE := "I've had time to think about it. The floor shook all that day, before. Not the way the ground shakes. In blows, all the same, one after another, with the same wait between. Like a machine. We had none that did that."
const A_DRAIN := "Out the other side of the range. We opened it every day, that was the work. And over there they didn't let it go to waste, I can tell you. ... They'll have wondered."
const A_WHY := "Mine's across the street. It's full up to the ceiling. This one was the baker's. ... There's a hole behind that cupboard. I made it the first winter, looking for candles. I got as far as the table, and I put the cupboard back."
const A_DO := "By the valley door, on the north bank, there's an iron post with five rings on it, to see how high she is. These legs don't climb out any more. Go and count how many are dry. Dry, mind. Not out: dry."
const A_EDGE := "And if you haven't been to the last farm, on the edge, go there first. The small ones come before the big one, and that's where they go."
const A_WAIT := ["The post's by the door. Where the river comes out. You can't miss it, it's the only thing there that stands up straight.", "How many dry? ... You haven't been. You'd have it in your face."]
const A_HOW := "How many dry?"
const A_WRONG := "If that many were dry, I'd sleep. ... She breathes. What comes up and goes back under is out, it isn't dry. Go again, and stay a while."
const A_ONE := "One. ... That night there was one."
const A_COMING := "Then it's the same lake, and she'll come out over the door. Not like those you've seen: five times that. Soon. I'll hear her before anybody. I've got nothing else to listen to."
const A_DRAIN2 := "If somebody opened the drain she'd go out the other side, like she should. But that's rock, and it wants a lot of hands, and a lot of hands would want to know whose idea it was."
const A_KNOW := "No. And you're not going to tell them. ... There were six plates on that table. You go and tell whoever was going to eat off them."
const A_WAGES := "Here. It was the last pay. I had it counted, on the table, in little piles, and nobody came back for it."
const A_AFTER := ["You can hear her from here. No, you can't. I can.", "If you see smoke, I'm well.", "The Guardian's still up there, isn't he? I told him not to let anybody in. I never told him until when.", "I make nails. Nobody needs them. They're good nails."]
const A_TABLE := "You've been past the table. ... No, don't tell me. I know how I left it. I only wanted to see your face."
const A_OUT := ["It's bigger than I remembered. Or I'm smaller.", "I'd forgotten that it goes dark by itself.", "Not yet. Don't make me talk yet. I'm looking.", "Whoever lives in those tents has a goat that never shuts up. I've been listening to it for years. I thought it was a hinge."]

# ---- what is down there
const LOOKS := {
	"table": "Six plates, six chairs, and the bread cut. What was on the plates is stone now. Nobody had sat down.",
	"tongue": "It came in at the window, fell to the floor and went no farther. There's a curtain in it.",
	"marks": "Lines on the wall, in pencil, one above another, with two names: BESS and ODGER. The last two are level with your belt. Somebody has written \"cheat, he's on tiptoe\".",
	"beds": "Made, with the sheets folded back. They were ready for that night.",
	"loom": "Half a blanket, green and white. It's the hill, with sheep.",
	"first": "The first stake of all. They drove it in outside, in front of the door, and the ash has pushed the two of them in. The year is cut twice: once with a knife, and once lower down, smaller, with a nail."}
const ASH_NO := "The ash doesn't mind that."
const ASH_GONE := "There's a way through."
const ASH_BLOWN := "The wind takes it out in one breath."
const OPEN := "Behind the cupboard there's a hole in the wall."

const GAUGE := "The lava goes up and down, very slowly, like something asleep."
const GAUGE_COLD := "All five rings are out, and the ground under them is black."
const HOLE := "Between two stakes, a square hole. Nobody drives one in here. And nobody fills it in."
const LEDGE := "From up here you can see one thing only: the door of the valley, open."
const STAKE := "It's one of theirs, with its year. It isn't in its place."
const FULL := "A stake with an old year on it, and a new one cut underneath."

# ---- the letter
const Q_SHOW := "Give the letter to them"
const Q_NOT := "Say nothing about it"
const GIVE := "You have a letter that was never sent. It's for Aldous, and it's also about this house."
const GIVE_A := "You have a letter with his name on it."
const A_LETTER := "(He holds it a long way from his eyes. Then very near. Then he isn't reading any more, and goes on holding it.)"
const A_LETTER2 := "Her eldest. On the second furnace. He whistled all day, I'd have thrown him in. ... An hour's walk. She lived an hour's walk from here, and I put damp wood on."
const A_LETTER3 := "Give me your arm. No, not to sit down. The irons."
const Q_ARM := "Help him up"
const W_LETTER := "(She reads it standing up.) ... Inside. My uncle was inside. And that winter, when they came asking for a roof, my grandmother told them at the door that there wasn't one. With him standing behind her."
const W_LETTER2 := "He never said. He said he'd been at the fair. We all knew there was no fair. ... Where was it? No. I know where. Where she could see that door."
const W_LETTER3 := "There's a hole by the road that she never let us fill. I'm going to cut that year again."
const R_LETTER := "(He reads it. He reads it again from the top.) ... My father told me he was at the fair that night. He'd change the subject. He was good at that. I'm good at that."
const R_LETTER2 := "Who else has seen this? ... Nobody. Good. ... No. I don't know if it's good. Leave it with me."
const W_AFTER := ["I keep thinking about a door. Not that one. Ours.", "Bess says my uncle used to look at the smoke, some evenings, and say that somebody ought to go down."]
const R_AFTER := ["I went up as far as the tents. I didn't say anything. I counted them. Five.", "He used to whistle. My father. It was the only thing he'd brought from there, and I never asked where from."]

const STEPS := {
	"asked": "By the valley door, on the north bank of the lava, there's an iron post with rings. Aldous wants to know how many are dry.",
	"read": "You have looked at the iron post. Tell Aldous, under the smoking chimney, how many rings are dry."}

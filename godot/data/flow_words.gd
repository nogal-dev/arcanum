class_name FlowWords
## What is said in "The flow" (v0.133). Who says it and when: world/flow_talk.gd and world/flow.gd.

const BYE := "Leave"
const Q_ON := "Go on"

# ---------------------------------------------------------------- while it comes

const HEAR := "Something is cracking out there, to the east, like a cart over gravel that never gets here."
const CALL := "It's coming down the old bed! Here! There are three places to turn it!"
const TITLE := "The lava comes down the valley"
const STONES := {
	"wenna": ["Stones! Anything that weighs!", "It has three hollows on its way! Lead it into them!", "Up there there's a floodgate, from when the Forge worked!", "By the travellers' fire, that block! Push it into the bed!", "The hollow beside us is shut by a crust! Break it!"],
	"wat": ["My back is not made for this!", "I can feel it in my teeth.", "Earth! Sand! Just below a hollow, so it backs into it!", "Water only works once it's here!", "If any gets over, throw water on it! Or another wall!"]}
const BACK := "Back! Leave it! Back to the house!"
const HOUSE := {
	"bess": ["It crackled like that in Vegahonda. All afternoon.", "Don't run, child. It never runs either.", "Leave the plates. I left the plates."],
	"nell": ["I can see it! It's got a skin!", "The bees have stopped.", "Mum's not coming back in. Mum!"],
	"bryn": ["I've loaded the cart. In case.", "If it goes round the house, it goes over my seed.", "Does this happen every spring? They told me once in a lifetime."]}

const OPENS := {
	"gate": "The floodgate gives, after sixty years.",
	"crust": "The crust breaks. The hollow is open."}
const BELOW := "It has gone by. A wall below would send it back here."
const LED := "It finds the hollow, and goes."
const THREAD := "Your wall is too far down: part of it goes over the top."
const THREAD_SAY := "It's coming over!"
const THREAD_DEAD := "That one goes no further."
const THREAD_IN := "What went over your wall has got to the farm."
const THREAD_LITTLE := "A thread of it gets to the farm, and dies there."
const FULL := "The hollow is full. What's left finds a way round, and it's thinner."
const CHOOSES := "It stands, and swells. It's looking for the lowest way."
const TELL := {
	"dry": "There's nothing to cool yet. Wait for it, or shut its way with something that weighs.",
	"steel": "The steel goes red, then soft, then it's gone.",
	"lightning": "Sparks. It doesn't even notice.",
	"steam": "Now you can't see it. It still comes.",
	"fire": "You give it more of what it has. It runs.",
	"wind": "The wind fans it. It runs.",
	"plant": "It burns before it takes root, and feeds it.",
	"over": "Nowhere else to go: it climbs over your wall, and swallows it.",
	"holds": "Its front goes black, and stops for a moment."}

const STOPS := {
	"held": "It stops at the gap in the wall. It ticks as it cools, like a pan.",
	"door": "It stops three steps from the house. The wall is warm to the touch.",
	"shed": "The shed goes without a flame, all at once. Behind it, the lava stops.",
	"hives": "It takes the shed, and then the hives, one after another. There it stops."}
const AWAY := "While you weren't there, the lava came down as far as it wanted."

const P_GATE := "{key}  Open the floodgate"
const P_BLOCK := "Push the block into the bed"
const P_HAY := "{key}  Sleep in the hay"
const P_FLOOR := "{key}  Sleep on the kitchen floor"
const HERE := "The lava"
const HERE_BED := "Across the bed"

# ---------------------------------------------------------------- that evening

const W_EVE := {
	"held": "It stayed at the wall. My grandfather put that wall up against the goats. ... You're the one who did that. I only threw stones at it.",
	"door": "I've had my hand on the wall, from inside. It's warm, like when there's somebody on the other side. ... Three steps. I've counted them.",
	"shed": "That was the hay for the winter. And the plough, and my father's scythe. ... The house is standing. Don't look at me like that, the house is standing.",
	"hives": "The shed. And the hives, all four. Nell gave them names, I know you don't give names to bees. ... The house is standing. I say it to hear it."}
const W_BED := "Nobody goes anywhere tonight with that out there cooling. There's hay in the shed, dry, up to here. You've earned it."
const W_FLOOR := "Nobody goes anywhere tonight with that out there cooling. There's no hay any more, so it's the kitchen floor. It's warm, that's something."
const Q_SLEEP := "Thank you. Good night"
const W_WAIT := "Go to sleep. It won't move tonight. I'll look at it for both of us."

const B_EVE := "In Vegahonda it came at night. We heard it all evening, just like today, and my father said it was the mill. ... Your three hollows were already there. Somebody dug them. Somebody always digs."
const N_EVE := {"": "I threw a stone on top and it didn't sink. It just sat there. Then it went red from below.", "hives": "They wouldn't leave. I opened the lids and I shouted at them, and they wouldn't leave."}
const T_EVE := "I've thrown stones since noon and it ate them like bread. You did that in a moment. ... I'm not complaining. I'd like to know how, that's all."
const R_EVE := "You were lucky with the wind. Those nomads up the road have their tents on sledges: this comes, they pull, and it's over. We've got walls. ... Well. Good night, and thank you. I mean it."

const SLEPT_HAY := "You sleep in the hay, with your boots on. Outside, it ticks as it cools."
const SLEPT_FLOOR := "You sleep on the kitchen floor. It's warm all night, and nobody asks why."
const MORNING := "Morning. The well gives a dry bucket: the heat has drunk it."

# ---------------------------------------------------------------- the next day

const W_COME := "Come with me a moment. It isn't far. There's something I want you to see."
const W_STAKES := {
	"done": "Look at them, along the road. Each one is from one spring. My grandmother put the first where the ash had got to, over there by the buildings with no doors. The next year, here. The next, here.",
	"lost": "The field's gone, so there's no hurry. Look at them, along the road. Each one is from one spring. My grandmother put the first where the ash had got to, over there by the buildings with no doors. The next year, here. The next, here."}
const W_STAKES2 := "This one is mine, from this year. Behind it there's my wall, and behind my wall there's my field, and behind my field, my kitchen. ... I've got next year's cut already. I don't know where to drive it in."
const Q_THANKS := "Keep it dry. You'll need it (+{xp} experience)"
const Q_WHAT := "And what will you do?"
const W_WHAT := "What we've always done. Sow. ... It goes somewhere, you know. It always goes somewhere. I'd like to know, for once, who decides where."

const AFTER := {
	"wenna": ["It's hard already. I walked on it this morning, as far as the wall. I don't know why.", "Every stone I take out of the field goes on top of the wall. Every one.", "If you hear it crack again, don't knock. Come straight in."],
	"wat": ["Wenna says one more course. She said that the last three courses.", "I carry them, she puts them. If I put one, she takes it off and puts it again."],
	"nell": ["It's got ropes in it, like when you pour batter. I've walked all of it, both ways.", "The first thing that grows on it is a little fern. I found one. I'm not telling anybody where."],
	"bess": ["Odger and I used to jump from stone to stone in that bed. It was a river, with water.", "You learn to sleep with one ear. The other's no use to me any more.", "He lives up there with the sledges. Forty years. It's half an hour's walk."],
	"bryn": ["Good morning! Mind the edge there, it cuts.", "I've sown twice this spring. The second time was because of the goats.", "Good people, the nomads. I only say they could be good people somewhere else."]}
const AFTER_LOST := {
	"nell": ["Mum's going to make the shed again. In stone, she says.", "There was one bee on the windowsill this morning. Just one."],
	"wat": ["The scythe was her father's. I found the blade. It's a puddle with a hole in it.", "No hay. We'll sell the calf, before it finds out."]}
const RAZED := ["You've got a nerve, coming down here.", "She put seed in there on her knees. Go on. Get out.", "..."]

const STEPS := {
	"runs": "The lava is coming down the old bed to Wenna's farm. It leaves by the lowest way it finds. Send it into the three hollows beside the bed ({n} of 3): with a wall just below one, or by opening it by hand.",
	"cool": "It has stopped. Talk to Wenna.",
	"bed": "Sleep at the farm: Wenna says there is room.",
	"dry": "The heat has drunk the well, and Wenna's field is dying.",
	"stakes": "Wenna wants to show you something by the road."}

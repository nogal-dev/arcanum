class_name HuntWords
## What is said and written in the hunts and with the two loads (v0.170).

## The signs: what you see. Nobody explains them.
const SIGNS := {
	"iron": ["Something lay down here while the edge was still soft, belly, elbows and tail, as long as a man. Beside it, drops of iron, gone cold.",
		"The rock is scored, and there is rust in the grooves. It was the rock that gave way. The steps are short here, and very deep.",
		"Somebody's campfire, flattened. It lay on it until there was no warmth left, and from here on the steps are long and smudged.",
		"The lava keeps it warm, and it is walking away from it. It hasn't turned aside once, not for the rocks and not for the road."],
	"beats": ["A bite, out of the bottom layer: the clear, blue ice, that comes from deep in the wall.",
		"Rings of frost, one inside another. The same again thirteen steps on, and again thirteen after that.",
		"Its shape, stamped in a puddle that froze with it inside. It had to break its way out.",
		"It went right past others of its kind and didn't stop. Out of the snow, onto the grass. What does ice want with grass?"],
	"heap": ["A paw, as wide as a cart. From close up it's hundreds of feet, each the size of a grain of barley.",
		"Lisbet's stone. The grass is trodden flat all round it, and under it there isn't a blade out of place.",
		"A fox. There isn't one bite on it bigger than a fingernail.",
		"A sack of grain that somebody has dropped, split open. Not a grain is missing. They live by the sea and eat what it leaves; they had no reason to come this far, and they didn't stop to eat."],
	"deaf": ["The rock has been pushed up from below, in slabs, one after another. It comes over the edge of the step from the one underneath. It didn't go round the cliff.",
		"Dust with claws in it: the stone creatures that lived on this step. All of them went the same way, down, and in a hurry.",
		"A circle bitten out of the rock, as clean as if it were cheese. In the middle, half a hat.",
		"The slabs come back here, to this wall, over and over, and there are grooves in it. She lives where there is no light at all. On the other side of this there is only a road."],
	"sickles": ["Somebody's boot, slit from the ankle down, as if with a razor. There is no blood on it, nor in it. It smells of herbs.",
		"Paws, three lots of them, side by side. They come out of nowhere in the middle of the road, and ten steps on they stop.",
		"A smear of green ointment on a stone, at the height of nobody's hand. Somebody has cleaned a paw here.",
		"The bed is made, and there's dust on it. Nine jars, all empty, licked clean. In the dust on the table there are the marks of small paws, and one ring where a jar isn't.",
		"Stones, the length of a person, and one jar at the end. They weren't laid by hands: they've been pushed here, one by one, from the foot of the rock wall, and the earth has been scratched up round them."],
}
const SIGN_NAME := "A trail"
const GO_ON := "Go on"
const SIGN_ALT := {"iron": {0: "A belly dragged through the ash, as long as a man, with its elbows on each side. Beside it, drops of iron, gone cold.", 3: "The springs keep it warm. But it came to them in a straight line, across the road and over the rocks, as if they had only been on its way."}}

## The same, as notes in the journal.
const NOTES := {
	"iron": ["It is as long as a man, and it drips iron.", "Cold, it takes short steps, and it is harder than the rock.", "It looks for heat. Warm, its steps are longer.", "It is walking away from the lava, in a straight line."],
	"beats": ["It has a piece of the deep ice inside it.", "Every so many steps, it leaves a ring of frost.", "What is wet around it freezes. So does it, if it is wet.", "It is walking away from the ice, towards the grass."],
	"heap": ["It isn't one animal. It is a great many small ones.", "What you throw at it, it goes round.", "Together, they can kill a fox.", "They are from the seashore, and they are walking inland without stopping to eat."],
	"deaf": ["It goes through the rock as if it were water, and it came up from below.", "What lived on that step has left it.", "It bites where something has just touched the ground.", "It keeps trying the east wall of the quarry."],
	"sickles": ["The cuts don't bleed, and they smell of herbs.", "There are three of them. They come and go through the air.", "One of them carries ointment.", "It is the ointment of the healer who lived in the hut by the first steps.", "The healer is dead. They buried her themselves."],
}
const NOTE_DONE := {
	"iron": {"dead": "I killed the iron salamander.", "alive": "The iron salamander went back into the lava, and the iron came off her."},
	"beats": {"dead": "I broke the one that beats.", "alive": "I took the splinter out of the one that beats. Without it, it was a rimeling."},
	"heap": {"dead": "I killed the Heap, one handful at a time.", "alive": "I took the Heap back to the mud, behind its two white ones."},
	"deaf": {"dead": "We killed the Deaf One, the three of us.", "alive": "We let the Deaf One go. She didn't go back down: she went on, to the east."},
	"sickles": {"dead": "I killed the three. The last one didn't defend herself.", "alive": "I let the three heal me, and I asked them. They won't cut anybody again."},
}

const SHORT := {"iron": "Follow the trail that starts by the river of lava, on the Cinder Road", "beats": "Follow the trail that starts at the ice quarry, in Rimewater", "heap": "Follow the trail that comes in from the mud, south of the marsh's saltpans", "deaf": "Meet Brida and Gorm on the quarry's high step, north of the rail", "sickles": "Wait by the cold fire of the Galecrag's travellers' field, at night",
	"ember": "Take the coal to Harl, at Hollowmere's gate", "iceblock": "Take the ice to Ysolde, in Hollowmere"}
const SHORT_FROM := {"ember": "Take a live coal from the ash gatherers' fire, on the Cinder Road", "iceblock": "Take a block from the ice quarry, in Rimewater"}
const SHORT_COLD := "Follow the trail that starts north of the hot springs, on the Cinder Road"
const PAPER_COLD := "It sat on my campfire and I broke my axe on it. It wasn't that size, nor made of that. It went off toward the hot springs."
const SHORT_LEAD := "Take the Heap back to the mud it came from"

const P := {"three": "[{key}] Ask them", "sign": "[{key}] Look", "pull": "[{key}] Pull out the splinter", "catch": "[{key}] Catch the white one", "free": "[{key}] Put them down", "load_ember": "[{key}] Take a live coal", "load_iceblock": "[{key}] Load a block of ice", "blow": "[{key}] (hold) Blow on it"}

const CLANG := "The iron stops it"
const GLOWS := "Red hot!"
const WENT_COLD := "Cold again"
const TURNS := "She has seen the lava"
const NO_GRIP := "The ice round it stops it"
const PARTED := "It comes apart!"
const CLOSED := "It closes up again"
const AROUND := "It opens, and closes"
const ONE_WHITE := "One. The other has seen you do it."
const LEADS := "You have the two white ones. The rest come along behind."
const FOLLOW := "They have stopped. They are waiting for the white ones."

const PROOF := {
	"iron": {"dead": "A claw of iron, to show for it.", "alive": "The iron has come off her in one piece, with the mould's mark on it. That will do as proof."},
	"beats": {"dead": "The splinter broke with it. You keep a piece of its ice, which doesn't melt.", "alive": "It looks at its chest, and at you, and runs. You have the splinter."},
	"heap": {"dead": "They don't know how to come together any more. You keep a white tail.", "alive": "They go into the mud like water. One of the white ones has left you a tuft of hair."},
	"deaf": {"dead": "Gorm has cut you a plate of her back, as proof.", "alive": "She has left a piece of the crystal she breathes with. That will do as proof."},
	"sickles": {"dead": "Three claws, as thin as paper. The jar has broken.", "alive": "The empty jar. That will do as proof."},
}

const COAL_LOW := "The coal is going dark"
const COAL_OUT := "The coal has gone out. There are more where it came from."
const ICE_LOW := "Half of it is water"
const ICE_OUT := "It has all melted. There is more where it came from."
const LOADED := {"ember": "A live coal, in a pot of ash. Walk, and blow on it when it goes dark.", "iceblock": "A block of ice, wrapped in straw. In the snow it will keep."}

## Odile: dead, alive.
const O := {
	"iron": ["That's a claw. ... It's heavier than the cash box. {c}. I'm not putting that on the beam.", "That's its skin. The paper says dead, not undressed. {c}, and don't tell me where the rest of it is."],
	"beats": ["It's cold, and it isn't melting, and it's on my ledger. {c}. Take it off my ledger.", "So it's alive and it's well. Marvellous. {c}. He'll say I'm paying people to be vets."],
	"heap": ["How many? No, don't tell me. {c}. I keep my grain in this house.", "You took them home. A hundred. On foot. {c}. ... Did they follow in a line? They did, didn't they."],
	"sickles": ["Is that all there was of it? I had written down a bandit. {c}. Wash your hands.", "An empty jar. I'm to pay {c} for an empty jar. ... What does it smell of? My mother had one that smelled like that."],
}
const LEFT_ICE := "Leave the ice"
const O_EMBER := "He's sent word already. He says the gate looks like a gate again. {c}."
const O_ICE := "She says her carter has asked for soup. {c}, for what was left of it."
const O_ICE_LITTLE := "She says it was a very cold cup of water. {c}."
const TO := {
	"harl": "Give it here, quick. ... There. My grandfather lit it from that same fire, and it went out on my watch, because of a sneeze. Nobody has to know.",
	"ysolde": "Upstairs, first door! ... He sighed. Did you hear that? Two days talking about a cow, and now he sighs.",
	"ysolde_little": "Is this all? ... It'll do for one cloth. Upstairs, first door.",
}

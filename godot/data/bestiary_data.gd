class_name BestiaryData
## The bestiary's words and numbers (docs/bestiary.md). Everything else on a page comes from the creature itself.

## What it takes to know one whole (the owner, 30 December; v0.218): how many victories, how many points for each of its attacks, with how many
## you can say how big it is, and after how many your mage adds something (WORN). It goes by how many of them there are wherever there are most,
## each time you come in: 25 or more, 15 to 24, 8 to 14, fewer. Of those there is only one of, one victory and short bars.
const KNOW := [{"n": 15, "bar": 30, "size": 5, "worn": 100, "gain": 100.0}, {"n": 10, "bar": 30, "size": 4, "worn": 60, "gain": 80.0}, {"n": 5, "bar": 20, "size": 3, "worn": 30, "gain": 50.0}, {"n": 3, "bar": 15, "size": 2, "worn": 15, "gain": 40.0}]
const ONLY := {"n": 1, "bar": 10, "size": 1, "worn": 0, "gain": 20.0}
const LIVES := {
	"tide": 0, "hawk": 0, "rimeling": 0, "imp": 0, "pebble": 0, "cinderling": 0, "zephyr": 0,
	"brute": 1, "devil": 1, "spiker": 1, "shaman": 1, "lurker": 1, "inkling": 1, "windweasel": 1,
	"archer": 2, "wisp": 2, "glacier": 2, "forgegolem": 2, "emberlancer": 2, "flarecaller": 2, "galecaller": 2, "frostworm": 2,
	"inkcrab": 3, "droplet": 3, "quaker": 3, "scrollsnake": 3, "eelstrike": 3, "sentinel": 3, "skylancer": 3, "paperfrog": 3, "jelly": 3,
	"stormsentry": 3, "penfish": 3, "octoreader": 3, "nightjar": 3, "icespider": 3, "minegolem": 3, "warden2": 3}
## Points for meeting an attack: the same proportion as the mastery it teaches.
const HIT := 1
const DODGE := 2
const PERFECT := 3
## How near a creature is when its page opens.
const SIGHT := 420.0
## Mastery for understanding a creature ("gain", above; the more it asks, the more it gives: owner, v0.218.1): this much shared by its elements, and as much by its forms. A master gives its
## seal instead.
const GAIN_GUARDIAN := 60.0
const GUARDIANS := ["warden", "witch", "tempest", "colossus", "rimeheart"]
const MASTERS := ["stoneheart", "forgemother", "archivist", "sovereign"]

## The outlaws' own chapter: people, wherever you meet them.
const OUTLAWS := "outlaws"
## Zones no road leads to any more, and creatures a place's own rooms set out.
const CLOSED := ["deep2", "deep3"]
## The adventurers' hunts: one of each, ever (HuntData).
const HUNTED := ["ironimp", "beatling", "heap", "deaf", "sickles"]
const ALSO := {"cinder": ["ironimp"], "rime": ["frostworm", "icespider", "beatling"], "marsh": ["heap"], "quarry": ["deaf"], "crag": ["windweasel", "nightjar", "sickles"], "deep": ["minegolem"], "capgate": ["sip", "gulp"]}
## Creatures of a single night (the capital's lamps): ending their quest completes their pages, and nothing more is taught.
const ONCE := ["sip", "gulp"]
## Creatures whose element changes: in their pages only the form of an attack counts.
const CHANGING := ["cultist", "sip", "gulp"]

const GOLD := Color("#ffd76a")
const INK := Color("#e8d8b0")

## In your own hand: when you first see it, and once you understand it.
## Written already, but nowhere to be met yet: the drowned keeper waits for the river valley.
const WAITING := ["warden2"]

const NOTES := {
	"frostworm": ["The ice opened a step and a half from me, and something looked out.", "It finds me by my feet. Beside a fire it won't come up: it would be the last thing it did."],
	"icespider": ["I took it for an icicle. It let itself fall.", "It doesn't chase me, it lays threads and waits. With a light I see them before my legs do."],
	"windweasel": ["A streak in the grass, going round me. It went round again, closer.", "It cuts when the ring is closed, along one line. I leave the ring on one side, and it cuts the air."],
	"nightjar": ["I nearly trod on that stone. It had eyes.", "It isn't after anybody. It sleeps on the road because the road is still warm, and it wants me to look where I put my feet."],
	"sickles": ["One knocks you down, one cuts you, and the last one heals you. In that order.", "In a land far to the east they tell the same thing: one trips, one cuts and one heals, so fast that you take it for the wind."],
	"ironimp": ["An ember salamander, the size of a man, with somebody's mould for a skin.", "Cold, nothing gets in. Hot, everything does, and she runs. I never found out where she was going."],
	"beatling": ["A rimeling as tall as I am. Something in its chest keeps time.", "It froze itself every six seconds, if it was wet. I only had to make sure that it was."],
	"heap": ["Big as a barn. It opened round my spell and closed again behind it.", "There were a hundred of them. Two were white, and the others only knew how to be together by looking at those."],
	"deaf": ["Nine paces long, no eyes, and something like crystal behind the head that never stops trembling.", "It was all in the feet. Whoever stood still wasn't there."],
	"imp": ["The first thing that burned me on the road out of Hollowmere.",
		"It swells its throat and spits at where I am. Not standing still is enough."],
	"devil": ["A knot of dust that turns on itself and looks for company.",
		"Its wave is wide but not long. Two steps to the side, never back."],
	"brute": ["A rock that decided to get up. It did not wake in a good mood.",
		"All its strength is in the ground around it. From afar it is only a slow stone."],
	"warden": ["It stands before the volcano as if someone had asked it to.",
		"Line, circle, mark on the ground. Once I could tell them apart, it had nothing left to teach me."],
	"tide": ["It moves its hands and the marsh answers.",
		"Its water doesn't fly at me: it reaches me. If I'm far enough, there is nobody to reach."],
	"wisp": ["A lantern in the mist. There was a hand holding it, and nobody behind the hand.",
		"It swings the light back before it lets it go. I move then, not after."],
	"lurker": ["I took it for a plant, until it opened down the middle and there were teeth.",
		"It never aims at me, but at the ground I stand on. I leave it the ground."],
	"archer": ["It draws a bow of ice and takes its time. It has plenty.",
		"The line shows before the arrow. Whoever crosses it, instead of running along it, gets away."],
	"witch": ["The cold in the marsh has a face, and it is hers.",
		"She has five ways to hurt me and uses them always in the same order. I learned the order."],
	"shaman": ["It talks to the storm. Worse, the storm listens.",
		"Its lightning looks for whoever is close. I count to one and step out of its reach."],
	"hawk": ["Nothing on the crag is as fast, not even the wind it rides.",
		"It marks its line and strikes. The moment after is mine."],
	"sentinel": ["Armour with no one inside. I looked.",
		"It pushes a front of steel ahead of it. It is heavy, it is slow, and it has two sides."],
	"rimeling": ["Small, white and in a bad temper. There are always more.",
		"Alone it is a snowball. In a group, the ice under my feet is what beats me."],
	"glacier": ["I thought it was part of the lake.",
		"The cold comes out of it in a circle. I let it reach me with my magic, never with my feet."],
	"rimeheart": ["In the middle of the lake something beats, very slowly.",
		"It is not cruel. It is winter, and winter also ends."],
	"colossus": ["They dug the quarry for years without knowing whose it was.",
		"Everything it does is earth, but no two blows alike. It taught me more than any book."],
	"pebble": ["A handful of gravel with ideas of its own.",
		"It throws what it is made of. It never seems to run out."],
	"spiker": ["The ground around it is full of holes. Now I know why.",
		"The crack opens first and the spikes come after. I only have to not be there."],
	"quaker": ["A mound that breathes.",
		"When it gathers itself, I step back. When it drops, I step in."],
	"minegolem": ["The miners' work, still walking with no miners left.",
		"It follows me wherever I go, and it weighs a great deal. That can be useful."],
	"stoneheart": ["They dug down until something beat back.",
		"It wore the whole mountain, and under it there was only a heart."],
	"cinderling": ["What spills out of the furnace and gets up and walks.",
		"The crust splits before it spits. One step aside, one answer."],
	"flarecaller": ["The founders ate out of it. Now it has legs, and nobody lifts the lid.",
		"Lid on, red hot, and then the fire comes out all round. I wait outside the circle, or cool it with water or frost before it blows."],
	"emberlancer": ["Somebody left two pokers in the fire. Something came to take them.",
		"Its two spikes go through whoever stays in the line. Then they have to grow back, and until they do it can't do a thing."],
	"forgegolem": ["Somebody cast it to work. Nobody told it to stop.",
		"Far away it throws, close up it spins, and it ends in a burst. The middle is the safest place there is. It is slow: I see it coming."],
	"forgemother": ["She doesn't tire. Striking her cold is striking an anvil.",
		"Hot, then quenched, like any other piece. She must have known."],
	"droplet": ["There is a little fish living in it. I don't know which of the two is after me.",
		"It swells before it spits, and the fish hides at the back. One wets me; three, one after another, are what hurts."],
	"eelstrike": ["I saw the lights under the boat and thought they were stars.",
		"It gathers in curves, its lights come on, and it lunges. It doesn't leave the water: on dry land I am out of its reach."],
	"jelly": ["So blue and so still that I nearly put my hand in to touch it.",
		"When its bell shuts, its arms go out stiff on every side. Two steps back and there is nothing to fear."],
	"inkling": ["The monks lost their inkwells one by one. I have found out who has them.",
		"A quick pinch, and at the first blow it shuts itself in. Nothing gets into that glass: I wait, or I go for its brothers."],
	"paperfrog": ["Somebody folded it once out of a wet page. It has kept hopping ever since.",
		"It crouches before it spits, and the ink comes straight at me. A step aside, once I see it leave its mouth."],
	"penfish": ["It writes on the water as it swims. I haven't managed to read it.",
		"It bends into an S before it lunges, nib first. When the water leaves, it only flops: I wait for the tide to do my work."],
	"scrollsnake": ["I took it for a scroll left on the floor. It had started unrolling when I saw its eyes.",
		"Coiled, it waits for me to come. It reaches as far as it is long: I stay outside, and it has to undo itself to follow me."],
	"octoreader": ["It has four books open and is reading all of them. I'm the one interrupting.",
		"One book lights up, it flings its arms wide and a wave of ink goes out all round. Stunned, it loses its place."],
	"inkcrab": ["Its shell is one of the archive's ink tanks. The monks filled their inkwells from it, until it walked away one night.",
		"From close, the claw; from afar, ink off its pen, held just as the monks hold theirs. It weighs too much to hurry."],
	"warden2": ["It still guards the shelves. The books drowned long ago.",
		"It throws, then it thrusts. Between one and the other there is time for a spell of mine."],
	"archivist": ["He knows the whole archive by heart. I am not in it.",
		"Without his water he was an old man with too many books."],
	"zephyr": ["A breath of air that didn't want to go by.",
		"It goes where there is no floor. I wait for it where there is."],
	"galecaller": ["The wind goes round it before it goes anywhere else.",
		"Its circle doesn't only hurt: it is how one falls from a tower."],
	"skylancer": ["It aims from the open air, where I can't follow.",
		"It chooses the line, I choose the moment."],
	"stormsentry": ["It was put here to stop someone. I'd say me.",
		"It shoots so that I come close, and it bursts when I do. I don't take the bait."],
	"sovereign": ["At the top there was no treasure. There was someone.",
		"Its bolt comes back from every wall. I stopped looking at the bolt and looked at the walls."],
	"tempest": ["Wind, and nothing but wind. The crag gave it everything it had.",
		"Five blows of the same wind, and none like the one before. I didn't win by being stronger, but by having seen them all."],
	"bandit": ["They ask for the purse first. Then they stop asking.",
		"They need to be at arm's length. I don't."],
	"thug": ["Big, slow, and sure of himself.",
		"He lifts the club so slowly that there is time to think. The mistake is to stay and watch."],
	"bandit_archer": ["Stays at the edge of the camp, where the light doesn't reach.",
		"Draws, holds, looses. I move on the second."],
	"assassin": ["I didn't see anyone. That was the warning.",
		"One lunge, and all the shadow is spent."],
	"chief": ["The others look at the chief before they move.",
		"Close, the blade. Far, the bow. The chief didn't get there by shouting."],
	"sip": ["They came up through the grate for the light, not for me.",
		"What leaked from the cut pipe grew hungry. There was no malice in it, only thirst."],
	"gulp": ["The bars bent to let it through.",
		"It never knew when to stop drinking. That is how I beat it."],
	"cultist": ["Among the thieves, one who prays.",
		"Real magic, badly learned. It could have been me."],
}

## What each form does when a creature uses it. BOUNCE: the Gale Sovereign's chain.
const FORMS := {
	"orb": "Flies straight at where you are, with no warning.",
	"lance": "Marks a line, then runs through everything on it.",
	"nova": "Marks a circle around it, then bursts. Get out of the circle.",
	"wave": "Rolls forward in a wide front, with no warning. Step aside.",
	"chain": "Reaches you if you are close when it lets go. Get out of its reach.",
	"trap": "Marks the ground where you stand, and it bursts a second later.",
	"orbit": "Circles it for a while and burns whoever comes close.",
	"beam": "Marks a long, thin line, then fires along it.",
	"barrier": "Shuts itself in.",
	"ring": "Goes round with shields of its own.",
	"armour": "Dresses in its own element.",
	"aura": "Marks a circle around it that takes longer to burst, and hits harder.",
	"strike": "A blow in front, from up close.",
	"shot": "An arrow along the line it marks.",
	"stab": "Lunges at you, then strikes where you were.",
}
const FIST := "Its own fist, straight at where you are. Its arm goes all the way round first."
const LIGHT := "The light in its lantern, straight at where you are. It swings it back first."
const MAW := "Opens a mouth in the ground under you. Its teeth show first; you still have time to get out."
const BOUNCE := "Bounces off the walls several times, while it lunges across the room."
## Theirs and nobody else's, by creature and form.
const THEIRS := {
	"frostworm:strike": "A bite along a line, out of a hole that opens beside you.",
	"icespider:strike": "A bite, from close. It comes running for whoever is caught.",
	"icespider:trap": "A thread of ice across your way, that holds you for a second. A dash or any spell breaks it.",
	"windweasel:strike": "A cut along one line, once it has closed its ring round you.",
	"nightjar:nova": "Opens its wings all at once, if you tread on it, and throws you two squares off.",
	"sickles:strike": "One shoves you off your feet along a line; another cuts along a longer one.",
	"inkling:strike": "A quick pinch, from very close.",
	"inkcrab:strike": "Its big claw, in front of it. It opens it well before.",
	"paperfrog:orb": "A mouthful of ink, straight at where you are. It crouches first.",
	"inkcrab:orb": "Ink off the tip of its pen, straight at where you are.",
	"penfish:lance": "Lunges along a line, nib first.",
	"scrollsnake:lance": "Strikes out of its coil, as far as it is long.",
	"eelstrike:lance": "Lunges along a line with its mouth open. Its lights come on first.",
	"octoreader:nova": "A wave of ink on every side. A stun cuts it short.",
	"jelly:nova": "Throws its arms out stiff on every side, not very far.",
}
## What a blow that is like a form of spell teaches of it, next to the spell itself.
const LIKE := .5
const BLOWS := {"strike": "Blow", "shot": "Arrow", "stab": "Lunge"}

## What there is to find out about the masters (Bestiary.struck): its id, its name, what it is, and what to ask until then.
const FACTS := {
	"sickles": [["stopped", "While she heals", "Any blow cuts it short, and it takes her a while to begin again.", "What if I strike the one with the jar?"], ["jar", "The jar", "Wind carries it off, and until she has it back nobody is healed.", "What would she do without her jar?"]],
	"ironimp": [["cold", "Cold", "The iron hardly lets anything through, and she is slow.", "What gets through that skin?"], ["hot", "Red-hot", "Fire, steam or the nearness of lava soften her: she takes all of it, and runs.", "What would heat do to it?"]],
	"beatling": [["ice", "Its ice", "The ice that has grown round it stops most of your magic.", "Why does my magic do so little to it?"], ["stiff", "Frozen", "Its own beat freezes it if it is wet, and then it breaks easily.", "What does its beat do to what is wet?"]],
	"deaf": [["under", "Under the rock", "Nothing touches her, and she goes to whatever touches the ground.", "How does she know where I am?"], ["full", "With a stone in her mouth", "Her teeth stick in it, and she can't go down until she gets rid of it.", "What if she bit something else?"], ["shut", "Shut up", "Her plates let nothing through until they are cracked. Cold does it at once.", "Can that be opened?"]],
	"heap": [["whole", "Together", "It opens round what you throw at it, and closes again.", "Why does nothing touch it?"], ["loose", "Scattered", "What pushes or bursts parts them, and for a while they don't know what to do.", "What if they were apart?"]],
	"forgemother": [
		["cold", "Cold", "Her iron hardly lets your magic through.", "What is her iron like when it is cold?"],
		["hot", "Red-hot", "Fire heats her, and then she takes more damage.", "What happens to cold iron near the fire?"],
		["cracked", "Quenched", "Water or frost on red-hot iron cracks it, and she takes much more damage.", "What happens to red-hot iron?"],
	],
	"stoneheart": [
		["shut", "Armoured", "The stone it wears stops most of your magic.", "What is it wearing?"],
		["open", "Stunned", "Stunned, staggered or frozen, its armour opens.", "Does the armour ever open?"],
		["wide", "Broken open", "The roof it cracks can fall on it, and so can its own slab. It breaks wide open.", "What hangs over its head?"],
	],
	"archivist": [
		["under", "Under the water", "No magic of yours reaches him there, or almost none.", "Where does he go when the tide rises?"],
		["conducts", "Lightning", "Water carries it: it is the one thing that reaches him below.", "What does water let through?"],
		["stranded", "Stranded", "With both sluices shut at low tide he has no water left, and takes much more damage.", "What would he do without his water?"],
	],
	"sip": [
		["light", "The light", "It leaves you for any lamp that burns.", "What does it come up for?"],
		["drinking", "While it drinks", "It takes twice the damage.", "What if I strike while it drinks?"],
		["colour", "What it drinks", "Its magic takes the element of the last light it drank.", "Where does its magic come from?"],
	],
	"gulp": [
		["shut", "When it isn't drinking", "It takes half the damage.", "Why does my magic do so little to it?"],
		["drinking", "While it drinks", "It takes twice the damage.", "What if I strike while it drinks?"],
		["burst", "Too full", "When it drinks a lamp dry, it bursts all around with that element.", "What happens when it finishes a lamp?"],
	],
}

## After a great many of them, one thing more, in your own hand. It gives nothing.
const WORN := {
	"imp": "I have stopped counting the burns on this sleeve. I count the sleeves.",
	"devil": "I have sand in places where I had no places.",
	"brute": "I greet the big rocks on the road now, just in case.",
	"tide": "I have been soaked so often that my boots have stopped complaining.",
	"wisp": "I had nothing left to read by last night, and I missed them.",
	"lurker": "I step round every plant I meet. I have offended a few cabbages.",
	"archer": "I have kept so many of her arrows that I could open a shop, if they didn't melt on the way.",
	"shaman": "We have met so often that by now the storm and I are on first-name terms.",
	"hawk": "I can tell a hawk from a cloud by the back of my neck.",
	"sentinel": "One of them had a nest in its helmet. I put it back where it was.",
	"rimeling": "Put them in a drink, somebody told me. I did. It bit the glass.",
	"glacier": "I sat down to rest on one. We were both very embarrassed.",
	"pebble": "I keep a stone in my pocket that looks at me. I don't dare to throw it away.",
	"spiker": "My soles have more holes than my stockings, and that is saying something.",
	"quaker": "I have slept beside one. It snores less than people do.",
	"minegolem": "If there were still a mine, I would ask for its wages.",
	"cinderling": "The cobbler no longer asks. He just holds out his hand for the boots.",
	"flarecaller": "I can no longer hear a lid rattle without throwing myself on the floor. At the inn they know me for it.",
	"emberlancer": "It would be a great help with a roast, if somebody explained it to it.",
	"forgegolem": "By the tenth I was giddy. By the fifteenth I was the one spinning.",
	"droplet": "I have thought about the fish a good deal. I think it drives.",
	"eelstrike": "So many lights, and not one of them has ever helped me find my boat.",
	"jelly": "I did put my hand in, in the end. I don't wish to talk about it.",
	"inkling": "I have enough ink for another three bestiaries. They don't know it, but they wrote this one.",
	"paperfrog": "I tried to fold one. Mine doesn't jump, but it doesn't spit either.",
	"penfish": "I have read what one wrote at last. All it said was: water.",
	"scrollsnake": "I no longer unroll a map without holding it by the neck.",
	"octoreader": "I lent it a book. It gave it back with notes in the margin, and it was right.",
	"inkcrab": "It has walked off with the tank, the pen and my good quill.",
	"warden2": "I have returned a book to it. Two hundred years late. It looked at me for a long time.",
	"zephyr": "I have been left without a hat eleven times. I don't wear a hat.",
	"galecaller": "I hold on to the furniture before I go into a room. Even at home.",
	"skylancer": "I have learned to look up. I have also learned where all the lamp posts are.",
	"stormsentry": "We have a routine by now. It shoots, I jump, it bursts. It never tires of it.",
	"frostworm": "I walk on tiptoe over ice. I walk on tiptoe over everything.",
	"icespider": "I knock the icicles off the eaves now, every one, with a broom. The neighbours thank me.",
	"windweasel": "I have been barbered by them more often than by anybody. They take too much off the left.",
	"nightjar": "I begged its pardon, and it blinked at me. I think we are friends.",
	"bandit": "They ask for the purse out of politeness now. We all know how it goes.",
	"thug": "I had time to eat an apple while he lifted it. He waited for me to finish.",
	"bandit_archer": "Somebody ought to tell them about campfires and being seen against them. It won't be me.",
	"assassin": "I have looked behind me so often that I walk straighter backwards.",
	"chief": "They are all called the chief. Nobody has ever seen them chosen.",
	"cultist": "One of them asked me how I hold my book. I told him. He was very grateful, until he cast.",
}

class_name RumourData
## Rumours (v0.109, docs/rumores.md): what you overhear, are told or read that is worth going to look at. This table
## holds every rumour, the talk of nameless people in the streets and at the inn, and the papers lying about. How they are
## learned and settled is in core/rumours.gd; where people stand and talk, in world/gossip.gd. Translations: i18n/rumours.csv.
##
## The rules: a rumour never marks anything (it names a place, and you go and look); it may exaggerate but it is never a
## lie; there is always something real behind it; and once you know what there was, nobody tells it as news.
##
## A condition is one or several of these with "|" between them (any will do): "q:<quest>" taken, "done:<quest>",
## "chest:<rune chest>" opened, "zone:<id>" been there, "seal:<id>", "beast:<id>" met, "member:<guild>", "way:<id>" known,
## "letter" (the one on the Cinder Road) found, "errand" (Brannoc's), "runes" (you can set them), "workshops" open, "mill" (you know who is under it), "end:<how it ended>".

const T := 48.0

## title: in the list. place: where it points. note: the slip on the screen. look: your mage's own words on where to begin.
## when: what must be true before anyone tells it. truth: [[condition, what there was], ...], the last that holds is shown.
## quest: the quest it leads to. talk: what two nameless people say of it, by zone ("inn": by the fire of the Lit Lamp; a
## rumour with any talk is told there too), and which line has the news. say: what someone with a name says of it.
## first: of those, the ones who only say it because it is news (their line is nowhere else, so it is said first).
## foe: what an outlaw you let go tells you.
const RUMOURS := [
	{"id": "lamps", "title": "The lamps to the north", "place": "The capital", "quest": "lamps",
		"note": "In the capital, the lamps north of the market die by themselves.",
		"look": "Somebody has to light them. I'd ask for that person in the market.",
		"talk": {
			"hub": {"key": 1, "lines": ["You're back early. Weren't you staying the night in the capital?", "With those lamps? North of the market they die by themselves, one after another. By dark nobody is out."]},
			"capgate": {"key": 1, "lines": ["Mind the north street on your way home.", "I know. The lamps up there die by themselves, every night. Old Wick lights them, and they die again."]}},
		"say": {"bell_ringer": "Through the next house there is a yard nobody uses. The grating there hums at night."},
		"truth": [["q:lamps", "True. The old lamplighter wants me to stay till dark and see it for myself."], ["done:lamps", "True, but they weren't dying. Something down below was drinking their light."]]},
	{"id": "order", "title": "The tower that teaches", "place": "The Sunward Rise",
		"note": "On the Sunward Rise there is a tower where they teach magic.",
		"look": "North of Galecrag, where the road climbs.",
		"talk": {"hub": {"key": 1, "lines": ["My niece has set her sleeves on fire again.", "Send her to the tower on the Sunward Rise. They take in people with the gift, and teach them not to."]}},
		"truth": [["zone:tower0|member:order", "True. The Sunward Order keeps a school there, and a doorkeeper who looks at you twice."]]},
	{"id": "cold", "title": "Winter past the marsh", "place": "Past the Saltmarsh",
		"note": "West of the Saltmarsh it is winter all year round.",
		"look": "The Saltmarsh road, and then west.",
		"talk": {"hub": {"key": 1, "lines": ["Is that snow on your cart? At this time of year?", "From past the marsh. Take the west road out of it, and by evening it's winter."]}},
		"say": {"ysolde": "Travellers say the marsh south of here has been colder every night. Strange, this time of year."},
		"truth": [["zone:rime", "True. It's called Rimewater, and the water there has forgotten how to move."]]},
	{"id": "savings", "title": "Where the river ends", "place": "Rimewater",
		"note": "In Rimewater, an old man kept his savings where the river ends. He never went back for them.",
		"look": "The river there is frozen. I can follow it all the way down.",
		"talk": {"hub": {"key": 1, "lines": ["And your uncle, who lived out past the marsh?", "He never trusted a drawer. He kept it all where the river ends, and then the whole valley froze. He never went back."]}},
		"truth": [["chest:river", "True. Years of it, coin by coin, and nobody left to spend it."]]},
	{"id": "shiny", "title": "Three mirrors in a month", "place": "Galecrag",
		"note": "The hawks of Galecrag take whatever shines.",
		"look": "They must take it somewhere. High up, among the rocks.",
		"say": {"odo": "The hawks go for the shiny things. I've lost three mirrors this month."},
		"truth": [["chest:nest", "Half true. The hawks keep what shines, but there wasn't one whole mirror in their nest."], ["q:mirror", "The hawks had nothing to do with it. I saw who takes them."]]},
	{"id": "mine", "title": "The mine that breathes", "place": "Greystone Quarry",
		"note": "In the old mine past the quarry, the walls breathe.",
		"look": "The mine is at the bottom of Greystone Quarry.",
		"say": {"harl": "The old mine past the quarry: miners came back saying the walls breathe. Nobody goes down any more."},
		"truth": [["zone:deep1|seal:stone", "Walls don't breathe. But the stone down there gets up and walks."], ["seal:stone", "It was a heart, under all that stone, and it was beating. Not any more."]]},
	{"id": "barred", "title": "Barred before dusk", "place": "Greystone Quarry", "quest": "mouths",
		"note": "At Greystone Quarry they bar their doors before dusk.",
		"look": "A row of houses, before you come to the pit. They must know what they bar them against.",
		"talk": {"hub": {"key": 1, "lines": ["Did you get your doorstep from Greystone?", "I got as far as the houses. They bar the doors before dusk, every one, and nobody asks you in. They haven't cut a stone in a year."]}},
		"truth": [["q:mouths", "True. Eight people, and fifty paces of barrier between their houses and what climbs out of the pit."], ["done:mouths", "It was true. Now the barrier is down at the pit, and the doors in the row are open."]]},
	{"id": "staples", "title": "A door that doesn't open", "place": "Greystone Quarry", "quest": "door",
		"note": "Somebody is paying outlaws to open a door that doesn't open, at the bottom of Greystone Quarry.",
		"look": "The only door down there is the mine's, and it was shut from outside. The quarrymen must know why.",
		"foe": "There's a man paying good coin down at the quarry. At night, for opening a door that doesn't open. We hold the lamp. He does it. He knows every staple by its name.",
		"truth": [["q:door", "True. He was opening the mine, and he knew every staple because he had been there when they were put in."], ["done:door", "It opened. His name is Rook, and he used to cut stone there."]]},
	{"id": "signe", "title": "Four went down", "place": "Greystone Quarry", "quest": "three",
		"note": "Four went down to raise the weights of the mine at Greystone, and three came up. The shift book has the names.",
		"look": "The weights are inside the mine. The fourth name is the one who raised the one by the track.",
		"talk": {"inn": {"key": 1, "lines": ["How many went down, that day at Greystone?", "Four. And ask any of them how many came up. They look at their boots."]}},
		"truth": [["signe:tag", "True. She was behind a door, and the bar was on the outside."]]},

	{"id": "sill", "title": "The split sill", "place": "The capital", "quest": "sill", "when": "works",
		"note": "The sill of the capital's west gate has split in two, and nobody cuts stone that big any more.",
		"look": "I walk over it every time I go in. The sergeant is right beside it.",
		"talk": {"capgate": {"key": 1, "lines": ["Mind the gate if you're bringing the cart. The sill has split.", "Again? They'd need it in one piece. And who cuts them that size now?"]}},
		"truth": [["sill:asked", "True. The sergeant wants one single stone, from Greystone."], ["sill:laid", "There is a new one now. I chose it."]]},
	{"id": "lights", "title": "Lights in the marsh", "place": "Saltmarsh", "quest": "sinking",
		"note": "There are lights over the Saltmarsh when the fog comes down, and people who follow them don't come back.",
		"look": "There's a village on stilts out there, past the river. They must have seen them closer than anyone.",
		"talk": {"hub": {"key": 1, "lines": ["No salt again this week? What do they do all day in that village on stilts?", "Bar their doors. There are lights over the marsh when the fog comes down, and whoever goes after one doesn't come back."]}},
		"truth": [["q:sinking", "True. There are three kinds, and the salt cart has to go past all of them."], ["done:sinking", "True, and no two of them were the same thing."]]},
	{"id": "mule", "title": "A mule with no carter", "place": "Saltmarsh", "quest": "reeds", "when": "done:sinking",
		"note": "A carter called Gil left the capital for salt. His mule got to the marsh, and he didn't.",
		"look": "They sent word from the village on stilts. The woman who gives the orders there will know more.",
		"talk": {"capgate": {"key": 1, "lines": ["Did Gil come back with that salt?", "The mule did get there. They've sent word from the village on stilts: the mule, and nobody holding it."]}},
		"truth": [["q:reeds", "He's in a camp in the reeds, tied up, waiting for a barge."], ["done:reeds", "They were selling people by the head, out in the reeds."]]},
	{"id": "flashes", "title": "A lighthouse that winks", "place": "Saltmarsh", "quest": "beacon", "when": "done:reeds",
		"note": "The Saltmarsh lighthouse went dark, but some nights it gives three flashes and goes out again.",
		"look": "Its keeper lives in the village on stilts now. He'll know who isn't him.",
		"talk": {"capgate": {"key": 1, "lines": ["The marsh lighthouse isn't dead, you know. I saw it three times the other night, one after another.", "A lighthouse is lit or it isn't. If it winks, it's winking at somebody."]}},
		"truth": [["q:beacon", "True. The keeper sleeps in the village, and somebody else sits at his table."], ["done:beacon", "True. It was winking at a barge."]]},
	{"id": "under", "title": "A bell under the water", "place": "Saltmarsh", "quest": "knell", "when": "done:sinking",
		"note": "There's a sunken church in the Saltmarsh, and at low water a bell can be seen in it. Some nights it rings by itself.",
		"look": "The monks it belonged to live on a rock in the south of the marsh. You need a boat.",
		"talk": {"hub": {"key": 1, "lines": ["My cousin fishes in the marsh. He says there are nights when a bell rings under his boat.", "That's the monks' church. It went down whole. They say that at low water you can walk in by the wall."]}},
		"truth": [["q:knell", "True. It's in the nave, sunk to the shoulder in the mud."], ["done:knell", "True. It took four casks and a tide to get it out."]]},
	{"id": "stakes", "title": "A stake for each spring", "place": "Cinder Road", "quest": "flow",
		"note": "On the Cinder Road, a family drives in a stake every spring where the ash has got to. There's hardly any road left between the last one and their house.",
		"look": "It's the first farm, coming from Hollowmere. The stakes are along the road.",
		"talk": {"hub": {"key": 0, "lines": ["You know Wenna's stakes, on the Cinder Road? This year's is right beside her wall.", "And she's sown again. ... Her aunt's from Vegahonda. You'd think they'd have learnt."]}},
		"truth": [["q:flow", "True. And this spring it isn't only ash."], ["done:flow", "True. There's nowhere to drive in the next one."]]},
	{"id": "crows", "title": "The crows of the Cinder Road", "place": "Cinder Road", "quest": "herd",
		"note": "Some people live off the ash on the Cinder Road, in five tents. They came to the fair without cheese this time, and they never come without cheese.",
		"look": "Their camp is off the road, to the north, before the hot springs.",
		"talk": {"hub": {"key": 0, "lines": ["The ash crows came to the fair with no cheese. They say the boy with the goats is late.", "Late. On the Cinder Road. ... Well. I liked that cheese."]}},
		"truth": [["q:herd", "True. The lava had got to the goats first."], ["done:herd", "True. Joss is back. Ask about the cheese at the camp."]]},
	{"id": "spouts", "title": "A spout gone still", "place": "Cinder Road", "quest": "spout",
		"note": "Above the buried village there was a jet of water taller than a house. A carter says it doesn't blow any more, and that the little ones round it have gone mad.",
		"look": "You climb to it by some steps, over Vegahonda's roofs. There's an old man sitting there, listening.",
		"talk": {"hub": {"key": 0, "lines": ["The big spout on the Cinder Road has stopped. I used to tell the time by it.", "And the small ones? ... Boiling the whole blessed day. I shouldn't like to be underneath."]}},
		"truth": [["q:spout", "True. An old man says it isn't dead, it's leaking."], ["done:spout", "True, and it's blowing again."]]},
	{"id": "salt", "title": "Half an hour's walk", "place": "Cinder Road", "quest": "wallwork",
		"note": "On the Cinder Road, the people from the farm and those in the tents live half an hour from one another, and haven't spoken in sixty years. They were one village.",
		"look": "I'd make myself useful to one of the two, and then I'd ask the other.",
		"talk": {"hub": {"key": 1, "lines": ["Wenna's lot would sooner eat ash than borrow salt from the ones who gather it.", "And they were all from Vegahonda! My mother used to say that at the dances there you couldn't tell which was which."]}},
		"truth": [["favour", "True. Each of them told me who would know how to do it, and that they'd never ask."], ["together", "It was true. Now they eat at the same table on market days."]]},
	{"id": "shy", "title": "It doesn't want company", "place": "Cinder Road", "when": "zone:cinder",
		"note": "Up at the hot springs of the Cinder Road there's a spout that blows for as long as somebody is by it, and stops when they go.",
		"look": "Water doesn't mind who's looking at it. Something in there does that.",
		"talk": {"hub": {"key": 1, "lines": ["I sat by it an hour, and it threw itself about the whole hour.", "And when you went away?", "Not a drop. As if it had been waiting for me to go."]}},
		"truth": [["stone", "It had a stone at the bottom, and the stone was warm. Now it keeps time like the others."]]},
	{"id": "orchard", "title": "The bit it never touched", "place": "Cinder Road", "when": "zone:cinder",
		"note": "There's a green bit left in the valley of the Cinder Road, behind a ravine, with a bench on it. Nobody has set foot there in sixty years.",
		"look": "You can see it from the road. The ravine would have to be filled with something, and there's only one thing in that valley that fills holes.",
		"talk": {"hub": {"key": 1, "lines": ["My mother was born there, and she says that there were apples.", "On the Cinder Road?", "Before it was called that."]}},
		"truth": [["orchard", "True. There is grass, a bench, and a tree with apples on it."]]},
	{"id": "doorkeeper", "title": "It doesn't come after you", "place": "Cinder Road", "quest": "wheel",
		"note": "They say there's a thing of iron before the volcano's door that pushes away whoever comes near, and that if you walk off it lets you go and stands where it stood.",
		"look": "Nobody guards a door for sixty years because it feels like it. Somebody told it to.",
		"talk": {"hub": {"key": 1, "lines": ["It threw me ten paces. And then it went back to its place, as if I'd never been there.", "And it didn't finish you off?", "It didn't even look. It's got a door for an arm. Two."]}},
		"truth": [["porter", "It was Aldous's, and it was only doing as it had been told."]]},
	{"id": "bignight", "title": "Sixty years to the day", "place": "Cinder Road", "quest": "spill", "when": "q:smoke",
		"note": "They say the lava of the Cinder Road is higher than anybody has seen it, and that there are nights when the ground shakes in Hollowmere's cellars.",
		"look": "If anybody knows when it's coming down, it's the one who opened the door the last time.",
		"talk": {"hub": {"key": 1, "lines": ["My jars were ringing again last night. All of them at once.", "It's the Cinder Road. My uncle says it only did that once before, and he won't say when."]}},
		"truth": [["q:spill", "True. It came down the whole valley in one night."]]},
	{"id": "chimney", "title": "Smoke from a buried house", "place": "Cinder Road", "quest": "smoke",
		"note": "On the Cinder Road there's a village under the ash, with nothing showing but its roofs. From one of the chimneys, every morning, there's smoke.",
		"look": "It's past the hot springs, where the stakes begin. I'd look for the smoke, and then for a way down it.",
		"talk": {"hub": {"key": 0, "lines": ["I came by Vegahonda early. One of the chimneys was smoking.", "Under all that? ... Nobody's lived there since before my father was born. You had the sun in your eyes."]}},
		"truth": [["q:smoke", "True. He burns damp wood in the mornings, so that it shows."]]},
	{"id": "gap", "title": "The stake that isn't there", "place": "Cinder Road", "when": "q:flow|done:flow",
		"note": "In the row of stakes along the Cinder Road there's one missing. The grandmother drove it in somewhere else that year, and would never say where.",
		"look": "Bess says that she came home from it with her skirt scorched. And that you could see the valley door from there.",
		"say": {"bess": "There's one missing in the row, had you seen? That year Wenna's grandmother came home with her skirt scorched, and all she'd say was that you could see the valley door from there."},
		"first": ["bess"],
		"truth": [["letter", "True. It's on a ledge over the lava, with a letter that she never sent."]]},
	{"id": "breath", "title": "A hill that breathes", "place": "Saltmarsh", "quest": "hermit", "when": "done:sinking",
		"note": "There's a hill by the sea, in the south of the Saltmarsh, that breathes when the water is high.",
		"look": "The breath comes out of a hole on top. Whatever does it must be underneath.",
		"talk": {"hub": {"key": 1, "lines": ["I slept on the marsh cliff once. The ground was snoring.", "It's a blowhole. My father showed me it. ... In his day it didn't take nets."]}},
		"truth": [["q:hermit", "True. There's a cave at the foot of the cliff, and somebody at home."], ["done:hermit", "True. It was the sea that breathed. Whoever was taking the nets was something else."]]},
	{"id": "hill", "title": "The house nobody climbs to", "place": "Saltmarsh", "quest": "witch", "when": "done:reeds",
		"note": "On the hill south of the Saltmarsh there is a house with its door open, and nobody goes up there any more.",
		"look": "The hill at the mouth of the channel. If the door is open, it isn't breaking in.",
		"talk": {"hub": {"key": 1, "lines": ["We used to climb that hill in the marsh to look at the sea. Do you still go?", "Not since the witch moved in. The door's always open up there, and there's never anybody in. That's what I don't like."]}},
		"truth": [["q:witch", "True. It's hers, and what she keeps in it isn't what they think."], ["done:witch", "True. She was never in because every night she was under the road, holding it up."]]},
	{"id": "clover", "title": "Clover", "place": "Greystone Quarry",
		"note": "The shepherd at Greystone has lost a sheep. She heads north, along the rim of the pit.",
		"look": "Along the rim, on the north side. She must be going somewhere.",
		"say": {"gerda": "Eleven, twelve... and that wretched Clover. Always lost somewhere. Last time I saw her she was heading north, along the rim of the pit."},
		"truth": [["hill:clover", "She gets in by a gap between two rocks, down to the high step. There is an old gallery there."]]},

	{"id": "nine", "title": "Nine, or eight", "place": "Greystone Quarry",
		"note": "On the hill of Greystone Quarry there is a ring of standing stones. Some count nine and some count eight.",
		"look": "In the north-west of the hill. I could count them myself.",
		"talk": {"hub": {"key": 1, "lines": ["Did you count the Quiet Ones, coming over the hill?", "Eight. My mother always said nine. I didn't stay to count again."]}},
		"truth": [["hill:home", "Nine. One of them had gone for a walk."]]},

	{"id": "leans", "title": "Something that leans on things", "place": "Greystone Quarry", "quest": "pile", "when": "done:door",
		"note": "Something big came out of the mine at Greystone Quarry, and lies there as if it were a heap of cut stone.",
		"look": "It only sleeps by the mine's door, they say. The quarrymen see that floor every day from above.",
		"talk": {"hub": {"key": 1, "lines": ["Have you seen the quarry's floor from the road?", "I have. There's a heap of cut stone by the mine. Squared, with the marks on it. I looked again after lunch and it was lying the other way."]}},
		"truth": [["q:pile", "True. Every stone in it has the mark of whoever cut it, and they can say the names."], ["done:pile", "It was true. It is in pieces now, and the pieces are being sold."]]},
	{"id": "bird", "title": "A bird made of wind", "place": "Galecrag", "quest": "mirror",
		"note": "Bram saw a bird made of wind over Galecrag.",
		"look": "Nobody believes him. I'd like to see it before I say the same.",
		"say": {"bram": "I saw a bird made of wind over the crag! You can't see it, you see what it knocks over. Nobody believes me."},
		"truth": [["q:mirror", "True. It's as big as I am, and it steals mirrors."], ["done:mirror", "True. And now it has a name."]]},
	{"id": "calma", "title": "A village over the clouds", "place": "Galecrag",
		"note": "They say there's a village on the Galecrag, above the cloud, and that its flags can be seen on a clear day.",
		"look": "The road up goes over a chasm, and its bridge fell years ago. There must be another way over.",
		"talk": {"hub": {"key": 1, "lines": ["My father traded with a village on the Galecrag. Above the clouds, he said.", "Above the clouds? What did he sell them, umbrellas?", "Rope went down and buttons went up. Then the bridge fell, and nobody went to pick it up."]}},
		"truth": [["done:kite", "True, and you can walk there again."], ["calma", "True. Eight houses on six rocks, and soup."]]},
	{"id": "thunder", "title": "The thunder that brings no rain", "place": "Galecrag", "when": "calma",
		"note": "In La Calma something bangs every afternoon, up above. There's never any lightning, and it never rains.",
		"look": "They all say it's a rock. They all say it the same way.",
		"say": {"tove": "The bang? A rock. Every afternoon. ... Yes, the same one, I suppose. Hand me that skein, would you?"},
		"first": ["tove"],
		"truth": [["beast:tempest", "It wasn't a rock."], ["ivo", "It wasn't a rock. It was a bird, pulling at a chain, and an old man who wouldn't let go."]]},
	{"id": "chained", "title": "The tower on a chain", "place": "Galecrag", "quest": "nest",
		"note": "The Sky Spire's door has an anchor's chain through it, and the chain goes up.",
		"look": "At the very top of Galecrag. Somebody has to be holding the other end.",
		"foe": "We went up to the Spire, two winters ago, to see what there was to take. There's a chain through the door, an anchor's, with links like my arm. We pulled at it. And something pulled back.",
		"truth": [["q:nest", "True, and he has a name."], ["done:nest", "It was true. The chain isn't in the door any more."]]},
	{"id": "bowls", "title": "Three bowls", "place": "Galecrag",
		"note": "On the Galecrag's first steps there are three stone bowls, one under another, and nobody knows what for.",
		"look": "Somebody cut them in the rock, with a groove from each to the next. They were for something that came from above.",
		"say": {"odo": "Three bowls, cut in the rock, one under another. I sat down by the lowest one to eat, once. It gives a little, if you put your weight on it."},
		"truth": [["basins", "They were for the rain. And behind the last one there's a room."]]},
	{"id": "glints", "title": "Flashes in the pines", "place": "Galecrag", "quest": "mirror",
		"note": "In the pines of Galecrag, something flashes from rock to rock when the sun comes out.",
		"look": "It has to be up from the meadow, where the pines begin.",
		"talk": {"hub": {"key": 0, "lines": ["When the sun comes out, something flashes in the pines of Galecrag. First on one rock, then on another. As if they were calling somebody.", "Calling whom? There's nothing up there but cloud."]}},
		"truth": [["done:mirror", "Mirrors, five of them. And yes, they were calling somebody."]]},
	{"id": "runes", "title": "The one who reads stones", "place": "The Sunward Rise",
		"note": "Someone in the Sunward Tower can read marked stones.",
		"look": "If I ever find a stone with marks on it, I know where to take it.",
		"talk": {"hub": {"key": 1, "lines": ["What became of that scratched stone you dug up?", "They aren't scratches. There's a man in the Sunward Tower who reads them. He asked me three times where I'd found it."]}},
		"truth": [["errand", "True. He is called Brannoc, and he wants his chisels back before he reads me anything."], ["runes", "True. The marks are runes, and now I can set them in a spell myself."]]},
	{"id": "rock", "title": "What was left on the rock", "place": "The Sunward Rise",
		"note": "Something was left on the flat rock of the Sunward Rise.",
		"look": "West of the road. A big flat rock, with steps cut into it.",
		"foe": "On the Sunward Rise, west of the road, there's a flat rock with steps cut into it. Somebody left a chest up there. None of us dared open it.",
		"truth": [["chest:rock", "True. A stone chest, and inside it somebody's savings. Whoever it was isn't coming back for them."]]},
	{"id": "lookout", "title": "What hums on the crag", "place": "Gallows Crag", "when": "way:gallows",
		"note": "In the old lookout on Gallows Crag, something hums at night.",
		"look": "Up on the crag. I'd go by day.",
		"foe": "The old lookout on Gallows Crag. We don't climb up there any more. There's something in it that hums at night.",
		"truth": [["chest:lookout", "True. It was a rune, alone in its stone chest."]]},
	{"id": "four", "title": "Four marks by a tower", "place": "The capital",
		"note": "On an old plan of the capital there are four red marks beside the bell tower.",
		"look": "One for the gate, two for the market, three for fire. Nobody says what four is for.",
		"say": {"bookseller": "I have half a plan upstairs, older than the city it shows. Somebody put four red marks beside the bell tower."}, "first": ["bookseller"],
		"truth": [["four", "I rang it four times, and every lamp in the quarter answered. Nobody will tell me why."]]},
	{"id": "bell", "title": "Nine days with a bell", "place": "The workshops", "quest": "bell", "when": "workshops",
		"note": "At the foundry they can't get a bell out of its clay.",
		"look": "The foundry is in the workshops, south of the market, across the avenue.",
		"talk": {"capgate": {"key": 1, "lines": ["And your husband? You never see him at the market now.", "At the foundry. Nine days they've been with a bell, and nobody can get the clay off it."]}},
		"say": {"town_smith": "Ottar has a bell stuck in its clay, down at the foundry. If you can hit a thing without breaking it, go and tell him."}, "first": ["town_smith"],
		"truth": [["q:bell", "True. Ottar, the master founder, was shouting at a bell."], ["done:bell", "True. The bell is out of its clay, and hangs over the market."]]},
	{"id": "glass", "title": "A hand that knows when to stop", "place": "The workshops", "quest": "glass", "when": "workshops",
		"note": "Ilvo the glassblower needs a hand that knows when to stop.",
		"look": "The glassworks is in the workshops, up by the avenue.",
		"talk": {"workshops": {"key": 1, "lines": ["Another one broken?", "I heard it from here. Ilvo blows them perfect, and then they crack. He says he needs a hand that knows when to stop."]}},
		"say": {"innkeep": "I ordered a lantern from Ilvo in the spring, down in the workshops. He says the glass wants a hand that knows when to stop. I don't even know what that means."}, "first": ["innkeep"],
		"truth": [["q:glass", "True. Ilvo blows, and his furnace gives him too much or nothing."], ["done:glass", "True. The glass came out whole, and it keeps my light."]]},
	{"id": "ram", "title": "Bring a shield", "place": "The workshops", "quest": "ram", "when": "workshops",
		"note": "At the proving house they'll hit any shield you bring.",
		"look": "The proving house is in the workshops, by the east wall.",
		"say": {"tguard_s": "See this dent? The proving house. Stane says every shield in the city has met his ram, and that he's bored."}, "first": ["tguard_s"],
		"truth": [["q:ram", "True. Stane's rams had never met a shield made of magic."], ["done:ram", "True. I stopped the Grandmother, and she split in two."]]},
	{"id": "wire", "title": "Three holes in a line", "place": "The workshops", "quest": "wire", "when": "workshops",
		"note": "Yorre the wire drawer can't get three holes to look at each other.",
		"look": "The wire house is the long one, at the bottom of the workshops.",
		"talk": {"workshops": {"key": 1, "lines": ["What is that scraping, all day long?", "Yorre, the wire drawer. He has three plates, and the holes won't look at each other. By now he'd try anything."]}},
		"say": {"bargemaster": "If Yorre ever gets his three holes in a line, I'll ask him for a cable. My lads are tired of climbing up for their lunch."}, "first": ["bargemaster"],
		"truth": [["q:wire", "True. Thirty years drilling holes, and they still won't look at each other."], ["done:wire", "True. The wire runs straight now, and the boatmen's lunch runs along it."]]},
	{"id": "kilns", "title": "The tiles that never come", "place": "The workshops", "quest": "kilns", "when": "workshops",
		"note": "Madda's tiles never come, and it rains in the canteen's soup.",
		"look": "Her kilns are in the yard, down in the workshops.",
		"talk": {"workshops": {"key": 1, "lines": ["Soup with rain again?", "The canteen has been waiting for tiles since autumn. Madda has three kilns, and each one breathes when it likes."]}},
		"say": {"canteen_cook": "Madda swears the tiles are nearly done. She's been swearing since autumn."},
		"truth": [["q:kilns", "True. Three kilns, each breathing at its own pace, and the tiles crack."], ["done:kilns", "True. They breathe together now, and the soup is only soup."]]},
	{"id": "mill", "title": "Nobody talks about the mill", "place": "The workshops", "quest": "hush", "when": "workshops",
		"note": "In the workshops there is a mill that stopped, and nobody wants to talk about it.",
		"look": "It's by the canal, above the bridge. Its wheel is still, with all that water going by.",
		"talk": {
			"workshops": {"key": 1, "lines": ["Why don't they start that mill again? With all that water.", "Which mill? I don't know of any mill. Have you seen how blue the canal is today?"]},
			"capgate": {"key": 1, "lines": ["I asked in the workshops for a sack of flour from the mill by the canal.", "And they changed the subject. They always do. I've never got one of them to say a word about that mill."]}},
		"say": {"bargemaster": "I set my course by the wheels. The one at the mill doesn't turn. I don't ask, and nobody tells me."}, "first": ["bargemaster"],
		"truth": [["q:hush", "Orsola didn't change the subject. Somebody takes water, and it isn't through the keys."], ["mill", "True. It had stopped on the outside. Inside, somebody was pumping."],
			["end:truth", "True. They had all signed not to say it, and I said it."], ["end:osanna", "True. They still don't talk about it. Not to me."], ["end:fix", "True. Now they talk about nothing else: it grinds again."]]},
	{"id": "books", "title": "The monk who came back dry", "place": "The Drowned Archive",
		"note": "A monk went down to the Archive's baths every night, and came back dry.",
		"look": "Somewhere in the Archive there are baths. With books in them.",
		"truth": [["chest:archive", "True. The way was behind the books, and the mirror knew it."]]},
	{"id": "channel", "title": "The channel he broke", "place": "The Ember Forge",
		"note": "In the Forge, the foreman broke a channel on purpose before he left.",
		"look": "On the floor of the foundry, where the metal pours.",
		"truth": [["chest:forge", "True. Past the broken channel there was a room nobody was meant to find."]]},
	{"id": "rod", "title": "Where the lightning goes", "place": "The Sky Spire",
		"note": "In the Spire, lightning always strikes the same rod, and goes into a wall.",
		"look": "High up in the Spire, by the bridge.",
		"truth": [["chest:spire", "True. There was something behind that wall."]]},
	{"id": "tank", "title": "The foreman's joke", "place": "Stoneheart Deep",
		"note": "In the mine, an empty tank hangs over a small door that only weight opens.",
		"look": "Not water, and not stones. Then what?",
		"truth": [["chest:deep", "True. It opened with the right weight, and the joke was on him."]]},
]

## The papers: note (lying on the ground) or notice (nailed up). text is what they say; quote, the part that matters.
const PAPERS := [
	# (in a chest: nobody sees it lying on the ground. QuarrySecrets opens it)
	{"id": "turns", "rumour": "signe", "zone": "quarry", "at": [77.0, 82.7], "kind": "note", "turn": 0.0, "chest": true, "from": "The shift book, in a chest on the flooded cut's islet",
		"text": "GREYSTONE. SHIFT BOOK.\n\nLast day. To the counterweights:\n\nAnsel, the balance.\nRook, the props.\nDunstan, the golems.\nSigne, the track.\n\nLamps out: four.\nLamps in:\n\n\n(The rest of the page is empty. The next one has been torn out.)"},
	{"id": "sister", "rumour": "rock", "zone": "rise", "at": [40.2, 44.6], "kind": "note", "turn": -.35, "from": "A letter on the ground, on the Sunward Rise",
		"text": "Brother,\n\nIf you find this, I've gone on to the tower. What we dug up was too heavy to carry and too strange to sell, so I left it on the flat rock west of the road, the one with steps cut into it. Nobody ever climbs up there.\n\nBring dry boots.\n\nYour sister"},
	{"id": "novice", "rumour": "books", "zone": "archive1", "at": [22.4, 47.6], "kind": "note", "turn": .3, "from": "A page from a diary, in the Drowned Archive",
		"text": "Eleventh day.\n\nBrother Anselm went down to the baths again after the last bell, with a lamp and no towel. An hour later he was back, with his hair dry.\n\nI have carried books down to those shelves myself. There is no need for so many books where people wash.\n\nI asked him. He said a mirror is for those who know how to look."},
	{"id": "letter", "rumour": "gap", "zone": "cinder", "at": [204.98, 19.32], "kind": "note", "turn": -.3, "chest": true, "from": "A letter that was never sent, at the foot of a stake, over the Cinder Road",
		"text": "Aldous:\n\nThis is the fourth time I've written it.\n\nOn the road they say that you opened it without looking at what was below. I say so too, when there are people. My eldest was on the second furnace that night. He came up the road at dawn with his boots smoking, and he had bread for his sister in his pocket.\n\nThe land can be ploughed again. Thank you.\n\nThis winter your people came to ask us for a roof, and I told them that there wasn't one. He was standing behind me when I said it. I don't know how to write that part.\n\n(It isn't signed.)"},
	{"id": "furnace", "rumour": "channel", "zone": "forge1", "at": [18.4, 37.6], "kind": "note", "turn": -.2, "from": "A note on the ground, in the Ember Forge",
		"text": "To whoever takes over the second furnace:\n\nDon't bother with the old channel. It's cut halfway, and the metal ends up all over the floor. It isn't worn out. I saw the foreman break it himself, with a sledgehammer, the night before he left.\n\nNobody breaks what leads nowhere."},
	{"id": "fortieth", "rumour": "rod", "zone": "spire1", "at": [42.5, 69.6], "kind": "note", "turn": .15, "from": "A page from a diary, in the Sky Spire",
		"text": "Fortieth storm.\n\nForty times the lightning has struck the same rod, up by the bridge. Never the tower. Never the bell.\n\nA rod takes the lightning somewhere. I followed it as far as the parapet, and there it goes into the wall.\n\nThere is nothing behind that wall. Three different people have told me so, without my asking."},
	{"id": "shift", "rumour": "tank", "zone": "deep1", "at": [56.4, 78.6], "kind": "note", "turn": -.3, "from": "A page from the shift book, in Stoneheart Deep",
		"text": "Night shift.\n\nThe foreman had us hang the tank again, over the small door. Empty. He says the door opens for anyone who can fill it, and he says it laughing: water runs out through the seams, and stones don't fit through the mouth.\n\nI don't like that man's jokes."},
	{"id": "plan", "rumour": "four", "zone": "capgate", "house": "books", "storey": 1, "at": [3.45, 3.95], "kind": "note", "turn": .25, "from": "Half of an old plan, in Lorne's reading room",
		"text": "...and the streets shall go round, and none of them straight to the middle.\n\nOne for the gate.\nTwo for the market.\nThree for fire.\n\n(Beside a small tower there are four marks in red ink, and a word somebody has scratched out.)\n\n(The sheet is torn from top to bottom. The other half isn't here. The date in the corner is older than the city.)"},
	{"id": "stones", "rumour": "runes", "zone": "capgate", "house": "books", "storey": 1, "at": [1.35, 4.35], "kind": "note", "turn": -.3, "from": "A loose page, in Lorne's reading room",
		"text": "On the scratched stones that farmers turn up:\n\nThey are not scratches. I have copied eleven of them, from eleven fields, and four of the marks come back again and again.\n\nI wrote about it to the tower on the Sunward Rise. A man there answered the same day, by a rider, and asked me only one thing: where."},
	{"id": "stane", "rumour": "ram", "zone": "workshops", "at": [112.62, 79.38], "kind": "notice", "turn": 0.09, "from": "A notice, by the gate of the proving house",
		"text": "WANTED\n\nShields that nobody has broken yet.\nAny make, any size.\nBring your own arm.\n\nStane, the proving house"},
	{"id": "soup", "rumour": "kilns", "zone": "workshops", "at": [101.71, 77.99], "kind": "notice", "turn": 0.2, "from": "A notice, on the wall of the canteen",
		"text": "TODAY: soup.\nTOMORROW: soup.\n\nIf it rains, more soup.\n\nComplaints about the roof: to Madda, at the kilns. Tell her I'm still waiting.\n\nHollis"},
]

## Where two people stand talking in each zone, in squares (or in a house's, on the storey it says), and which way they face each other; off the walkers' routes. The last of each
## of the capital's is in the court its neighbours share.
const SPOTS := {
	"hub": [[28.2, 26.9, .15], [47.4, 24.2, 2.6]],
	"capgate": [[37.6, 75.4, .15], [65.2, 69.8, 2.6], [69.4, 89.4, -.25], [64.6, 48.0, 1.78], [44.6, 64.0, .1], {"house": "inn", "storey": 1, "at": [2.5, 3.5], "turn": 1.571}],
	"workshops": [[59.4, 59.2, .7], [57.7, 94.0, .55], [89.0, 71.9, .4], [56.98, 32.09, .97]],
}
const LOOKS := {
	"hub": ["villager", "elder", "villager_f", "carpenter"],
	"capgate": ["villager_f", "mother", "courier", "elder", "noble", "girl", "monk", "villager"],
	"workshops": ["carpenter", "villager", "sailor", "villager_f", "elder", "mother"],
}

## What they talk about when there is no news for you: what you have changed, [condition, lines], and nothing in particular.
const AFTER := {
	"hub": [["done:pile", ["There's a cart of cut stone at the crossing again. I counted two this week.", "Greystone stone? I'd forgotten the colour of it."]],
		["done:mouths", ["They're baking again up at Greystone. You can smell it from the road.", "Is it true they threw stones at them? With their hands?"]],
		["done:q1", ["The roads are quieter. Have you noticed?", "Somebody has been busy out there."]]],
	"capgate": [
		["done:lamps", ["I came home by the north street last night.", "So did I. All lit. I'd forgotten what the doors look like."]],
		["done:bell", ["Hear that? That's the new bell.", "Nine days in its clay, and a mage got it out by throwing magic at it. My husband still tells it."]],
		["done:glass", ["What was Ilvo singing about this morning?", "A pane of glass that didn't break. He's told the whole street."]]],
	"workshops": [
		["end:fix", ["Is that bread? From here?", "From the mill by the canal. Flour from thirty steps away. I'd forgotten what warm bread weighs."]],
		["end:truth", ["The loom has been quiet for days.", "And it will be. Ask at the gate what a bucket of water costs."]],
		["end:osanna", ["Lower your voice.", "I wasn't saying anything."]],
		["done:kilns", ["No cloth on the canteen roof today.", "Tiles. Real ones. I miss the rain in the soup, a little."]],
		["done:wire", ["Look up. There goes lunch.", "It crosses the water by itself now. The gulls have noticed too."]],
		["done:ram", ["They've stood the Grandmother's head by the gate.", "Split down the middle. I walked round it twice."]]],
}
const SMALL := {
	"hub": [["Rain before evening?", "Ask my knee. It has never been wrong."], ["The well water is good this year.", "It's good every year. You forget."]],
	"capgate": [["How much is a loaf now?", "I've stopped asking. I just hold out my hand."], ["He said he'd be by the fountain.", "They always say the fountain."], ["Have you been up to the high terrace lately?", "With these legs? I've been meaning to since spring."]],
	"workshops": [["What did you say?", "I said that after a year you don't hear the hammers!"], ["New apron?", "Old apron. New burns."]],
	"inn": [["Is that your third bowl?", "It's a long road. I'm starting early."], ["I'll pay you tomorrow.", "That's what you said tomorrow."], ["They say this city was drawn before it was built.", "Then whoever drew it never carried a barrel uphill."]],
}
## Where they don't trust you, they stop as you come near; where they like you, they turn and tell you.
const HUSH := ["Shh. Look who's coming.", "Later. Not in front of the mage."]
const TELL := "Look who it is. Go on, tell them."

## The Lit Lamp: the fire you sit by, and who is at the tables ([look, square, the way they look]); they talk in pairs.
const FIRE := {"zone": "capgate", "at": [42.89, 55.97], "see": [42.95, 52.85]}
const TABLES := [["courier", [41.22, 50.26], 1.03], ["elder", [42.67, 49.13], -2.17], ["noble", [44.06, 51.63], 0.93], ["sailor", [45.52, 50.51], -2.27], ["monk", [38.62, 52.04], -1.44]]
const PAIRS := [[0, 1], [2, 3]]
const SIT := "Press {key} to sit by the fire and listen"
const UP := "Move to get up"
const SOUP := "The tables have gone back to their soup. They'll have more to say another time."
const QUIET := "The tables have gone quiet since you came in."
## Between one piece of news at the inn and the next, seconds played.
const INN_REST := 480.0

## They start as you come this near, you hear them this near, and they give up on you this far (world units).
const START := 520.0
const HEAR := 380.0
const LOSE := 620.0
## Between one piece of news in the street and the next; between two talks of the same people.
const NEWS_REST := 75.0
const TALK_REST := 16.0

## The words of the slip, the page and the papers.
const NEW := "A new rumour"
const SETTLED := "A rumour settled"
const READ := "Press {key} to read"
const KEEP := "Keep it"
const SAID := "“{words}”"
const VOICE := {
	"talk:hub": "Heard in Hollowmere, from two people talking",
	"talk:capgate": "Heard in the capital's west quarter, from two people talking",
	"talk:workshops": "Heard in the workshops, from two people talking",
	"talk:inn": "Heard by the fire of the Lit Lamp",
	"foe": "Told by an outlaw I let go",
}

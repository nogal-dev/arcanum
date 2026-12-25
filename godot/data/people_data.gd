class_name PeopleData
## The people who matter in your mage's life (v0.101, docs/relaciones.md): who has a page in the Journal's Relationships
## tab, and every line written there, in your mage's own hand. How things are noted is in core/people.gd. Its
## translations are in i18n/people.csv.
##
## A page can only say what you have lived or heard. Conditions ("need") are the name of something noted on that page
## ("tale", "join:ash"...), "done:<quest>", or "" for from the start.

## Where they stand in the book, in order. Someone in none of these has no page.
const GROUPS := [
	["Hollowmere", ["tobin", "maren", "pell"]],
	["The roads", ["wenna", "corbin", "odo", "dunstan", "thora", "jory", "ilse"]],
	["The Sunward Order", ["porter", "master", "artificer", "archivist", "grandmaster"]],
	["The Circle of Ash", ["contact", "warlock", "blood_sorcerer", "archmage"]],
	["The capital", ["lamplighter", "urchin", "gate_sergeant", "founder", "glassblower", "prover", "wiredrawer", "potter", "wheel_master", "osanna"]],
]
## The Circle's name is not written until you have been taken in.
const STRANGERS := "Strangers"

const WHERE := {
	"tobin": "Hollowmere",
	"maren": "Hollowmere",
	"pell": "Hollowmere, on the farm",
	"wenna": "Cinder Road, by the field",
	"corbin": "Saltmarsh, by the cart",
	"odo": "Stormcrag, with the caravan",
	"dunstan": "Greystone Quarry",
	"thora": "Greystone Quarry, at the barrier",
	"jory": "Greystone Quarry, at the barrier",
	"ilse": "Rimewater, near the well",
	"porter": "Sunward Tower, at the door",
	"master": "Sunward Tower, first floor up",
	"artificer": "Sunward Tower, the workshop",
	"archivist": "Sunward Tower, among the books",
	"grandmaster": "Sunward Tower, the observatory",
	"contact": "Gallows Crag, the ossuary",
	"warlock": "Gallows Crag, the hall of rites",
	"blood_sorcerer": "Gallows Crag, the catacombs",
	"archmage": "Gallows Crag, the sanctum",
	"lamplighter": "the capital, west quarter",
	"urchin": "the capital, near the lamps",
	"gate_sergeant": "the capital, west gate",
	"founder": "the capital, the foundry",
	"glassblower": "the capital, the glassworks",
	"prover": "the capital, the proving house",
	"wiredrawer": "the capital, the wire house",
	"potter": "the capital, the kilns' yard",
	"wheel_master": "the capital, the Wheel",
	"osanna": "the capital, the shut mill",
}
## The Contact, before you know the Circle.
const WHERE_UNKNOWN := "who knows"

## Who they are: [need, text].
const WHO := {
	"tobin": [["", "Looks after the valley's roads. When something goes wrong out there, I'm the one who gets asked."], ["done:q4", "Says I have done more for this valley than anyone could ask. Still tells me to take care."]],
	"maren": [["", "Hollowmere's old teacher. Shows you what she knows and sends you out to learn the rest."], ["tale", "Her first spell was the same as mine. It went badly for her too."]],
	"pell": [["", "Has a farm in Hollowmere. We met the day the house caught fire."]],
	"wenna": [["", "Works a field beside the Cinder Road, where nobody else would sow."]],
	"corbin": [["", "A carter. Crosses the Saltmarsh with a mule and whatever the cart will hold."]],
	"odo": [["", "A pedlar who takes a caravan over Stormcrag, fog or no fog."]],
	"dunstan": [["", "A quarryman from Greystone. Keeps one eye on the hill."]],
	"thora": [["", "The quarry master at Greystone. Gives the orders, and sleeps less than anybody."], ["done:mouths", "The quarry master at Greystone. She says the row's doors are open to me, any of them."]],
	"jory": [["", "The apprentice at Greystone. Thin arms, a bucket in each hand, and always about to run."], ["done:mouths", "The apprentice at Greystone. He threw the first stone."]],
	"ilse": [["", "Fetches the water at Rimewater. That well is the whole hamlet's."]],
	"porter": [["", "Keeps the door of the Sunward Tower, and says who climbs the stairs."]],
	"master": [["", "Hands out the Order's work: people out there who need what we can do."]],
	"artificer": [["", "The Order's artificer. Reads runes and knows how to cut them into a spell."]],
	"archivist": [["", "Keeps the Order's books. Lent a page to a scholar who never came back, and I went down for it."]],
	"grandmaster": [["", "Leads the Sunward Order. Told me that light is not a gift, but work."]],
	"contact": [["letter", "A stranger in a wide hat who fell into step beside me on the road and was gone a moment later."], ["join:ash", "Guards the way into the Circle of Ash, and knew what I had done before I said a word."]],
	"warlock": [["", "Hands out the Circle's work. Pays for results, not for prayers."]],
	"blood_sorcerer": [["", "Reads runes for the Circle, down in the catacombs."]],
	"archmage": [["", "Leads the Circle of Ash. Told me that power is not given, but taken."]],
	"lamplighter": [["", "Lights the lamps of the west quarter, one by one, with a ladder and a lot of patience."], ["done:lamps", "The lamp beside him has burned with my magic since that night."]],
	"urchin": [["", "The boy who holds Old Wick's ladder. Everybody saw him by the lamps, and nobody asked him."]],
	"founder": [["", "Casts bells in the capital's workshops, and shouts at whoever goes near one."]],
	"glassblower": [["", "Blows glass in the capital's workshops, and always two of everything."]],
	"prover": [["", "Hits everything that leaves the capital's workshops, and stamps whatever is left standing."]],
	"wiredrawer": [["", "Pulls wire in the longest house of the workshops. Thirty years at it, and he still listens to every length."]],
	"potter": [["", "Fires the tiles of half the city in three wood kilns, and talks to them as if they were mules."]],
	"wheel_master": [["", "Runs the Wheel, the guild of those who make things. Every tool in the city has its stamp on it."], ["hush:fix", "Says there is a chair for me in her house whenever I want it."]],
	"osanna": [["", "The miller of a mill that had stopped. For a year she gave water to six workshops from under its floor."], ["hush:osanna", "The guard has her. She hasn't given another name."], ["hush:fix", "Her mill turns again, and she grinds wheat."]],
	"gate_sergeant": [["", "Commands the guard at the capital's west gate."]],
}

## What you have heard. "line" is what is said in the game (word for word: that is how it is recognised), "say" how your
## mage writes it down. Told by the person the page is about, it goes under who they are; by anyone else, under what
## people say.
const HEARD := {
	"maren_mage": {"about": "maren", "from": "ysolde", "line": "Maren was a battle mage once, you know. She will not talk about it.", "say": "She was a battle mage once. She will not talk about it."},
	"maren_bram": {"about": "maren", "from": "bram", "line": "Maren says if I practise I can make an orb of water. I made a puddle.", "say": "She told me I could make an orb of water if I practised. I made a puddle."},
	"pell_fences": {"about": "pell", "from": "pell", "line": "The imps keep burning my fences. Every season the same.", "say": "The imps burn the fences every season. Up they go again, every season."},
	"pell_field": {"about": "pell", "from": "pell", "line": "You want to learn earth magic? Dig a field for a summer. That teaches patience, at least.", "say": "Thinks the best way to learn earth magic is to dig a field for a whole summer."},
	"wenna_gran": {"about": "wenna", "from": "wenna", "line": "My grandmother farmed this road before the fires. Stubborn, like me.", "say": "Her grandmother farmed that road before the fires came. Stubbornness runs in the family."},
	"corbin_monks": {"about": "corbin", "from": "corbin", "line": "I carry salt to Hollowmere and fish to the Archive monks. They never pay on time.", "say": "Carries salt to Hollowmere, and fish to the monks of the Archive, who never pay on time."},
	"odo_wares": {"about": "odo", "from": "odo", "line": "Pins, ribbons, salt, lamp oil. Anything you need, I carry it.", "say": "Pins, ribbons, salt, lamp oil: if it fits in the caravan, it's for sale."},
	"odo_hawks": {"about": "odo", "from": "odo", "line": "The hawks go for the shiny things. I've lost three mirrors this month.", "say": "The hawks have taken three mirrors in a month. They like shiny things."},
	"dunstan_years": {"about": "dunstan", "from": "dunstan", "line": "Forty years cutting stone. The hill always wins in the end.", "say": "Forty years cutting stone, and the hill always wins in the end."},
	"thora_orders": {"about": "thora", "from": "dunstan", "line": "Thora gives the orders. It's better that way.", "say": "Dunstan could give the orders, and says it's better that she does."},
	"thora_evenings": {"about": "thora", "from": "thora", "line": "I look down there every evening. I couldn't tell you what for.", "say": "Looks down at the mine every evening, and couldn't say what for."},
	"jory_pool": {"about": "jory", "from": "thora", "line": "Jory wants to throw one at the pool, to see what happens. I've told him what happens.", "say": "Wants to throw a stone at the pool, to see what happens."},
	"jory_arms": {"about": "jory", "from": "berit", "line": "It stood as near as you are now. And that boy, with arms like two sticks...", "say": "Berit had one of them in front of her, and it was he who threw. With arms like two sticks, she says."},
	"jory_wedges": {"about": "jory", "from": "jory", "line": "I put those wedges in. Seven days, it took me. The day after, we ran.", "say": "Spent seven days putting five wedges in a rock. The day after, they all ran."},
	"ilse_arms": {"about": "ilse", "from": "ilse", "line": "I carry water to the whole hamlet. My arms are stronger than any guard's.", "say": "Claims to have stronger arms than any guard, from carrying water to the whole hamlet."},
	"edric_pim": {"about": "master", "from": "apprentice", "line": "Are you new too? The Master makes us practise the orb until our hands shake.", "say": "He makes us practise the orb until our hands shake."},
	"brannoc_tables": {"about": "artificer", "from": "artificer", "line": "Careful where you step. Half of what's on these tables is unfinished, and the other half is unfinished and dangerous.", "say": "Half of what lies on those tables is unfinished. The other half is unfinished and dangerous."},
	"thessaly_shelves": {"about": "archivist", "from": "archivist", "line": "Every spell the Order ever wrote down is somewhere on these shelves. Most of them are even in order.", "say": "Swears that every spell the Order ever wrote down is on those shelves, and most of them in order."},
	"solenne_town": {"about": "grandmaster", "from": "grandmaster", "line": "From up here you can see the whole valley. One day a town will stand beside this hill. Until then, the tower keeps watch.", "say": "Believes a town will stand beside the hill one day. Until then, the tower keeps watch."},
	"ilsabet_price": {"about": "blood_sorcerer", "from": "blood_sorcerer", "line": "Every spell costs something. I just choose who pays.", "say": "Says every spell costs something, and it's only a matter of choosing who pays."},
	"noctis_burn": {"about": "archmage", "from": "archmage", "line": "Light and dark both burn. Only one of them admits it.", "say": "Says light and dark both burn, and that only one of them admits it."},
	"wick_years": {"about": "lamplighter", "from": "lamplighter", "line": "Forty years with this ladder, and I never had to light the same lamp twice in one night.", "say": "Forty years with the same ladder."},
	"wick_drunk": {"about": "lamplighter", "from": "lamplighter", "line": "There's a lamp that won't take any light now, not even mine. Something drank it to the bottom. You wouldn't know about that, would you?", "say": "Asked me about a lamp that won't take any light now. I said nothing."},
	"wick_copper": {"about": "lamplighter", "from": "urchin", "line": "Wick gives me a copper if I hold the ladder.", "say": "He gives me a copper if I hold the ladder."},
	"wick_job": {"about": "lamplighter", "from": "urchin", "line": "I hold the ladder. Wick says it's the most important job.", "say": "He says holding the ladder is the most important job."},
	"wick_steps": {"about": "lamplighter", "from": "urchin", "line": "Wick lets me go up the ladder now. Three steps.", "say": "He lets me go up the ladder now. Three steps."},
	"nit_dark": {"about": "urchin", "from": "urchin", "line": "I don't like the dark. That's why I stay near the lamps. And then they go out.", "say": "Doesn't like the dark. That's why you always find him near a lamp."},
	"nit_guard": {"about": "urchin", "from": "tguard_n", "line": "This boy has stood by every lamp that has died tonight. Every single one. Give me one good reason not to lock him up.", "say": "He stood by every lamp that died that night. Every single one."},
	"nit_why": {"about": "urchin", "from": "gate_sergeant", "line": "The boy is home already. He asked me why you said it was him.", "say": "He asked me why you said it was him."},
	"ottar_mother": {"about": "founder", "from": "founder", "line": "The furnaces haven't gone cold in eleven years. My mother lit them.", "say": "The furnaces haven't gone cold in eleven years. His mother lit them."},
	"ottar_credit": {"about": "founder", "from": "patternmaker", "line": "First I draw it, then I carve it in wood, then he buries it in clay and takes the credit.", "say": "I draw it and carve it in wood, and he buries it in clay and takes the credit."},
	"ilvo_lamps": {"about": "glassblower", "from": "glassblower", "line": "Every lamp in the market has a pane of mine in it. I was sorry to see them dark.", "say": "There is a pane of his in every lamp of the market."},
	"ilvo_sings": {"about": "glassblower", "from": "glass_girl", "line": "He sings while it cools. He thinks nobody hears.", "say": "He sings while the glass cools, and thinks nobody hears."},
	"stane_toe": {"about": "prover", "from": "prover", "line": "I've broken four hundred shields and one toe. The toe was the shield's fault.", "say": "He has broken four hundred shields and one toe. He blames the shield."},
	"stane_breaks": {"about": "prover", "from": "proof_hand", "line": "He says you learn more from the ones that break. He says it every time one breaks.", "say": "He says you learn more from the ones that break. He says it every time one breaks."},
	"yorre_house": {"about": "wiredrawer", "from": "wiredrawer", "line": "Why is the house so long? You try drawing a straight wire round a corner.", "say": "The house is that long because a wire can't be drawn straight round a corner."},
	"yorre_plates": {"about": "wiredrawer", "from": "wiredrawer", "line": "I kept your three plates. I polish them on Sundays.", "say": "He keeps my three plates, and polishes them on Sundays."},
	"madda_roofs": {"about": "potter", "from": "potter", "line": "Red tiles, blue tiles, brown tiles. Look up in any street of this city: that's me.", "say": "Look up in any street of the capital, she says: that's her."},
	"madda_soup": {"about": "potter", "from": "canteen_cook", "line": "Madda swears the tiles are nearly done. She's been swearing since autumn.", "say": "She has been swearing since autumn that the canteen's tiles are nearly done."},
	"madda_listen": {"about": "potter", "from": "potter", "line": "They still breathe together. Some nights I stand in the middle, just to listen.", "say": "Some nights she stands in the middle of the three kilns, just to listen to them."},
	"orsola_flour": {"about": "wheel_master", "from": "wheel_master", "line": "Listen to that mill. Years since we had flour of our own.", "say": "She likes to stand and listen to the mill."},
	"orsola_twelve": {"about": "wheel_master", "from": "wheel_master", "line": "I have a paper with twelve names on it, and you gave them one. Your work is still welcome here. You'll understand if the rest isn't.", "say": "She has a paper with twelve names on it, and she knows that I gave one."},
	"osanna_sundays": {"about": "osanna", "from": "weaver", "line": "She used to come up on Sundays, when nobody was looking, and listen to me weave.", "say": "On Sundays she came up, when nobody was looking, to listen to the loom."},
	"osanna_saw": {"about": "osanna", "from": "founder", "line": "Osanna. My mother taught her to use that saw.", "say": "His mother taught her to use the saw."},
	"osanna_bowl": {"about": "osanna", "from": "canteen_cook", "line": "Osanna eats here now, at noon, like everyone. I'd been leaving her bowl at the mill for years.", "say": "She eats at the canteen now. For years he left her bowl at the mill's door."},
	"osanna_green": {"about": "osanna", "from": "dyer", "line": "I've dyed a cloth for Osanna. Green. She only wears green.", "say": "She only wears green."},
	"nit_marbles": {"about": "urchin", "from": "urchin", "line": "Ilvo pays me in marbles. And in coppers.", "say": "Ilvo pays him in marbles, and in coppers."},
	"aldith_roofs": {"about": "gate_sergeant", "from": "gate_sergeant", "line": "Welcome to the capital. Keep your magic off the roofs and we'll get along.", "say": "As long as my magic stays off the roofs, we'll get along."},
}

## A quest in the thread: [while it lasts, once done]. {who} is who fell.
const QUESTS := {
	"q1": ["Twelve creatures have to go from the roads out of Hollowmere.", "Twelve creatures fewer. The roads are a little quieter."],
	"q2": ["One of the four guardians at the ends of the roads has to fall.", "{who} fell."],
	"q3": ["Down into a dungeon, to face whoever rules it.", "{who} fell, at the bottom of it all."],
	"q4": ["The guardians of all four roads have to fall.", "All four fell. The valley's roads are open."],
	"c_rope": ["The chief of an outlaw camp, alive.", "Brought in alive, tied up and in a foul temper."],
	"c_pack": ["A great beast has come down on the Rise with its pack.", "The road up the Rise is safe again."],
	"c_page": ["Thessaly's page is down in the Drowned Archive.", "I brought the page up, a little damp."],
	"a_ashes": ["Something has to fall, by my own hand.", "It fell, and it was my doing."],
	"a_debt": ["The outlaws of the quarry owe the Circle.", "The debt is settled. Their chief won't owe anyone again."],
	"a_fear": ["Somewhere has to learn to be afraid of me.", "They bar their doors when they see me coming."],
	"lamps": ["Every night the lamps go out, and their light runs off under the street.", "Somebody had cut the pipe under the court. The lamps burn again."],
	"glass": ["He is blowing the glass of a lantern, and needs my breath to keep it at its point.", "It waits in the window upstairs, with my element in it."],
	"ram": ["He tests shields with a ram, and had never had one like mine to hit.", "The Grandmother's head stands by the gate, with my shield's mark in the iron."],
	"wire": ["He needs three holes that look at each other, and has never got them.", "The boatmen's lunch goes over the canal on a wire that ran through my three holes."],
	"kilns": ["Her three kilns breathe each at its own pace, and need one breath for all three.", "They still breathe together. Tiles with my element's sheen keep the rain out of the canteen's soup."],
	"hush": ["Somebody takes water from the spring without the keys. I have to shut the three of them, and listen.", "It was the shut mill, and all of them knew."],
	"mouths": ["Three mouths to shut, and a barrier to take down to the pit.", "They hold ten paces now, where they held fifty. And they threw the first stone themselves."],
	"bell": ["He has a bell that has to come out of its clay without a nick.", "It rings in the belfry by the market, with my element's voice."],
}
const QUEST_READY := "It's done. I have to go back and say so."
const SOMEONE := "The guardian"

## A trouble in the thread, by how it ended: {el} is the element that did it, {said} what they told you.
const TROUBLE := {
	"done": "I helped with {el}. \"{said}\"",
	"lost": "I tried, and it wasn't enough. \"{said}\"",
	"razed": "I brought it down myself. \"{said}\"",
}

## Everything else in the thread: [title, line].
const LOG := {
	"l:nova": ["She taught me the nova", "Once my orb had reached mastery 5."],
	"l:lance": ["She taught me the lance", "Once my orb had reached mastery 5."],
	"l:shield": ["She taught me the shield", "Once my orb had reached mastery 5."],
	"l:element": ["She taught me a second element", "Once the first guardian had fallen."],
	"l:channel": ["She taught me to channel", "Once I came back with my first seal."],
	"tale": ["She told me about her first spell", "I had to ask."],
	"hint": ["She told me about the Sunward Tower", "She thinks the Order will want to meet me."],
	"rune": ["I showed her a rune", "She couldn't read it. She sent me to Brannoc, at the Sunward Tower."],
	"join:sun": ["I joined the Order", "The stairs of the tower are open to me."],
	"left:sun": ["I left the Order", "I gave back my rank and my cloak."],
	"off:sun": ["The Order kept my cloak", "Until my deeds turn back to the light."],
	"on:sun": ["The Order gave me back my cloak", "My deeds had turned back to the light."],
	"rank:sun:1": ["I rose in the Order", "The workshop is open to me now."],
	"rank:sun:2": ["I rose to the top of the Order", "All the tower is open to me now."],
	"gm:sun": ["I was received in the observatory", "They had heard of me up there."],
	"page": ["I brought back the lost page", "From the bottom of the Drowned Archive."],
	"errand": ["The stolen chisels", ""],
	"trial": ["The three seals", "I struck them in the order they lit up."],
	"runes": ["I learned to inscribe runes", "A rune is a shape that magic remembers."],
	"letter": ["A sealed letter", "It speaks of others like me, and of a way past the reeds, south of Saltmarsh."],
	"join:ash": ["I joined the Circle", "The hall of rites is open to me."],
	"left:ash": ["I left the Circle", "They let you go only once."],
	"off:ash": ["The Circle kept my cloak", "They say I have gone soft."],
	"on:ash": ["The Circle gave me back my cloak", "They say I remembered who I am."],
	"rank:ash:1": ["I rose in the Circle", "The sanctum is open to me now."],
	"rank:ash:2": ["I rose to the top of the Circle", "Now they lower their eyes when I pass."],
	"gm:ash": ["I was received in the sanctum", "They had heard whispers about me."],
	"nit:free": ["I spoke up for him", "The guard let him go."],
	"nit:held": ["I kept quiet", "The guard took him to the barracks for the night."],
	"nit:accused": ["I said it was him", "The guard took him away. It wasn't him."],
	"nit:freed": ["I got him out of the barracks", "The sergeant sent him home that same night."],
	"vouch": ["I spoke up for Nit", "The boy went home, and I was left with the job of finding what was really behind it."],
	"throw": ["He taught me to throw", "I was doing it from the shoulder, it seems."],
	"breath": ["He taught me to hold and to let go", "Mostly to let go."],
	"stand": ["He taught me to stand", "With my feet, not with my arm."],
	"past": ["He taught me to look past what I hit", "To what is behind it."],
	"ground": ["She taught me to choose my ground", "First the place, and then the breath."],
	"four:lamplighter": ["The lamps lit by themselves", "All of them at once, and he hadn't left his chair."],
	"four:master": ["The lamps answered the bell", "The tower saw in what order. I was asked to tell nobody."],
	"four:warlock": ["The Circle had been waiting for it", "Four strokes of a bell. They won't say why."],
	"nit:glass": ["He works for Ilvo now", "He turns the pipe until the lamps need lighting."],
	"nit:sweeps": ["He sweeps the foundry now", "He doesn't look up when I come in."],
	"mill": ["I found her under the mill", "She was pumping for her life, and couldn't stop."],
	"seal:asked": ["She broke her own seal for me", "I had only asked."],
	"seal:me": ["The seal I broke", "She found it on the ground. She said so in front of everyone."],
	"hush:truth": ["I told the whole truth", "In front of the whole quarter. There is a fine for every name on the paper."],
	"hush:osanna": ["I gave one name", "Hers. Everybody heard me, and nobody said a word."],
	"hush:fix": ["I said a pipe had burst", "And the Wheel paid for a new one. Everyone in that yard knew it wasn't true."],
	"wedges": ["We wetted his wedges", "Two buckets and five wedges, and the whole rock came down in one piece."],
	"fetched": ["He came out after me", "Thora wanted to know why I was shutting the mouths. So did he."],
	"stamp": ["The stamp on the collar", "The pipe had been cut with a tool from the workshops. The avenue was opened, and I went through first."],
}
## The chisels, step by step.
const ERRAND := {
	"asked": "The quarry bandits have them. No chisels, no rune.",
	"found": "I have them. They're wanted back at the tower.",
	"done": "I took them back to the tower.",
}

## What someone has taught you, for the top of the page: noted thing -> its name (or a form's).
const TAUGHT := {"l:nova": "Nova", "l:lance": "Lance", "l:shield": "Shield", "l:channel": "Channel", "l:element": "a second element", "runes": "runes", "throw": "to throw", "breath": "to hold and let go", "stand": "to stand firm", "past": "to look past what you hit", "ground": "to choose your ground"}

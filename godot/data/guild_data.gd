class_name GuildData
## The guild of light (v0.66): the Sunward Order, in its tower on the Sunward Rise, north of Stormcrag. Its people, who
## may join, how far up the tower each rank goes, and what they say. Art from the Cartographer v937 (the tower, outside
## and its four floors: tools/carto/tower.cjs) and v927+ (its people: tools/carto/people.cjs ... guild).

const ID := "sun"
const NAME := "The Sunward Order"
## Where the tower stands: the zone and its site in the zone's layout (compose.py's 'sites').
const ZONE := "rise"
const SITE := "tower"
## Light karma counts here (SIGN 1; the Circle of Ash, AshData, counts dark karma).
const SIGN := 1
## The sprite ending for its cloaks ("-order1" to "-order3", Cartographer v938).
const CLOAK_ID := "order"
## Karma needed to be taken in (KarmaData's "Bright"). Below this the doorkeeper welcomes you to the hall, no further.
const JOIN_AT := 20.0
## Karma under which the doorkeeper is cold with you (KarmaData's "Shadowed").
const COLD_AT := -20.0

## The ranks: the highest floor each opens (0 the hall, 1 the study, 2 the workshop, 3 the observatory), and what it
## takes to reach it: contracts done and karma (v0.66.1; to raise as the world grows and has more work).
const RANKS := [
	{"name": "Apprentice", "floor": 1, "contracts": 0, "karma": 20.0},
	{"name": "Brother or Sister", "floor": 2, "contracts": 2, "karma": 35.0},
	{"name": "Master", "floor": 3, "contracts": 3, "karma": 60.0},
]
## Who takes you in, and who greets a new Master the first time.
const PORTER := "porter"
const GM := "grandmaster"
## Who gives the Order's contracts (WorldData.QUESTS with "contract": true and this giver).
const GIVER := "master"
## Karma for each contract done (helping people), on top of its experience.
const CONTRACT_KARMA := 2.0
## The great beast's pack on the Rise (c_pack): where (one of the Rise's clearings), who, its level over the zone's top.
const PACK_AT := 1
const PACK := ["stormsentry", "hawk", "hawk", "hawk"]
const PACK_LVL := 1
## The lost page (c_page): where it lies on the Drowned Archive's lower floor, on the south high shelf, and how near you pick it up.
const PAGE_AT := [1484, 2230]
const PAGE_NEAR := 46.0
## While c_rope is taken, a camp's chief always yields when beaten (you can't hold a blow; this is the chance).
const ROPE_CHIEF_YIELD := 1.0

## Who lives in the tower (the ids are their spots in the Cartographer's layout).
const PEOPLE := ["porter", "healer", "archivist", "master", "apprentice", "apprentice2", "artificer", "grandmaster", "astronomer", "guardian"]

## The doorkeeper.
const PORTER_OPEN := "Welcome to the Sunward Tower. The hall is open to anyone who comes in peace. The floors above belong to the Order, and the Order takes only those whose deeds lean toward the light."
const PORTER_ASK := "Word of your deeds climbed the hill before you did. The Order would have you, if you will have it. Will you join the Sunward Order?"
const PORTER_COLD := "Your shadow came in before you. Say what you need, and go."
const PORTER_BACK := "Welcome back, {rank}. The stairs are yours."
const JOIN := "Join the Order"
const NOT_YET := "Not yet"
const JOINED := "You joined the Sunward Order as an Apprentice. The study, upstairs, is open to you."

## Master Edric and the contracts.
const WORK := "The Order is more than a tower. Out there, people need what we can do. Here is work, if you want it."
const WORK_NONE := "There is no more work for now. The world will bring us more soon enough."
const WORK_DONE := "Well done. The Order will remember it."
const WORK_FAIL := "You were asked to bring them alive. This one won't count."
const PAGE_FOUND := "You found Thessaly's page. Take it back to Master Edric."
const PAGE := "Thessaly's page"
const NOT_MEMBER := "Contracts are for the Order. Speak to the doorkeeper downstairs first."

## Rising in rank.
const RANK_UP := "The Order has watched you work. From today you are a {rank}. The workshop, upstairs, is open to you."
const RANK_MASTER := "From today you are a Master of the Order. The Grand Master waits for you in the observatory."
const GM_FIRST := "So you are the one they talk about. Light is not a gift, Master. It is work, and you have done it."

## The cloak, taken while your karma has fallen below the Order's (JOIN_AT), given back when it rises again.
const CLOAK_TAKEN := "Your deeds have turned away from the light. Leave the cloak here until they turn back."
const CLOAK_BACK := "The Order gives you back your cloak."
## The Mirror page: wear the cloak or not.
const CLOAK := "The Order's cloak"
const WEAR := "Wear it"
const WEAR_NOT := "Leave it off"
const CLOAK_KEPT := "The Order keeps it while your karma is below +20."

## One guild at a time: what each says to a member of the other, and leaving your own.
const OTHER := "You wear the Circle's colours. The Order won't have you while you do. Leave them first, for good."
const LEAVE := "Leave the Order"
const LEAVE_ASK := "You may leave the Order, if you must. You will give back your rank and your cloak. Are you sure?"
const LEAVE_YES := "Yes, I'm leaving"
const LEFT := "You left the Sunward Order."

## Climbing higher than you may.
const STAIRS_SHUT := "The doorkeeper bars the stairs: the floors above belong to the Order."
const STAIRS_RANK := "The higher floors are for those of higher rank in the Order."

## Old Maren, once your karma is bright enough: where the tower is (said once).
const MAREN_HINT := "You lean toward the light, child, and people have noticed. North of Stormcrag, up the old paved road, stands the Sunward Tower. Its Order will want to meet you."
const MAREN_THANKS := "I'll go and see"

## What the others say (one line each for now; their work for you comes with the contracts).
const LINES := {
	"healer": "Sit a moment if you are hurt. Light mends what it touches.",
	"archivist": "Every spell the Order ever wrote down is somewhere on these shelves. Most of them are even in order.",
	"master": "Magic is learned by using it. I only show you where to point it.",
	"apprentice": "Are you new too? The Master makes us practise the ball until our hands shake.",
	"apprentice2": "Don't touch the targets. Pim set one on fire last week.",
	"artificer": "Careful where you step. Half of what's on these tables is unfinished, and the other half is unfinished and dangerous.",
	"grandmaster": "From up here you can see the whole valley. One day a town will stand beside this hill. Until then, the tower keeps watch.",
	"astronomer": "The stars don't move for anyone. That's what I like about them.",
	"guardian": "The Order keeps the roads as safe as it can. Someone has to.",
}

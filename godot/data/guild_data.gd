class_name GuildData
## The guild of light (v0.66): the Sunward Order, in its tower on the Sunward Rise, north of Stormcrag. Its people, who
## may join, how far up the tower each rank goes, and what they say. Art from the Cartographer v937 (the tower, outside
## and its four floors: tools/carto/tower.cjs) and v927+ (its people: tools/carto/people.cjs ... guild).

const ID := "sun"
const NAME := "The Sunward Order"
## Where the tower stands: the zone and its site in the zone's layout (compose.py's 'sites').
const ZONE := "rise"
const SITE := "tower"
## Karma needed to be taken in (KarmaData's "Bright"). Below this the doorkeeper welcomes you to the hall, no further.
const JOIN_AT := 20.0
## Karma under which the doorkeeper is cold with you (KarmaData's "Shadowed").
const COLD_AT := -20.0

## The ranks, and the highest floor each opens (0 the hall, 1 the study, 2 the workshop, 3 the observatory).
## Only the first is given in v0.66; contracts raise you in v0.66.1.
const RANKS := [
	{"name": "Apprentice", "floor": 1},
	{"name": "Brother or Sister", "floor": 2},
	{"name": "Master", "floor": 3},
]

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

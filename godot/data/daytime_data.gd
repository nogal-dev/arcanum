class_name DaytimeData
## Day and night (v0.172, docs/tiempo.md): how long each part lasts, what light it has, who stays up, what sleeps and what comes out.
## How it works is in core/daytime.gd (the clock and the light), world/bedtime.gd (people) and world/nightlife.gd (creatures).

## Seconds of play. A day goes from one sunrise to the next: dawn, day, dusk, night.
const DAY := 2400.0
const DAWN := 180.0           # dawn is over
const DUSK := 1260.0          # the light begins to go
const NIGHT := 1440.0         # it is night, until the end
const MORNING := 200.0        # when a new game begins, and when a quest's night is over
const MIDNIGHT := 1920.0      # what a quest's night puts the clock at

## Where there is a sky.
const OPEN := ["hub", "cinder", "marsh", "crag", "quarry", "rime", "rise", "gallows", "capgate", "workshops"]

## What the sky does to every colour: [second of the day, colour].
const SKY := [[0.0, "#5d6a9c"], [60.0, "#a88fa8"], [120.0, "#f2cdb4"], [190.0, "#ffffff"], [1240.0, "#ffffff"], [1310.0, "#ffd9ac"], [1370.0, "#d08f8c"], [1440.0, "#6b6796"],
	[1530.0, "#424f80"], [2280.0, "#424f80"], [2400.0, "#5d6a9c"]]
## The lamps and windows: [second, how much they shine].
const GLOW := [[0.0, 1.0], [90.0, .45], [170.0, 0.0], [1270.0, 0.0], [1370.0, .6], [1470.0, 1.0], [2400.0, 1.0]]
## What you see round you at night without any light: [how far, how strong, its colour].
const YOURS := [540.0, .44, "#c6cff0"]

const TORCH := [240.0, .55, "#ffb060"]
const WINDOW := [135.0, .5, "#ffcf86"]
const DOOR := [160.0, .5, "#ffcf86"]
const LAMP := [290.0, .75, "#ffc27a"]
const LAVA := [330.0, .7, "#ff7a34"]
const FIRE := [300.0, 1.0, "#ffa050"]
const ROOM := [420.0, .7, "#ffd9a0"]
## Rimewater's heart, down in the ice.
const HEART := [620.0, .55, "#7fd0ff"]
const BEACON := [900.0, .9]

## Torches and windows drawn in the maps: tools of the Cartographer's own places.
const TORCHES := {"hub": [[216, 1056], [624, 1104], [1056, 1104], [1776, 1104], [2208, 1104], [2616, 1152], [1368, 216], [1320, 624], [1320, 1080], [1608, 1032], [1272, 1320], [1608, 1320]],
	"marsh": [[3283, 2051], [4112, 2706], [4467, 3331], [4884, 3776], [5175, 4106], [5815, 4188], [6284, 4146], [6903, 4441], [7024, 4992]]}
const WINDOWS := {"hub": [[792, 96], [456, 144], [936, 192], [1848, 480], [2088, 480], [1128, 672], [1176, 672], [2568, 768], [936, 864], [984, 864], [2088, 1056], [888, 1392], [312, 1488], [2184, 1536], [1320, 1584], [1752, 1584], [888, 1680], [312, 1776], [1416, 1776], [1656, 1776], [696, 2016], [600, 2160], [648, 2160], [720, 216], [576, 264], [1008, 264], [1248, 600], [1728, 648], [2208, 648], [1056, 744], [1056, 792], [1728, 888], [2208, 888], [2496, 888], [2496, 936], [2256, 1416], [1392, 1464], [2256, 1464], [1056, 1512], [1392, 1512], [2448, 1512], [1056, 1560], [144, 1608], [2112, 1608], [144, 1656], [1248, 1656], [1824, 1656], [1248, 1704], [1824, 1704], [480, 1992], [480, 2040], [768, 2088]]}
## Houses with nobody in them (under the ash, under water): no windows there.
const DARK_HOUSES := ["cinder"]

# ---------------------------------------------------------------- waiting

const HOURS := [["Sunrise", 60.0], ["Midday", 720.0], ["Sunset", 1290.0], ["Midnight", 1920.0]]
const RUSH := 4.0             # seconds it takes the sky to go by
const NEAR := 72.0
const WAIT := "Press {key} to wait by the fire"      # (the Lit Lamp's)
const INN := "Press {key} to wait at the inn"
const INN_AT := [1656, 1420]
const ASK := "Wait until"
const NOT_NOW := "Not now"
const IN_FIGHT := "Not with something after you."
const IN_QUEST := "Not in the middle of this."
const BROKEN := "Something has found you."
const HINT := "At night people go home and shut their doors. By a fire or in a bed you can wait for the morning."

# ---------------------------------------------------------------- people

const SHUT := "Shut until morning."
## They go in one after another as the light goes, and come out the same way.
const IN_FROM := 1330.0
const IN_OVER := 150.0
const OUT_FROM := 40.0
const OUT_OVER := 110.0
const WALK := 74.0
const HOUSE := 560.0          # farther than this from any door, they only leave while you aren't looking
## Who stays up, by place. In a village, whoever keeps watch and whoever can't sleep. In a city, a few places are open.
const UP := {
	"hub": ["harl", "driver_hub"],
	"cinder": ["odger", "aldous", "driver_cinder"],
	"marsh": ["halla", "abel", "lisle", "driver_marsh"],
	"crag": ["dagny", "driver_crag"],
	"quarry": ["rook", "roald", "driver_quarry"],
	"rime": ["leif", "eskil", "driver_rime"],
	"capgate": ["gate_sergeant", "tguard_n", "tguard_s", "innkeep", "lamplighter", "town_baker", "herbalist", "urchin", "lamp_ash", "carter"],
	"workshops": ["wguard", "gate_sergeant", "canteen_cook"],
}
## Only there at night.
const NIGHTLY := ["fence"]
## What they say as you go by, once a night.
const SAYS := {
	"harl": "Gate's open. I only look at what comes in.",
	"odger": "The springs are louder at night. No, they aren't. It's the rest that shuts up.",
	"aldous": "Sixty years without a sky. I'm not going to waste one sleeping.",
	"halla": "I work at night. You know what at.",
	"abel": "Somebody has to stay awake up here. That's the whole trade.",
	"dagny": "At my age you don't sleep. You wait for it to be a decent hour.",
	"roald": "MY TURN TO WATCH! ... Sorry. My turn to watch.",
	"leif": "I count them at night. With the lamp behind, you see them better.",
	"eskil": "I'll go in a minute. That's what I tell her every night.",
	"innkeep": "We don't shut. Somebody always arrives.",
	"town_baker": "Bread for the morning is made now. If you want it hot, this is the hour.",
	"herbalist": "People fall ill at night. So I'm open at night, and I sleep when I can.",
	"lamplighter": "I go round twice. The second time is to be sure.",
	"urchin": "Me? I'm going home. In a bit.",
	"canteen_cook": "The foundry's late shift eats at this hour. Sit down, if you find room.",
	"fence": "Lovely night. Nobody about.",
}
## Whose each house of the capital is, besides those of HomeData.WHO: shut while they sleep.
const KEEPS := {"smith": "town_smith", "shop": "grocer", "hall": "weigher", "baths": "bath_keeper",
	"wire": "wiredrawer", "rueda": "wheel_master", "dyers": "dyer", "tanner": "tanner", "tools": "toolseller"}
## Big buildings whose gate shuts at night.
const HALLS := ["foundry", "glass", "proof"]

# ---------------------------------------------------------------- creatures

## They sleep where they live as soon as it is dark. Whatever is made of ice, mist or stone doesn't.
const SLEEPS := ["hawk", "imp", "emberlancer", "tide", "lurker"]
const HEARS := 95.0           # nearer than this, one that sleeps wakes
const HEARS_RUN := 210.0      # if you run
const HEARS_SPELL := 330.0    # where a loud spell lands
## What comes out at night besides, by place (the lone ones, in NightFoeData): [kind, ...], how many together (or [fewest, most]), and one pack for each so many of the day's.
const NIGHT_OUT := {
	"cinder": [["cinderling", "devil"], 3, 4],
	"marsh": [["wisp", "archer"], 3, 4],
	"crag": [["windweasel"], [1, 3], 3],
	"quarry": [["quaker", "pebble"], 2, 4],
	"rime": [["wisp", "rimeling"], 3, 3],
	"rise": [["shaman", "devil"], 2, 3],
	"gallows": [["wisp", "shaman"], 3, 3],
}
const AWAY := [520.0, 760.0]  # how far from a day's pack they come out
const CLEAR := 620.0          # and how far from people, ways out and fields, at least
const UNSEEN := 900.0         # they come and go farther than this from you

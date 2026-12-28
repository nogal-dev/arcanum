class_name WaterFoeData
## The creatures of the water (v0.166, docs/criaturas-nuevas.md): how big each is, how it goes, and how long before each blow you see it coming.
## Health and base damage are in WorldData; here every blow does exactly that damage, or the share of it said in HARM.

## How big they are drawn, by the Cartographer's own measure, and how much ground they need under them, in units.
const SCALE := {"inkling": 1.0, "paperfrog": 1.0, "penfish": 1.3, "scrollsnake": 1.5, "octoreader": 1.4, "inkcrab": 1.7, "droplet": 1.0, "eelstrike": 1.8, "jelly": 1.6}
const FEET := {"inkling": 11.0, "paperfrog": 12.0, "penfish": 13.0, "scrollsnake": 16.0, "octoreader": 22.0, "inkcrab": 32.0, "droplet": 11.0, "eelstrike": 17.0, "jelly": 22.0}
const ELITE := 1.3
## How far they reach, for what is written round them, at the size they were drawn.
const OUT := {"inkling": 15.0, "paperfrog": 20.0, "penfish": 20.0, "scrollsnake": 24.0, "octoreader": 25.0, "inkcrab": 29.0, "droplet": 13.0, "eelstrike": 24.0, "jelly": 25.0}
## Units a second. Slow: any quicker, their feet would slide. (Those of the browser's time keep their old speed in WorldData.)
const PACE := {"inkling": 58.0, "paperfrog": 46.0, "penfish": 80.0, "scrollsnake": 58.0, "octoreader": 36.0, "inkcrab": 34.0, "droplet": 46.0, "eelstrike": 88.0, "jelly": 40.0}
## Those that never leave the water, and how deep it has to be for them, in each place's own levels.
const FISH := ["penfish", "eelstrike", "jelly"]
const NEEDS := {"archive": .15, "marsh": .07, "cave": .03}

## What each movement of theirs strikes with: the line in front of it (len, from its middle, and half its width) or the ring round it, and for
## how long before it lands it has stopped turning with you; late: how long its wave takes to get to you. Those that throw say how fast it goes.
const BLOW := {
	"inkling:pinch": {"len": 36.0, "w": 11.0, "fixed": .31},
	"penfish:lunge": {"len": 92.0, "w": 10.0, "fixed": .35},
	"scrollsnake:strike": {"len": 72.0, "w": 12.0, "fixed": .32},
	"eelstrike:lunge": {"len": 100.0, "w": 17.0, "fixed": .35},
	"inkcrab:pinch": {"len": 72.0, "w": 19.0, "fixed": .42},
	"octoreader:cast": {"r": 170.0, "late": .18},
	"jelly:sting": {"r": 56.0},
	"paperfrog:spit": {"speed": 270.0},
	"inkcrab:flick": {"speed": 290.0},
	"droplet:spit": {"speed": 270.0},
}
## The hermit of the ink tank: its ink does this share of what its claw does (18 and 11).
const HARM := {"inkcrab:flick": .61}
const NEAR_CLAW := 84.0        # this near it uses the claw

## The little hermit, the first time it is hurt, hides: nothing reaches it for this long.
const SHUT := 1.5
const HIDES := 2.4             # how much quicker than drawn it goes in
## The snake: this near it coils up, and this far it gives up waiting and slithers off; and how much quicker than drawn it does so.
const COILS := 112.0
const LEAVES := 190.0
const WAITS := 2.2             # or this long, with you out of its reach
const QUICK := {"coil": 1.5, "recoil": 1.35, "leave": 1.7, "settle": 1.6}
const WORD := "Tock"

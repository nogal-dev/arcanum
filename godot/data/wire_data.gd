class_name WireData
## The wire house and its commission, the lance's (docs/capital-trefileria.md): three plates pierced in one shot, so that a
## copper wire can go straight through them. Places are in squares (48 units) of the workshops' zone and match
## tools/carto/workshops.py.

const T := 48.0
const QUEST := "wire"

const HOUSE := [95.0, 88.0, 20.0, 4.0]
const FORGE := [104.0, 88.0, 106.0, 90.0]
const FLOOR := [99.05, 88.1, 114.8, 91.87]      # where the carts may go: past the boards
const BOARDS := [97.75, 88.3, 98.95, 91.75]     # the boards you shoot from
## The brass ring you shoot through slides along the edge of the boards.
const RING := {"x": 98.72, "from": 88.75, "to": 91.4, "first": 90.1}
const RING_PUSH := 74.0
const CART := 44.0                               # a cart's side, in units
const PUSH := 82.0
const YORRE := [102.1, 88.75]

## How far off the string a plate may be, and by what your lance is taken for the ring's: how near you are, how well you aim.
const TOL := 9.0
const NEAR := 66.0
const AIM := .5
const EDGE := 7.0                                # the forge's bricks stop a lance this close

## The rounds: the bead to ring, and the carts, [size (0 the wide plate, 2 the fine one), x, y, bolted].
const ROUNDS := [
	{"bead": [106.95, 90.9], "carts": [[0, 101.1, 91.2]]},
	{"bead": [109.9, 89.9], "carts": [[1, 100.7, 91.1], [0, 103.0, 91.3]]},
	{"bead": [112.62, 90.15], "carts": [[0, 102.2, 90.9, true], [2, 107.0, 91.3], [1, 109.6, 90.0]]},
]
## Where they wait when there is no work.
const PARKED := [[0, 100.4, 91.35], [1, 101.5, 91.35], [2, 108.6, 91.35]]

## Your lance as it goes through: how wide at first and after each plate.
const WIDE := [21.0, 11.0, 7.0, 4.0]
## The copper's way once the three are pierced, in seconds: its end goes through, hooks on the small wheel, the thick wheel
## empties onto it, the tail of the bar comes after, and it rests.
const PULL := {"through": 2.4, "hook": .5, "wind": 5.6, "tail": 1.5, "rest": 1.7}
const TURNS := [2.2, 8.5]                        # of bar on the thick wheel, and of wire on the small one
## A plate doesn't file the copper down: it squeezes it, and it comes out longer. What does come off is the bar's dark
## skin, in flakes, nearly all at the first plate: how many lie by each in the end.
const FLAKES := [34, 15, 4]
const REACH := 260.0                             # the lance's own (Spells._lance)
const PACE := 1250.0
const SQUEEZE := .17                             # how long each plate holds it
## What pierces steel does it its own way: how far it reaches (against 1), how far off the string a plate may still be, and
## how long the plate stays too hot to touch.
const PIERCE := {
	"water": {"reach": 1.25}, "fire": {"reach": 1.0, "hot": 4.0}, "sand": {"reach": .92, "tol": 14.0}, "lightning": {"reach": .88, "tol": 16.0}, "steel": {"reach": 1.0},
}
## The others, and what becomes of them at the first plate.
const NOT := {"earth": "under", "wind": "drag", "frost": "shatter", "plant": "cling", "steam": "fog"}
const DRAG := 26.0

const NEED := "I pull wire. It isn't a trade for the impatient. What I'm missing is something that goes straight through everything in front of it, and all you have with you is good intentions. The old teacher in your valley shows people a thing she calls a lance. Come back when you can throw one."
const NEED_PIERCE := "A lance, good. Of what? No. It has to go through a finger of steel. Fire goes through steel, if it's narrow enough. So does water, pushed hard. Sand, lightning, steel itself if you know how to ask it. Come back with one of those."
const ASK := "A wire is a bar that has gone through three holes, each one finer than the last. And the three have to look at each other. If one is off by a hair, the wire comes out like a pig's tail. I drill them one at a time, and in thirty years they have never once lined up. But if something made all three in one go..."
const TAKE := "I'll do it in one go"
const HOW := "What do I have to do?"
const TOLD := "Slide the brass ring along the boards: your lance comes out through there, and a string shows you where it's going. Put the carts on the string. Each has a funnel with a plate at the bottom. What goes in wide is squeezed, comes out thinner, and flies on with more strength, like water when you put your thumb over the pipe. So, the wide plate first, then the middling one, then the fine one. If it gets to the end, it rings the bead."
const WORKING := "The ring, the string, the carts. Wide first, fine last. And mind the forge, it isn't moving for anybody."
const AGAIN := "Put the carts back where they were"
const DONE_ASK := "Listen to that. Not a scrape. Thirty years drilling holes, and today is the first time a wire has come out of this house straight. {mark} I'll run a length of it over the canal: the boatmen have been shouting across for their lunch since before I was born. Now come here. You throw it at things. Don't. Throw it at what is behind them."
const LEARN := "Learn from Yorre (lance mastery, +{xp} experience)"
const LEARNED := "Yorre taught you to look past what you hit: your lance has grown."
const AFTER := ["The basket goes over eleven times a day. Nobody has shouted since. I almost miss it.", "I kept your three plates. I polish them on Sundays.", "A reel of that wire is yours, when you need it. Copper remembers what made it."]
const PRACTISE := "I'd like to shoot again"
const COLD := "I know who you are. I'm not standing in front of anything you throw."
## What your lance left in the plates.
const MARK := {
	"water": "Cold holes, polished like a river stone.", "fire": "Look at the blue round the edges, like a pigeon's neck.", "sand": "Soft as old glass, the edges.",
	"lightning": "And a little star burnt round each one.", "steel": "I can't even find where you cut. It's as if the plate had wanted the hole.",
}

const BARKS := {
	"start": ["One plate to begin with. Get it on the string!"], "good": ["Through! Did you hear that bead?"], "done": ["All three! Quick, the copper!"],
	"ring": ["From the boards! Through the ring!"], "short": ["It ran out of breath. Closer together!", "Too far for it! Put them closer."], "side": ["You hit the iron, not the funnel! Put it on the string."],
	"small": ["Too fine for something that fat! The wide one goes first."], "forge": ["My forge! Go round it, not through it!"], "missed": ["That one never went through the plate."],
	"earth": ["It came up from underneath! Under isn't through."], "wind": ["It only dragged it. Air doesn't bite steel."], "frost": ["An icicle against a finger of steel. No."],
	"plant": ["It's holding on to it. It isn't going through."], "steam": ["Now it's wet. And warm. But it's whole."],
	"round": ["Two now. I've put them wherever they fell, so look at them first.", "All three. The wide one is bolted to the floor, that one won't come to you. You go to it."],
	"back": ["There. Where they were."], "practise": ["As much as you like. I'll cut new plates."],
}
const HOT := "It's still red hot."
const RING_SAY := "Press {key} to slide the ring"

const NOW := {
	"on": "In the wire house, put the carts on the string and send your lance through every plate in one shot.",
	"ready": "The three plates are pierced, and the copper runs straight. Talk to Yorre in the wire house.",
}

## The wire over the canal, from the house to the other bank, and the basket that goes along it.
const CABLE := [[104.6, 92.02], [100.72, 102.85]]
const BASKET := {"go": 7.5, "wait": 4.0}

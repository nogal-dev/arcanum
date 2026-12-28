class_name CoachData
## Rusk's coaches (v0.169, docs/aventureros.md): for money, from one stop to any other place with a stop where you have already been. The game
## is world/coach.gd. Places in game units; turn: which way the horses look, in degrees (0: north).

const STOPS := {
	"capgate": {"who": "carter", "at": [2040, 4350]},      # the coach yard, where Rusk himself stands (his coach is in the map)
	"hub": {"who": "driver_hub", "at": [1880, 1390]},      # (the coach by the inn has always been there)
	"quarry": {"who": "driver_quarry", "at": [7156, 4714], "coach": [7232, 4763], "turn": 20},
	"marsh": {"who": "driver_marsh", "at": [4908, 1396], "coach": [4876, 1312], "turn": 82},
	"cinder": {"who": "driver_cinder", "at": [2250, 2934], "coach": [2198, 3008], "turn": 112},
	"crag": {"who": "driver_crag", "at": [4185, 9368], "coach": [4146, 9287], "turn": 77},
	"rime": {"who": "driver_rime", "at": [9166, 3062], "coach": [9146, 2974], "turn": 90},
}
## By how many roads away it is (Karma.roads), the last for anything farther.
const PRICE := [10, 10, 15, 20]
const SIZE := [100.0, 250.0]      # of the coach with its horses, for walking round it

const ASK := "Where do you go?"
const SAY := {
	"carter": "Wherever there's a road, and wherever you've been. I don't take people to places they've only heard of: they cry the whole way.",
	"": ["One of Rusk's. Same price for everybody, and the same bench.", "The horses know the way. I'm here for the shouting.", "Get in if you're getting in. They don't like standing."],
}
const WHERE := "Where to? You've {c}."
const LINE := "{name} · {c}"
const NOWHERE := "You haven't been anywhere else we stop. Walk there once, and next time I'll take you."
const NO_MONEY := "That isn't enough, I'm afraid."
const PARCEL := "Not with that on your back. The last one broke at the first ford, and they said it was my driving."
const DOWN := "There's somebody of yours on the ground over there. Go and see to that."
const FIGHT := "With that behind you? They'd bolt."
const BUSY := "Finish what you're in the middle of. I'm not going anywhere."
const ARRIVED := "{name}. Mind the step."
const NOT_NOW := "Not now"

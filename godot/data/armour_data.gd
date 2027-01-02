class_name ArmourData
## What each element's armour does (v0.224, docs/armaduras.md): you dress in your element, until you take it off or your mana runs out.
## Damage is a share of a normal hit. Distances in the world's units, times in seconds. `stop`: to whoever strikes you; `does`: what it does by itself once complete, and `says` how the book calls it.

const SQ := 48.0
const HIT := 1.0            # (a normal hit, from this form's own base)
const WHOLE := 6.0          # (this long on, it is complete)
const OFF := 2.0            # (its cooldown when you take it off, and when it breaks)
const BROKEN := 10.0
const COST := .06           # (each second, of all your mana: it lasts as long at any level; the owner, 2 January 2027, docs/mana.md)
const DEAR := 2.0 / 3       # (what makes it cheaper never takes off more than a third)
const LEAST := .3           # (it can't be taken off sooner)
const NEAR := 70.0          # (a blow from this near, past your shapes, is from close up)
const FAR := 9 * SQ         # (Seeking: how far whoever throws is answered)
const DRESS := .6           # (how long it takes to cover you, and to go)
const UNDRESS := .6
const TEACHES := .3         # (mastery a second, in a fight)
const STOPS := "Whoever strikes you"
const COSTS := "Mana each second"
const LIFE := "Health each second"
const FULL := "Complete at"

## What the masteries are worth.
const SOON := 4.0
const THRIFT := .25
const TOUGH := .25
const SPITE := .25
const TROPHY := 10.0
const TROPHY_FAR := 5 * SQ
const KEEPS := 5.0
const SKIN := .2
const QUICK := .15
const BREATH := 1.5
const BREATH_R := 3 * SQ
const BREATH_CD := 5.0

## The runes: how much farther what it does by itself gets (Seeking); how near your aim whoever wears it must be (Distance); how long it comes back for (Resonance); how often it leaves a patch (Trail); from how far (Step).
const WIDER := 1.5
const AIM := 90.0
const ECHO := 4.0
const TRAIL_EVERY := 2.0
const STEP := 6 * SQ

const KINDS := {
	"fire": {"stop": .4, "near": 5 * SQ, "gives": .02, "most": 4,
		"desc": "A mane and a cape of fire. Whoever strikes you burns. Complete, each enemy burning within five squares gives you 2% of your mana a second, up to four of them."},
	"water": {"does": .6, "says": "Its coils", "every": 3.0, "near": 3 * SQ, "holds": 1.0, "takes": .55,
		"desc": "A water serpent swims round you and swallows what they throw: shots cost you no mana. Complete, every three seconds it coils round the nearest and squeezes for a second."},
	"earth": {"does": 1.0, "says": "Your charge", "costs": .5, "pace": .8, "long": .36, "wide": 20.0, "push": 3 * SQ,
		"desc": "A golem's stone. Nothing pushes, throws or stuns you, and each blow costs half. You walk a fifth slower. Complete, your dash is a charge that throws them three squares, and hurts more if they crash."},
	"wind": {"pace": 1.2, "turns": 46.0, "v": 420.0,
		"desc": "You go a hand above the ground, a fifth faster, and tread on nothing: not puddles, nor brambles, nor fire they leave there. Lava and deep water still stop you. Complete, one shot in two turns aside, and may hit another of them."},
	"lightning": {"does": .7, "says": "Your bolt", "dash": .5, "leaps": 6 * SQ, "wide": 16.0, "gap": 34.0,
		"desc": "Your hair stands on end. Your dash comes back in half the time. Complete, your dash is a bolt: six squares at once, through them, and it strikes each one you cross."},
	"steel": {"does": .3, "says": "Each punch", "plates": 4, "forge": 3.0, "every": .5, "walks": 190.0, "back": 6.0, "rise": 1.1, "near": 7 * SQ,
		"desc": "Four plates. Each one stops a blow, at no mana, and falls; another is forged every three seconds. Complete, an empty suit of armour steps out of a circle and fights at your side, and they go for it."},
	"plant": {"does": .25, "says": "The brambles, each second", "heal": .01, "every": .25, "step": 20.0, "stays": 4.0, "wide": 22.0, "slow": .5,
		"desc": "Bark, and antlers in flower. You heal 1% of your health a second. Complete, brambles grow where you have walked, for four seconds: they hurt, and are crossed at half pace."},
	"frost": {"near": 2 * SQ, "slow": .55, "pace": 1.5, "step": 20.0, "stays": 3.0, "wide": 24.0,
		"desc": "A crown and a mantle of ice. Within two squares of you they go at little more than half pace. Complete, you skate, half as fast again, and they slip where you have been."},
	"sand": {"does": .5, "says": "The claw", "holds": .5, "every": 1.0, "reach": 3 * SQ, "wide": 40.0, "at": .2,
		"desc": "Half of you is a beast of sand. Whoever strikes you from close up is stuck for half a second, arm and all. Complete, each time you cast, a huge claw strikes the same way, once a second at most."},
	"steam": {"stop": .4, "push": 2 * SQ, "every": 4.0, "more": .5,
		"desc": "Skin red hot, and whistling. A jet throws whoever strikes you two squares back. Complete, it whistles every four seconds, and your next spell comes out half as strong again, and half as big again."},
	"light": {"does": .3, "says": "Each feather", "blinds": 1.0, "every": 1.0, "reach": 7 * SQ, "flies": .32,
		"desc": "Wings of light. Whoever strikes you is blind for a second. Complete, each spell you cast throws a feather at the nearest enemy, which leaves a flame at their feet, once a second at most."},
	"dark": {"life": .02, "least": .2, "drinks": .1, "cap": .04,
		"desc": "Your own shadow, on top of you. It costs 2% of your health a second instead of mana. Complete, a tenth of the damage you do comes back to you as health, up to 4% a second."},
}

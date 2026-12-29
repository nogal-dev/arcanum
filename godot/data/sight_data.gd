class_name SightData
## How the outlaws notice you (v0.118, world/sight.gd): with their eyes and their ears, like anybody. Distances in game
## units, times in seconds, angles in radians.

## By day they see this far where they look, and this much to each side; by night, whatever the light falls on, however far.
const FAR := 430.0
const FAR_NIGHT := 900.0
const HALF := 1.12
## Within this they notice you in the dark too, in front of them; and behind them, only if you bump into them.
const TOUCH := 74.0
const BUMP := 27.0
## How much light has to fall on you to be seen, and how much for the whole of it.
const LIT := .15
const LIT_FULL := .5
## Hardly anybody looks up: seen from below, only this near (share of the above).
const UP := .42
## A cliff hides who is behind its lip: a level is this many times what their eyes are above the ground.
const LIP := 1.9
## How fast they become sure it is you (a second): near and well lit, far or half in the dark. And how fast they forget.
const SURE := [3.4, .85]
const FORGET := .3
## From this on they doubt: they turn to look, ask who's there, and one of them comes.
const DOUBT := .34
const LOOKS := 1.1            # how long they stare before one of them starts walking
const WAITS := 5.0            # the others keep looking that way this long
const SEARCH := 3.4           # looking about where they thought they saw or heard you
const STUCK := 1.3
const TURN := 5.0
const WALK := .72             # their pace on the way to look, and on their rounds, against running at you
const ROUNDS := .5
const BARK := 2.6             # between one voice and the next

## What they hear, and from how far: you running (every stride), a fall, and a spell where it lands.
const RUNNING := 215.0
const FALL := 190.0
const LOUD := 430.0
const SOFT := 95.0
const LOUD_ONES := ["fire", "lightning", "earth", "steel"]
## The spells that give light enough to be seen by, and how far.
const GLOWS := {"fire": 170.0, "lightning": 190.0, "light": 230.0}
const GLIMMER := 90.0

## Taken from behind, they give up without a fight: how near, and how far round from where they look you have to be.
const BEHIND := 58.0
const BEHIND_ANGLE := 1.75

## The lantern some carry by night: how far it lights ahead and how wide (to each side); and the little it lights round them.
const LANTERN := {"reach": 285.0, "half": 1.05, "strength": 1.0, "round": 62.0, "glow": .5, "c": "#ffc98a"}

## Dragging somebody tied up: how long the rope is, and your pace.
const ROPE := 34.0
const DRAG := .55

const TAKE := "{key}  Take them from behind"
const WATCHED := "Somebody would see it"
const DRAG_THEM := "{key}  Drag them"
const TAKEN := ["Don't. Don't. My hands are up.", "Easy! Easy. I'm not moving.", "... All right. All right, you've got me."]
const WHO := ["Who's there?", "Did you hear that?", "Hey! Who's that?", "What was that?"]
const GOES := ["I'll go and look.", "Stay here. I'm going.", "Wait. I'll see."]
const NOTHING := ["Nothing. Rats.", "Nobody. This place gets on my nerves.", "A stone, falling. Again.", "Nothing here."]
const FOUND := ["They've tied one of ours up! Everybody up!", "Here! Someone's got one of us!"]

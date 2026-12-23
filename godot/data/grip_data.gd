class_name GripData
## Hands on things (v0.88, the owner's rule): nothing moves by bumping into it. By something you can move, the interact
## button takes hold of it: what runs or slides is pushed and pulled, what can be lifted is carried and set down.
## Too big for either: that is what magic and golems are for.

const REACH := 30.0           # how near the spot where you would stand, to take hold
const SPIN_REACH := 44.0      # the same, for a beam you walk round
const LIFT_REACH := 26.0      # how near a rock's edge, to lift it
const GAP := 3.0              # between you and what you push
const STEP_IN := 420.0        # how fast you take your place behind it
const PULLS := .8             # pulling, against pushing
const CARRY := .75            # your pace with something in your arms
const PUT_REACH := 112.0
const KNOCK := 170.0          # a blow that throws you this hard makes you let go

const TAKE := "{key}  Take hold"
const LIFT := "{key}  Pick it up"
const LET_GO := "{key}  Let go"
const PUT := "{key}  Put it down"
const HERE := "{key}  Here"
const FULL := "Your hands are full."

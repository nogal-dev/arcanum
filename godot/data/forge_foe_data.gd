class_name ForgeFoeData
## The five creatures of the Ember Forge (v0.164, docs/criaturas-nuevas.md): how long each thing they do takes. Damage is in WorldData; what is
## worth a share of it says so here.

## The salamander and the drop of slag gather their ball before it leaves (seconds: the pictures of their «spit» up to where it goes).
const LEAD := {"imp": .595, "cinderling": .54}
## From their middle to where it leaves, in units.
const MOUTH := {"imp": 21.6, "cinderling": 14.4}
## How big they are drawn, by the Cartographer's own measure (v0.164.1, the owner's: a golem isn't smaller than a man, nor the mantis), and how
## much ground they need under them, in units. An elite grows as the rest do, but the golem, that would be as big as the Forgemother.
const SCALE := {"flarecaller": 1.2, "emberlancer": 1.55, "forgegolem": 2.1}
const FEET := {"flarecaller": 17.0, "emberlancer": 22.0, "forgegolem": 40.0}
const ELITE := 1.3
const ELITE_GOLEM := 1.12
## How far they reach, for what is written round them, at the size they were drawn.
const OUT := {"imp": 20.0, "cinderling": 14.0, "flarecaller": 20.0, "emberlancer": 22.0, "forgegolem": 28.0}

## The pressure pot: it puts its lid on and turns red (you see the ring), and it blows; water or frost in the last moment, and it only cools.
const BOIL := 1.46
const COOL_REST := 2.6      # until it tries again

## The poker mantis: she aims, turning with you until FIXED before they land; her two spikes do the lance's damage once, not each; and they
## have to grow back before she can do anything at all.
const AIM := 1.07
const FIXED := .6
const GROWS := 2.9

## The anvil golem (seconds; lengths in squares, speeds in squares a second, at its own size).
const THROW := {"back": .9, "rel": 1.7, "late": 1.95, "haul": 2.85, "end": 4.05}
const SPIN := {"turn": .5, "ramp": 1.9, "hold": .45, "stop": .55, "rest": .2, "home": 1.0}
const TURNS := 2
const WARN := .8            # its burst is told this long before
const BURST_AT := 2.5       # just as it reaches its top speed
const TOUCH := .625         # of its damage: a crucible that hits you as it spins, once in each spin
const SHOVE := 300.0
const BURST_R := 170.0      # its ring: past its crucibles, and past where it begins to turn
const BALL_R := 7.0
const THROWS := 2           # so many from afar, and then it comes for you
const NEAR := 150.0         # this near it spins, whatever it was about to do
const CHAIN := .46
const SLACK := .2
const BODY := .52
const APART := .28
const FLYING := 1.1
const RUB_AIR := 4.5
const RUB_STOP := 9.0
const RUB_FLOOR := 15.0
const HURTS := 3.0
const POT_R := .15          # a crucible
## What a drop of the slag burns, of its damage, if you tread on it while it glows.
const DROP := .2

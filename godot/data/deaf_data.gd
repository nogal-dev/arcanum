class_name DeafData
## The Deaf One (v0.171, docs/aventureros.md), the hunt that takes you up to rank C: places and numbers. What is said is in DeafWords; the
## game is world/deaf.gd. Places in squares of 48, distances in game units, times in seconds.

const T := 48.0
## The high step of the quarry, north of the rail: where she goes about, and its middle.
const ARENA := Rect2(118.4, 37.0, 14.8, 24.4)
const MIDDLE := [126.0, 50.0]
## What lived there has left: no pack of creatures from here while the paper is yours.
const EMPTY := Rect2(114, 28, 32, 38)
## Where Brida and Gorm wait for you, and how near you have to be for them to say something.
const MEET := {"brida": [127.4, 59.6], "gorm": [129.2, 60.4]}
const HAIL := 330.0
const BY_THEM := 66.0
## Whoever you have hired keeps away from this much round it.
const APART := 900.0

# ---------------------------------------------------------------- what she feels
## How far off she notices it: your steps, running, a dash, what lands (soft and loud), a stone, Gorm's mace.
const WALK := 300.0
const RUN := 760.0
const DASH := 900.0
const SOFT := 520.0
const LOUD := 1300.0
const STONE := 1500.0
const MACE := 3000.0
const STEP := .28              # one tremor each so many seconds of walking
const FADES := 260.0           # what she has noticed counts so much less each second
const FORGETS := 3.2           # and this long after, she has lost it
const UNDER := 212.0           # how fast she goes under the rock
const PROWL := 74.0            # and with nothing to go to

# ---------------------------------------------------------------- what she does
const BITE_R := 72.0
const BITE_T := 1.05
const BITE := 1.6              # times her damage
const REAR := 165.0            # how far behind her bite she comes out of the rock
const LONG := 318.0            # from nose to tail
const OUT := 2.7               # she stays out this long if she has bitten nothing
const STUCK := 6.5             # and this, with a stone between her teeth
const HELD := 4.6              # and this, with Gorm there
const DIVE := .7
const LUNGE := 250.0
const LUNGE_T := .9
const LUNGE_W := 26.0
const LUNGE_DMG := 1.3
const NOTICES := 300.0         # out, she goes for whoever is this near and doesn't keep still

## How much of a blow gets through: out, with her mouth full, coiled up, on the ground, and once her plates are broken.
const TAKES := {"out": 1.0, "stuck": 1.4, "coil": .05, "down": 1.5}
const BROKEN := 1.15
## Where each part of the fight ends, in parts of her life.
const PARTS := [.66, .33, .08]

## Gorm knocks on the rock if nothing has happened for this long.
const KNOCKS := 8.0

# ---------------------------------------------------------------- Brida's moment: three breaths of gravel
const TAKE_COVER := 2.1        # from the shout to the first
const BREATHS := 3
const EVERY := 1.15
const GRAVEL := 1.5            # times her damage, each of the three
const GRAVEL_R := 640.0
const PLANT := 150.0           # how far from her nose Brida plants her shield
const BEHIND := 48.0           # to each side of her
const BACK := 190.0            # and behind her
const LOADED := 7.0            # seconds on the ground if Brida's blow takes a spell of yours along
const UNLOADED := 3.0

# ---------------------------------------------------------------- Gorm's: she shuts up her plates
const CRACK := .13             # what each spell of yours opens
const CRACKS := {"earth": .26, "steel": .26, "frost": 1.0}
const SPIKE_EVERY := 1.7
const SPIKE_T := .95
const SPIKE_R := 54.0
const SPIKE := 1.2
const HINT := 9.0
const SPLIT := 5.5             # seconds on the ground

# ---------------------------------------------------------------- the stones
const STONES := [[121.0, 42.0], [129.6, 44.0], [124.4, 47.0], [131.0, 51.4], [120.6, 53.6], [126.4, 55.6], [130.2, 57.6]]
const STONE_R := 13.0
const BY_STONE := 46.0
const THROW := 300.0
const FLIES := .55
const IN_RING := 78.0          # a stone this near the bite ends in it

## Their blows, once she is out (about a twentieth of yours), and how often.
const HITS := {"brida": [2.6, 1.5], "gorm": [5.2, 2.1]}
const ARM := 34.0
const FRAIL := .3

const AWAY := 118.0            # let go, how fast she goes
const EAST := [133.6, 48.6]
const SPARED := 2.0            # karma

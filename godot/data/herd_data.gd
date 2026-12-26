class_name HerdData
## "The goats on the rock" (v0.134, docs/zona-ceniza-misiones.md §2): the lava has closed a ring round the rock where the ash gatherers' goats
## were grazing, with Joss on it, and the ring rises. Who does what is in world/herd.gd, the words in HerdWords and world/camp_talk.gd.
## Places are squares of the Cinder Road's map.

const T := 48.0
const QUEST := "herd"
const ZONE := "cinder"
const XP := 320
const SITE := "goatring"      # (its place in CrossData.MORE)

const ROCK := [189.5, 90.5]
## Where each of the six stands; the last is the old one, by the crack where her kid is.
const GOATS := [[187.0, 89.0], [189.4, 88.2], [191.6, 89.4], [188.4, 91.6], [191.0, 91.8], [186.2, 91.0]]
const OLD := 5
const CRACK := [185.7, 92.2]
const JOSS := [190.0, 90.2]
## Where they gather once they are out, and the pen in the camp.
const GATHER := [203.6, 89.4]
const PEN := [73.2, 36.4]
const PEN_HALF := [2.7, 1.9]

## The Forge's old walkway, on the bank, and the way it goes when pushed.
const GANGWAY := [203.6, 83.0]
const LONG := 80.0
const PUSHES := 46.0

const SEES := 760.0          # from here he sees you, and it begins
const CLOCK := 300.0         # seconds until the rock begins to go
const GOES := 13.0           # and this long in going
const RIM := .3              # how much of it has gone by then
const WARN := [150.0, 70.0, 30.0]
const SPEED := 150.0
const EACH := 1.1            # one behind the other
const BALK := 2              # on frost, so many cross and no more
const PUSHED := 105.0        # on glass, while you push
const SINKS := 24.0          # with the kid in your arms, what the ways still last
const SPARE := 6.0           # they don't step onto what is about to go

## With the camp's trust, the kid comes with you this far from the pen.
const FOLLOWS := 1900.0

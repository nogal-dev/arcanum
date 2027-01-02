class_name RimeFoeData
## The two creatures that come out at night in Rimewater (v0.212, docs/criaturas-noche.md): the frost worm and the icicle spider. Times in
## seconds, lengths in units (48 a square). What they do is in world/rime_foes.gd.

# ---------------------------------------------------------------- the frost worm
## It lives under the ice and comes up through a hole of its own, always in another place: bites once, stays out for a moment and goes back in.
const NOTICES := 330.0        # it feels you walk, from this near
const LOSES := 760.0
const UNDER := 150.0          # how fast it goes down there
const WAITS := [1.0, 2.0]     # and how long it stays down, at least and at most
const FROM_YOU := 66.0        # how far from you its hole opens
const APART := .8             # between one coming up and the next
const WARN := .9
const REACH := 74.0           # from the middle of its hole
const WIDE := 13.0
const OUT := 1.3              # out there after biting, when it can be hit
const HOLE := 38.6            # its drawing's middle, from the hole's
const FIRE := 200.0           # never nearer than this to a fire of yours
const GIVES_UP := 5.0         # seconds without being able to come up
const THAW := 2.6             # what is left of it
## Here the snow is over (tools/carto/rime.py, `warm`): it doesn't live farther east, and others come out there.
const SNOW_ENDS := 142.0
const EAST := [["wisp", "rimeling"], 3]

# ---------------------------------------------------------------- the icicle spider
const THREADS := 4            # at once, those it has laid in front of you
const HOME := 3               # those already there, round its tree
const LASTS := 12.0
const GROWS := .6             # a thread holds nobody until it is whole
const LONG := 1.4             # of the drawing, that is 1.8 squares
const HOLDS := 1.0
const DROPS := 190.0          # as near as this and it lets itself fall
const FALLS := .34
const KEEPS := 175.0          # how far from you it likes to be
const WEAVES := 3.4           # seconds between one thread and the next
const SPINS := 1.0
const RUSH := 1.9             # how much faster it comes for whoever is caught
const BITES := .7
const TEETH := 62.0           # how far the bite gets
const JAW := 15.0
const AFTER := 1.0
const NEAR_FREE := 62.0       # it bites whoever comes this near, caught or not

class_name MasterData
## The Abyssal Archivist's fight (v0.94; docs/drowned-archive.md): the monk who stayed below, reading. He wears no armour:
## the water hides him. Positions are in squares; the hall is built by tools/carto/archive.py, whose boxes match these.

const T := 48.0
const AT := [22, 18.6]
const R := 38.0
## Where he swims: the middle of the hall, which every bookcase of the ring looks onto.
const SWIMS := [15.2, 14.8, 13.6, 7.6]

## Out of the water. keep: how near he comes.
const PACE := 66.0
const KEEP := 130.0
const ATTACKS := [{"el": "water", "form": "ball", "cd": 1.4, "range": 360, "keep": KEEP}, {"el": "water", "form": "wave", "cd": 2.8, "range": 420, "keep": KEEP},
	{"el": "water", "form": "lance", "cd": 2.4, "range": 380, "keep": KEEP}, {"el": "water", "form": "nova", "cd": 3.0, "range": 150, "keep": KEEP}]

## Under it, no magic reaches him but lightning, at this share. dive, rise: the water over the floor that takes him in and
## leaves him out.
const DIVE := 1.0
const RISE := .7
const CONDUCTS := .5
const SWIM := 165.0
## What he does from below, by turns: he comes up to send a wave (warn, then up for a while, when he can be hit), or he
## strikes up from under you.
const EVERY := [2.3, 1.7]     # seconds between, calm and furious
const WAVE := {"warn": .95, "up": 1.7, "half": 92.0, "v": 330.0, "far": 980.0, "dmg": 1.5, "push": 235.0, "fan": .5}
const REACH := {"warn": 1.05, "r": 92.0, "dmg": 1.2}
const BREAKS_ICE := 3.0
const ICE_BURST := {"r": 170.0, "warn": .7, "dmg": 1.3, "up": 2.6}

## The two sluices: the wheel, and where he stands to wrench it. With both shut at low water he is stranded.
const SLUICES := [{"wheel": [23.7, 10.9], "stand": [23.6, 13.2]}, {"wheel": [21.2, 26.2], "stand": [21.3, 23.8]}]
const STRANDED := 1.6         # the damage he takes
const CRAWL := 74.0
const WRENCH := 2.6           # seconds to wrench one open
const LETS_GO := .035         # the share of his health that makes him let go; each time, more
const LETS_GO_MORE := 1.7
const DAZED := 1.3
const JAMMED := 11.0

## Below this share of his health he breaks both sluices, and the bookcases in the middle come down and float.
const FURY := .35
const RUSH := 1.9             # how much faster the tide runs from then on
const SMASH := 1.3
const CASES := [[0.0], [2.094], [4.189]]     # where each stands on the ring they will drift round (angle)
const DRIFT := {"at": [22, 18.6], "rx": 5.0, "ry": 2.2, "turn": .26}
const CASE := [4.0, 1.2]
const RAFT := [4.0, 2.6]
const DESK := [23.7, 18.6]

## What the tide brings him, while there are fewer than this.
const BRINGS := 2
const BRINGS_MOST := 8

const WOKE := "He lifts his eyes from the book. He hides in the water: look for him when it goes."
const TIDE_IN := "The water is coming back. Get up on a bookcase!"
const DIVES := "He is under the water. He has to come up to send a wave."
const UNDER := "Under the water"
const CONDUCTED := "The water carries the lightning down to him."
const SLUICE_SHUT := "One sluice is shut. The water still comes by the other."
const BOTH_SHUT := "Both sluices are shut at low water. He is stranded!"
const KEPT_HIGH := "Both sluices are shut, and the water stays up, with him under it."
const STRANDED_WORD := "Stranded"
const GOES := "He crawls to a sluice to wrench it open. Stop him!"
const LET_GO := "He lets go of the wheel."
const OPENED := "He wrenches the sluice open, and jams the wheel."
const JAM_WORD := "Jammed"
const ICE_SAY := "He is breaking the ice from below!"
const FURIOUS := "He breaks the sluices, and the bookcases come down. The tide runs wild!"
const DRAINS := "The water goes down, and does not come back."

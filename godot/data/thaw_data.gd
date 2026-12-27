class_name ThawData
## "The first one" (v0.156, docs/zona-rimewater-misiones.md §2): places, in squares of Rimewater, and numbers. What is said is in ThawWords.

const T := 48.0
const QUEST := "first"
const ZONE := "rime"
const XP := 350
const GOOD := 6                      # karma, and what is said of you, if whoever it is wakes
const WORD_GOOD := 20.0
const WORD_BAD := 12.0
const REST := 40.0                   # seconds after the well before they call you together

## Who it can be, who asks for each, and who they are among the village afterwards.
const WHO := ["solveig", "yrsa", "carter"]
const ASKS := {"solveig": "ilse", "yrsa": "eskil", "carter": "leif"}
const PERSON := {"solveig": "solveig", "yrsa": "yrsa", "carter": "hemming"}

## Where everybody stands: along the way from the well to the wall, handing buckets on, or aside; and round the block when it is out.
const ROW := {"leif": [89.6, 58.6], "ilse": [92.2, 58.2], "anders": [95.0, 57.7], "gro": [98.0, 57.3], "sunniva": [101.0, 56.8], "eskil": [91.4, 54.2]}
const BLOCK := [90.2, 56.2]
const ROUND := {"leif": [88.4, 57.8], "ilse": [91.8, 57.6], "anders": [88.4, 54.6], "gro": [93.4, 55.8], "sunniva": [92.8, 54.2], "eskil": [90.6, 53.8]}
const STANDS := [90.2, 56.4]         # whoever has woken, until you have spoken
const LIVES := {"solveig": [104.6, 60.8], "yrsa": [97.2, 65.0], "hemming": [108.4, 57.2]}
const GRAVE := 5                     # which of Eskil's is no longer empty
const MELTS := 9.0                   # seconds the block takes, and what they say after it
const SPEAKS := 3.6

## Whose hands pass the buckets, by how it was told; seconds between one bucket and the next, and how big a block they can take the weight of
## (times what the body itself takes up in the wall).
const PAIL := {"all": 1.3, "some": 2.0, "late": 2.8}
const HEAVY := {"all": 3.4, "some": 2.9, "late": 2.5}

## How thick the ice is over each, against 1 for the nearest.
const DEEP := {"solveig": 1.0, "carter": 1.5, "yrsa": 2.0}
const LIGHT := 3                     # how many times you can hurt them

## What opens the ice: how wide (units), how fast (a second, or at a blow), and from how near it hurts whoever is inside.
const TOOLS := {"steam": {"r": 100.0, "k": 2.6}, "fire": {"r": 96.0, "k": 5.0, "near": 74.0}, "steel": {"r": 34.0, "k": 16.0, "near": 14.0},
	"lightning": {"r": 116.0, "blow": 1.9, "near": 150.0}, "earth": {"r": 150.0, "blow": 2.4, "near": 185.0}, "water": {"every": .55}}
const BLOWS := .75                   # seconds between two blows
const BURNS := 1.1                   # seconds too close before it burns
const POUR := {"wide": 78.0, "long": 460.0, "k": 1.5, "t": .9}
const WET := 5.0                     # seconds that what you poured stays wet: the beat freezes it again first
const CREEP := .6                    # what the beat puts back at the edges of what is open, against how thick it is there
const BACK := .12                    # and on what was only half melted
const FACE_OPEN := .42
## The old crack beside Solveig, that blows run along.
const CRACK := [[1310, 30], [1270, 160], [1320, 300], [1276, 440], [1325, 610], [1290, 770]]
const CRACK_NEAR := 210.0

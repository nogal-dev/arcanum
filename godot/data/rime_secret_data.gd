class_name RimeSecretData
## Rimewater's secrets (v0.167, docs/zona-rimewater.md): places, in squares of the zone, and numbers. What is said is in RimeSecretWords.

const T := 48.0
const ZONE := "rime"

# A. The glass trees that ring. note: how high it sounds, from 0 to 4; the song goes by TREES' own order in SONG
const TREES := [[100.22, 31.66], [108.83, 23.97], [114.6, 29.7], [109.09, 34.28], [104.0, 35.25]]
const NOTES := [3, 0, 2, 4, 1]
const SONG := [2, 0, 4, 3, 1]
const PITCH := [1.0, 1.125, 1.25, 1.5, 1.667]      # five notes that never sound wrong together
const GLASS := 2.1                    # how high the bell sounds, as glass
const TREE_R := 1.05
const BY_TREE := 80.0
const MELTS := ["fire", "steam"]
const HELD_GAP := .55                 # what is held in the hand strikes again after this
const BIG := [108.4, 28.6]
const BY_BIG := 104.0
const FALLS_FOR := 1.5
const HUMS := 12.0                    # Ilse, each so many seconds, if you are near
const HUM_NEAR := 430.0
const HUM_NOTE := .62
const HUM_HOLDS := 2.0

# B. The glove thief. Her way from the square to the den; each print shows as the beat goes over it
const TRAIL := [[114.6, 59.4], [116, 63.4], [116.4, 67.6], [118, 72], [121.6, 77], [124.4, 81.4], [128.6, 86.4], [130.4, 93], [135.6, 98.4], [141.4, 102.8], [143.6, 109], [149.2, 112.6], [154.8, 112.4], [158.2, 116.8], [161.3, 119.3]]
const STEP := 25.0
const SHOWS := 10.0                   # seconds a print stays
const FADES := 3.0
const DEN := [162.2, 119.9]
const BY_DEN := 74.0
const FOX := [164.4, 118.2]
const FOX_SHY := 170.0
const FOX_BACK := 330.0
const CASH := 35
const PEG := [115.4, 62.2]            # where the village hangs one for her

# C. The giant's pick. The way up: [the foot, the top] of each step of ice; where the water has to land is between the two
const STEPS := [[[12.3, 74.5], [12.3, 72.1]], [[11.4, 70], [9.0, 70]], [[7.2, 70], [5.0, 70.4]]]
const FACE_R := 1.35
const BY_STEP := 62.0
const PUDDLE := 66.0                  # what drips makes a puddle at the foot: the beat catches you in it
const HOLDS := 1.4
const CLIMBS := .55
const POURS := {"water": .5, "steam": .34}
const POUR_HELD := .05
## The ledges you can stand on: x from, x to, y from, y to.
const LEDGES := [[10.5, 14.3, 66.2, 72.9], [6.2, 10.0, 66.2, 72.9], [1.9, 5.8, 66.2, 72.9]]
const HEAD := [2.5, 69.0]
const HAFT := [6.5, 69.9]
const BY_PICK := 140.0

# E. Halvard's savings, under the foot of the wall
const HOARD := [86.2, 82.6]
const HOARD_R := 1.0
const OPENS := {"fire": .36, "steam": .26, "earth": .3, "steel": .3, "lightning": .3}
const OPENS_HELD := .05
const CHIP := .13
const CHIP_EVERY := .4
const CLOSES := .4                    # what each beat gives it back
const SAVED := 80

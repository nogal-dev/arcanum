class_name HiredData
## Whoever you pay to go with you (v0.169, docs/aventureros.md): numbers. What they say is in HiredWords; the game is world/hired.gd.
## Distances in game units, times in seconds.

## What one day of theirs is: time with you, out there. It stops wherever they can't come.
const DAY := 2400.0
const DAYS := [1, 2, 3, 5]
const LATE := 300.0             # they warn you when this much is left

## rank, price a day. hp: how much more than anybody else they bear; frail: how much of a blow gets through. bait: under 1, creatures
## would rather go for them. hit and cd: an ordinary blow (about 5% of what you do) and how often. cost and skill_cd: what they do best,
## in mana (of 100) and in time.
const WHO := {
	"hobb": {"rank": "D", "price": 40, "hp": 2.4, "frail": .5, "bait": .6, "hit": 2.4, "cd": 1.6, "cost": 25.0, "skill_cd": 7.0, "clumsy": .7},
	"lisbet": {"rank": "D", "price": 40, "hp": 1.3, "frail": 1.0, "bait": 1.3, "hit": 3.6, "cd": 2.4, "cost": 12.0, "skill_cd": 3.6, "clumsy": .1},
	"brida": {"rank": "C", "price": 80, "hp": 3.0, "frail": .4, "bait": .55, "hit": 2.6, "cd": 1.5, "cost": 15.0, "skill_cd": 6.0, "clumsy": .5},
	"gorm": {"rank": "C", "price": 80, "hp": 3.2, "frail": .6, "bait": .8, "hit": 5.2, "cd": 2.1, "cost": 25.0, "skill_cd": 8.0, "clumsy": .8},
	"bastian": {"rank": "C", "price": 80, "hp": 1.1, "frail": 1.0, "bait": 1.6, "hit": 1.5, "cd": 2.6, "cost": 20.0, "skill_cd": 40.0, "clumsy": .1},
}
## Brida: how far before you she stands, and what part of an orb's damage she gives back with the spell that has gone by her shield.
const BEFORE := 62.0
const BY_SHIELD := 46.0
const ECHO := .5
## Gorm: what he takes, of all its life, from what is frozen, stunned or cracked; and from a master.
const BREAKS := .15
const BREAKS_BOSS := .02
## Bastian: how far behind he keeps, what he gives you back and from how low; and once a day, on your feet again if he is this near.
const KEEPS := 150.0
const HEALS := .18
const HEALS_UNDER := .8
const RAISES := .35
const RAISES_FROM := 520.0
const MANA := 100.0
const REST := 60.0              # out of a fight, all their mana comes back in this
const IN_FIGHT := .08           # and in one, at this part of that pace

## Hobb: how near he gets, how far his shout reaches and for how long they mind it (a master, this part of it).
const REACH := 40.0
const SHOUT := 270.0
const DARED := 5.0
const DARED_BOSS := .5
## Lisbet: how far she shoots, how near she lets anything come, and how hard her good arrows throw back what is coming for you.
const SHOT := 440.0
const NEAR := 190.0
const KNOCK := 300.0
const STRUCK := 6.0             # what you hit this long ago is still what she shoots at
const WIND_UP := .4

## Nobody goes farther than this from you after anything.
const LEASH := 520.0
## Left behind (a boat, a cart over a chasm, a leap): they find their own way after this long, out of this distance.
const LOST := 520.0
const STUCK := 230.0
const LOST_FOR := 2.5
const FAR := 1500.0

## On the ground they last this long. And if they are finished off with you farther than this, you had left them.
const LASTS := 34.0
const LEFT := 1000.0
## Hurt, they stay at the guild this long, in days of the game; after something they saw you do, this long without wanting to go with you.
const HURT := 1.0
const SOUR := 3.0
## What they see from this far; and from how bad it is on.
const SEES := 900.0
const EVIL := -2.0
## If you leave one to die: karma, what is told, how many days everybody charges double. The second time, the badge.
const KARMA := -8.0
const WORD := 10.0
const DOUBLE := 3.0
const NO_BADGE := 2

const NEAR_TALK := 54.0

## Where Lisbet comes for less: her sister is safe because you said nothing.
const GRATEFUL := .5

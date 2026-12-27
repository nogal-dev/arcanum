class_name PeaksData
## The high mountain (v0.141, docs/zona-stormcrag.md): the drop, the cloud and the gusts. Every number of world/peaks.gd.

## Going over into the drop: seconds until the cloud has you, and until you are on the ledges below it. It hurts as any long fall
## (HeightData.FALL), but leaves you at least this share of your health.
const FALL_T := .8
const LAND_T := .45
const LEFT := .1

## Off an edge with the wind behind: how fast you must go, how strong it must be, how much behind you, and how fast it carries you.
const LEAPS := 380.0
const CARRIES := 90.0
const BEHIND := .6
const FLIES := 640.0

## The gusts: how often one comes down from the nest, how fast it travels, how long it warns and blows.
const EVERY := 12.0
const SPEED := 1500.0
const WARN := 1.6
const BLOW := 1.2
## How fast it carries you off at its strongest, on the lowest ground and for each height more. (From 250 on it throws you over an edge.)
const PUSH := 20.0
const PUSH_MORE := 33.0
## Out of the wind: behind something tall, or at the foot of higher ground, this near.
const LEE := 110.0
const LEE_WALL := [28.0, 62.0]
## With the wind at its strongest, at the top: how much farther a spell goes with it, and how much less against it.
const REACH := .4

## Inside the cloud: how far you see, and how much nearer than elsewhere a creature must be to notice you.
const SEES := 205.0
const NOTICES := .6
## Nobody notices you from this many heights away.
const TOO_HIGH := 4

const WOOD := ["#8d6a42", "#7d5c38", "#99764c", "#86643c"]
const FLAGS := ["#c8503c", "#d9a53c", "#4f8f6a", "#4a78b0", "#d8d2c0"]

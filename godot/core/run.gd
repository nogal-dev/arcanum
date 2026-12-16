extends Node
## What only lives while the game runs and is not a node of its own (part of the browser's W): the mode, the clock,
## notifications, the zone banner and the fade between zones. The player, the zone and (later) creatures and spells
## are nodes under the World.

## 'start' (title), 'play', 'menu' (the book) or 'dead'.
var mode := "start"
## Seconds of play since the game started (W.time).
var time := 0.0
## The grimoire is open: the world is drawn without text or interface (W.quiet).
var quiet := false
## The zone name shown on arrival, and the fade between zones.
var banner := {"name": "", "sub": "", "t": 0.0}
var fade := 0.0

# ---------- notifications ----------
## Notifications sit above the experience bar, two at most: a third pushes the oldest out.
const MAX_TOASTS := 2
var toasts: Array[Dictionary] = []


## Show a notification. The same message twice in a row is merged into one with a count.
func toast(text: String, c := Color("#ecebf7"), quest := "") -> void:
	for t in toasts:
		if t.text == text:
			t.n += 1
			t.t = maxf(t.t, 4.0)
			return
	toasts.append({"text": text, "c": c, "t": 4.0 + minf(3.0, text.length() / 40.0), "n": 1, "quest": quest})
	while toasts.size() > MAX_TOASTS: toasts.pop_front()


func _process(dt: float) -> void:
	for t in toasts: t.t -= dt
	toasts = toasts.filter(func(t): return t.t > 0)
	banner.t = maxf(0.0, banner.t - dt)
	fade = maxf(0.0, fade - dt * 2.5)

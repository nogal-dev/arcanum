class_name Poison
## Poison (v0.176, the first in the game: plant's lance): in doses. Each hurts every second; what stops giving it to them lets it go, a dose a second.
## A creature's: meta "poison" {n, per, t, last, el}. It works on all of them, stone and iron too. Two poisons don't add up: whoever gives more doses counts.

const COLOUR := Color("#b56be0")
const PALE := Color("#f0d8ff")
const DARK := Color("#7c3aa8")


## One more dose, up to `most`; each takes `per` a second.
static func dose(e: Enemy, per: float, most: int) -> void:
	if e.trouble != "" or e.hp <= 0: return
	var p: Dictionary = e.get_meta("poison") if e.has_meta("poison") else {"n": 0, "per": per, "t": 0.0, "last": 0.0}
	if p.n < most: p.n += 1
	p.per = maxf(p.per, per)
	p.last = Run.time
	e.set_meta("poison", p)


static func doses(e: Enemy) -> int: return e.get_meta("poison").n if e.has_meta("poison") else 0


static func update(dt: float) -> void:
	for e: Enemy in Run.E:
		if not e.has_meta("poison"): continue
		var p: Dictionary = e.get_meta("poison")
		p.t += dt
		if e.hp <= 0: e.remove_meta("poison")
		elif p.t >= 1:
			p.t -= 1
			if e.yielded == "": Combat.deal(e, p.per * p.n, Color("#9ad63c") if p.get("spores", false) else COLOUR, true)
			if Run.time - p.last > 1.05: p.n -= 1
			if p.n <= 0: e.remove_meta("poison")


## A drop over them for each dose.
static func draw(fx: OrbFX) -> void:
	for e: Enemy in Run.E:
		if not e.has_meta("poison") or e.hp <= 0 or e.sunk: continue
		var n: int = e.get_meta("poison").n
		if e.get_meta("poison").get("spores", false):
			AuraFX.stains(fx, e, n)
			continue
		for i in n:
			var at := e.position + Vector2((i - (n - 1) / 2.0) * 9, -e.r - 24 + 1.5 * sin(Run.time * 4 + i))
			for q: Array in [[4.2, Color("#2a1038")], [3.0, COLOUR]]:
				fx.disc(at, q[0], q[1])
				fx._plain([at + Vector2(-q[0] * .86, -q[0] * .5), at + Vector2(0, -q[0] * 2.1), at + Vector2(q[0] * .86, -q[0] * .5)], q[1])
			fx.disc(at + Vector2(-1, .2), 1.1, PALE)

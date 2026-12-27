class_name FlowArt
extends Node2D
## How "The flow" looks (v0.133; what happens is in Flow): the lava itself, on a pane over the ground (flow.gdshader); what is at each of
## its three hollows, whole and used; the embers that run ahead of it into the bed it is going to take, which is how you see at a glance
## which way it will go; and the steam where it goes black. Its pieces are the Cartographer's (v0.144.1).

const EMBER := Color(1, .62, .2)
var _mat: ShaderMaterial
var _high: Node2D
var _words: Node2D


static func lay(zone: Zone) -> void:
	var v := FlowArt.new()
	v.name = "Flow"
	v.z_index = -1
	zone.add_child(v)


func _ready() -> void:
	var box: Array = Flow.map().box
	var pane := ColorRect.new()
	pane.name = "Pane"
	pane.position = Vector2(box[0], box[1])
	pane.size = Vector2(box[2], box[3])
	pane.z_as_relative = false
	pane.z_index = -9
	pane.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_mat = ShaderMaterial.new()
	_mat.shader = preload("res://world/flow.gdshader")
	for k in ["main", "side", "way"]: _mat.set_shader_parameter(k + "_map", load("res://assets/cinder/flow-%s.png" % k))
	_mat.set_shader_parameter("squares", pane.size / FlowData.T)
	_mat.set_shader_parameter("bends", Vector3(Flow.map().at[0], Flow.map().at[1], Flow.map().at[2]))
	var pools := PackedVector2Array()
	for q in Flow.map().pools: pools.append((Vector2(q[0], q[1]) - pane.position) / FlowData.T)
	_mat.set_shader_parameter("pools", pools)
	pane.material = _mat
	add_child(pane)
	_high = _layer(7, _draw_high)
	_words = _layer(8, _draw_words)
	_words.visibility_layer = GameWorld.LABELS
	_feed()


func _layer(z: int, f: Callable) -> Node2D:
	var n := Node2D.new()
	n.z_as_relative = false
	n.z_index = z
	n.draw.connect(f)
	add_child(n)
	return n


func _here() -> bool: return get_parent() == Run.zone and Flow.on() and Run.P != null
func _seen(p: Vector2, r := 1300.0) -> bool: return Run.P.position.distance_to(p) < r


func _process(_dt: float) -> void:
	if not _here(): return
	_feed()
	for n in [self, _high, _words]: n.queue_redraw()


## What the shader needs to know, each frame.
func _feed() -> void:
	var w := Flow.w
	var wide := Vector4(FlowData.WIDE[0], 0, 0, 0)
	var n := 0.0
	for i in 3:
		n += Flow.thin(i)
		wide[i + 1] = Flow.wide_with(n)
	var over := PackedVector4Array()
	for i in 4:
		var h = w.threads[i] if i < w.threads.size() else null
		over.append(Vector4(h.from, h.head, Flow.thick(h), h.cold) if h != null else Vector4(0, -9, 0, 0))
	_mat.set_shader_parameter("threads", over)
	_mat.set_shader_parameter("level", w.level)
	_mat.set_shader_parameter("head", w.head)
	_mat.set_shader_parameter("wide", wide)
	_mat.set_shader_parameter("aside", Vector3(w.arms[0].s, w.arms[1].s, w.arms[2].s))
	_mat.set_shader_parameter("fill", Vector4(w.arms[0].fill, w.arms[1].fill, w.arms[2].fill, w.pool))
	_mat.set_shader_parameter("cold", w.cold)
	_mat.set_shader_parameter("cold_side", Vector3(w.arms[0].cold, w.arms[1].cold, w.arms[2].cold))
	(get_node("Pane") as ColorRect).visible = w.head > 0


func _draw() -> void:
	if not _here(): return
	for q in Flow.w.walls: if _seen(Flow.at(q.s)): _wall(q)
	if _seen(Flow.sq(FlowData.BENDS[0].at)): _gate()
	if _seen(Flow.w.block.p) and not Flow.w.block.get("under", false): AshArt.put(self, "block", Flow.w.block.p)
	if _seen(Flow.sq(FlowData.BENDS[2].at)): _crust()
	if Flow.lost("shed") or Flow.w.has("shed_gone"): _ruin()


## A cut block, seen from above, with its shadow to the south-east like everybody's.
## The bed shut across: a bank of earth or sand that grows, or the lava's own skin gone black from side to side.
func _wall(a: Dictionary) -> void:
	if a.k <= .02 or a.el == "block": return
	var p := Flow.at(a.s)
	var u := Flow.along(a.s)
	var side := u.orthogonal()
	var cold: bool = a.el in FlowData.COOL + ["absorb"]
	var tone := Color("#d8b878") if a.el == "sand" else Color("#2a2527") if cold else Color("#7d6248")
	if a.el == "stone": tone = Color("#8a8078")
	if a.el == "steel": tone = Color("#8d99a3").lerp(Color("#e0652a"), clampf(Flow.w.level * 2, 0, 1) if is_same(a, Flow.w.wall) else 0.0)
	bank_on(self, p, side.angle(), a.k, tone)


## A bank across a bed, of whatever it is: k, how much of it there is.
static func bank_on(c: CanvasItem, p: Vector2, turn: float, k: float, tone: Color, size := 1.0) -> void:
	c.draw_set_transform(p + Vector2(5, 7), turn, Vector2(size, 1))
	c.draw_colored_polygon(_bank(k), Color(0, 0, 0, .28))
	c.draw_set_transform(p, turn, Vector2(size, 1))
	c.draw_colored_polygon(_bank(k), tone.darkened(.45))
	c.draw_colored_polygon(_bank(k, .9), tone)
	c.draw_colored_polygon(_bank(k, .6), tone.lightened(.12))
	for b in int(34 * k):
		var q: Vector2 = Vector2((fmod(b * .618, 1.0) - .5) * 176, (fmod(b * .381, 1.0) - .5) * 42) * k
		var r: float = 5.0 + 6 * fmod(b * .73, 1.0)
		c.draw_circle(q, r, tone.darkened(.3))
		c.draw_circle(q - Vector2(1, 1.6), r * .78, tone.lightened(.05 + .12 * fmod(b * .29, 1.0)))
	c.draw_set_transform(Vector2.ZERO)


## Its outline: long, with blunt ends and a lumpy edge. (small: a layer further in)
static func _bank(k: float, small := 1.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	var h := 29.0 * (.45 + .55 * k) * small
	var l := maxf(4.0, 106.0 * (.35 + .65 * k) - h - 29.0 * (1 - small))
	for b in 40:
		var t := TAU * b / 40
		var q := Vector2(cos(t), sin(t))
		out.append(Vector2(signf(q.x) * l * pow(absf(q.x), .35) + q.x * h, q.y * (h + (2.6 * sin(b * 1.9) + 1.8 * sin(b * 3.3)) * h / 29)))
	return out


## The floodgate at the first hollow's mouth: two posts of the Forge's stone, an iron plate between them, and a wheel to lift it.
func _gate() -> void:
	var a: Dictionary = Flow.w.arms[0]
	var p := Flow.sq(FlowData.BENDS[0].at)
	var open: float = 1.0 if a.how == "gate" else clampf(float(Flow.w.work.get("t", 0.0)) / FlowData.GATE_SECS, 0, 1)
	if a.led and a.how != "gate": open = 1.0      # (it bursts it, if the bed is shut some other way)
	AshArt.put(self, "sluice-" + ("closed" if open < .4 else "half" if open < .85 else "open"), p)
	AshArt.put(self, "sluicewheel", p + Vector2(1.6 * 48, 0), open * TAU * 1.5, 1.0, Color.WHITE, 4)


## The wall of an old flow that shuts the last hollow, thin and full of cracks: it lets go in pieces.
func _crust() -> void:
	var a: Dictionary = Flow.w.arms[2]
	if a.full: return
	AshArt.put(self, "crustwall-" + ("broken" if a.led else "cracked" if Flow.w.get("crust_k", 0.0) > .25 else "sound"), Flow.sq(FlowData.BENDS[2].at))


## What is left of the shed, sticking out of the black: beams burnt to the heart, and the ash of a winter's hay.
func _ruin() -> void: AshArt.put(self, "shed", Flow.sq(FlowData.SHED))


# ---------------------------------------------------------------- over it

func _puff(p: Vector2, r: float, c: Color) -> void: _high.draw_texture_rect(Vale._soft, Rect2(p - Vector2(r, r), Vector2(r, r) * 2), false, c)


## The hollow it is going to take, as things stand: -1, none.
func _goes() -> int:
	var w := Flow.w
	if w.into >= 0: return w.into
	if w.wall != null:
		var i := Flow.out(w.wall.s)
		return i if i >= 0 and Flow.need(i, w.wall.s) <= Flow.high(w.wall) else -1
	for i in 3: if not w.arms[i].led and w.arms[i].open != "" and Flow.map().at[i] >= w.head - .1 and Flow.map().at[i] - w.head < 7.0: return i
	return -1


func _draw_high() -> void:
	if not _here() or Vale._soft == null: return
	var w := Flow.w
	if w.ph == "": return
	var t: float = w.t
	var p := Flow.at(w.head)
	if w.ph == "runs" and _seen(p, 1500):
		# what is about to happen: embers run ahead of it, into the bed it is going to take
		var i := _goes()
		var turns: bool = i >= 0
		for b in 30:
			var h := fmod(t * .34 + b * .0333 * 7, 1.0)
			var far: float = h * 7.5
			var s: float = (w.head if not turns else minf(w.head, Flow.map().at[i])) + far
			var q: Vector2
			var u: Vector2
			if turns and s > Flow.map().at[i]:
				var on: float = s - Flow.map().at[i] + w.arms[i].s
				q = Flow.aside(i, on)
				u = (Flow.aside(i, on + .3) - Flow.aside(i, on - .3)).normalized()
			else:
				q = Flow.at(s)
				u = Flow.along(s)
			q += u.orthogonal() * (fmod(b * .618, 1.0) - .5) * 62 + Vector2(0, -7 * sin(h * 21 + b))
			var f := (1 - h) * minf(1, h * 8)
			_puff(q, 15, Color(1, .42, .1, .42 * f))
			_high.draw_line(q - u * (6 + 9 * (1 - h)), q, Color(EMBER, .85 * f), 3.2 * (1 - h * .5), true)
		for b in 9:      # and the air over its front
			var h := fmod(t * .22 + b / 9.0, 1.0)
			_puff(p + Vector2(sin(b * 2.4) * 50 + h * 20, cos(b * 3.1) * 38 - h * 76), 16 + 34 * h, Color(.30, .26, .26, .26 * sin(h * PI)))
			_high.draw_circle(p + Vector2(sin(b * 4.4 + 1) * 58 + sin(h * 9 + b) * 6, cos(b * 2.1) * 40 - h * 90), 2.2 * (1 - h * .5), Color(1, .66 - .3 * h, .25, sin(h * PI)))
		_puff(p, 130, Color(1, .4, .1, .16 + .04 * sin(t * 3)))
		for k in w.threads:
			if k.done: continue
			var q := Flow.at(k.head)
			_puff(q, 70, Color(1, .45, .1, .2 + .05 * sin(t * 4)))
			for b in 6:
				var h := fmod(t * .5 + b / 6.0, 1.0)
				_high.draw_circle(q + Vector2(sin(b * 4.4) * 26, cos(b * 2.1) * 18 - h * 50), 2.2 * (1 - h * .5), Color(1, .66 - .3 * h, .25, sin(h * PI)))
		# it laps at the top of what holds it: this is how you see how long it has left
		if w.wall != null and w.into < 0:
			var full: float = clampf(w.level / maxf(.05, Flow.high(w.wall)), 0, 1)
			var u := Flow.along(w.wall.s)
			for b in int(16 * smoothstep(.45, 1.0, full)):
				var h := fmod(t * .8 + b * .137, 1.0)
				var q := Flow.at(w.wall.s) + u.orthogonal() * (fmod(b * .618, 1.0) - .5) * 170 + u * (-26 + 40 * h * full)
				_puff(q, 17, Color(1, .42, .1, .6 * sin(h * PI)))
				_high.draw_circle(q, 5 * (1 - h * .4), Color(1, .72 - .3 * h, .25, .95 * sin(h * PI)))
		if w.hold > 0:
			for b in 14:
				var h := fmod(t * .5 + b / 14.0, 1.0)
				_puff(p + Vector2(sin(b * 2.4) * 60, cos(b * 3.1) * 40 - h * 70), 18 + 40 * h, Color(.94, .95, .95, .5 * sin(h * PI)))
	if w.has("shed_gone") and t - w.shed_gone < 26:
		var q: Vector2 = Flow.sq(FlowData.SHED)
		for b in 16:
			var h := fmod(t * .4 + b / 16.0, 1.0)
			_puff(q + Vector2(sin(b * 2.4) * 44 + h * 34, cos(b * 3.1) * 30 - h * 130), 18 + 46 * h, Color(.16, .14, .14, .5 * sin(h * PI)))
			if b < 9: _puff(q + Vector2(sin(b * 4.1) * 40, cos(b * 2.7) * 30 - h * 46), 22 * (1 - h), Color(1, .5 - .2 * h, .12, .8 * (1 - h)))
	if w.ph == "cools":
		for s in range(2, 40, 3):
			var q := Flow.at(w.head - s)
			if not _seen(q): continue
			var h := fmod(t * .3 + s * .37, 1.0)
			_puff(q + Vector2(h * 22, -h * 60), 20 + 34 * h, Color(.85, .84, .83, .24 * sin(h * PI) * (1 - w.cold * .6)))


# ---------------------------------------------------------------- words

func _draw_words() -> void:
	if not _here() or Run.quiet: return
	if Run.talk_to.begins_with("flow:"): Look.wtext(_words, Look.BODY, 14, tr(Flow.prompt(Run.talk_to)).format({"key": Controls.prompt("interact")}), Run.P.position + Vector2(0, 52), Color("#ffd76a"))
	var k: Dictionary = Flow.w.work
	if k.is_empty(): return
	var p := Run.P.position + Vector2(0, -44)
	_words.draw_arc(p, 14, 0, TAU, 28, Color(0, 0, 0, .55), 6, true)
	_words.draw_arc(p, 14, -PI / 2, -PI / 2 + TAU * k.t / FlowData.GATE_SECS, 28, Color("#ffd76a"), 4, true)

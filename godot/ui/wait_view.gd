class_name WaitView
extends Control
## Waiting (v0.172): the round of the day, with where the sun is now, and the four hours you can wait for, each in its place on it.

static var me: WaitView
## Beds that are something of their own: what gets you into them.
static var BEDS := {"home:bed": func(): Homes.use("home:bed"), "witch:bed": func(): Witch.use("witch:bed"), "calma:net": func(): Calma.use("calma:net")}
## Where each hour stands on the round.
const TURN := [[0.0, 180.0], [720.0, 270.0], [1350.0, 360.0], [1920.0, 450.0], [2400.0, 540.0]]
const R := 118.0

var _bed := ""
var _picks: Array[Button] = []
var _no: Button


func _ready() -> void:
	me = self
	theme = Look.theme()
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = MOUSE_FILTER_STOP
	draw.connect(_paint)
	hide()


func ask(bed := "") -> void:
	var no := Daytime.bars()
	if bed != "" and (no != "" or bed == "calma:net" and not Calma.w.said.has("net")):
		BEDS[bed].call()
		return
	if no != "":
		Run.toast(tr(no), Color("#ff9a7a"))
		return
	_bed = bed
	Kit.clear(self)
	_picks.clear()
	for h in DaytimeData.HOURS:
		var b := Kit.button(tr(h[0]), _go.bind(float(h[1])), "gbtn", 17)
		add_child(b)
		_picks.append(b)
	_no = Kit.button(tr(DaytimeData.NOT_NOW), close, "btn", 14)
	add_child(_no)
	Run.mode = "menu"
	Run.quiet = true
	Sound.play("page")
	show()
	_place()
	# (what you most likely want: the morning, or in the morning, the dusk)
	_picks[0 if Daytime.hour() > 720 else 2].grab_focus()
	modulate.a = 0
	create_tween().tween_property(self, "modulate:a", 1.0, .16)


static func at(h: float) -> float:
	for i in range(1, TURN.size()): if h <= TURN[i][0]: return deg_to_rad(remap(h, TURN[i - 1][0], TURN[i][0], TURN[i - 1][1], TURN[i][1]))
	return PI


func _mid() -> Vector2: return size / 2 - Vector2(0, Kit.px(10))


func _place() -> void:
	for i in _picks.size():
		var b := _picks[i]
		b.reset_size()
		var u: Vector2 = [Vector2.LEFT, Vector2.UP, Vector2.RIGHT, Vector2.DOWN][i]
		b.position = _mid() + u * Kit.px(R + 34) + Vector2(u.x * b.size.x / 2, u.y * b.size.y / 2) - b.size / 2
	_no.reset_size()
	_no.position = Vector2(size.x / 2 - _no.size.x / 2, _mid().y + Kit.px(R + 108))


func _process(_dt: float) -> void:
	if not visible: return
	_place()
	queue_redraw()


func _paint() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color(.02, .015, .05, .72))
	var c := _mid()
	var r := Kit.px(R)
	draw_circle(c, r + Kit.px(9), Color("#15112a"), true, -1, true)
	# the colours of the sky, all the way round
	for i in 120:
		var a := TAU * i / 120.0 + PI
		var h := _hour(a)
		var q := Daytime._along(DaytimeData.SKY, h)
		var sky := Color(q[0]).lerp(Color(q[1]), q[2])
		if h > DaytimeData.DAWN and h < DaytimeData.DUSK: sky = Color("#8fc4ea")
		draw_arc(c, r - Kit.px(13), a, a + TAU / 118.0, 4, sky, Kit.px(26), true)
	for s in [r, r - Kit.px(26)]: draw_arc(c, s, 0, TAU, 96, Look.BRASS, Kit.px(1.6), true)
	for h in DaytimeData.HOURS:
		var u := Vector2.from_angle(at(h[1]))
		draw_line(c + u * (r - Kit.px(26)), c + u * r, Look.BRASS, Kit.px(1.6), true)
	# where it is now: a sun, or a moon
	var p := c + Vector2.from_angle(at(Daytime.hour())) * (r - Kit.px(13))
	if Daytime.dark_out():
		draw_circle(p, Kit.px(9), Color("#1b1a3a"), true, -1, true)
		draw_circle(p, Kit.px(7.4), Color("#eef0ff"), true, -1, true)
		draw_circle(p + Vector2(Kit.px(3), -Kit.px(2)), Kit.px(6), Color("#424f80"), true, -1, true)
	else:
		draw_circle(p, Kit.px(9), Color("#7a4a12"), true, -1, true)
		draw_circle(p, Kit.px(7.4), Color("#ffd76a"), true, -1, true)
	Ink.draw(self, Look.TITLE, Kit.fs(19), tr(DaytimeData.ASK), c, Color("#f1e6c8"))


static func _hour(a: float) -> float:
	var d := fposmod(rad_to_deg(a) - 180.0, 360.0) + 180.0
	for i in range(1, TURN.size()): if d <= TURN[i][1]: return remap(d, TURN[i - 1][1], TURN[i][1], TURN[i - 1][0], TURN[i][0])
	return 0.0


func _go(h: float) -> void:
	var bed := _bed
	_shut()
	if bed == "":
		Daytime.wait(h)
		return
	var awake := bed == "home:bed" and not Homes.sleepy()
	BEDS[bed].call()
	if awake: Daytime.wait(h)
	else: Daytime.sleep(h)
	Save.save()


func close() -> void:
	if not visible: return
	_shut()
	Sound.play("ui_back")


func _shut() -> void:
	hide()
	Run.mode = "play"
	Run.quiet = false


func _unhandled_input(e: InputEvent) -> void:
	if not visible: return
	if e.is_action_pressed("ui_cancel"): close()
	get_viewport().set_input_as_handled()

class_name Mate
extends Body
## Someone on your side (v0.117): their body and how they look. Their mind is Mates'. A thing the creatures break, such as
## a cart of stakes, is one too, without a mind (kind "cart").

var id := ""
var kind := "person"
## What they do: "stay" (at home, or going there), "go" (along `to`), "follow" (you), "push" (a cart takes them along),
## "work" (whoever leads them says when it is done), "down" (fallen), "gone" (walked off).
var mind := "stay"
var home := Vector2.ZERO
var to: Array = []
var look := 0.0
## 0: with a creature near they crouch, hands on their heads; 1: they throw stones; 2: they go and look for them.
var brave := 0
var fear := 0.0
var cd := 0.0
var foe: Enemy = null
## A stone being raised (counts down to the throw), a pick coming down, how long they have been on the ground.
var wind := 0.0
var swing := 0.0
var threw := 0.0
var down_t := 0.0
## How long they last on the ground with nobody by them (0: they always get up by themselves), how long it has been, and the end of it.
var lasts := 0.0
var bled := 0.0
var dead := false
var hurt_at := -99.0
var walked := 0.0
var going := Vector2.ZERO
## How hard they hit and are hit, against what they would (they are no fighters); and how often they don't get out of the way (0 to 1).
var arm := 1.0
var frail := 1.0
## How far a creature counts them, against how far they are (under 1: it would rather have them than you).
var bait := 1.0
var clumsy := 0.0
## Nobody goes for them, nor hurts them (they are worth money); and how fast they go, against anybody else.
var prized := false
var limp := 1.0
## What they carry: "", "pick", "buckets", "stake"; and their words.
var holds := ""
## A picture of theirs that goes before any other (tied, held, in the water...), while it lasts.
var still_as := ""
## Sitting by your fire (Rest), 0 to 1.
var sits := 0.0
var say_text := ""
var say_t := 0.0
var bark_at := -99.0
var alpha := 1.0
## Somebody leads them just now, and nobody else gives them a place (world/colossus.gd).
var busy := false
## Paid to go with you, and by what name (world/hired.gd).
var hire := ""
var tex: Texture2D
var _labels: Node2D


static func make(who: String, at: Vector2, picture: Texture2D, level := 1) -> Mate:
	var m := Mate.new()
	m.id = who
	m.team = "ally"
	m.position = at
	m.home = at
	m.r = 12.0
	m.tex = picture
	m.max = MateData.HP * pow(MateData.GROWS, level)
	m.hp = m.max
	m.cd = randf_range(.2, 1.4)
	return m


func _ready() -> void:
	motion_mode = MOTION_MODE_FLOATING
	collision_layer = 0
	collision_mask = Zone.L_WALK
	var cs := CollisionShape2D.new()
	var c := CircleShape2D.new()
	c.radius = r
	cs.shape = c
	add_child(cs)
	_labels = Node2D.new()
	_labels.visibility_layer = GameWorld.LABELS
	_labels.z_index = 5
	_labels.draw.connect(_draw_labels)
	add_child(_labels)


func standing() -> bool: return hp > 0 and mind != "down" and mind != "gone"
func crouched() -> bool: return kind == "person" and mind != "down" and fear > 0 and brave == 0


## (Whoever shouts hushes those beside them; a passing word waits for another time.)
func say(s: String, force := false) -> void:
	if not force and Run.time - bark_at < MateData.BARK: return
	for m in Mates.people():
		var d: Vector2 = (m.position - position).abs()
		if m == self or m.say_t <= .3 or d.x > MateData.VOICES.x or d.y > MateData.VOICES.y: continue
		if not force: return
		m.say_t = .3
	bark_at = Run.time
	say_text = tr(s)
	say_t = 2.4 + say_text.length() * .035


## Walking, thrown about, never over an edge by themselves. (Nobody bumps into them: they are never in your way.)
func move(dt: float, walk: Vector2, zone: Zone) -> void:
	var shove := Vector2(kx, ky)
	velocity = Heights.gate(zone, position, walk + shove, dt, r, shove.length() > 220)[0]
	velocity = Tide.gate(zone, position, velocity, dt, r, shove.length() > 220)      # (nor into deep water)
	var was := position
	move_and_slide()
	kx *= exp(-6 * dt)
	ky *= exp(-6 * dt)
	position = position.clamp(Vector2(r, r), zone.size - Vector2(r, r))
	going = (position - was) / maxf(dt, .0001)
	walked += going.length() * dt


func _process(dt: float) -> void:
	say_t = maxf(0, say_t - dt)
	queue_redraw()
	_labels.z_index = (5 if _labels.z_as_relative else 7) + int(say_t > 0)      # (what is said, over everybody's bars)
	_labels.queue_redraw()


## Their pictures, by pose (assets/people/quarry, tools/carto/people.cjs), and where the hand with the stone is.
static var _pics := {}
static var _palms := {}
static func pic(who: String, pose: String) -> Texture2D:
	var f := "%s-%s" % [who, pose] if pose != "" else who
	if not _pics.has(f):
		_pics[f] = null
		for place in ["quarry", "marsh", "farm", "calma"]:
			var path := "res://assets/people/%s/%s.png" % [place, f]
			if ResourceLoader.exists(path): _pics[f] = load(path)
	return _pics[f]


## What they are doing, as a picture.
func pose() -> String:
	if mind == "down" or dead: return "down"
	if still_as != "": return still_as
	if crouched(): return "cower"
	var go := going.length() > 20
	var step := 1 + int(walked / 17.0) % 2      # (one foot, the other)
	if mind == "push": return "push%d" % ((1 + step) if go else 1)
	if swing > 0: return "pick1" if swing > .2 else "pick2"
	if wind > 0: return "throw1"
	if threw > 0: return "throw2"
	if holds == "buckets": return "bucket%d" % step if go else "bucket"
	if go: return "walk%d" % (1 + step)
	if holds == "pick" and brave > 0: return "pick1"
	return "idle2" if fmod(Run.time + hash(id) % 7, 9.0) < 3.0 else ""


func _draw() -> void:
	if alpha <= 0: return
	if id == "salt": return SinkingArt.draw_cart(self)
	if id == "knell": return      # (KnellArt)
	if kind == "cart": return Quarry.draw_cart(self)
	var p := pose()
	var t := pic(id, p)
	if t == null: t = tex
	if hire != "": p = Hired.pose(self, p)
	if hire != "" and p == "down": t = Hired.fallen(hire)
	var tremble := Vector2(randf_range(-1, 1), randf_range(-1, 1)) * .8 if crouched() and Run.mode == "play" else Vector2.ZERO
	var tone := Color(1, 1, 1, alpha)
	if Run.time - hurt_at < .15: tone = Color(1.5, .9, .85, alpha)
	if t != null:
		var down := Hired.seated(hire, sits) if hire != "" and p != "down" else null
		if down != null: t = down
		elif sits > 0: _lap(sits, Color("#4a3f36", alpha))
		draw_set_transform(tremble, look + PI / 2 + (Hired.sway(self) if hire != "" else 0.0), Vector2.ONE * Player.SPR * (1 - Player.LOW * sits))
		draw_texture(t, Vector2(-71, -72), tone)
		if hire != "": Hired.draw_hands(self, p)
		if p == "throw1":
			if _palms.is_empty(): _palms = JSON.parse_string(FileAccess.get_file_as_string("res://assets/people/quarry/palms.json"))
			var h = _palms.get(id, {}).get("throw1")
			if h is Array or h is Dictionary:
				var at := (Vector2(h[0], h[1]) if h is Array else Vector2(h.x, h.y)) - Vector2(71, 72)
				draw_circle(at, 7.4, Color("#2a2620", alpha))
				draw_circle(at - Vector2(1, 1.4), 5.6, Color("#a59a86", alpha))
		# (only the apprentice has his bucket in his picture)
		if p.begins_with("bucket") and id != "jory":
			var at: Vector2 = {"bucket": Vector2(23, -13), "bucket1": Vector2(21, -13), "bucket2": Vector2(26, -4)}[p]
			for q in [[9.4, "#1d140c"], [7.6, "#8a6438"], [5.6, "#1d140c"], [4.8, "#6fa8c8"]]: draw_circle(at, q[0], Color(q[1], alpha))
		draw_set_transform(Vector2.ZERO)
	if mind != "down" or hp > 0: return
	var up := clampf(1 - down_t / MateData.DOWN, 0, 1)
	if lasts > 0:
		draw_arc(Vector2.ZERO, r + 9, 0, TAU, 32, Color(0, 0, 0, .5), 5, true)
		draw_arc(Vector2.ZERO, r + 9, -PI / 2, -PI / 2 + TAU * clampf(1 - bled / lasts, 0, 1), 32, Color("#ff7a5a"), 3, true)
	if up > .01: draw_arc(Vector2.ZERO, r + (9 if lasts <= 0 else 14), -PI / 2, -PI / 2 + TAU * up, 24, Color("#e8d8b8", .8), 2.5, true)


## The legs of whoever sits with them crossed, before them (a stand-in, for those with no picture of it).
func _lap(k: float, c: Color) -> void:
	for side in [-1, 1]:
		draw_set_transform(Vector2.from_angle(look) * 9 * k + Vector2.from_angle(look + PI / 2) * 8 * side * k, look + side * .95, Vector2(1, .5))
		draw_circle(Vector2.ZERO, 12, Color(Color("#1d1712"), c.a), true, -1, true)
		draw_circle(Vector2.ZERO, 10.2, c, true, -1, true)
	draw_set_transform(Vector2.ZERO)


## Words, and how much they still bear, on the layer the book's pictures leave out.
func _draw_labels() -> void:
	if Run.quiet or alpha < .4: return
	if say_t > 0: TroubleLayer.bubble_on(_labels, Vector2(0, -r - 32), say_text, minf(1, say_t * 3))
	if mind == "down" and lasts > 0: Look.wtext(_labels, Look.BODY_BOLD, 14, tr(Quests._npc(id).name), Vector2(0, r + 30), Color("#ffb09a"))
	if hire != "" and Run.talk_to == "hired:talk": Look.wtext(_labels, Look.BODY, 14, tr(HiredWords.PROMPT).format({"key": Controls.prompt("interact"), "name": tr(Quests._npc(id).name)}), Vector2(0, r + 26), Color("#ffd76a"))
	if hp > 0 and hp < max and (kind == "cart" or Run.time - hurt_at < 6):
		var w := 44.0 if kind == "cart" else 26.0
		var y := -58.0 if kind == "cart" else -r - 9
		_labels.draw_rect(Rect2(-w / 2 - 1, y - 1, w + 2, 6), Color(0, 0, 0, .6))
		_labels.draw_rect(Rect2(-w / 2, y, w * hp / max, 4), Color("#e0b45a") if kind == "cart" else Color("#7fc4ff"))

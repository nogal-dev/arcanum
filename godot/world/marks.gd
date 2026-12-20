class_name ZoneMarks
extends Node2D
## What stands on a zone's ground above its picture (drawWorld in render.ts, after the ground): the exits with
## where they lead (greyed while sealed), the signs over buildings, and the villagers, who turn to face you when you
## come near, with their name, their role, "press to talk", and a gold "!" when a reward waits with them.
## Since v0.63.1 they carry themselves by what the place thinks of you (Karma.stage): they greet you and come closer,
## watch you from afar, turn their backs and step away; at the alarm the bell rings and they run indoors; infamous where
## there are no guards, they flee and leave a bundle behind. Where each one is lives in Run.people.

var zone: Zone
var _people := {}
var _stage := ""
var _stage_t := 0.0
var _rang := -1.0
var _here := 0.0  # seconds in this zone  # when the bell rang (rings spread from the Hall for a few seconds)
var _bundles := []  # [{id, at}]


## Where a villager stands now.
static func where(n: Dictionary) -> Vector2:
	var p = Run.people.get(n.id)
	return p.at if p != null else Vector2(n.x, n.y)


## Gone indoors or fled: nobody to talk to.
static func gone(id: String) -> bool: return Run.people.get(id, {}).get("gone", false)


func _ready() -> void:
	Run.people = {}
	for n in zone.def.get("npcs", []): Run.people[n.id] = {"at": Vector2(n.x, n.y), "to": Vector2(n.x, n.y), "gone": false, "bark": -1e9, "near": false, "fled": false, "a": 1.0}
	z_index = 2  # with the creatures, under the air layer and you
	for n in zone.def.get("npcs", []):
		var s := Sprite2D.new()
		var path := "res://assets/people/%s.png" % n.id
		if ResourceLoader.exists(path):
			s.texture = load(path)
			s.centered = false
			s.offset = Vector2(-71, -72)
			s.scale = Vector2.ONE * Player.SPR
			s.position = Vector2(n.x, n.y)
			# with the creatures (z 2), over the troubles' scenes (z 1, which hid Pell below his farmhouse), and drawn
			# before this node, so under the names drawn here
			s.show_behind_parent = true
			add_child(s)
			_people[n.id] = s


func _process(dt: float) -> void:
	var P := Run.P
	_stage_t -= dt
	if _stage_t <= 0:
		_stage_t = .5
		_stage = Karma.stage(zone.def.id)[1] if not zone.def.get("npcs", []).is_empty() else "unknown"
	var guarded: bool = zone.def.get("npcs", []).any(func(n): return n.id == KarmaData.GUARD)
	var alarm := _stage == "alarm" and guarded
	var fear := _stage in ["guards", "alarm"] and not guarded
	_here += dt
	# the bell rings a moment after you arrive, once the zone's name has gone
	if alarm and _rang < 0 and P != null and _here > KarmaData.BELL_AFTER:
		_rang = Run.time
		Run.txt(P.position.x, P.position.y + 110, tr(KarmaData.ALARM), "#ff8070", true, 3.5)
	alarm = alarm and _rang >= 0
	for n in zone.def.get("npcs", []):
		var me: Dictionary = Run.people[n.id]
		if me.gone: continue
		var home := Vector2(n.x, n.y)
		var d: float = P.position.distance_to(me.at) if P != null else 1e9
		var toward: Vector2 = (P.position - me.at).normalized() if P != null and d > 1 else Vector2.DOWN
		var look := PI / 2
		var speed := KarmaData.SLIDE
		var tier := _tier()
		me.to = home
		if alarm and n.id != KarmaData.GUARD:
			# to their own door, and in
			var h: Array = KarmaData.HOMES.get(n.id, [n.x, n.y])
			me.to = Vector2(h[0], h[1])
			speed = KarmaData.RUN
			look = (me.to - me.at).angle()
			if not me.fled:
				me.fled = true
				_bark(n, me, KarmaData.ALARM_RUN, true)
			if me.at.distance_to(me.to) < 8: me.gone = true
		elif fear:
			if not me.fled and d < KarmaData.FLEE:
				me.fled = true
				_bark(n, me, [KarmaData.FLEE_LINE], true)
				if Save.d.played - float(Save.d.get("gifts", {}).get(n.id, -1e9)) > KarmaData.DAY: _bundles.append({"id": n.id, "name": n.name, "at": home})
			if me.fled:
				me.to = me.at - toward * 600
				speed = KarmaData.RUN
				look = -toward.angle()
				me.a = maxf(0, me.a - dt * 1.2)
				if me.a <= 0: me.gone = true
		elif tier == "hated":
			if d < KarmaData.NEAR:
				me.to = home - toward * KarmaData.STEP * 2
				look = toward.angle() + PI  # their back to you
		elif tier == "wary":
			var far := KarmaData.WATCH if _stage in ["watched", "feared"] else KarmaData.NEAR * 1.5
			if d < far: look = toward.angle()
			if _stage == "feared" and d < 150: me.to = home - toward * KarmaData.STEP
		elif d < KarmaData.NEAR or (_stage == "famous" and d < 400):
			look = toward.angle()
			if _stage == "remembered": me.to = home + toward * KarmaData.STEP
			elif _stage == "famous": me.to = home + toward * KarmaData.STEP * 2
		# a word as you come near
		var near: bool = d < KarmaData.NEAR
		if near and not me.near and tier != "" and not alarm and not fear:
			_bark(n, me, KarmaData.BARKS["famous" if _stage == "famous" else tier], false)
		me.near = near
		me.at = me.at.move_toward(me.to, speed * dt)
		if _people.has(n.id):
			_people[n.id].position = me.at
			_people[n.id].rotation = look + PI / 2
			_people[n.id].modulate.a = me.a
			_people[n.id].visible = not me.gone
	# a bundle left behind: walk over it to take it
	for b in _bundles.duplicate():
		if P != null and P.position.distance_to(b.at) < 40:
			_bundles.erase(b)
			var gifts: Dictionary = Save.d.get("gifts", {})
			gifts[b.id] = Save.d.played
			Save.d.gifts = gifts
			Save.d.rested = minf(Rules.RESTED_CAP, Save.d.rested + KarmaData.GIFT_REST)
			Run.toast(tr(KarmaData.BUNDLE_TOAST).format({"name": tr(b.name), "m": roundi(Save.d.rested / 60)}), Color("#c9a0a0"))
	queue_redraw()


## liked, wary or hated; "" while unknown.
func _tier() -> String:
	if _stage in ["greeted", "remembered", "famous"]: return "liked"
	if _stage in KarmaData.WARY: return "wary"
	if _stage in KarmaData.HOSTILE: return "hated"
	return ""


func _bark(n: Dictionary, me: Dictionary, lines: Array, now: bool) -> void:
	if not now and Run.time - me.bark < KarmaData.BARK_GAP: return
	me.bark = Run.time
	me.say = tr(lines[floori(Run.rand() * lines.size()) % lines.size()])
	me.say_t = KarmaData.BARK_SECS


func _draw() -> void:
	if Run.quiet: return
	var f := Look.BODY
	for s in zone.def.get("signs", []):
		# A small plaque over the building.
		var t := tr(s[2])
		var w := Look.TITLE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x / 2 + 10
		var r := Rect2(s[0] - w, s[1] - 12, w * 2, 24)
		Look.rrect(self, r, 4, Color("#0d0b1cd0"))
		Look.rrect_line(self, r, 4, Look.BRASS, 1.2)
		Ink.draw(self, Look.TITLE, 13, t, Vector2(s[0], s[1]), Color("#f1e6c8"))
	for ex in zone.def.exits:
		var shut: bool = ex.get("sealed", false) and not Run.E.is_empty()
		var r := Rect2(ex.x, ex.y, ex.w, ex.h)
		draw_rect(r, Color("#55505033") if shut else Color("#b9a8ff22"))
		draw_rect(r, Color("#6a6460") if shut else Color("#b9a8ff"), false, 2)
		var label := tr(ex.label)
		if ex.w > ex.h:
			var top: bool = ex.y < 50
			var t := tr("{label} · sealed").format({"label": label}) if shut else label
			t = ("↑ " if top else "↓ ") + t
			Look.wtext(self, f, 14, t, Vector2(ex.x + ex.w / 2, ex.y + ex.h + 78 if top else ex.y - 8), Color("#9a948c") if shut else Color("#e8e2ff"))
			continue
		var w := f.get_string_size(label + " →", HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x
		if ex.x < 50: Look.wtext(self, f, 14, "← " + label, Vector2(ex.x + ex.w + 8 + w / 2, ex.y + ex.h / 2 + 4), Color("#e8e2ff"))
		else: Look.wtext(self, f, 14, label + " →", Vector2(ex.x - 8 - w / 2, ex.y + ex.h / 2 + 4), Color("#e8e2ff"))
	# the bell: rings spreading from the Hall of the Seven
	if _rang >= 0 and Run.time - _rang < 4:
		var b := Vector2(KarmaData.BELL[0], KarmaData.BELL[1])
		for i in 3:
			var k := fmod(Run.time - _rang + i * .5, 1.5) / 1.5
			draw_arc(b, 40 + k * 260, 0, TAU, 48, Color(1, .75, .4, (1 - k) * .7), 4, true)
	for b in _bundles:
		draw_circle(b.at + Vector2(2, 3), 11, Color(0, 0, 0, .35))
		draw_circle(b.at, 11, Color("#8a6a44"))
		draw_arc(b.at, 11, 0, TAU, 20, Color("#3a2a1a"), 2, true)
		draw_line(b.at + Vector2(-4, -10), b.at + Vector2(4, -14), Color("#3a2a1a"), 2)
		Look.wtext(self, f, 13, tr(KarmaData.BUNDLE), b.at + Vector2(0, 30), Color("#e8d8c0"))
	for n in zone.def.get("npcs", []):
		if gone(n.id): continue
		var me: Dictionary = Run.people[n.id]
		var at: Vector2 = me.at
		if me.get("say_t", 0.0) > 0:
			me.say_t -= get_process_delta_time()
			TroubleLayer.bubble_on(self, at + Vector2(0, -50), me.say, minf(1, me.say_t * 3) * me.a)
		if not _people.has(n.id):
			draw_circle(at + Vector2(3, 4), 14, Color(0, 0, 0, .4))
			draw_circle(at, 14, Color(n.c))
		Look.wtext(self, Look.BODY_BOLD, 14, tr(n.name), at + Vector2(0, -30), Color.WHITE)
		Look.wtext(self, f, 13, tr(n.role), at + Vector2(0, 36), Color("#cfc9ef"))
		if Run.talk_to == n.id:
			Look.wtext(self, f, 13, tr("Press {key} to talk").format({"key": Controls.prompt("interact")}), at + Vector2(0, 52), Color("#ffd76a"))
		# A reward waiting with this person: a gold "!" bobbing over their name.
		if not Quests.ready(n.id).is_empty():
			var by := at + Vector2(0, -60 + sin(Run.time * 4) * 3)
			draw_circle(by, 11, Color("#1b1638"))
			draw_arc(by, 11, 0, TAU, 24, Color("#ffd76a"), 2, true)
			Ink.draw(self, Look.TITLE, 15, "!", by, Color("#ffd76a"))

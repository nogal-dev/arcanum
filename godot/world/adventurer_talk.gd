class_name AdventurerTalk
## Who says what in the adventurers' guild (v0.168; the game is Adventurers', the words AdventurerWords').

const W := preload("res://data/adventurer_words.gd")
const D := preload("res://data/adventurer_data.gd")

static func T(s: String) -> String: return TranslationServer.translate(s)
static func _bye(close: Callable, s := "Farewell") -> Dictionary: return {"label": T(s), "fn": close}
static func _pick(a: Array) -> String: return T(a[floori(Run.rand() * a.size()) % a.size()])
static func _next(box: Dictionary, reopen: Callable) -> void:
	Run.dialog_next = box
	reopen.call()


static func talk(id: String, close: Callable, reopen: Callable) -> Dictionary:
	if id.begins_with("adv:sign-"): return Quests._say({"name": HuntWords.SIGN_NAME, "role": "", "c": "#d8c8a0"}, T(Hunts.sign_text(int(id.get_slice("-", 1)))), [_bye(close, HuntWords.GO_ON)])
	if id in ["adv:brida", "adv:gorm"]: return Deaf.talk(id.get_slice(":", 1), close, reopen)
	if id == "adv:cart": return Escort.talk(close)
	if id == "adv:three": return Sickles.talk(close, reopen)
	if id == "adv:corwen": return _corwen(Adventurers.npc("corwen"), close, reopen)
	if id == "adv:wenzel": return _wenzel(close)
	if id == "adv:roswitha": return _roswitha(Adventurers.npc("roswitha"), close, reopen)
	if id in ["adv:agda", "adv:fitch", "adv:pair", "adv:osgood"]: return SeekTalk.talk(id.get_slice(":", 1), close, reopen)
	var n := Quests._npc(id)
	if HiredData.WHO.has(id) and not (id == "lisbet" and (Adventurers._known() or Adventurers._d().ros == "hid" and Adventurers._d().sister == "")):
		var paid := Hired.hall(id, n, close, reopen)
		if not paid.is_empty(): return paid
	match id:
		"marshal": return _marshal(n, close, reopen)
		"odile": return _odile(n, close, reopen)
		"hobb": return Quests._say(n, T(W.HOBB_OUT) if Adventurers._of("garrod", "") == "out" and Run.rand() < .6 else _pick(W.HOBB), Hired.offer(id, n, close, reopen) + [_bye(close)])
		"lisbet": return _lisbet(n, close, reopen)
		"garrod": return _garrod(n, close, reopen)
		"fitch": return SeekTalk.hall(n, close)
		"brida", "gorm": return _pair(id, n, close, reopen)
		"bastian": return Quests._say(n, _pick(W.BASTIAN), Hired.offer(id, n, close, reopen) + [_bye(close)])
	var p := Adventurers.parcel()
	if p != "" and Adventurers.loaded() and Adventurers.job(p).to == id: return _parcel(p, n, close)
	return {}


# ---------------------------------------------------------------- the master

static func _marshal(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Adventurers._d()
	if d.get("struck", false): return Quests._say(n, T(HiredWords.M_OUT), [_bye(close, "Leave")])
	if d.get("buried", []).size() > 0 and not d.get("told", true):
		d.told = true
		return Quests._say(n, T(HiredWords.M_ONE), [_bye(close, "Leave")])
	if d.badge != "":
		if Adventurers.mine(D.RISE).get("state", "") == "back":
			var how: String = d.mine[D.RISE].get("how", "dead")
			return Quests._say(n, T(W.M_RISE[how]).format({"c": Purse.say(Adventurers.pay_of(D.RISE))}), [{"label": T(W.Q_C), "fn": func():
				_give(D.RISE, Adventurers.pay_of(D.RISE))
				Adventurers.rise()
				for id in ["brida", "gorm"]: People.add(id, "deaf")
				_next(Quests._say(n, T(W.M_GROUP), [_bye(close, W.Q_FINE)]), reopen)}])
		if d.rope and d.garrod in ["", "offer", "kept"] and not d.mine.has("wenzel"):
			return Quests._say(n, _pick(W.M_AFTER), [{"label": T(W.Q_TELL), "fn": func():
				_cut()
				_next(Quests._say(n, T(W.M_CUT), [_bye(close, W.Q_FINE)]), reopen)}, _bye(close)])
		if d.badge == "C" and not d.has("group"): return Quests._say(n, T(W.M_CHOOSE), [_bye(close)])
		if Adventurers.mate() != "" and Run.rand() < .4: return Quests._say(n, _pick(W.M_HAVE), [_bye(close)])
		return Quests._say(n, T(W.M_WINDOW) if d.dead and Run.rand() < .4 else _pick(W.M_AFTER), [_bye(close)])
	if d.trial == "passed":
		return Quests._say(n, T(W.M_OPENED if d.won.has(D.TOO_MUCH) else W.M_LEFT), [{"label": T(W.Q_BADGE), "fn": func():
			d.badge = "D"
			if Adventurers.on(): Adventurers.w.stay = true
			var q := Quests.def(D.BADGE)
			Save.d.quests[D.BADGE].state = "done"
			Save.d.pinned = Save.d.pinned.filter(func(x): return x != D.BADGE)
			Rules.gain_char_xp(q.xp)
			Run.toast(T("Reward: +{xp} experience.").format({"xp": q.xp}), Color("#ffd76a"))
			Sound.play("learn")
			Save.save()
			close.call()}])
	if d.trial == "on": return Quests._say(n, T(W.M_WAIT), [_bye(close, W.Q_FINE)])
	if Adventurers.refused(): return Quests._say(n, T(W.M_DARK), [_bye(close, "Leave")])
	var opts := [{"label": T(W.Q_JOIN), "fn": func(): _next(Quests._say(n, T(W.M_ASK), [{"label": T(W.Q_YES), "fn": func():
		d.trial = "on"
		Commission.start(D.BADGE)
		close.call()}, _bye(close, "Not now")]), reopen)}]
	for q in [[W.Q_WHAT, W.M_WHAT], [W.Q_RULES, W.M_RULES], [W.Q_ARM, W.M_ARM]]:
		opts.append({"label": T(q[0]), "fn": func(): _next(Quests._say(n, T(q[1]), [{"label": T(W.Q_FINE), "fn": reopen}]), reopen)})
	return Quests._say(n, T(W.M_FIRST), opts + [_bye(close)])


## It is known who cut it: he leaves, and doesn't come back.
static func _cut() -> void:
	Adventurers._d().garrod = "out"
	Karma.shift(D.KARMA.rope_told)
	Save.save()


# ---------------------------------------------------------------- the counter

static func _odile(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Adventurers._d()
	if d.get("struck", false): return Quests._say(n, T(HiredWords.O_OUT), [_bye(close, "Leave")])
	if d.badge == "": return Quests._say(n, T(W.O_NEW), [_bye(close)])
	var opts := []
	for id in d.mine:
		if d.mine[id].state == "back" and id == D.RISE: opts.append({"label": T(W.Q_RISE), "fn": func(): _next(Quests._say(n, T(W.O_RISE), [_bye(close, W.Q_FINE)]), reopen)})
		elif d.mine[id].state == "back": opts.append({"label": T(W.Q_PAPER).format({"name": T(W.PAPERS[id][0])}), "fn": func(): _next(_paid(id, n, close, reopen), reopen)})
	if not d.mine.values().all(func(m): return m.state == "back"):
		opts.append({"label": T(W.Q_BACK), "fn": func():
			var which := []
			for id in d.mine:
				if d.mine[id].state != "on": continue
				which.append({"label": T(W.Q_THIS).format({"name": T(W.PAPERS[id][0])}), "fn": func():
					d.mine.erase(id)
					d.took.erase(id)
					Adventurers._page()
					_next(Quests._say(n, T(W.O_BACK), [_bye(close, W.Q_FINE)]), reopen)})
			_next(Quests._say(n, T(W.O_WHICH), which + [_bye(close, "Not now")]), reopen)})
	var said := T(W.O_DARK) if Adventurers.refused() else _pick(W.O_HI)
	return Quests._say(n, said, opts + [_bye(close)])


## A paper is paid, and struck off.
static func _paid(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var m := Adventurers.mine(id)
	var pay := Adventurers.pay_of(id)
	var c := Purse.say(pay)
	var ok := [_bye(close, W.Q_FINE)]
	if id == "corwen" and Adventurers._d().dead:
		Adventurers._shut(id)
		return Quests._say(n, T(W.O_CORWEN_DEAD), ok)
	if id == "wenzel":
		return Quests._say(n, T(W.O_WENZEL), [{"label": T(W.Q_CUT), "fn": func():
			_give(id, pay)
			_cut()
			_next(Quests._say(n, T(W.O_CUT).format({"c": c}), ok), reopen)}, {"label": T(W.Q_FELL), "fn": func():
			_give(id, pay)
			Adventurers._d().garrod = "offer"
			_next(Quests._say(n, T(W.O_FELL).format({"c": c}), ok), reopen)}])
	if id == "roswitha":
		return Quests._say(n, T(W.O_ROS), [{"label": T(W.Q_ROS_HID), "fn": func():
			_ros("hid")
			Adventurers._shut(id)
			_next(Quests._say(n, T(W.O_ROS_HID), ok), reopen)}, {"label": T(W.Q_ROS_TOLD), "fn": func():
			_ros("told")
			_give(id, pay)
			_next(Quests._say(n, T(W.O_ROS_TOLD).format({"c": c}), ok), reopen)}])
	var said := W.O_CLEAR
	if id == "corwen": said = W.O_CORWEN
	elif id in SeekData.IDS: said = SeekWords.AT[m.get("how", "given") if id == "fitch" else id]
	elif HuntWords.O.has(id): said = HuntWords.O[id][1 if m.get("how", "") == "alive" else 0]
	elif Adventurers.job(id).kind == "alive": said = Cage.paid(id)
	elif id == "ember": said = HuntWords.O_EMBER
	elif id == "iceblock": said = HuntWords.O_ICE_LITTLE if m.k < .4 else HuntWords.O_ICE
	elif Adventurers.job(id).has("bees"): said = W.O_BEES
	elif Adventurers.job(id).has("breaks"): said = W.O_CARRY if m.n == Adventurers.job(id).breaks else W.O_SOME if m.n > 0 else W.O_NOTHING
	_give(id, pay)
	return Quests._say(n, T(said).format({"c": c, "n": m.get("n", 0)}), ok)


static func _give(id: String, pay: int) -> void:
	if pay > 0: Rules.gain_char_xp(D.XP)
	Purse.gain(pay, PurseData.PAID)
	Adventurers._shut(id)


static func _ros(how: String) -> void:
	var d := Adventurers._d()
	d.ros = how
	d.ros_at = Save.d.played
	Karma.shift(D.KARMA["ros_" + how])


# ---------------------------------------------------------------- the others

static func _lisbet(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Adventurers._d()
	if d.ros == "hid" and d.sister == "":
		var end := func(took: bool):
			d.sister = "thanked"
			if took: Purse.gain(D.SISTER, PurseData.PAID)
			Save.save()
			close.call()
		return Quests._say(n, T(W.LISBET_HID), [{"label": T(W.Q_TAKE), "fn": end.bind(true)}, {"label": T(W.Q_KEEP), "fn": end.bind(false)}])
	if Adventurers._known():
		var first: bool = d.sister == ""
		d.sister = "lost"
		return Quests._say(n, T(W.LISBET_TOLD if first else W.LISBET_COLD), [_bye(close, "Leave")])
	return Quests._say(n, T(W.LISBET_HID_AFTER) if d.sister == "thanked" and Run.rand() < .5 else _pick(W.LISBET), Hired.offer("lisbet", n, close, reopen) + [_bye(close)])


## Brida and Gorm: before the Deaf One, while you choose, and once you have.
static func _pair(id: String, n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Adventurers._d()
	if d.badge == "": return Quests._say(n, _pick(W[id.to_upper()]), [_bye(close)])
	if d.badge == "D": return Quests._say(n, T(W.OFF[id]) if Adventurers._paid() >= D.RISE_AFTER and Run.rand() < .7 else _pick(W[id.to_upper()]), [_bye(close)])
	var g := Adventurers.group()
	if g.is_empty(): return Quests._say(n, T(W.JOIN[id]), [{"label": T(W.Q_JOIN_ME), "fn": func():
		_next(Quests._say(n, T(W.Q_SURE), [{"label": T(W.Q_YES_GROUP), "fn": func():
			close.call()
			_name(id, n, close, reopen)}, _bye(close, "Not now")]), reopen)}, _bye(close, "Not now")])
	if g.mate == "": return Quests._say(n, T(W.NOT_NOW[id]), [_bye(close, "Leave")])
	var lines: Array = W[id.to_upper()] + (W.DEAD_ONE if Hunts.end("deaf") == "dead" else W.LEFT_ONE)[id]
	if g.mate != id: return Quests._say(n, T(W.OTHER[id]) if Run.rand() < .4 else _pick(lines), Hired.offer(id, n, close, reopen) + [_bye(close)])
	return Quests._say(n, _pick(lines), Hired.offer(id, n, close, reopen) + [{"label": T(W.RENAME), "fn": func():
		close.call()
		_name(id, n, close, reopen)}, _bye(close)])


static func _name(id: String, n: Dictionary, close: Callable, reopen: Callable) -> void:
	Run.mode = "menu"
	NamePad.me.ask(W.NAME, Adventurers.group().get("name", ""), "", func(s):
		Run.mode = "play"
		if s == null or str(s).strip_edges() == "": return
		var called := str(s).strip_edges().replace("[", "(").replace("{", "(")
		if Adventurers.mate() == id:
			Adventurers._d().group.name = called
			Save.save()
		else: Adventurers.found(id, called)
		if Adventurers.on(): Adventurers.w.said = 0.0
		Run.toast(T(W.NAMED[id]).format({"name": called}), Color(n.c)))


static func _garrod(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var d := Adventurers._d()
	if d.garrod == "paid": return Quests._say(n, _pick(W.GARROD_BOUGHT), [_bye(close)])
	if d.garrod == "kept": return Quests._say(n, T(W.GARROD_NO), [_bye(close)])
	if d.garrod != "offer": return Quests._say(n, _pick(W.GARROD), [_bye(close)])
	return Quests._say(n, T(W.GARROD_ROPE), [{"label": T(W.Q_SIXTY), "fn": func():
		d.garrod = "paid"
		Karma.shift(D.KARMA.rope_paid)
		Purse.gain(D.ROPE, PurseData.PAID)
		Save.save()
		_next(Quests._say(n, T(W.GARROD_PAID), [_bye(close, W.Q_FINE)]), reopen)}, {"label": T(W.Q_NO), "fn": func():
		d.garrod = "kept"
		Save.save()
		_next(Quests._say(n, T(W.GARROD_NO), [_bye(close, W.Q_FINE)]), reopen)}])


# ---------------------------------------------------------------- out there

static func _parcel(p: String, n: Dictionary, close: Callable) -> Dictionary:
	var m := Adventurers.mine(p)
	var j := Adventurers.job(p)
	if HuntData.LOADS.has(p):
		return Quests._say(n, T(HuntWords.TO.ysolde_little if p == "iceblock" and m.k < .4 else HuntWords.TO[n.id]), [{"label": T(W.LEFT if p == "ember" else HuntWords.LEFT_ICE), "fn": func():
			Adventurers._back(p, W.GIVEN)
			close.call()}, _bye(close, "Not now")])
	var whole: bool = not j.has("breaks") or int(m.n) == int(j.breaks)
	var said: String = W.TO[n.id][0 if whole else 1] if whole or int(m.n) > 0 else W.NOTHING_LEFT
	return Quests._say(n, T(said), [{"label": T(W.LEFT), "fn": func():
		Adventurers._back(p, W.GIVEN)
		close.call()}, _bye(close, "Not now")])


static func _corwen(n: Dictionary, close: Callable, _reopen: Callable) -> Dictionary:
	return Quests._say(n, T(W.C_MEET[int(Adventurers._d().lost) % W.C_MEET.size()]), [{"label": T(W.C_GO), "fn": func():
		Adventurers._d().mine.corwen.led = true
		Adventurers.w.people.corwen.mind = "follow"
		Save.save()
		close.call()}, _bye(close, "Not now")])


static func _wenzel(close: Callable) -> Dictionary:
	return Quests._say(Adventurers.npc("wenzel"), T(W.W_LOOK), [{"label": T(W.W_TAKE), "fn": func():
		Adventurers._d().rope = true
		Adventurers._back("wenzel", W.W_DONE)
		close.call()}, _bye(close, W.W_LEAVE)])


static func _roswitha(n: Dictionary, close: Callable, reopen: Callable) -> Dictionary:
	var m := Adventurers.mine("roswitha")
	var last := func(): return Quests._say(n, T(W.R_FORTY), [{"label": T(W.Q_R_NOBODY), "fn": func():
		Adventurers._back("roswitha")
		_next(Quests._say(n, T(W.R_THANKS), [_bye(close, W.Q_FINE)]), reopen)}, {"label": T(W.Q_R_THINK), "fn": func():
		Adventurers._back("roswitha")
		close.call()}])
	if m.get("met", false): return last.call()
	return Quests._say(n, T(W.R_MEET), [{"label": T(W.Q_R_FORTY), "fn": func():
		m.met = true
		_next(last.call(), reopen)}])

class_name GameWorld
extends Node2D
## The running world: the current zone, you, the creatures, the spell layers and the camera, and one frame of play
## in the browser's order (update() in game.ts). Entering a zone swaps the Zone node and clears the zone's objects.

## The world is drawn at this scale, so you see more of it; the interface keeps its size (ZOOM in world.ts).
const ZOOM := .8
## The visibility layer of words and marks over the world (numbers, names, bars, bubbles, signs, people's marks, the
## conjuring circle): the book's pictures are taken by a second view of the world that leaves it out (v0.74.1).
const LABELS := 2

var zone: Zone
var player: Player
var camera: Camera2D
var creatures: Node2D
var _last_seal_msg := -9.0
var _away := false       # until now you weren't playing, but talking, reading or in a menu
## Tests drive input through these instead of the devices: which slots are held this frame, and the aim point.
var test_input := {}


func _ready() -> void:
	# drawing order: the zone, the ground layer, creatures, the air layer, you, floating text (over roofs and the dark)
	add_child(LateFX.Shapes.make(true))      # (shadows on their feet, under what is in the air)
	for spec in [["Ground", Effects.Layer.GROUND, 1], ["Air", Effects.Layer.AIR, 3], ["Over", Effects.Layer.OVER, 5], ["Text", Effects.Layer.TEXT, 7]]:
		var fx := Effects.new()
		fx.name = spec[0]
		fx.layer = spec[1]
		fx.z_index = spec[2]
		if spec[1] == Effects.Layer.TEXT: fx.visibility_layer = LABELS
		add_child(fx)
	add_child(LateFX.Shapes.make(false))      # (and lying on the ground, over what else is on it)
	# conjuring: the circle on the ground under you, the motes and the stream in the air
	for spec in [["ConjureGround", ConjureFX.Layer.GROUND, 1], ["ConjureAir", ConjureFX.Layer.AIR, 3]]:
		var cf := ConjureFX.new()
		cf.name = spec[0]
		cf.layer = spec[1]
		cf.visibility_layer = LABELS
		cf.z_index = spec[2]
		add_child(cf)
	add_child(Hits.Paint.new())
	add_child(Shade.new())
	var tl := TroubleLayer.new()
	tl.name = "Troubles"
	add_child(tl)
	creatures = Node2D.new()
	creatures.name = "Creatures"
	creatures.z_index = 2
	add_child(creatures)
	player = Player.new()
	player.name = "Player"
	player.z_index = 4
	add_child(player)
	camera = Camera2D.new()
	camera.zoom = Vector2.ONE * ZOOM
	camera.process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS
	player.add_child(camera)  # it follows you without lagging a frame


## Start playing the loaded save: where it was saved, or the zone's arrival point if that map changed since.
func begin() -> void:
	Run.boss_down = {}
	Bestiary.adopt()
	People.sync()
	Artifacts.reset()
	Hired.reset()
	Purse.reset()
	Hearth.fresh()
	Run.slips.clear()
	Run.mode = "play"
	var id: String = Save.d.zone
	if not Zone.ready_to_enter(id): id = "hub"
	var at := Vector2(Save.d.px, Save.d.py)
	var z: Dictionary = WorldData.ZONES[id]
	if id != Save.d.zone or int(Save.d.get("zoneVer", 0)) != int(z.get("ver", 0)):
		var s = z.get("spawn")
		at = Vector2(s[0], s[1])
	if id == OpenDoor.ZONE and OpenDoor.night(): at = OpenDoor.sq(DoorData.YOU)
	if id == ReedData.ZONE and ReedNight.night(): at = ReedNight.sq(ReedData.YOU)
	if id == Colossus.ZONE and Colossus.state() == "fight": at = Colossus.start()
	player.refresh_look()
	player.reset()
	var storey := int(Save.d.get("storey", 0))
	Tide.waking = true
	enter_zone(id, at)
	Storeys.put(player, Storeys.under(at, storey))


func enter_zone(id: String, at: Vector2) -> void:
	Save.d.zone = id
	Save.d.px = at.x
	Save.d.py = at.y
	Hired.leave()
	Portals.change(zone, id)
	if zone:
		# (out of the world at once: for one step its walls would still push you about in the new one)
		remove_child(zone)
		zone.queue_free()
	Troubles.leave()
	if Run.P:
		for i in 4: Spells.release(i)
	Run.clear_zone()
	Sound.quiet_loops()
	zone = Zone.new()
	zone.setup(id)
	add_child(zone)
	move_child(zone, 0)
	player.zone = zone
	Run.zone = zone
	Bestiary.enter(id)
	Rumours.enter(id)
	Sight.clear()
	Bandits.forget()
	Creatures.populate(self, id)
	Grip.lay(zone)
	Spire.lay_mills(self, zone)
	Forge.lay(self, zone)
	Deep.lay(self, zone)
	DeepHeart.lay(self, zone)
	Archive.lay(self, zone)
	Tide.lay(zone)
	Vale.lay(zone)
	Peaks.lay(zone)
	Pulse.lay(self, zone)
	Bandits.lay_camp(zone)
	Guild.lay_tower(zone)
	Settle.lay(zone)
	Storeys.lay(zone)
	Townsfolk.lay(zone)
	Gossip.lay(zone)
	Lamps.lay(self, zone)
	Hush.lay(self, zone)
	Quarry.lay(self, zone)
	OpenDoor.lay(self, zone)
	Colossus.lay(self, zone)
	QuarryWorks.lay(zone)
	Signe.lay(self, zone)
	Sill.lay(self, zone)
	Sinking.lay(self, zone)
	ReedNight.lay(self, zone)
	Witch.lay(self, zone)
	Beacon.lay(self, zone)
	Knell.lay(self, zone)
	Surge.lay(self, zone)
	Hermit.lay(self, zone)
	Hermit.murmur(zone)
	Flow.lay(self, zone)
	Spout.lay(self, zone)
	Nest.lay(self, zone)
	Storm.lay(self, zone)
	Prep.lay(self, zone)
	Basins.lay(self, zone)
	Kite.lay(self, zone)
	Sled.lay(self, zone)
	GaleSecrets.lay(self, zone)
	Sickles.lay(self, zone)
	Calma.lay(zone)
	Skies.lay(self, zone)
	Chick.lay(self, zone)
	Smoke.lay(self, zone)
	Drop.lay(self, zone)
	Thaw.lay(self, zone)
	Missing.lay(self, zone)
	Props.lay(self, zone)
	RimeSecrets.lay(self, zone)
	RimeFoes.clear(self)
	Adventurers.lay(self, zone)
	Coach.lay(zone)
	QuarrySecrets.lay(self, zone)
	Burrow.lay(self, zone)
	Workshops.lay(zone)
	Foundry.lay(self, zone)
	Glassworks.lay(self, zone)
	Proving.lay(self, zone)
	Wireworks.lay(self, zone)
	Kilns.lay(self, zone)
	Cellar.lay(self, zone)
	Homes.lay(zone)
	Portals.lay(zone)
	Crossing.lay(zone)
	Herd.lay(self, zone)      # (its ring is one of the crossings)
	Favour.lay(self, zone)
	Spill.lay(self, zone)      # (it lies over all that)
	Porter.lay(self, zone)
	AshSecrets.lay(self, zone)
	Hearth.lay(zone)
	Blind.lay(zone)
	Chests.lay(zone)
	RuneTrial.lay(zone)
	player.position = at
	player.hop = {}
	player.drop = {}
	Storeys.put(player, 0)
	Hired.lay(self, zone)
	if Daytime.open_air(zone): Night.lay(zone)
	Daytime.enter(zone)
	Nightlife.lay(self, zone)
	player.kx = 0
	player.ky = 0
	player.slide = Vector2.ZERO
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(zone.size.x)
	camera.limit_bottom = int(zone.size.y)
	camera.reset_smoothing()
	var lv := Rules.zone_levels(id)
	Run.banner = {"name": Zone.shown_name(zone.def), "sub": "" if Cellar.fighting() else tr("You are safe here") if zone.def.get("safe", false) else tr("Creature level {a} to {b}").format({"a": lv[0], "b": lv[1]}), "t": 3.2}
	Run.fade = 1.0
	Save.save()


## A creature joins the zone (its packs, and the ones tests and the test panel set out).
func add_creature(e: Enemy) -> Enemy:
	Dress.settle(e)
	creatures.add_child(e)
	Run.E.append(e)
	return e


func _physics_process(dt: float) -> void:
	if Run.mode != "play" or zone == null:
		_away = true
		return
	if _away:
		# back from a talk, the book or a menu: a key still held down (the 1 that said goodbye) is no spell until you press it again
		_away = false
		for i in 4:
			Spells.release(i)
			if Input.is_action_pressed("cast_%d" % (i + 1)): Run.eat_slots[i] = true
	# a conjuring that takes hold stops the world for a tenth of a second
	if Run.hitstop > 0:
		Run.hitstop -= dt
		return
	Rules.tick()
	Run.time += dt
	Artifacts.update(dt)
	Purse.update(dt)
	Save.d.played += dt
	Daytime.update(dt)
	var t := test_input
	player.move = t.get("move", Controls.move_vector())
	# the view goes for a moment to what you have set off (Stoneheart Deep's slab): you wait
	var away := Deep.glancing() or OpenDoor.glancing() or Witch.glancing() or Chick.glancing() or Kite.glancing() or Storm.glancing()
	away = away or GaleSecrets.glancing() or Sled.lifted()
	if Artifacts.peers(player.move, dt): away = true
	if Daytime.rushing() or Rest.on(): away = true
	player.move = Rest.walks(player.move, dt)
	if away: player.move = Vector2.ZERO
	var walked := not Run.escort.is_empty()
	# walked out by a guard: you go where he takes you, at a walk (KarmaData.ESCORT_LONG later he just puts you out)
	if walked:
		# along the streets, turn by turn
		var way: Array = Run.escort.get("way", [])
		if not way.is_empty() and player.position.distance_to(way[0]) < 30 and way.size() > 1: way.pop_front()
		Run.escort.to = way[0] if not way.is_empty() else Run.escort.end
		player.move = (Run.escort.to - player.position).normalized() * .7
		Run.escort.t = Run.escort.get("t", 0.0) + dt
		if Run.escort.t > KarmaData.ESCORT_LONG:
			enter_zone(Run.escort.zone, Run.escort.at)
			return
	var slots: Array = t.get("slots", range(4).map(func(i: int) -> bool: return Input.is_action_pressed("cast_%d" % (i + 1)) and not Run.eat_slots[i]))
	Waves.aim = t.get("aim", player.aim)
	if walked: Grip.let_go()
	Grip.drive(player, dt, player.move != Vector2.ZERO and player.dash_cd <= 0 and t.get("dash", Input.is_action_just_pressed("dash")), slots.has(true) and not Run.eat_click)
	player.step(dt, false if walked or (Grip.busy() and not Grip.delicate()) else t.get("run", Controls.run_down(player.move != Vector2.ZERO)), false if walked or away else Rest.dashes(t.get("dash", Input.is_action_pressed("dash"))))

	# casting: one action per slot; held forms run while their button is down
	var out := [false, false, false, false]      # (a chain already out answers to its own key: caught, or torn off)
	if not Conjure.is_open() and not Run.eat_click:
		for i in 4: out[i] = (Save.d.slots[i].form == "chain" and Chains.button(i, slots[i])) or (Save.d.slots[i].form == "wave" and Waves.button(i, slots[i])) or (Save.d.slots[i].form == "barrier" and Barriers.button(i, slots[i])) or (Save.d.slots[i].form == "ring" and Rings.button(i, slots[i])) or (Save.d.slots[i].form == "armour" and Armours.button(i, slots[i]))
	var unbroken := 1.0
	for i in 4:
		if Run.chan[i].on and Save.d.slots[i].form == "channel" and Rules.mile("channel", "Unbroken"): unbroken = 1.3
	for i in 4: Run.cds[i] = maxf(0, Run.cds[i] - dt * unbroken * (AuraData.KINDS.steam.quick if Auras.rhythm > 0 else 1.0) * Armours.rhythm())
	Conjure.update(dt)
	Crossing.update(dt)
	Hearth.update(dt)
	var tied: bool = Run.shield.t > 0 or Conjure.is_open() or walked or away or Grip.busy() or Sled.busy() or Kite.holds() or Prep.hands() or Storm.hands() or Waves.riding() or Barriers.ties()
	if player.running or tied:
		# (no spells while you choose what to conjure, or while its circle forms)
		for i in 4:
			# (wind's orbit is the only thing you can keep up at a run)
			if not tied and slots[i] and Orbits.sails(i) and (not Run.eat_click or t.has("slots")) and not Knell.hands() and not Hermit.hands(): Spells.hold_slot(i, dt, player.aim.x, player.aim.y)
			else: Spells.release(i)
	else:
		# you can cast anywhere, the village included (it only teaches out in the world)
		if Run.eat_click and not Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT): Run.eat_click = false
		for i in 4:
			if Run.eat_click and not t.has("slots"):
				Spells.release(i)
				continue
			var down: bool = t.get("slots", [false, false, false, false])[i] if t.has("slots") else Input.is_action_pressed("cast_%d" % (i + 1))
			if down and (Knell.hands() or Hermit.hands()): continue
			if Run.eat_slots[i]:
				if down: continue
				Run.eat_slots[i] = false
			var f = Save.d.slots[i].form
			var a: Vector2 = t.get("aim", Controls.spell_aim(player.position, player.aim, f if f != null else ""))
			if f != null and MagicData.HELD.has(f):
				if down: Spells.hold_slot(i, dt, a.x, a.y)
				else: Spells.release(i)
			elif down and not out[i]: Spells.cast_slot(i, a.x, a.y)

	Spells.update_spells(dt)
	_hazards(dt)
	Mates.update(dt, zone)
	Hired.update(dt)
	Sight.update(dt)
	Nightlife.update(dt, zone)
	Creatures.update(dt, zone)
	if not Run.BARRIERS.is_empty(): Barriers.walls()
	Troubles.update(dt)
	var alive := []
	for e in Run.E:
		if e.hp > 0: alive.append(e)
		else:
			if not e.no_death: Combat.enemy_died(e)
			# kept a moment (hidden) so magic still on its way can safely ask about it
			e.hide()
			e.process_mode = Node.PROCESS_MODE_DISABLED
			get_tree().create_timer(3.0).timeout.connect(e.queue_free)
	Run.E = alive
	Combat.tick_world_effects(dt)
	Run.tick_effects(dt)
	_exits()
	Run.talk_to = Witch.near(player.position) if Tide.aboard() else ""
	if Tide.aboard() and Run.talk_to == "": Run.talk_to = Knell.near(player.position)
	if Tide.aboard() and Run.talk_to == "": Run.talk_to = Surge.near(player.position)
	if Tide.aboard() and Run.talk_to == "": Run.talk_to = Hermit.near(player.position)
	if Tide.aboard() and Run.talk_to == "": Run.talk_to = Tide.near(player.position)
	for n in zone.def.get("npcs", []):
		if not Tide.aboard() and int(n.get("storey", 0)) == player.storey and not ZoneMarks.gone(n.id) and not Hush.helping(n.id) and not Favour.helping(n.id) and not Spill.helping(n.id) and player.position.distance_to(ZoneMarks.where(n)) < 60: Run.talk_to = n.id
	if Run.talk_to == "" and Bandits.asking_near(player.position) != null: Run.talk_to = "foe"
	if Run.talk_to == "" and Sight.back_to(player.position) != null: Run.talk_to = "behind"
	if Run.talk_to == "":
		var ch := Chests.near(zone, player.position)
		if ch != "": Run.talk_to = "chest:" + ch
	if Run.talk_to == "": Run.talk_to = Gossip.near(zone, player.position)
	if Run.talk_to == "" and RuneTrial.chisels_near(zone, player.position): Run.talk_to = "chisels"
	if Run.talk_to == "" and Spire.on(zone):
		var vi := Spire.near_vane(zone, player.position)
		if vi >= 0: Run.talk_to = "vane:%d" % vi
	if Run.talk_to == "" and Forge.on(zone): Run.talk_to = Forge.near(zone, player.position)
	if Run.talk_to == "" and Deep.on(zone): Run.talk_to = Deep.near(zone, player.position)
	if Run.talk_to == "" and Archive.on(zone): Run.talk_to = Archive.near(zone, player.position)
	if Run.talk_to == "" and Lamps.on(zone): Run.talk_to = Lamps.near(player.position)
	if Run.talk_to == "": Run.talk_to = Witch.near(player.position)
	if Run.talk_to == "": Run.talk_to = Beacon.near(player.position)
	if Run.talk_to == "": Run.talk_to = Flow.near(player.position)
	if Run.talk_to == "": Run.talk_to = Spout.near(player.position)
	if Run.talk_to == "": Run.talk_to = Chick.near(player.position)
	if Run.talk_to == "": Run.talk_to = Nest.near(player.position)
	if Run.talk_to == "": Run.talk_to = Storm.near(player.position)
	if Run.talk_to == "": Run.talk_to = Prep.near(player.position)
	if Run.talk_to == "": Run.talk_to = Basins.near(player.position)
	if Run.talk_to == "": Run.talk_to = Kite.near(player.position)
	if Run.talk_to == "": Run.talk_to = Sled.near(player.position)
	if Sled.busy(): Run.talk_to = ""
	if Run.talk_to == "": Run.talk_to = GaleSecrets.near(player.position)
	if Run.talk_to == "": Run.talk_to = Skies.near(player.position)
	if Run.talk_to == "": Run.talk_to = Calma.near(player.position)
	if Run.talk_to == "": Run.talk_to = Smoke.near(player.position)
	if Run.talk_to == "": Run.talk_to = Missing.near(player.position)
	if Run.talk_to == "": Run.talk_to = Props.near(player.position)
	if Run.talk_to == "": Run.talk_to = Thaw.near(player.position)
	if Run.talk_to == "": Run.talk_to = Drop.near(player.position)
	if Run.talk_to == "": Run.talk_to = RimeSecrets.near(player.position)
	if Run.talk_to == "": Run.talk_to = Adventurers.near(player.position)
	if Run.talk_to == "": Run.talk_to = Favour.near(player.position)
	if Run.talk_to == "": Run.talk_to = AshSecrets.near(player.position)
	if Run.talk_to == "": Run.talk_to = Porter.near(player.position)
	if Run.talk_to == "": Run.talk_to = Spill.near(player.position)
	if Run.talk_to == "": Run.talk_to = Hermit.near(player.position)
	if Run.talk_to == "": Run.talk_to = Surge.near(player.position)
	if Run.talk_to == "": Run.talk_to = Knell.near(player.position)
	if Run.talk_to == "": Run.talk_to = Tide.near(player.position)
	if Run.talk_to == "": Run.talk_to = Portals.near(zone, player.position)
	if Run.talk_to == "": Run.talk_to = Hush.near(player.position)
	if Run.talk_to == "": Run.talk_to = Cellar.near(player.position)
	if Run.talk_to == "": Run.talk_to = Homes.near(player.position)
	if Run.talk_to == "": Run.talk_to = OpenDoor.near(player.position)
	if Run.talk_to == "": Run.talk_to = Signe.near(player.position)
	if Run.talk_to == "": Run.talk_to = Sill.near(player.position)
	if Run.talk_to == "": Run.talk_to = QuarrySecrets.near(player.position)
	if Run.talk_to == "": Run.talk_to = Sinking.near(player.position)
	if Run.talk_to == "": Run.talk_to = ReedNight.near(player.position)
	if Run.talk_to == "": Run.talk_to = Quarry.near(player.position)
	Portals.update(zone, player.position)
	if Run.talk_to == "":
		var di := Settle.near_door(player.position)
		if di >= 0: Run.talk_to = "door:%d" % di
	# with your hands on something, the button is for that; otherwise anything else comes first (but not a door behind you,
	# when the beam of a key is nearer)
	if Grip.busy() or (Run.talk_to == "" and Grip.near(player)): Run.talk_to = "grip"
	elif Run.talk_to.begins_with("door:") and Grip.near(player) and Grip.nearer(player.position, Settle.doors[int(Run.talk_to.substr(5))].middle()): Run.talk_to = "grip"
	if Run.talk_to == "": Run.talk_to = Hired.near(player.position)
	if Run.talk_to == "": Run.talk_to = Daytime.near(player.position)
	if Daytime.rushing() or Rest.on(): Run.talk_to = ""

	Run.second_wind = maxf(0, Run.second_wind - dt)
	var P := player
	if Rules.char_stat("secondWind") > 0 and P.hp > 0 and P.hp < P.max * .3 and Run.second_wind <= 0:
		P.hp += P.max * .25
		Run.second_wind = 60
		Run.toast(tr("Second wind!"), Color("#7ee07e"))
	# (what stops the last blow: a witch who is only trying you, a rope)
	if P.hp <= 0 and (Witch.stays_hand() or Hired.raises() or Artifacts.pull()): return
	if P.hp <= 0:
		Run.mode = "dead"
		# (you didn't walk away: you fell)
		if Run.trouble.has("chain"): Run.trouble.chain = {}
		Bestiary.lost()
		Run.dead_t = 2.2
		return
	# the Sky Spire's wind, current and falls (v0.71); last, since it may take you to another floor
	Spire.update(self, dt)
	Forge.update(self, dt)
	Deep.update(self, dt)
	DeepHeart.update(self, dt)
	Archive.update(self, dt)
	Tide.update(self, dt)
	Lamps.update(dt)
	Foundry.update(dt)
	Glassworks.update(dt)
	Proving.update(dt)
	Wireworks.update(dt)
	Kilns.update(dt)
	Hush.update(dt)
	Cellar.update(dt)
	Homes.update(dt)
	Quarry.update(dt)
	OpenDoor.update(dt)
	Colossus.update(dt)
	Burrow.update(dt)
	Signe.update(dt)
	Sill.update(dt)
	Sinking.update(dt)
	ReedNight.update(dt)
	Witch.update(dt)
	Beacon.update(dt)
	Knell.update(dt)
	Surge.update(dt)
	Hermit.update(dt)
	Flow.update(dt)
	Spout.update(dt)
	Smoke.update(dt)
	Drop.update(dt)
	Thaw.update(dt)
	Favour.update(dt)
	Spill.update(dt)
	Porter.update(dt)
	AshSecrets.update(dt)
	Herd.update(dt)
	QuarrySecrets.update(dt)
	Peaks.update(dt)
	Pulse.update(dt)
	Missing.update(dt)
	Props.update(dt)
	RimeSecrets.update(dt)
	RimeFoes.update(dt)
	Adventurers.update(dt)
	Chick.update(dt)
	Kite.update(dt)
	Sled.update(dt)
	GaleSecrets.update(dt)
	Sickles.update(dt)
	Nest.update(dt)
	Prep.update(dt)
	Basins.update(dt)
	Storm.update(dt)
	Skies.update(dt)


## Screen shake (presentation only: the camera's offset, never the world), and the death screen's count.
func _process(dt: float) -> void:
	Artifacts.real(dt / Engine.time_scale)
	Shields.real(dt / Engine.time_scale)
	var m := Run.shake * 22 if Save.settings.get("shake", true) else 0.0
	camera.offset = Vector2((randf() - .5) * m, (randf() - .5) * m) if m > 0 else Vector2.ZERO
	camera.offset += Deep.look_away() + Proving.look_away() + Wireworks.look_away() + Kilns.look_away() + Gossip.look_away() + OpenDoor.look_away() + Witch.look_away() + Chick.look_away() + Kite.look_away() + Storm.look_away() + Sled.look_away() + Artifacts.peered() + Shields.look_away()
	if not Run.snap_req.is_empty() and not Run.snap_busy: _snap(Run.snap_req)
	if Run.mode == "dead":
		Run.dead_t -= dt
		if Run.dead_t <= 0: respawn()


## You wake up in Hollowmere with nothing lost (respawn).
func respawn() -> void:
	Run.mode = "play"
	Hired._fell = true
	player.reset()
	Artifacts.rest()
	# in the Sky Spire, at the last waystone you woke (v0.71)
	var way := Spire.waystone_back(zone.id)
	if way.is_empty(): way = Forge.waystone_back(zone.id)
	if way.is_empty(): way = Deep.waystone_back(zone.id)
	if way.is_empty(): way = Archive.waystone_back(zone.id)
	if way.is_empty(): way = Lamps.wake_at(zone.id)
	if way.is_empty(): way = Hush.wake_at(zone.id)
	if way.is_empty(): way = OpenDoor.wake_at(zone.id)
	if way.is_empty(): way = Colossus.wake_at(zone.id)
	if way.is_empty(): way = Quarry.wake_at(zone.id)
	if way.is_empty(): way = Sinking.wake_at(zone.id)
	if way.is_empty(): way = ReedNight.wake_at(zone.id)
	if way.is_empty(): way = Beacon.wake_at(zone.id)
	if way.is_empty(): way = Surge.wake_at(zone.id)
	if way.is_empty(): way = Favour.wake_at(zone.id)
	if way.is_empty(): way = Spill.wake_at(zone.id)
	if way.is_empty(): way = Storm.wake_at(zone.id)
	if way.is_empty(): way = Adventurers.wake_at(zone.id)
	if not way.is_empty():
		enter_zone(way.zone, Vector2(way.x, way.y))
		Run.toast(tr(way.get("say", SpireData.BACK)), Color("#cfe9ff"))
		return
	enter_zone("hub", zone.spawn_point() if zone.id == "hub" else Vector2(WorldData.ZONES.hub.spawn[0], WorldData.ZONES.hub.spawn[1]))
	Run.toast(tr("You wake up in Hollowmere. Nothing was lost."), Color("#cfc9ef"))


## The dungeon itself attacks with its element (hazards in game.ts).
func _hazards(dt: float) -> void:
	var z: Dictionary = zone.def
	var P := player
	var dmg := 10 * pow(1.12, Rules.zone_levels(zone.id)[1])
	var ring := func(x: float, y: float, r: float, t: float, el: String) -> void:
		Run.TE.append({"kind": "ring", "x": x, "y": y, "x2": 0.0, "y2": 0.0, "r": r, "w": 0.0, "t": t, "total": t, "el": el, "form": "orb", "dmg": dmg, "hazard": true})
	var hz = z.get("hazard")
	if hz == "rockfall" or hz == "eruption":
		Run.haz_t -= dt
		if Run.haz_t > 0: return
		Run.haz_t = (1.7 if z.get("boss") else 2.4) * (.8 + Run.rand() * .4)
		var a := Run.rand() * PI * 2
		var r := Run.rand() * 150
		var x := P.x + cos(a) * r
		var y := P.y + sin(a) * r
		if hz == "rockfall": ring.call(x, y, 55, 1.1, "earth")
		else:
			# The forge floor erupts in a line of three vents.
			var b := Run.rand() * PI
			for k in range(-1, 2): ring.call(x + cos(b) * k * 120, y + sin(b) * k * 120, 58, 1.2 + (k + 1) * .15, "fire")
	elif hz == "gust":
		# Gusts sweep the spire: a warning, then a strong push. The pits are a long way down.
		var gs := Run.gust
		gs.t -= dt
		if gs.t <= 0 and gs.warn <= 0:
			var a := Run.rand() * PI * 2
			gs.dx = cos(a)
			gs.dy = sin(a)
			gs.warn = 1.2
		if gs.warn > 0:
			gs.warn -= dt
			if gs.warn <= 0:
				gs.t = 5 + Run.rand() * 2
				Rules.gain("wind", 1)
		elif gs.t > 4.2:
			P.kx += gs.dx * 1500 * dt
			P.ky += gs.dy * 1500 * dt
			for e: Enemy in Run.E:
				e.kx += gs.dx * 1500 * dt
				e.ky += gs.dy * 1500 * dt
		for q in z.get("pits", []):
			var c := Vector2(q[0], q[1])
			if P.position.distance_to(c) < q[2] - 4:
				P.hp -= P.max * .12
				P.position = Vector2(700, 860)
				P.kx = 0
				P.ky = 0
				Run.toast(tr("You fell through a gap in the spire floor."), Color("#dfe9ee"))
			for e: Enemy in Run.E:
				if e.tier != "boss" and e.position.distance_to(c) < q[2] - 4:
					e.hp = 0
					Run.txt(c.x, c.y - 20, "Fell", Color("#dfe9ee"))


## You leave only by walking into an exit, never by being pushed through it.
func _exits() -> void:
	var p := player.position
	var mv: Vector2 = player.move
	for ex in zone.def.exits:
		if not Guild.exit_open(ex) or ex.get("ask", false): continue      # (a gate that asks is world/portals.gd's)
		var q := (Portals.frame(ex).affine_inverse() * p).abs()
		var inside: bool = q.x < ex.w / 2.0 + 10 and q.y < ex.h / 2.0 + 10
		if not inside: continue
		# a door or a stair inside the zone: you go through by walking into it the way it faces (dir)
		if ex.get("inner", false):
			var dir := Vector2(ex.dir[0], ex.dir[1])
			if mv.dot(dir) <= 0:
				player.position -= dir * 12
				continue
			var shut := Guild.stairs_shut(int(ex.floor), zone.def.get("guild", "sun")) if ex.has("floor") and ex.floor > zone.def.get("floor", 0) else ""
			if shut != "":
				if Run.time - _last_seal_msg > 3:
					_last_seal_msg = Run.time
					Run.toast(shut, Color("#c99a66"))
				player.position -= dir * 20
				break
			enter_zone(ex.to, Vector2(ex.tx, ex.ty))
			break
		var out := Portals.outward(ex, zone.size)
		if mv.dot(out) <= 0:
			player.position -= out * 12
			continue
		# a way still closed (the capital's avenue, until the lamps burn again)
		if Workshops.shut(ex):
			if Run.time - _last_seal_msg > 3:
				_last_seal_msg = Run.time
				Run.toast(tr(WorkData.SHUT), Color("#c99a66"))
			player.position -= out * 20
			break
		# (blocks and staples in the mine's door, and a whole night to get through before you can leave)
		var held := OpenDoor.holds(ex)
		if held == "": held = ReedNight.holds(ex)
		if held == "": held = Beacon.holds()
		if held == "": held = Surge.holds(ex)
		if held == "": held = Hermit.holds(ex)
		if held == "" and Favour.mode() != "": held = ReedWords.NOT_NOW
		if held == "": held = Spill.holds(ex)
		if held == "": held = Nest.holds(ex)
		if held == "": held = Storm.holds()
		if held == "": held = Hired.holds()
		if held != "":
			if Run.time - _last_seal_msg > 3:
				_last_seal_msg = Run.time
				Run.toast(tr(held), Color("#c99a66"))
			player.position -= out * 20
			break
		# a village that has thrown you out won't let you back in until the next day
		if Karma.barred(ex.to):
			if Run.time - _last_seal_msg > 3:
				_last_seal_msg = Run.time
				Run.toast(tr(KarmaData.BARRED).format({"place": tr(WorldData.ZONES[ex.to].name)}), Color("#c97060"))
			player.position -= out * 20
			break
		if ex.get("sealed", false) and not Run.E.is_empty():
			if Run.time - _last_seal_msg > 3:
				_last_seal_msg = Run.time
				Run.toast(tr("The way is sealed. Defeat every creature on this floor ({n} left).").format({"n": Run.E.size()}), Color("#c99a66"))
			player.position.y += 20 if ex.y < zone.size.y / 2 else -20
			break
		enter_zone(ex.to, Vector2(ex.tx, ex.ty))
		break


## A picture of the world around area (x, y, w, h) for the book: the next frame is drawn without the interface, world
## text or speech bubbles, then copied, cropped and kept as a small JPEG (base64). The callback gets "" when too much
## of the area is out of view. with_you widens it to take in your mage when you are near (snapArea in render.ts).
func _snap(req: Dictionary) -> void:
	Run.snap_req = {}
	Run.snap_busy = true
	var s := ""
	if Run.mode == "play" and not Run.quiet: s = await _snap_area(req.area, req.with_you)
	Run.snap_busy = false
	req.fn.call(s)


## The second view the pictures are taken with: the same world, without its words and marks (LABELS) and without
## the interface (which lives on its own layer), drawn once when a picture is wanted. Nothing on screen is hidden,
## and the place need not be on screen at all (v0.74.1; before, the screen itself was copied with everything hidden).
var _snapper: SubViewport
const SNAP_W := 540  # drawn at this width, kept at 360


func _snap_area(area: Array, with_you: bool) -> String:
	var ax: float = area[0]
	var ay: float = area[1]
	var aw: float = area[2]
	var ah: float = area[3]
	var p0 := Vector2(ax - 80, ay - 70)
	var p1 := Vector2(ax + aw + 80, ay + ah + 130)
	var P := player.position
	if with_you and P.distance_to(Vector2(ax + aw / 2, ay + ah / 2)) < 700:
		p0 = p0.min(P - Vector2(70, 70))
		p1 = p1.max(P + Vector2(70, 70))
	# never past the zone's edges
	p0 = p0.max(Vector2.ZERO)
	p1 = p1.min(zone.size)
	if _snapper == null:
		_snapper = SubViewport.new()
		_snapper.name = "Snapper"
		_snapper.world_2d = get_viewport().world_2d
		_snapper.canvas_cull_mask = 1  # the world, not its labels
		_snapper.render_target_update_mode = SubViewport.UPDATE_DISABLED
		add_child(_snapper)
	var k := SNAP_W / (p1.x - p0.x)
	_snapper.size = Vector2i(SNAP_W, maxi(1, roundi((p1.y - p0.y) * k)))
	_snapper.canvas_transform = Transform2D(0.0, Vector2(k, k), 0.0, -p0 * k)
	TiledPicture.also = Rect2(p0, p1 - p0)
	for n in ["Tiles", "Over"]: if zone.has_node(n): zone.get_node(n).show_round(TiledPicture.round_about(P))
	_snapper.render_target_update_mode = SubViewport.UPDATE_ONCE
	await RenderingServer.frame_post_draw
	await RenderingServer.frame_post_draw
	TiledPicture.also = Rect2()
	var cut := _snapper.get_texture().get_image()
	cut.resize(360, maxi(1, roundi(360.0 * cut.get_height() / cut.get_width())), Image.INTERPOLATE_BILINEAR)
	return Marshalls.raw_to_base64(cut.save_jpg_to_buffer(.72))

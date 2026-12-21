extends RefCounted
## Calls (v0.74.1): a trouble's cry comes in from the side of whoever cries, stays near the top to be read, and goes
## back to them; while the trouble goes on off screen, an arrow at the screen's edge points to it.

var t


func run(runner) -> void:
	t = runner
	# the quarry, west of the rockslide: Dunstan is off screen to the right
	await t.from_save("rocks", "quarry", Vector2(2950, 2250))
	Run.banner.t = 0.0
	for e in Run.E.filter(func(x): return x.trouble == ""): e.hp = 0.0  # nobody in the way of the pictures
	await t.step(2)
	t.check(not Run.trouble.is_empty(), "the rockslide begins as you come near")
	t.check(Run.calls.size() == 1, "Dunstan calls out: %d call" % Run.calls.size())
	t.check(Run.toasts.filter(func(x): return x.text.contains("Dunstan")).is_empty(), "the cry is no longer a notification")
	var k: Dictionary = Run.calls[0]
	t.check(k.at.x > t.player().position.x, "the call comes from Dunstan's side (right)")
	await _until(k, .08)
	await t.shot("call-1-coming.png")
	await _until(k, 2.0)
	await t.shot("call-2-reading.png")
	# while the book is open the call waits
	var before: float = k.t
	Run.mode = "menu"
	await t.step(30)
	t.check(is_equal_approx(k.t, before), "the call waits while a menu is open")
	Run.mode = "play"
	await _until(k, Run.CALL_IN + k.hold + Run.CALL_OUT * .5)
	await t.shot("call-3-going.png")
	await t.step(60)
	t.check(Run.calls.is_empty(), "the call has gone")
	# the "before" picture is taken though the rockslide is off screen, and nothing on screen was hidden for it
	t.check(Run.trouble.get("snap", "") != "", "the before picture was taken with the rockslide off screen")
	if Run.trouble.get("snap", "") != "":
		var img := Image.new()
		img.load_jpg_from_buffer(Marshalls.base64_to_raw(Run.trouble.snap))
		img.save_png(ProjectSettings.globalize_path("res://../test/call-snap.png"))
	await t.shot("call-4-arrow.png")

	# from the other side: west of you
	t.teleport(Vector2(4500, 2250))
	Run.call_out("Dunstan", "Over here!", Vector2(3760, 2440))
	await t.step(1)
	var k2: Dictionary = Run.calls[0]
	await _until(k2, .25)
	await t.shot("call-5-from-left.png")
	Run.calls.clear()


## Step until the call has been showing for `secs`.
func _until(k: Dictionary, secs: float) -> void:
	var n := 0
	while k.t < secs and n < 2000:
		await t.step(1)
		n += 1

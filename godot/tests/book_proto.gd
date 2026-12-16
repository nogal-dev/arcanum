extends RefCounted
## A prototype sheet, not a test of the game: the grimoire floating over the mage's hand instead of the staff, and
## the form glyphs. Uses test/mage-nostaff.png (the mage with the staff taken out, until the Cartographer draws one).
## node tools/godot/test.mjs book_proto  →  test/proto-book.png

var t
var mage: Texture2D
const EL := ["fire", "water", "earth", "wind", "lightning", "frost", "plant", "steel", "sand", "steam"]
const FORMS := ["ball", "lance", "nova", "channel", "shield", "chain", "orbit", "beam", "aura", "wave", "trap"]


func run(runner) -> void:
	t = runner
	var img := Image.load_from_file(ProjectSettings.globalize_path("res://").path_join("../test/mage-nostaff.png"))
	mage = ImageTexture.create_from_image(img)
	var layer := CanvasLayer.new()
	layer.layer = 100
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.draw.connect(_sheet.bind(c))
	layer.add_child(c)
	t.main.add_child(layer)
	for i in 3:
		await t.step(1)
		c.queue_redraw()
	await t.shot("proto-book.png")
	t.check(true, "drawn")


func _col(el: String) -> Color: return Color(MagicData.ELEMENTS[el].c)


func _label(ci: CanvasItem, s: String, at: Vector2, size := 9, col := Color(.85, .8, .7)) -> void:
	var f := Look.BODY
	var w := f.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	ci.draw_string(f, at - Vector2(w / 2, 0), s, HORIZONTAL_ALIGNMENT_LEFT, -1, size, col)


func _sheet(ci: Control) -> void:
	var W := ci.size.x
	ci.draw_rect(Rect2(Vector2.ZERO, ci.size), Color("#1b1626"))
	# 1. the glyphs: every form, each in a different element
	_label(ci, "Form glyphs (shape = form, colour = element)", Vector2(W / 2, 16), 11, Color("#ffd76a"))
	for i in FORMS.size():
		var at := Vector2(W / 2 + (i - 5) * 80, 52)
		var col := _col(EL[i % EL.size()])
		for k in 4: ci.draw_circle(at, 30 - k * 4, Color(col, .04))
		FormGlyph.draw(ci, FORMS[i], at, 22, col, 2.0)
		_label(ci, FORMS[i], at + Vector2(0, 38))
	# the ball and the lance in every element, small
	for i in EL.size():
		FormGlyph.draw(ci, "ball", Vector2(W / 2 + (i - 4.5) * 34, 118), 11, _col(EL[i]), 1.4)
	# on the page: each element as the book shows it lit (paper behind)
	ci.draw_rect(Rect2(W / 2 - 5 * 34 - 4, 133, 10 * 34 + 8, 30), Color("#f7efd8"))
	for i in EL.size():
		FormGlyph.draw(ci, "chain", Vector2(W / 2 + (i - 4.5) * 34, 148), 11, HeldBook.on_paper(_col(EL[i])), 1.4)
	# 2. the mage with the book, large: right hand / left hand, casting, held spell, running, turning a page
	_label(ci, "The grimoire over the hand (large)", Vector2(W / 2, 182), 11, Color("#ffd76a"))
	var row := [
		["idle: written in ink", 1, 1.0, "chain", "lightning", 0.0, .6, -1.0, 0.0, false],
		["book right · fire ball", 1, 1.0, "ball", "fire", 1.0, .6, -1.0, 0.0, true],
		["book left · water lance", -1, 1.0, "lance", "water", 1.0, .6, -1.0, 0.0, true],
		["held: lightning beam", 1, 1.0, "beam", "lightning", 1.0, .6, -1.0, 1.3, true],
		["changing spell", 1, 1.0, "nova", "frost", .4, .6, .45, 0.0, false],
		["running: closed", 1, 0.0, "ball", "fire", 0.0, .6, -1.0, 0.0, false],
	]
	for i in row.size():
		var r: Array = row[i]
		var at := Vector2(W / 2 + (i - 2.5) * 160, 300)
		_mage(ci, at, 1.45, r[1], r[2], r[3], _col(r[4]), r[5], r[6], r[7], r[8], r[9], ["#ff7a3d", "#3f8cff"])
		_label(ci, r[0], at + Vector2(0, 92), 10)
	# 3. growth, and the real size in the game
	_label(ci, "It grows with you: notebook → tome (left, large) · as big as in the game (right)", Vector2(W / 2, 430), 11, Color("#ffd76a"))
	var all := []
	for e in ["fire", "water", "earth", "wind", "lightning", "frost"]: all.append(MagicData.ELEMENTS[e].c)
	for i in 3:
		var g := i / 2.0
		var at := Vector2(110 + i * 120, 520)
		_mage(ci, at, 1.0, 1, 1.0, "ball", _col("earth"), .6, g, -1.0, 0.0, false, all.slice(0, i * 3))
		_label(ci, ["notebook", "halfway", "tome"][i], at + Vector2(0, 62), 10)
	for i in 4:
		var at := Vector2(560 + i * 90, 515)
		var e: String = ["fire", "water", "lightning", "sand"][i]
		_mage(ci, at, .57, 1 if i % 2 == 0 else -1, 1.0, ["ball", "lance", "chain", "trap"][i], _col(e), [1.0, 0.0, 1.0, 0.0][i], i / 3.0, -1.0, 0.0, true, all.slice(0, i * 2))
	_label(ci, "(in game: the mage is about 80 px tall)", Vector2(695, 580), 9)


## The mage (facing up) with the book over one hand and the other hand casting. side 1: book on the right.
func _mage(ci: CanvasItem, at: Vector2, sc: float, side: int, open: float, form: String, col: Color, glow: float,
		growth: float, turn: float, flutter: float, casting: bool, ribbons: Array) -> void:
	var P := func(x: float, y: float) -> Vector2: return at + (Vector2(x, y) - Vector2(71, 72)) * sc
	var skin := Color("#e8b88a")
	var robe := Color("#8a68c8")
	ci.draw_texture_rect(mage, Rect2(at - Vector2(71, 72) * sc, Vector2(140, 140) * sc), false)
	# the book hand: reaching forward, palm up, the book floating above it
	var bx := 71 + side * 22.0
	var sh := Vector2(71 + side * 18.0, 67)
	var hand := Vector2(bx, 46) if open > .5 else Vector2(71 + side * 19.0, 58)
	ci.draw_line(P.call(sh.x, sh.y), P.call(hand.x, hand.y + 3), robe.darkened(.15), 7 * sc, true)
	ci.draw_circle(P.call(hand.x, hand.y), 3.6 * sc, skin)
	ci.draw_arc(P.call(hand.x, hand.y), 3.6 * sc, 0, TAU, 16, Color("#2a1a14"), maxf(1, sc), true)
	var bc: Vector2 = P.call(bx, 30.0) if open > .5 else P.call(71 + side * 21.0, 50.0)
	HeldBook.draw(ci, bc, sc * .9, open, form, col, glow, growth, ribbons, turn, flutter)
	# the casting hand, forward on the other side, glowing with the element
	if casting:
		var ch := Vector2(71 - side * 16.0, 40)
		var csh := Vector2(71 - side * 18.0, 67)
		ci.draw_line(P.call(csh.x, csh.y), P.call(ch.x, ch.y + 3), robe.darkened(.15), 7 * sc, true)
		for k in 5: ci.draw_circle(P.call(ch.x, ch.y - 2), (12 - k * 2) * sc, Color(col, .12))
		ci.draw_circle(P.call(ch.x, ch.y), 3.6 * sc, skin)
		ci.draw_arc(P.call(ch.x, ch.y), 3.6 * sc, 0, TAU, 16, Color("#2a1a14"), maxf(1, sc), true)
		ci.draw_circle(P.call(ch.x, ch.y - 9), 4.5 * sc, Color(col.lerp(Color.WHITE, .4), .95))

class_name GuildPage
extends Node2D
## Thessaly's lost page (contract c_page, v0.66.1): a page glowing on the Drowned Archive's floor; walking over it
## picks it up and the contract is done.

var _t := 0.0


func _ready() -> void:
	z_index = 1


func _process(dt: float) -> void:
	if is_queued_for_deletion(): return
	_t += dt
	queue_redraw()
	if Run.P and Run.P.position.distance_to(global_position) < GuildData.PAGE_NEAR and Guild.contract_on("c_page"):
		Guild.complete("c_page")
		Run.toast(TranslationServer.translate(GuildData.PAGE_FOUND), Color("#ffe08a"))
		Run.ring(global_position.x, global_position.y, 30, Color("#ffe08a"), .5)
		queue_free()


func _draw() -> void:
	var glow := .5 + .5 * sin(_t * 3)
	draw_circle(Vector2.ZERO, 26 + glow * 6, Color(1, .88, .5, .12 + glow * .1))
	draw_set_transform(Vector2.ZERO, -.25, Vector2.ONE)
	draw_rect(Rect2(-11, -14, 22, 28), Color("#efe4c4"))
	draw_rect(Rect2(-11, -14, 22, 28), Color("#8a6a3a"), false, 1.5)
	for i in 5: draw_line(Vector2(-7, -8 + i * 5), Vector2(7 - (i % 2) * 4, -8 + i * 5), Color("#6a5a4a"), 1)
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE)
	if not Run.quiet: Look.wtext(self, Look.BODY, 13, TranslationServer.translate(GuildData.PAGE), Vector2(0, 34), Color("#ffe9b0"))

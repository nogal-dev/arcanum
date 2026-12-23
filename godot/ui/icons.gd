class_name Icons
## Element and form icons (game-icons.net paths in IconData), drawn as white textures tinted by the caller
## (glyph in the browser's render.ts). Each icon is rasterised once from its SVG path at a size big enough to
## stay sharp at the camera's zoom, then cached.

const PX := 128
static var _tex := {}


static func texture(id: String) -> Texture2D:
	if _tex.has(id): return _tex[id]
	var svg := '<svg xmlns="http://www.w3.org/2000/svg" width="512" height="512" viewBox="0 0 512 512"><path fill="#fff" d="%s"/></svg>' % IconData.ICON_PATHS[id]
	var img := Image.new()
	img.load_svg_from_string(svg, PX / 512.0)
	img.generate_mipmaps()  # (for what draws them small and asks for them, such as the bookmarks)
	var t := ImageTexture.create_from_image(img)
	_tex[id] = t
	return t


## Draw icon `id` centred on `at`, `s` units across, in colour c.
static func draw(ci: CanvasItem, id: String, at: Vector2, s: float, c: Color) -> void:
	ci.draw_texture_rect(texture(id), Rect2(at - Vector2(s, s) / 2, Vector2(s, s)), false, c)

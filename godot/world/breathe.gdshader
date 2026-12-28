shader_type canvas_item;
// Your mage breathes (v0.160): the shoulders and the robe swell and sink, the head stays above them and nods a little, and one arm and then the
// other settles. In pixels of the picture (140 by 140, looking up).
uniform float air = 0.0;       // -1 breathed out, 1 breathed in (more, out of breath)
uniform float arms = 0.0;      // -1 to 1: which arm is a little ahead

varying vec4 tint;

void vertex() { tint = COLOR; }

void fragment() {
	vec2 at = UV / TEXTURE_PIXEL_SIZE;
	vec2 head = at - vec2(70.0, 70.0);
	float robe = smoothstep(11.0, 19.0, length(head));
	vec2 q = at - vec2(70.0, 75.0);
	vec2 off = q * vec2(.070, .115) * air * robe;
	off.y += clamp(q.x / 24.0, -1.0, 1.0) * arms * 2.3 * robe;
	off.y -= air * 1.1 * (1.0 - robe);
	COLOR = texture(TEXTURE, (at - off) * TEXTURE_PIXEL_SIZE) * tint;
}

shader_type canvas_item;
// The air shimmering over a fire (TroubleFX): what is behind is shifted by drifting noise, strongest in the middle
// and fading to nothing at the edges, so the rect never shows.

uniform sampler2D screen : hint_screen_texture, filter_linear;
uniform sampler2D noise : repeat_enable, filter_linear;
uniform float strength = 0.0;

void fragment() {
	vec2 n = texture(noise, UV * vec2(1.6, 1.0) + vec2(TIME * 0.03, TIME * 0.32)).rg - 0.5;
	float fade = smoothstep(0.0, 0.3, UV.y) * smoothstep(1.0, 0.75, UV.y) * smoothstep(0.0, 0.2, UV.x) * smoothstep(1.0, 0.8, UV.x);
	COLOR = texture(screen, SCREEN_UV + n * strength * fade * 0.01);
}

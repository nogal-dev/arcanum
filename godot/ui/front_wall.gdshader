shader_type canvas_item;
// What covers the wall of ice (v0.155): the snow blown against it and the cloudiness of its face. mask: r snow, g cloudiness.
uniform sampler2D mask : filter_linear;
uniform sampler2D snow : repeat_enable, filter_linear;
uniform sampler2D frost : repeat_enable, filter_linear;
uniform float glow = 0.0;
const vec2 SIZE = vec2(3840.0, 1200.0);

void fragment() {
	vec2 at = UV * SIZE / 1024.0;
	vec4 m = texture(mask, UV);
	vec3 f = texture(frost, at).rgb;
	vec3 lump = texture(snow, at).rgb;
	float c = clamp(m.g * 1.75 - (1.0 - f.r) * .75, 0.0, 1.0);
	float fern = f.g * smoothstep(.12, .5, m.g);
	vec3 col = mix(vec3(.60, .76, .82), vec3(.80, .91, .95), f.b) + fern * .16;
	float a = clamp(c * .96 + fern * .5, 0.0, .97);
	float e = m.r + (f.b - .5) * .55 + (f.r - .5) * .25;
	float s = smoothstep(.44, .54, e);
	// (the snow's edge throws a little shade on the ice)
	float rim = smoothstep(.30, .46, e) * (1.0 - s);
	col = mix(col, vec3(.13, .27, .36), rim * .5);
	a = max(a, rim * .35);
	col = mix(col, lump * (.86 + .14 * smoothstep(.5, .75, e)), s);
	a = max(a, s);
	col += vec3(.10, .20, .24) * glow;
	a = max(a, glow * .16);
	COLOR = vec4(col, a);
}

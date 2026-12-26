shader_type canvas_item;
render_mode blend_add;
// The low meadow bending as a gust goes over it (v0.141): bands of light that run with the wind.
uniform sampler2D mask : filter_linear, repeat_disable;
uniform vec2 zone;
uniform vec2 from;
uniform vec2 size;
uniform vec2 nest;
uniform float front = -9.0;      // seconds since the gust left the nest
uniform float speed = 1500.0;
float hash(vec2 p) { p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = from + UV * size, r = p - nest;
	float d = length(r), k = front - d / speed;
	float env = smoothstep(-.5, .5, k) * (1.0 - smoothstep(2.0, 3.6, k));
	float side = atan(r.x, r.y) * d;
	float bend = noise(vec2(side * .0032, 1.0)) * 170.0;
	float n = noise(vec2((d + bend) * .017 - TIME * 7.0, side * .0062)) * .65 + noise(vec2((d + bend) * .052 - TIME * 12.0, side * .019)) * .35;
	float low = 1.0 - smoothstep(-.6, .4, (texture(mask, p / zone).r * 255.0 - 128.0) / 25.0);
	COLOR = vec4(vec3(.62, .58, .34), smoothstep(.5, .85, n) * env * low * .42);
}

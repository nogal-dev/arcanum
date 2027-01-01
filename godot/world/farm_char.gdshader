shader_type canvas_item;
// What the fire has burnt of Pell's roof (v0.208), as the Cartographer draws it: singed straw, black straw, and the hole with its rafters and embers.
uniform sampler2D roof : filter_linear, repeat_disable;      // how crooked it all is: assets/farm/roof.frames
uniform vec4 fires[12];      // where each one is (squares from the middle of the house), how far it has burnt, how alive it is
uniform float hot[12];
uniform int many = 4;
const vec2 HALF = vec2(3.46, 2.96);
/* how deep in the burning a place is (0 at its border, 1 in the middle), and which fire it belongs to */
float deep(vec2 p, out int which, out float inside) {
	vec4 r = texture(roof, (p + HALF) / (2.0 * HALF));
	vec2 q = p + r.xy * .8 - .4;
	float n = r.z * .8 - .4, m = -9.0;
	which = 0;
	for (int i = 0; i < many; i++) {
		if (fires[i].z < .05) continue;
		float v = 1.0 - distance(q, fires[i].xy) / fires[i].z;
		if (v > m) { m = v; which = i; }
	}
	inside = r.w * 2.5 - 1.0;
	return min(m + n * min(1.0, 2.0 + m), inside);
}
float hash(vec2 p) { p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { return .55 * noise(p) + .29 * noise(p * 2.1 + vec2(7, 3)) + .16 * noise(p * 4.3 + vec2(1, 9)); }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * HALF;
	int w; float inside, d = deep(p, w, inside), t = TIME;
	vec3 c = vec3(18.0, 11.0, 7.0);
	float a = .45 * smoothstep(-.34, -.12, d) + .5 * smoothstep(-.1, -.02, d);
	if (d > .4) {
		float beam = step(abs(mod(p.x + 9.0, .62) - .31), .05), e = hot[w] * smoothstep(.52, .66, fbm(p * 5.0 + vec2(t * .3, -t * .2)));
		vec3 q = mix(mix(vec3(12, 8, 6), vec3(126, 38, 6), e * .75), mix(vec3(44, 28, 18), vec3(150, 52, 20), e), beam);
		c = mix(vec3(20, 12, 8), q, smoothstep(.4, .5, d));
		a = 1.0;
	}
	COLOR = vec4(c / 255.0, a * COLOR.a);
}

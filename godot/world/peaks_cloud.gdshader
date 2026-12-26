shader_type canvas_item;
// The cloud a mountain stands in (v0.141), by how high you are: from below it hides the heights that are in it and over it; inside, you see
// what is near; from above it is a white sea that hides all that is below. The same picture is laid twice: under those who cross the
// bridges (sea = 1: only the sea), and over everybody, with the bridges left clear.
uniform sampler2D mask : filter_linear, repeat_disable;      // how far in squares (128 = the edge, 25 a square): red, inside the heights it hides from below; green, inside those over it, bridges too; blue, without them
uniform vec2 zone;      // the zone's size
uniform vec2 from;
uniform vec2 size;
uniform vec2 you;
uniform vec2 cam;
uniform float below = 1.0;
uniform float inside_ = 0.0;
uniform float above = 0.0;
uniform float white = 0.0;
uniform float sees = 205.0;
uniform float wind = 0.0;
uniform float sea = 0.0;
uniform vec2 lane[12];      // the path the light has opened through it (v0.143), as far as open, and whoever makes her own way in it
uniform int lanes = 0;
uniform float open = 0.0;      // in units along it
uniform float wide = 150.0;
uniform vec2 bird = vec2(-9999.0);
float hash(vec2 p) { p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float puffs(vec2 p) {
	float v = 0.0, a = .5;
	for (int i = 0; i < 4; i++) { v += a * noise(p); p = mat2(vec2(1.6, 1.2), vec2(-1.2, 1.6)) * p + 7.3; a *= .5; }
	return v / .9375;
}
float clear(vec2 p, float n) {
	float s = smoothstep(150.0, 60.0, distance(p, bird) + (n - .5) * 60.0), u = 0.0;
	for (int i = 0; i + 1 < lanes; i++) {
		vec2 a = lane[i], d = lane[i + 1] - a;
		float L = length(d), k = min(L, open - u);
		if (k <= 0.0) break;
		float t = clamp(dot(p - a, d) / L, 0.0, k);
		s = max(s, smoothstep(wide * 1.25, wide * .55, distance(p, a + d / L * t) + (n - .5) * 110.0));
		u += L;
	}
	return s;
}
void fragment() {
	vec2 p = from + UV * size;
	vec4 m = (texture(mask, p / zone) * 255.0 - 128.0) / 25.0;
	// it lies far below, so it goes by slower than the ground
	vec2 w = vec2(TIME * .035 + wind * .3, TIME * .012 + wind);
	vec2 q = mix(p, p - cam * .28, above) / 48.0 * .30 + w;
	float n = puffs(q + puffs(q * .7 - w) * .9);
	float lit = clamp((n - puffs(q + vec2(.16, .16) + puffs(q * .7 - w) * .9)) * 5.0, -1.0, 1.0);
	float top = sea > .5 ? m.b : m.g;
	float a_top = smoothstep(.35, 1.9, -top + (n - .5) * 2.2) * above;
	vec3 c = mix(vec3(.74, .82, .905), vec3(.965, .98, .995), smoothstep(.24, .62, n)) + lit * vec3(.085, .075, .05);
	c *= mix(.80, 1.0, smoothstep(.4, 3.2, -m.b));
	float a = a_top;
	if (sea < .5) {
		float up = smoothstep(-.7, 1.7, m.r + (n - .5) * 3.0) * .985;
		vec3 cu = mix(vec3(.62, .68, .74), vec3(.86, .89, .92), smoothstep(.2, .75, n)) + lit * .05;
		float d = distance(p, you) + (n - .5) * 190.0;
		float in_ = max(smoothstep(sees * .6, sees * 1.5, d) * .985, .13 + .13 * n);
		vec3 ci = mix(vec3(.60, .66, .70), vec3(.80, .845, .87), smoothstep(.2, .8, n));
		float gap = 1.0 - clear(p, n);
		float ab = up * below * gap, ai = in_ * inside_ * gap;
		float s = a_top + ab + ai + 1e-4;
		c = (c * a_top + cu * ab + ci * ai) / s;
		a = 1.0 - (1.0 - a_top) * (1.0 - ab) * (1.0 - ai);
		c = mix(c, vec3(.95, .97, .99), white);
		a = max(a, white);
	}
	COLOR = vec4(c, a);
}

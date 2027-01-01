shader_type canvas_item;
// The fog on Odo's road (v0.207), as the Cartographer draws it: long shreds, combed one way. Its thickness is the cover (never so much that what is under cannot be
// guessed), and its shreds are always there, however thick it is. Dust turns it round in bands, steam makes it roll, and drawn out it runs to your hands.
uniform sampler2D was : filter_linear, repeat_disable;      // how thick, square by square (1 = 2); two of them, and how far from one to the other
uniform sampler2D now : filter_linear, repeat_disable;
uniform float between = 0.0;
uniform vec2 from;      // the corner, in squares from the middle
uniform vec2 size;
uniform vec2 you;
uniform vec3 dark : source_color = vec3(.62, .675, .714);
uniform vec3 pale : source_color = vec3(.97, .98, .99);
uniform float smooth_ = 0.0;
uniform float dust = 0.0;
uniform float roll = 0.0;
uniform float pull = 0.0;
float hash(vec2 p) { p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { return .55 * noise(p) + .29 * noise(p * 2.1 + vec2(7, 3)) + .16 * noise(p * 4.3 + vec2(1, 9)); }
float shreds(vec2 p, float t) {
	return .62 * fbm(vec2(p.x * .6 - t * .26 + 1.1 * noise(vec2(p.x * .5 + 3.0, p.y * .8 + t * .05)), p.y * 1.5 + 1.3 * noise(vec2(p.x * .55 - t * .08, p.y * .4)) + 7.0))
		+ .38 * fbm(vec2(p.x * .8 - t * .62 + 30.0, p.y * 1.9 + 1.1 * noise(vec2(p.x * .6 - t * .3, p.y * .5 + 9.0)) + 17.0));
}
// each band goes half a turn and is lost, so it never winds into a whirlpool
float band(vec2 p, float t, float o, out float w) {
	vec2 d = (p - vec2(2.6, -4.2)) * vec2(1.0, 1.15);
	float r = length(d), z = t * .6 + o, c = floor(z), u = z - c, a = atan(d.y, d.x) - (u - .5) * 5.2 / (1.0 + .5 * r), q = .8 * r;
	w = pow(sin(u * 3.14159), 2.0) + .0001;
	return fbm(vec2(cos(a) * q + c * 5.3 + o * 9.0 + 40.0, sin(a) * q + r * .75 + c * 3.7 + 40.0 + .5 * noise(p * 1.6 + vec2(c, 0))));
}
float swirl(vec2 p, float t) {
	float a, b, x = band(p, t, 0.0, a), y = band(p, t, .5, b);
	return .5 + 1.5 * ((x * a + y * b) / (a + b) - .5);
}
// one billow over another, each growing as it goes, lit on one side and in shade on the other
float rolls(vec2 p, float t) {
	vec2 i = floor(p), f = fract(p);
	float v = .3, top = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = vec2(float(x), float(y));
		float h = hash(i + c + 3.0), u = fract(t * (.16 + .1 * h) + h * 7.0), r = (.45 + .55 * u) * (.8 + .4 * h);
		vec2 d = (c + .5 + .5 * vec2(h - .5, fract(h * 13.0) - .5) - f) / r;
		float w = (1.0 - dot(d, d)) * min(1.0, 5.0 * min(u, 1.0 - u));
		if (w > top) { v = mix(v, .36 + .42 * w + .16 * (d.x + d.y), smoothstep(0.0, .3, w - top + .1)); top = w; }
	}
	return v;
}
float billow(vec2 p, float t) {
	vec2 q = p + vec2(1.5, 1.1) * (vec2(fbm(p * 1.3 + vec2(t * .2, 0)), fbm(p * 1.3 + vec2(9, -t * .2))) - .5);
	return .3 * rolls(q * .55, t) + .2 * rolls(q * 1.2 + 4.0, t * 1.3) + .5 * fbm(p * 1.1 + vec2(-t * .25, t * .18) + .9 * noise(p * .8 + t * .1));
}
float comb(vec2 p, float t) {
	vec2 d = p - you;
	float r = length(d), a = atan(d.y, d.x) - .34 * r + .08 * sin(r * 1.6 + t);
	return fbm(vec2(cos(a) * 4.0 + 20.0, sin(a) * 4.0 + r * .55 + t * 1.5));
}
void fragment() {
	vec2 p = from + UV * size;
	float d = mix(texture(was, UV).r, texture(now, UV).r, between) * 2.0, t = TIME;
	float n = shreds(p, t);
	// (round, and melted by big tongues of its own: never a straight side)
	vec2 e = abs(UV - .5) * 2.0;
	float rim = (1.0 - pow(pow(e.x, 2.6) + pow(e.y, 2.6), 1.0 / 2.6)) * 11.0 + (fbm(p * .33 + vec2(-t * .05, 2.0)) - .5) * 5.0 + (n - .5) * 3.0;
	vec2 far = min(UV, 1.0 - UV) * size;
	d *= smoothstep(.2, 5.5, rim) * smoothstep(.1, 1.8, min(far.x, far.y));
	if (d <= .02) { COLOR = vec4(0.0); }
	else {
		if (dust > 0.0) n = mix(n, swirl(p, t), dust);
		if (roll > 0.0) n = mix(n, billow(p, t), roll);
		if (pull > 0.0) n = mix(n, comb(p, t), pull);
		d *= mix(.12, 1.0, smoothstep(.45, 1.5, distance(p, you) + (n - .5) * .5));
		float N = clamp(.5 + 1.9 * (n - .5), 0.0, 1.0), z = d * 1.3 + 1.15 * (N - .5) * min(1.0, d * 3.0) - .1;
		float a = .42 * smoothstep(0.0, .3, z) + .2 * smoothstep(.5, 1.1, z) + .24 * smoothstep(1.1, 1.75, z);
		float T = mix(.5 * smoothstep(.28, .56, N) + .5 * smoothstep(.5, .84, N), smoothstep(.05, .95, N), smooth_);
		COLOR = vec4(mix(dark, pale, T), z <= 0.0 ? 0.0 : min(.82, a + (.07 + .1 * T) * smoothstep(0.0, .3, z)));
	}
}

shader_type canvas_item;
// The mane and the cape of fire (v0.224): tongues that grow backwards out of an arc round your head, which is at the middle looking right. In squares.
uniform float half_ = 1.0;
uniform float s = 0.0;
uniform float r0 = .05;      // where they begin, how far they get, half the arc, and how many
uniform float R = .56;
uniform float hw = 1.28;
uniform float n = 7.0;
uniform float k = 1.0;
uniform float hot = 0.0;
uniform float sway = 0.0;
uniform float sp = 2.4;
uniform float sd = 0.0;
varying vec2 p;
varying vec4 tint;

float h1(float i) { return fract(sin(i * 127.1 + 311.7) * 43758.5453); }
float h2(vec2 c) { return fract(sin(dot(c, vec2(127.1, 311.7))) * 43758.5453); }
float no(vec2 q) {
	vec2 i = floor(q);
	vec2 f = q - i;
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y);
}
float lens(float x) { return sin(clamp(x, 0.0, 1.0) * PI); }

float fire(vec2 u) {
	float d = length(u);
	if (d < r0 * .6 || d > R * 1.25) return -1.0;
	float q = (d - r0) / (R - r0) / max(k, .05);
	float b = atan(-u.y, -u.x) + sway * q * q + (no(vec2(d * 7.0 - s * sp + sd, atan(u.y, -u.x) * 2.0 + 20.0)) - .5) * .5 * max(0.0, q);
	if (abs(b) > hw * 1.15) return -1.0;
	float h = -9.0;
	for (float i = 0.0; i < n; i += 1.0) {
		float x = i / (n - 1.0) * 2.0 - 1.0;
		float l = (.62 + .38 * lens(fract(s * (.9 + .3 * h1(i + sd)) + h1(i * 3.0 + sd)))) * (1.0 - .3 * x * x);
		float t = q / l;
		if (t > 1.0) continue;
		t = max(0.0, t);
		h = max(h, (1.0 - pow(t, 1.25)) * 1.06 - abs(b - x * hw * .9 - .07 * sin(s * 3.1 + i * 2.0 + sd)) / (hw / n * (1.25 + .5 * h1(i * 5.0 + sd))) * (.28 + .75 * t));
	}
	return h + .34 * (no(vec2(u.x * 9.0 + s * sp * cos(b) + sd + 40.0, u.y * 9.0 + 30.0)) - .5);
}

void vertex() {
	p = (UV - .5) * 2.0 * half_;
	tint = COLOR;
}

void fragment() {
	float px = .034;
	float h = fire(p);
	vec3 c = vec3(.29, .078, .031);
	float a = 1.0;
	if (h < .07) {
		float m = max(max(fire(p + vec2(px, 0)), fire(p - vec2(px, 0))), max(fire(p + vec2(0, px)), fire(p - vec2(0, px))));
		a = smoothstep(.05, .09, m);
	} else {
		h += .22 * hot;
		c = h > .86 ? vec3(1, .965, .8) : h > .6 ? vec3(1, .847, .376) : h > .38 ? vec3(1, .67, .17) : h > .2 ? vec3(.933, .416, .125) : vec3(.7, .19, .102);
	}
	COLOR = vec4(c, a) * tint;
}

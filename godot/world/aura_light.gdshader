shader_type canvas_item;
render_mode unshaded;
// The rounds of daylight of light's aura (v0.215): who = [x, y, how far it reaches, how strong], in squares from you; where they cross, whiter; `f` how far into a beat (0 to 1, or less than 0).
uniform float s = 0.0;
uniform float f = -1.0;
uniform vec4 who[16];
uniform int many = 0;
varying vec2 q;
float h2(vec2 p) { p = mod(p, 289.0); vec3 a = fract(vec3(p.xyx) * .1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 p) { vec2 i = floor(p), g = p - i; g = g * g * (3.0 - 2.0 * g); return mix(mix(h2(i), h2(i + vec2(1, 0)), g.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), g.x), g.y); }
float n3(vec2 p) { return .62 * vn(vec2(.79 * p.x - .61 * p.y, .61 * p.x + .79 * p.y) + 50.0) + .38 * vn(1.9 * vec2(.44 * p.x - .9 * p.y, .9 * p.x + .44 * p.y) + vec2(9, 70)); }
float ss(float a, float b, float x) { return smoothstep(0.0, 1.0, clamp((x - a) / (b - a), 0.0, 1.0)); }
void vertex() { q = VERTEX / 48.0; }
void fragment() {
	float m = 0.0, b = 0.0;
	for (int i = 0; i < many; i++) {
		vec2 x = q - who[i].xy; float R = who[i].z, r = length(x); if (r > R * 1.1 || R < .05) continue;
		vec2 d = x / max(r, 1e-4); float w = s * .16 * (i == 0 ? 1.0 : -1.0); d = vec2(d.x * cos(w) - d.y * sin(w), d.x * sin(w) + d.y * cos(w));
		float n = .8 * n3(d * 2.2 + vec2(s * .2 + who[i].x, 20.0 + s * .14)) + .2 * n3(d * 6.0 + vec2(s * .29 + 9.0, 35.0 + s * .2)), edge_ = R * (.90 + .20 * (n - .5));
		m += who[i].w * ss(0.0, .85 * min(1.0, R / 2.0), edge_ - r + .08) * (.62 + .26 * ss(.30, .66, n) * min(1.0, r * 2.0) + 1.25 * pow(max(0.0, 1.0 - r / R), 1.4));
		if (f >= 0.0) { float D = R * .98 * (1.0 - pow(1.0 - min(1.0, f / .62), 3.0)), e = (D - r) / (R * .34); if (e > -.22 && e < 1.0) b += who[i].w * (1.0 - min(1.0, f / .75)) * (e < 0.0 ? 1.0 + e / .22 : pow(1.0 - e, 1.6)) * (.7 + .6 * n); }
	}
	float v = min(1.0, .42 * m + .5 * b);
	vec3 c = mix(vec3(.90, .68, .20), vec3(1.0, .93, .62), ss(.25, 1.0, v));
	COLOR = vec4(c, min(.80, .12 * min(1.0, m * 2.0) + .72 * v));
}

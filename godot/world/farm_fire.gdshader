shader_type canvas_item;
// The fire on Pell's roof (v0.208), as the Cartographer draws it, seen from straight above: no tongues, but light that boils along the rim of each hole, in flat colours.
uniform float lean = 0.0;
uniform vec2 way[12];        // which way each one leans
uniform float clip = -1.0;  // how far in from the walls something has covered it already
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
float turned(vec2 p) { return fbm(vec2(.79 * p.x - .61 * p.y + 50.0, .61 * p.x + .79 * p.y + 50.0)); }
float boil(vec2 p, float t, float k) { return .5 * (turned(p * k + vec2(-t * 1.15, t * 1.3)) + fbm(vec2(.9 * p.x + .44 * p.y, .9 * p.y - .44 * p.x) * k * 1.15 + vec2(t * 1.25 + 9.0, -t * 1.1 + 4.0))); }
float rim(float d, float w) { return 1.0 - abs(d - .14) / w; }
void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * HALF;
	int w; float inside, d = deep(p, w, inside), t = TIME, k = fires[w].w;
	float wall = min(HALF.x - abs(p.x), HALF.y - abs(p.y));
	COLOR = vec4(0.0);
	if (k > .02 && wall > .05 && wall > clip - .17 && d > -.22 - .6 * lean && d < .8) {
		float dd = d - .42 * (1.0 - min(1.0, k)), b = rim(dd, .34 * max(1.0, k)), q = 1.0 - .55 * lean;
		vec2 to = way[w];
		if (lean > .03) for (int n = 1; n < 15; n++) {
			float u = float(n) * .046 * lean, e; int o;
			b = max(b, rim(deep(p - to * u, o, e), .34) - u * .75);
		}
		vec2 s = vec2(p.x * (to.x * to.x * q + to.y * to.y), p.y * (to.y * to.y * q + to.x * to.x)) - to * lean * t * 1.6;
		float v = .62 * b + 1.9 * (boil(s, t, 2.8) - .5) - .12 - 1.15 * (1.0 - min(1.0, k)) - .75 * (1.0 - smoothstep(-.15, .42, inside - .5 * (boil(p, t * 1.3, 1.7) - .4)));
		if (v > 0.0) {
			vec3 c = vec3(125, 31, 16);
			c = mix(c, vec3(201, 58, 23), smoothstep(.05, .09, v));
			c = mix(c, vec3(240, 102, 42), smoothstep(.15, .19, v));
			c = mix(c, vec3(255, 154, 46), smoothstep(.29, .33, v));
			c = mix(c, vec3(255, 201, 92), smoothstep(.45, .49, v));
			c = mix(c, vec3(255, 240, 176), smoothstep(.62, .66, v));
			COLOR = vec4(c / 255.0, min(1.0, v / .03));
		}
	}
}

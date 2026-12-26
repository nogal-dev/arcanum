shader_type canvas_item;
// The arm of lava that fills the ravine (v0.139, world/ash_secrets.gd): it runs along four points, spreads into a pool and goes black.
// The same lava as the great night's (spill.gdshader), without its maps. Lengths in squares.
uniform vec2 squares;
uniform vec2 pts[4];
uniform float head;
uniform float wide;
uniform float pool;
uniform float cold;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
vec2 plates(vec2 p) {
	vec2 g = floor(p), f = fract(p);
	float a = 9.0, b = 9.0, who = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = vec2(float(x), float(y));
		float h = hash(g + c);
		float d = length(c + vec2(h, hash(g + c + 17.0)) * .8 + .1 - f);
		if (d < a) { b = a; a = d; who = h; } else if (d < b) b = d;
	}
	return vec2(b - a, who);
}
vec2 lava(vec2 p) {
	float n = noise(p * .8) * .55 + noise(p * 1.9 + 7.0) * .3 + noise(p * 4.1) * .15;
	vec2 k = plates(p * .8 + n * .7);
	return vec2(n + .1 * (1.0 - smoothstep(.0, .12, k.x)), step(.62, k.y) * smoothstep(.10, .15, k.x));
}

void fragment() {
	vec2 p = UV * squares;
	float d = -9.0, run = 0.0, along = 0.0, off = 9.0;
	vec2 go = vec2(0.0, -1.0);
	for (int i = 0; i < 3; i++) {
		vec2 e = pts[i + 1] - pts[i];
		float l = length(e), left = head - run;
		if (left > 0.0) {
			float u = clamp(dot(p - pts[i], e / l), 0.0, min(l, left)), g = length(p - pts[i] - e / l * u);
			if (wide * .5 - g > d) { d = wide * .5 - g; go = e / l; along = run + u; off = g; }
		}
		run += l;
	}
	if (pool > 0.0) d = max(d, pool - length((p - pts[3]) * vec2(.86, 1.12)));
	d += ((noise(p * .9) - .5) * 1.1 + (noise(p * 2.3 + 5.0) - .5) * .5) * .7;
	if (d < -.6) discard;
	go *= 1.0 - cold;
	float a = fract(TIME * .14), b = fract(a + .5);
	vec2 l = mix(lava(p * .9 - go * a * 2.6), lava(p * .9 - go * b * 2.6 + 31.0), abs(a * 2.0 - 1.0));
	float hot = l.x + .06 * sin(TIME * .9 + noise(p * .5) * 9.0);
	vec3 c = mix(vec3(.62, .13, .04), vec3(.90, .33, .06), smoothstep(.28, .5, hot));
	c = mix(c, vec3(1.0, .62, .15), smoothstep(.54, .68, hot));
	c = mix(c, vec3(1.0, .88, .50), smoothstep(.74, .86, hot));
	c = mix(c, vec3(.17, .12, .12) + .10 * noise(p * 5.0), smoothstep(.4, .62, l.y) * .94);
	c = mix(c, vec3(.33, .08, .05), (1.0 - smoothstep(.05, .4, d)) * .8);
	float rope = sin(along * 5.0 + noise(p * .6) * 9.0 + off * off * 1.6) * .5 + .5;
	vec2 crack = plates(p * .8 + noise(p * 1.3) * .5);
	vec3 black = mix(vec3(.16, .145, .155), vec3(.27, .245, .255), rope * .55 + noise(p * 3.0) * .45);
	black = mix(black, vec3(.09, .08, .085), 1.0 - smoothstep(.02, .09, crack.x));
	black += vec3(.95, .32, .06) * (1.0 - smoothstep(.0, .07, crack.x)) * (1.0 - smoothstep(.55, 1.0, cold));
	black *= 1.0 - .45 * (1.0 - smoothstep(.0, .3, d));
	c = mix(c, black, smoothstep(.0, .75, cold + (l.y - .5) * .3 * (1.0 - cold)));
	COLOR = d < 0.0 ? vec4(mix(vec3(.85, .28, .08), vec3(.05), max(cold, .25)), smoothstep(-.4, .02, d) * .42) : vec4(c, 1.0);
}

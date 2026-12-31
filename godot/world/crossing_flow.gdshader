shader_type canvas_item;
// The river lower or higher than it was, and the lava out of its bed (v0.196): what 0 the river drawn into a thread, its bed bare;
// 1 the river over both banks; 2 the lava grown. k: how far it has got. burnt: what it leaves behind on the ground as it goes back.
uniform int what = 0;
uniform vec2 size;
uniform float half_range = 160.0;
uniform float k = 0.0;
uniform float burnt = 0.0;
uniform float wide = 140.0;      // how far beyond the shore
uniform float width = 300.0;     // the river's own
uniform vec2 way = vec2(0.0, 1.0);      // the way it runs

// in the marsh, where the tide really puts the water (marsh_water.gdshader): the heights of its ground and the water's
uniform sampler2D heights_of : filter_linear, repeat_disable;
uniform vec4 told;
uniform vec4 heights;
uniform vec2 zone = vec2(0.0);      // its size, in units; 0: no tide
uniform float level = 0.0;
uniform vec2 corner;

float height(vec2 uv) {
	float r = texture(heights_of, uv).r * 255.0;
	if (r < told.y) return mix(heights.x, heights.y, r / told.y);
	if (r < told.z) return mix(heights.y, heights.z, (r - told.y) / (told.z - told.y));
	return mix(heights.z, heights.w, (r - told.z) / (told.w - told.z));
}

float h(vec2 q) { return fract(sin(dot(q, vec2(41.3, 289.1))) * 43758.5); }
float n(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
// how far from the nearest edge between two stones, and which stone
vec2 plates(vec2 p) {
	vec2 g = floor(p), f = fract(p);
	float a = 9.0, b = 9.0, who = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = vec2(float(x), float(y));
		float s = h(g + c);
		float d = length(c + vec2(s, h(g + c + 17.0)) * .8 + .1 - f);
		if (d < a) { b = a; a = d; who = s; } else if (d < b) b = d;
	}
	return vec2(b - a, who);
}
vec4 over(vec4 a, vec4 b) { float o = b.a + a.a * (1.0 - b.a); return vec4(mix(a.rgb, b.rgb, b.a / max(o, .001)), o); }
// streaks that run along it: l how far along, c across, both in squares
float run(float l, float c, float pace) { return smoothstep(.70, .78, n(vec2(c * 7.0, l * .9 - TIME * pace)) * .72 + n(vec2(c * 15.0 + 4.0, l * 1.7 - TIME * pace * 1.3)) * .34); }

vec4 bed(vec2 p, float d) {
	float l = dot(p, way), c0 = dot(p, vec2(way.y, -way.x));
	if (d < 0.0) return vec4(0.0);
	float in_ = d / (width / 48.0 * .5);      // 0 at the shore, 1 in the middle
	float w = .13 * (n(vec2(l * 1.1, c0 * .4)) * 2.0 - 1.0) + .05 * (n(p * 3.7) * 2.0 - 1.0);
	vec3 c = mix(vec3(.553, .463, .314), vec3(.435, .357, .239), smoothstep(.24, .27, in_ + w));
	c = mix(c, vec3(.329, .271, .184), smoothstep(.47, .50, in_ + w * 1.2));
	c = mix(c, vec3(.247, .208, .145), smoothstep(.65, .68, in_ - w));
	c *= mix(1.0, .86, smoothstep(.62, .7, n(vec2(c0 * 5.0, l * 1.1))));
	// gravel, in banks
	vec2 g = plates(p * 7.0);
	float many = smoothstep(.45, .7, n(p * 1.6 + 9.0)) * (1.0 - smoothstep(.5, .8, in_));
	float stone = step(1.0 - .55 * many, g.y) * smoothstep(.16, .22, g.x);
	c = mix(c, mix(vec3(.42, .39, .34), vec3(.70, .65, .56), fract(g.y * 37.0)), stone);
	// what is left of it: the river itself, seen shallower, in a thread that winds
	float half_ = mix(1.04, .27, pow(k, .8)) + .06 * k * (n(vec2(l * .8, c0 * .4)) * 2.0 - 1.0);
	float water = in_ - (1.0 - half_) + .02 * k * (n(vec2(l * 3.1, c0 * .6)) * 2.0 - 1.0);
	c = mix(c, vec3(.173, .141, .09), .55 * smoothstep(-.14, -.06, water) * k);
	vec4 o = vec4(c, 1.0);
	float e = smoothstep(-.004, .012, water);
	vec4 thin = vec4(mix(vec3(.44, .66, .73), vec3(.42, .45, .38), .35), .42 * k);
	thin = over(thin, vec4(.85, .93, .96, .75 * k * run(l, c0, 1.4)));
	o = mix(o, thin, e);
	float lip = smoothstep(.014, .004, abs(water)) * step(.38, n(vec2(l * 1.7, TIME * .15)));
	return over(o, vec4(.9, .96, .98, .8 * lip * k));
}

vec4 flood(vec2 p, float d) {
	if (d < -wide / 48.0 * 1.1) return vec4(0.0);
	float l = dot(p, way), c0 = dot(p, vec2(way.y, -way.x));
	float far = wide / 48.0 * (.78 + .22 * (n(vec2(l * .8, c0 * .35)) * 2.0 - 1.0) + .09 * (n(p * 2.7) * 2.0 - 1.0));
	float o = d + far * smoothstep(0.0, 1.0, k * 1.9 - .9 * n(vec2(l * .75, c0 * .3 + 8.0))) + .03 * sin(TIME * 1.6 + l * 2.2) * k;
	vec4 c = vec4(0.0);
	float wet = d + far;
	if (d < 0.0) c = vec4(.10, .17, .10, burnt * (.17 * smoothstep(0.0, .06, wet) + .14 * smoothstep(.3, .36, wet)));
	if (o < 0.0 || k <= 0.0) return c;
	float shown = clamp(k * 5.0, 0.0, 1.0);
	float w = .12 * (n(p * 1.7) * 2.0 - 1.0);
	vec4 s = vec4(.365, .58, .65, .5);
	s = over(s, vec4(.2, .443, .604, .3 * smoothstep(.2, .32, o + w)));
	s = over(s, vec4(.2, .443, .604, .32 * smoothstep(.75, .9, o + w)));
	s = over(s, vec4(.2, .443, .604, .4 * smoothstep(1.35, 1.5, o + w)));
	// where the river was it is still itself, only without a hard bank
	float still = smoothstep(-.1, .45, d + w);
	if (zone.x > 0.0) still *= smoothstep(.0, .12, level - height((corner + p * 48.0) / zone));
	s.a *= 1.0 - .72 * still;
	s = over(s, vec4(.88, .95, .97, .36 * run(l, c0, d > 0.0 ? 1.5 : .6)));
	s.a *= shown;
	float lip = smoothstep(.075, .03, abs(o - .04)) * (.55 + .45 * n(vec2(l * 1.6 + TIME * .2, 4.0)));
	float froth = 0.0;
	if (o < .22) {
		vec2 g = plates(p * 6.0 + 3.0);
		froth = step(.80, g.y) * smoothstep(.12, .2, g.x) * smoothstep(.22, .05, o);
	}
	return over(s, vec4(.93, .97, .99, max(lip, froth * .8)));
}

float hot(vec2 p) { return n(p * .8) * .55 + n(p * 1.9 + 7.0) * .3 + n(p * 4.1) * .15; }

vec4 lava(vec2 p, float d) {
	float l = dot(p, way), c0 = dot(p, vec2(way.y, -way.x));
	float far = wide / 48.0 * (.86 + .16 * (n(vec2(l * .9, c0 * .4)) * 2.0 - 1.0) + .08 * (n(p * 2.9) * 2.0 - 1.0));
	float o = d + (far + .1) * k - .1 * step(.001, k) + .02 * sin(TIME * 1.1 + l * 2.0) * k;
	vec4 c = vec4(0.0);
	if (d < 0.05) {
		float was = d + far + .1 * (n(p * 3.0) - .5);
		c = vec4(.07, .043, .035, burnt * (.4 * smoothstep(0.0, .05, was) + .35 * smoothstep(.28, .33, was)));
		vec2 g = plates(p * 6.0);
		c = over(c, vec4(mix(vec3(.14, .12, .115), vec3(.29, .25, .22), fract(g.y * 31.0)), burnt * step(.86, g.y) * smoothstep(.15, .2, g.x) * step(.05, was)));
		c = over(c, vec4(.96, .54, .15, burnt * step(.95, g.y) * smoothstep(.10, .04, abs(g.x - .3)) * step(.05, was) * (.5 + .5 * sin(TIME * 3.0 + g.y * 90.0))));
	}
	if (k <= 0.0) return c;
	c = over(c, vec4(.10, .03, .012, .6 * smoothstep(-.42, -.05, o) * clamp(k * 4.0, 0.0, 1.0)));
	c = mix(c, vec4(.165, .078, .05, 1.0), smoothstep(-.11, -.09, o));
	c = mix(c, vec4(.48, .14, .03, 1.0), smoothstep(-.055, -.04, o));
	c = mix(c, vec4(1.0, .77, .35, 1.0), smoothstep(-.02, -.005, o));
	if (o < .012) return c;
	// it creeps out, slower at the sides, under plates of skin
	vec2 q = p + 40.0 - way * TIME * .32 + .3 * vec2(n(p), n(p + 9.0));
	float a = hot(q) + .06 * sin(TIME * .9 + n(p * .5) * 9.0);
	vec3 s = mix(vec3(.62, .13, .04), vec3(.90, .33, .06), smoothstep(.28, .5, a));
	s = mix(s, vec3(1.0, .62, .15), smoothstep(.54, .68, a));
	s = mix(s, vec3(1.0, .88, .50), smoothstep(.74, .86, a));
	vec2 g = plates(q * .9);
	s = mix(s, vec3(.35, .07, .02), step(.84, g.y) * smoothstep(.07, .11, g.x) * .9);
	s = mix(s, vec3(.17, .12, .12) + .10 * n(p * 5.0), step(.84, g.y) * smoothstep(.13, .17, g.x));
	// (in its own bed the lava underneath goes on being seen)
	return vec4(s, 1.0 - smoothstep(.15, .7, d));
}

void fragment() {
	vec2 at = UV * size;
	vec4 t = texture(TEXTURE, UV);
	float d = (t.r * 255.0 - 128.0) / 127.0 * half_range / 48.0;
	vec2 p = at / 48.0;
	COLOR = what == 0 ? bed(p, d) : what == 1 ? flood(p, d) : lava(p, d);
	if (what == 0) COLOR.a *= smoothstep(0.0, .06, k) * smoothstep(0.0, .03, d);
}

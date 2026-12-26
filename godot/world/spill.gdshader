shader_type canvas_item;
// The great night's lava (v0.137, world/spill_art.gd): as the one that came to the farm (flow.gdshader), three times as wide, down one of two
// beds, with the place where it can be held, whose skin goes black from side to side, and the pool over what it has come to. Its maps are made by
// tools/carto/ash.py (spill). Lengths in squares.
uniform sampler2D main_map : filter_nearest, repeat_disable;
uniform sampler2D way_map : filter_linear, repeat_disable;
uniform vec2 squares;
uniform float head;
uniform float wide;
uniform float pool;           // how far it has spread at its end
uniform vec2 pool_at;
uniform float cold;
uniform vec2 neck;            // where it is held, and how much of its skin is made
uniform float skin;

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
// how far along the bed, and how far from its middle: read by hand between texels, since the two bytes can't be mixed by themselves
vec2 bed(vec2 uv) {
	ivec2 n = textureSize(main_map, 0);
	vec2 q = uv * vec2(n) - .5;
	ivec2 i = ivec2(floor(q));
	vec2 f = q - floor(q), o = vec2(0.0);
	for (int y = 0; y < 2; y++) for (int x = 0; x < 2; x++) {
		vec3 t = texelFetch(main_map, clamp(i + ivec2(x, y), ivec2(0), n - 1), 0).rgb;
		o += vec2(floor(t.r * 255.0 + .5) + t.g * 255.0 / 256.0, t.b * 10.0) * (x == 0 ? 1.0 - f.x : f.x) * (y == 0 ? 1.0 - f.y : f.y);
	}
	return o;
}
// how far inside a stream this is (below 0, outside), with a round end
float stream(float s, float off, float end, float half_) {
	float over = s - (end - half_);
	return half_ - (over > 0.0 ? length(vec2(over, off)) : off);
}

void fragment() {
	vec2 p = UV * squares;
	float wob = (noise(p * .5) - .5) * 1.8 + (noise(p * 1.7 + 5.0) - .5) * .7;
	vec2 m = bed(UV);
	float d = head > 0.0 ? stream(m.x, m.y, head, wide * .5) : -9.0;
	if (pool > 0.0) d = max(d, pool - length(p - pool_at));
	d += wob * .6;
	if (d < -1.0) discard;
	float shut = skin * (1.0 - smoothstep(4.6, 6.2, length(p - neck) + (noise(p * 1.4) - .5) * 1.6));
	float col = max(cold, shut);
	vec2 go = (texture(way_map, UV).rg - .502) * 2.0 * (1.0 - col);
	float a = fract(TIME * .14), b = fract(a + .5);
	vec2 l = mix(lava(p * .8 - go * a * 2.6), lava(p * .8 - go * b * 2.6 + 31.0), abs(a * 2.0 - 1.0));
	float hot = l.x + .06 * sin(TIME * .9 + noise(p * .5) * 9.0);
	vec3 c = mix(vec3(.62, .13, .04), vec3(.90, .33, .06), smoothstep(.28, .5, hot));
	c = mix(c, vec3(1.0, .62, .15), smoothstep(.54, .68, hot));
	c = mix(c, vec3(1.0, .88, .50), smoothstep(.74, .86, hot));
	c = mix(c, vec3(.17, .12, .12) + .10 * noise(p * 5.0), smoothstep(.4, .62, l.y) * .94);
	// its front is the hottest, and rolls its own crust under
	float front = head > 0.0 ? smoothstep(3.4, .4, head - m.x) * step(m.y, wide) * (1.0 - col) : 0.0;
	c = mix(c, vec3(1.0, .70, .24), front * .45 * smoothstep(.0, .5, d));
	float rim = 1.0 - smoothstep(.05, .5, d + (noise(p * 2.6) - .5) * .35);
	c = mix(c, vec3(.33, .08, .05), rim * .8);
	// what it is once cold: black, in ropes, with a last glow in its cracks
	float rope = sin(m.x * 5.0 + noise(p * .6) * 9.0 + m.y * m.y * 1.6) * .5 + .5;
	vec2 crack = plates(p * .62 + noise(p * 1.3) * .5);
	vec3 black = mix(vec3(.16, .145, .155), vec3(.27, .245, .255), rope * .55 + noise(p * 3.0) * .45);
	black = mix(black, vec3(.09, .08, .085), 1.0 - smoothstep(.02, .09, crack.x));
	black += vec3(.95, .32, .06) * (1.0 - smoothstep(.0, .07, crack.x)) * (1.0 - smoothstep(.55, 1.0, col));
	black *= 1.0 - .45 * (1.0 - smoothstep(.0, .35, d));
	c = mix(c, black, smoothstep(.0, .75, col + (l.y - .5) * .3 * (1.0 - col)));
	float shade = smoothstep(-.42, .02, d);
	COLOR = d < 0.0 ? vec4(mix(vec3(.85, .28, .08), vec3(.05), max(col, .25)), shade * .42 * step(.001, head)) : vec4(c, 1.0);
}

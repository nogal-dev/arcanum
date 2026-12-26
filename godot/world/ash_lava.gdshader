shader_type canvas_item;
// The Cinder Road's lava (v0.132): it runs down the river, creeps round the goats' rock and barely stirs in the lake where it ends, under
// black plates. plan (made by tools/carto/ash.py, six texels a square): red and green the way it goes, blue how far in from the edge.
uniform sampler2D plan : filter_linear, repeat_disable;
uniform vec2 squares;

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// how far from the nearest crack between plates (0 on it), and which plate this is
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
// x: how hot it is there; y: how much of a black plate floats on it
vec2 lava(vec2 p, float still) {
	float n = noise(p * .8) * .55 + noise(p * 1.9 + 7.0) * .3 + noise(p * 4.1) * .15;
	vec2 k = plates(p * .8 + n * .7);
	float crust = step(mix(.80, .30, still), k.y) * smoothstep(.10, .15, k.x);
	return vec2(n + .25 * (1.0 - smoothstep(.0, .12, k.x)) * (.3 + still), crust);
}

void fragment() {
	vec3 t = texture(plan, UV).rgb;
	float d = (t.b - .502) * 5.0;
	if (d < 0.0) discard;
	vec2 p = UV * squares, go = (t.rg - .502) * 2.0;
	float still = 1.0 - smoothstep(.1, .8, length(go));
	// carried along in two overlapping goes, so that it never stretches
	float a = fract(TIME * .16), b = fract(a + .5);
	vec2 l = mix(lava(p - go * a * 3.6, still), lava(p - go * b * 3.6 + 31.0, still), abs(a * 2.0 - 1.0));
	float hot = l.x + .06 * sin(TIME * .9 + noise(p * .5) * 9.0);
	vec3 c = mix(vec3(.62, .13, .04), vec3(.90, .33, .06), smoothstep(.28, .5, hot));
	c = mix(c, vec3(1.0, .62, .15), smoothstep(.54, .68, hot));
	c = mix(c, vec3(1.0, .88, .50), smoothstep(.74, .86, hot));
	c = mix(c, vec3(.17, .12, .12) + .10 * noise(p * 5.0), smoothstep(.4, .62, l.y) * .94);
	// it cools against the bank
	float rim = 1.0 - smoothstep(.05, .5, d + (noise(p * 2.6) - .5) * .35);
	c = mix(c, vec3(.33, .08, .05), rim * .8);
	COLOR = vec4(c, smoothstep(0.0, .10, d));
}

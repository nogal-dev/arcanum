shader_type canvas_item;
// The lava that climbs over the goats' rock (v0.134): the look of ash_lava, creeping inwards. UV: the place, in squares; COLOR.r: how far
// it is from its lip (0) to the old edge (1).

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

void fragment() {
	vec2 p = UV;
	float d = COLOR.r;
	float n = noise(p * .8 + TIME * .05) * .55 + noise(p * 1.9 + 7.0 - TIME * .07) * .3 + noise(p * 4.1) * .15;
	vec2 k = plates(p * .9 + n * .7);
	float crust = step(.45, k.y) * smoothstep(.10, .15, k.x);
	float hot = n + .2 * (1.0 - smoothstep(.0, .12, k.x)) + .05 * sin(TIME * .9 + n * 9.0);
	vec3 c = mix(vec3(.62, .13, .04), vec3(.90, .33, .06), smoothstep(.28, .5, hot));
	c = mix(c, vec3(1.0, .62, .15), smoothstep(.54, .68, hot));
	c = mix(c, vec3(1.0, .88, .50), smoothstep(.74, .86, hot));
	c = mix(c, vec3(.17, .12, .12) + .10 * noise(p * 5.0), smoothstep(.4, .62, crust) * .94);
	// its lip: ragged, bright, with a dark thread before it
	float e = d + (noise(p * 3.2) - .5) * .5;
	if (d < .5 && e < -.02) discard;
	c = mix(vec3(1.0, .80, .38), c, smoothstep(.0, .22, e));
	c = mix(vec3(.16, .08, .07), c, smoothstep(-.02, .05, e));
	COLOR = vec4(c, 1.0);
}

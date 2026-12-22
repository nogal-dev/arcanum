shader_type canvas_item;
// The Drowned Archive's water in one room: it covers the floor below its level, darker the deeper, with a pale line
// along whatever stands out of it. heights: the floor's levels, one texel a square (3 or more never gets wet).
uniform sampler2D heights : filter_nearest;
uniform vec2 at;       // the room's corner, in squares
uniform vec2 box;      // its size, in squares
uniform vec2 whole;    // the floor's size, in squares
uniform float level = 0.0;
uniform float ice = 0.0;
uniform vec2 flow = vec2(0.0);
uniform float drop = 0.0; // the quay over it: the wall's face, north, shows as far down as the water

float ground(vec2 p) { return texture(heights, p / whole).r * 255.0; }
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// thin bright lines that wander, as light on a pool's floor
float gleam(vec2 p) {
	float a = noise(p + vec2(TIME * .21, TIME * .13)), b = noise(p * 1.7 - vec2(TIME * .17, -TIME * .19));
	return pow(1.0 - abs(a + b - 1.0), 14.0);
}

void fragment() {
	vec2 p = at + UV * box;
	float depth = level - ground(p);
	float face = max(0.0, drop - level) * .42;
	if (depth < .02 || p.y - at.y < face) discard;
	vec2 q = p - flow * TIME * 1.4;
	float shore = 0.0;
	for (int k = 0; k < 8; k++) {
		float a = float(k) * .7854;
		vec2 o = vec2(cos(a), sin(a)) * (.2 + .07 * sin(TIME * 1.3 + p.x * 2.0 + p.y * 1.4));
		if (ground(p + o) >= level - .02) shore += .25;
	}
	if (drop > 0.0) shore += 1.0 - smoothstep(.04, .2, p.y - at.y - face);
	shore = min(shore, 1.0);
	vec3 shallow = vec3(.24, .50, .56), deep = vec3(.035, .13, .20);
	float k = smoothstep(0.0, 2.0, depth);
	vec3 c = mix(shallow, deep, k);
	float l = gleam(q * .8) * (1.0 - .55 * k);
	c += vec3(.30, .48, .48) * l * .7;
	c = mix(c, vec3(.62, .82, .84), shore * .55);
	float a = mix(.34, .9, k) + shore * .25;
	if (ice > 0.0) {
		// frost: pale, with long cracks
		float n = noise(p * .9) * .6 + noise(p * 3.1) * .4;
		float crack = smoothstep(.035, .0, abs(noise(p * .55 + 7.0) - .5)) + smoothstep(.03, .0, abs(noise(p * 1.2 + 31.0) - .5)) * .6;
		vec3 f = mix(vec3(.55, .74, .84), vec3(.86, .95, .99), n) + crack * .16;
		c = mix(c, f, ice);
		a = mix(a, .93, ice);
	}
	COLOR = vec4(c, min(a, 1.0));
}

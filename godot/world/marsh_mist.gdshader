shader_type canvas_item;
// The mist that never leaves the drowned wood.
uniform vec2 squares;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = UV * squares, w = vec2(TIME * .16, TIME * .05);
	float n = noise(p * .13 + w * .4) * .55 + noise(p * .3 - w) * .3 + noise(p * .7 + w * 1.6) * .15;
	float edge = 1.0 - smoothstep(.45, 1.0, length((UV - .5) * 2.0) + (noise(p * .2) - .5) * .4);
	COLOR = vec4(.80, .86, .86, edge * smoothstep(.34, .8, n) * .5);
}

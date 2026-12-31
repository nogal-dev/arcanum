shader_type canvas_item;
// Steam, smoke and dust at the crossings: round puffs that melt into one another and fray. COLOR is their light tone.
varying vec2 at;

float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 q) { return n(q) * .55 + n(q * 2.1 + 7.0) * .29 + n(q * 4.3 + 3.0) * .16; }

void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	float r = 1.0 - dot(q, q);
	float f = r * 1.25 + 1.1 * fbm(fract(at / 9600.0) * 480.0 + vec2(-TIME * .5, TIME * .6)) - .95;
	float a = r <= 0.0 ? 0.0 : .5 * smoothstep(-.02, .12, f) + .3 * smoothstep(.36, .5, f) + .12 * smoothstep(.74, .86, f);
	COLOR = vec4(mix(COLOR.rgb * .8, COLOR.rgb, smoothstep(.35, .8, f)), a * COLOR.a);
}

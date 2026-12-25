shader_type canvas_item;
// The fog of "The sinking road": all there is but what is near you; it thickens until there is nothing (white).
uniform vec2 from;
uniform vec2 size;
uniform vec2 you;
uniform float clear = 300.0;
uniform float dens = 0.0;
uniform float white = 0.0;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = from + UV * size, q = p / 48.0, w = vec2(TIME * .22, TIME * .07);
	float n = noise(q * .16 + w * .5) * .5 + noise(q * .42 - w) * .32 + noise(q * 1.1 + w * 1.7) * .18;
	float d = distance(p, you) + (n - .5) * 190.0;
	float a = smoothstep(clear * .62, clear * 1.75, d) * (.90 + .1 * n);
	a = max(a, .16 + .10 * n) * dens;
	a = mix(a, 1.0, smoothstep(0.0, 1.0, white));
	vec3 c = mix(vec3(.33, .40, .45), vec3(.49, .56, .60), n);
	COLOR = vec4(mix(c, c * 1.22 + .04, white), a);
}

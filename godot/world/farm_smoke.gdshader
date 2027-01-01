shader_type canvas_item;
// The smoke of Pell's fire (v0.208), as the Cartographer draws it: dark, thick where it is born, and carried off; what is under it is still seen.
uniform vec4 fires[12];      // where, how far it has burnt, how much smoke it gives
uniform int many = 4;
uniform vec2 from;          // the corner, in squares from the middle of the house
uniform vec2 size;
uniform vec2 drift = vec2(1.0, -1.15);
uniform float thick = .58;
float hash(vec2 p) { p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 p) { return .55 * noise(p) + .29 * noise(p * 2.1 + vec2(7, 3)) + .16 * noise(p * 4.3 + vec2(1, 9)); }
float rnd(float i) { return fract(sin(i * 127.1 + 3.7) * 43758.5453); }
void fragment() {
	vec2 p = from + UV * size;
	float f = 0.0, t = TIME, few = 1.5 * min(1.0, 2.2 / sqrt(float(many)));
	for (int i = 0; i < many; i++) {
		if (fires[i].w <= .02 || fires[i].z <= .1) continue;
		float I = float(i);
		// (nothing of this one gets this far)
		if (distance(p, fires[i].xy + drift * 1.1) > 3.6 + fires[i].z * 1.6) continue;
		for (int j = 0; j < 7; j++) {
			float J = float(j), z = t / 4.2 + J / 7.0 + rnd(I * 3.0), u = fract(z), w = floor(z);
			vec2 at = fires[i].xy + vec2(.15, .1) * drift + (1.9 * drift + vec2(.5 * rnd(w + I + J), -.4 * rnd(w * 3.0 + I + J))) * u;
			float r = fires[i].z * (.3 + .95 * u), d = dot(p - at, p - at) / (r * r * 2.5);
			if (d < 1.0) f = max(f, (1.0 - d) * few * fires[i].w * pow(1.0 - u, .6) * min(1.0, u * 2.4));
		}
	}
	COLOR = vec4(0.0);
	if (f > 0.0) {
		float z = f * 1.2 + 1.1 * fbm(p * 2.4 + vec2(-t * .35, t * .42)) - .95;
		if (z > 0.0) COLOR = vec4(mix(vec3(30, 27, 26), vec3(96, 89, 85), smoothstep(.35, .85, z)) / 255.0, thick * (.5 * smoothstep(-.02, .5, z) + .2 * smoothstep(.4, 1.05, z)));
	}
}

shader_type canvas_item;
// The lake of lava seen from its bank (front_gauge.gd): a level surface up to the far side. deep: how far under your eyes it is, in the
// scene's units, where the post stands; cold: gone out.
uniform float deep = 300.0;
uniform float cold = 0.0;
uniform vec2 size = vec2(1920.0, 1050.0);

float h(vec2 p) { p = fract(p * vec2(.1031, .1030)); p += dot(p, p.yx + 33.33); return fract((p.x + p.y) * p.x * 7.13); }
float n(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
float fbm(vec2 p) { return .55 * n(p) + .28 * n(p * 2.1 + 7.0) + .17 * n(p * 4.3 + 3.0); }

void fragment() {
	vec2 p = UV * size;
	float z = deep / max(p.y, 1.0);
	if (z > 5.0) discard;
	float t = TIME * (1.0 - cold);
	vec2 q = vec2((p.x - 960.0) * z / 230.0 + t * .035, z * 4.2);
	q += .7 * vec2(fbm(q * .7 + t * .02), fbm(q * .7 + 9.0 - t * .017));
	// plates of crust, and what shows between them
	float a = fbm(q * 1.15), b = fbm(q * 2.6 + 20.0);
	float crack = 1.0 - smoothstep(.0, .13, abs(a - .5)), fine = 1.0 - smoothstep(.0, .06, abs(b - .5));
	float hot = clamp(crack + fine * .45 * smoothstep(.36, .5, a), 0.0, 1.0) * (.85 + .15 * sin(t * .8 + a * 20.0));
	vec3 crust = mix(vec3(.10, .055, .06), vec3(.27, .12, .09), b);
	vec3 c = mix(crust, vec3(.86, .25, .06), smoothstep(.05, .5, hot));
	c = mix(c, vec3(1.0, .72, .28), smoothstep(.55, .98, hot));
	c = mix(c, mix(vec3(.09, .08, .09), vec3(.19, .17, .18), b) * (1.0 - .5 * crack), cold);
	c = mix(c, mix(vec3(.72, .27, .13), vec3(.16, .12, .13), cold), smoothstep(2.2, 5.0, z) * .8);
	COLOR = vec4(c, 1.0);
}

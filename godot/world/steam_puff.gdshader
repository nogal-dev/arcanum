shader_type canvas_item;
// The steam that leaves a thing it has hit: rounds that go on, grow, rise towards you and come apart (hit_marks.gd).
uniform vec2 way = vec2(0.0, -1.0);
uniform float seed = 0.0;
uniform float t = 0.0;            // seconds
float hash(float a) { return fract(sin(a * 91.7 + seed) * 43758.5); }
float h2(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
void fragment() {
	vec2 q = (UV - .5) * 2.6;      // squares
	q += .035 * vec2(sin(q.y * 9.0 + t * 1.6 + seed), sin(q.x * 8.0 - t * 1.3 + seed * 2.0)) + .012 * vec2(sin(q.y * 23.0 - t * 2.0), sin(q.x * 21.0 + t * 2.2));
	float k = -1.0, old = 1.0;
	for (float i = 0.0; i < 11.0; i++) {
		float u = (t - i * .07) / (1.2 + .7 * hash(i));
		if (u <= 0.0 || u >= 1.0) continue;
		float a = (hash(i + 20.0) - .5) * 2.6, e = 1.0 - (1.0 - u) * (1.0 - u);
		vec2 dir = mat2(vec2(cos(a), sin(a)), vec2(-sin(a), cos(a))) * way;
		vec2 m = dir * (.04 + (.25 + .45 * hash(i + 40.0)) * e) + vec2(-dir.y, dir.x) * .06 * sin(u * 6.0 + i);
		float r = (.10 + .15 * e) * (.7 + .6 * hash(i + 60.0));
		float d = r - length(q - m) - smoothstep(.45, 1.0, u) * r * (.3 + .9 * noise((q - m) * 5.0 + i * 7.0));
		if (d > k) { k = d; old = u; }
	}
	// soft and see-through: with a hard edge it is ice, with a round one a bubble
	float body = smoothstep(-.01, .045, k) * .5 + smoothstep(.04, .09, k) * .34;
	COLOR = vec4(mix(vec3(.74, .81, .86), vec3(.98, .99, .99), smoothstep(.0, .07, k)), body * (1.0 - smoothstep(.55, 1.0, old)));
}

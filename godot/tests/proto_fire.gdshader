shader_type canvas_item;
render_mode unshaded;
// Fire in flat tones. what 0: the orb flying to the right, with its tail; what 1: the burst (p 0 to 1); what 2: a small tornado from above.
uniform int what = 0;
uniform float p = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;

float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 q) { return n(q) * .55 + n(q * 2.1 + 7.0) * .3 + n(q * 4.3 + 3.0) * .15; }

vec4 tones(float k) {
	// the same five colours as its icon
	if (k > .78) return vec4(1.0, .94, .72, 1.0);
	if (k > .56) return vec4(1.0, .73, .27, 1.0);
	if (k > .34) return vec4(.98, .46, .16, 1.0);
	if (k > .16) return vec4(.76, .19, .10, 1.0);
	if (k > .09) return vec4(.22, .06, .05, .95);
	return vec4(0.0);
}

void fragment() {
	vec2 q = UV * 2.0 - 1.0;
	if (what == 0) {
		vec2 c = q - vec2(.55, 0.0);
		float back = max(-c.x, 0.0);
		float wob = (fbm(vec2(q.x * 3.0 + t * 7.0, q.y * 4.0 + seed)) - .5);
		c.y += wob * back * .55;
		float w = .30 * (1.0 - back / 1.5);
		float body = 1.0 - length(vec2(c.x > 0.0 ? c.x : c.x * .22, c.y * (.30 / max(w, .02)))) / .30;
		float eat = fbm(vec2(q.x * 5.0 + t * 11.0, q.y * 7.0)) * back * 1.15;
		COLOR = tones(clamp(body * 1.1 - eat, 0.0, 1.0));
	} else if (what == 1) {
		float d = length(q);
		float a = atan(q.y, q.x);
		float r = .92 * (1.0 - pow(1.0 - clamp(p * 2.2, 0.0, 1.0), 3.0));
		vec2 dir = q / max(d, .001);
		float edge = fbm(dir * 2.6 + vec2(seed, p * 1.5)) * .55 + fbm(q * 5.0 - dir * p * 4.0 + seed) * .45;
		float body = 1.0 - d / max(r * (.62 + edge * .62), .001);
		float hot = clamp(body * 2.6, 0.0, 1.0) * (1.25 - p * 1.35) + (edge - .5) * .35;
		// it opens from the middle as it dies, and what is left is torn smoke
		float hole = smoothstep(.0, .25, d - (p - .38) * 1.7 + (edge - .5) * .7);
		float on = step(.0, body) * step(.5, hole);
		vec4 c = tones(clamp(hot, .10, 1.0));
		if (hot < .16) c = vec4(.17, .13, .13, .62 * (1.0 - p));
		c.a *= on;
		// a flash at the very start
		if (p < .10 && d < r * .9) c = vec4(1.0, .97, .86, 1.0);
		COLOR = c;
	} else {
		vec4 c = vec4(0.0);
		// thin threads of air wound round a funnel that sways: the higher, the wider and the clearer
		for (int i = 0; i < 16; i++) {
			float f = float(i) / 15.0;
			vec2 mid = vec2(sin(t * 3.0 - f * 3.4), cos(t * 2.3 - f * 3.0)) * .17 * f;
			vec2 v = (q - mid) * vec2(1.0 + .08 * sin(f * 9.0 + t * 4.0), 1.0);
			float r = length(v), a = atan(v.y, v.x);
			float s1 = h(vec2(float(i), 3.0));
			// each thread is an arc of its own length, that winds inward behind its head
			float at_ = fract((a + s1 * 6.28 + t * (15.0 - 7.0 * f)) / 6.28318);
			float len = .45 + .35 * h(vec2(float(i), 8.0));
			float R = (.05 + .68 * f) * p * (.86 + .14 * at_ / len) + .012 * sin(a * 3.0 + t * 9.0);
			float th = (.012 + .030 * f) * sin(3.14159 * clamp(at_ / len, 0.0, 1.0)) * p;
			float k = step(abs(r - R), th) * step(at_, len);
			if (k > 0.0) c = vec4(mix(vec3(.60, .62, .60), vec3(.97, .99, 1.0), f), .95 - .15 * f);
			else if (r < R && c.a < .30) c = vec4(.80, .86, .88, c.a + .022);
		}
		// the dust it lifts
		float d = length(q), a = atan(q.y, q.x);
		float dust = fbm(vec2(cos(a - t * 2.5), sin(a - t * 2.5)) * 2.2 + d * 3.0 - t);
		if (c.a < .4 && d > .25 && d < .92 * p && dust > .60) c = vec4(.70, .63, .50, .5);
		COLOR = c;
	}
}

shader_type canvas_item;
render_mode unshaded;
// Fire in flat tones. what 0: the orb flying to the right, with its tail; what 1: the burst (p 0 to 1); what 2: a small tornado from above.
uniform int what = 0;
uniform float p = 0.0;
uniform float t = 0.0;
uniform float seed = 0.0;
uniform vec4 ca : source_color = vec4(1.0);      // the lightest, the middle and the darkest of an element
uniform vec4 cb : source_color = vec4(.7, .7, .7, 1.0);
uniform vec4 cc : source_color = vec4(.4, .4, .4, 1.0);
uniform float thick = 1.0;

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
	} else if (what == 3) {
		// a drop of water in the air: a skin that trembles, its light and its shade
		float a = atan(q.y, q.x), d = length(q);
		float R = .52 + .045 * sin(a * 3.0 + t * 17.0) + .03 * sin(a * 5.0 - t * 23.0) + max(-q.x, 0.0) * .22 * (1.0 - smoothstep(.0, .5, abs(q.y)));
		vec4 c = vec4(0.0);
		if (d < R) {
			c = cb;
			if (length(q - vec2(-.10, -.12)) > R * .86) c = cc;
			if (length(q - vec2(.10, -.14) - .02 * sin(t * 13.0)) < R * .46) c = mix(cb, ca, .45);
			if (length(q - vec2(.16, -.22)) < R * .19) c = ca;
			if (d > R - .055) c = vec4(cc.rgb * .55, 1.0);
		}
		COLOR = c;
	} else if (what == 4) {
		// a sheet of water thrown forward from the left edge, in a fan that tears into drops
		vec2 v = q + vec2(.92, 0.0);
		float d = length(v), a = atan(v.y, v.x);
		float reach = 1.75 * (1.0 - pow(1.0 - clamp(p * 1.5, 0.0, 1.0), 2.5));
		float fing = fbm(vec2(a * 5.0 + seed, 1.0)) * .7 + fbm(vec2(a * 14.0, d * 2.0 - p * 3.0)) * .5;
		float front = reach * (.55 + fing * .62) * (1.0 - abs(a) * .55);
		float tail = 1.95 * smoothstep(.18, 1.0, p) * (.75 + .5 * fbm(vec2(a * 9.0, 4.0)));
		float hole = step(.40 + p * .24, fbm(v * 6.0 - vec2(p * 5.0, 0.0)) + .32 * (1.0 - p));
		vec4 c = vec4(0.0);
		if (abs(a) < .62 && d < front && d > tail && hole > 0.0) {
			c = cb;
			if (d > front - .13) c = ca;
			else if (fbm(vec2(a * 16.0, d * 2.5 - p * 6.0)) > .56) c = mix(cb, ca, .5);
			else if (d < tail + .16) c = cc;
			c.a = .92;
		}
		COLOR = c;
	} else if (what == 5) {
		// a puff in three flat tones: it swells, tears and goes
		// (round lumps of different sizes, each on its own way out)
		float grow = 1.0 - pow(1.0 - clamp(p * 1.7, 0.0, 1.0), 3.0);
		float body = -1.0, high = 0.0, sum = 0.0;
		for (int i = 0; i < 13; i++) {
			float f = float(i);
			float a = f * 2.4 + h(vec2(f, seed)) * 1.1;
			float far = (i == 0 ? 0.0 : .22 + .36 * h(vec2(f, seed + 4.0))) * grow * (1.0 + .25 * p);
			float R = (.20 + .13 * h(vec2(f, seed + 9.0))) * grow * (1.0 - .55 * p * h(vec2(f, seed + 2.0)));
			vec2 v = q - vec2(cos(a), sin(a)) * far;
			float k = R - length(v) + (fbm(q * 6.0 + seed) - .5) * .07;
			body = max(body, k);
			float w8 = exp(k * 16.0);
			sum += w8;
			high += w8 * (-v.y - v.x * .5) / max(R, .01);
		}
		high = high / sum + (fbm(q * 4.0 + seed) - .5) * .5;
		float eat = fbm(q * 5.0 + seed + p) + .12 - p * p * .95;
		vec4 c = vec4(0.0);
		if (body > 0.0 && eat > 0.0) {
			c = high > .38 ? ca : high > -.35 ? cb : cc;
			if (body < .022) c = cc;
			c.a = thick * (1.0 - smoothstep(.6, 1.0, p));
		}
		COLOR = c;
	} else if (what == 6) {
		// a blow of air going out: crescents, one behind the other
		float d = length(q), a = atan(q.y, q.x);
		vec4 c = vec4(0.0);
		for (int i = 0; i < 3; i++) {
			float f = float(i);
			float k = clamp(p * 1.35 - f * .12, 0.0, 1.0);
			float R = .95 * (1.0 - pow(1.0 - k, 2.2)) * (1.0 - f * .06);
			float arc = sin(a * (3.0 + f) + f * 2.0 + seed + p * 2.0);
			float th = min(.085, d * .22) * smoothstep(-.1, .9, arc) * (1.0 - k) * step(.01, k) + .0;
			if (abs(d - R) < th) c = vec4(mix(cb.rgb, ca.rgb, 1.0 - f * .4), .95);
		}
		COLOR = c;
	} else if (what == 7) {
		// a ball of loose stuff that spins (sand) or boils (steam), with its darker edge
		float d = length(q), a = atan(q.y, q.x) + t * 9.0 * thick + d * 4.0 * thick;
		vec2 w = vec2(cos(a), sin(a)) * d;
		float b = fbm(w * 4.5 + vec2(seed, -t * 2.0 * (1.0 - thick)));
		float R = .56 + (b - .5) * .30 + max(-q.x, 0.0) * .30;
		vec4 c = vec4(0.0);
		if (d < R) {
			c = b > .56 ? ca : b > .42 ? cb : cc;
			if (d > R - .06) c = cc;
		} else if (q.x < -.2 && b > .60 + (-.2 - q.x) * .16 && abs(q.y) < .42) c = cb;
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

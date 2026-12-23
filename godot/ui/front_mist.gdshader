shader_type canvas_item;
// What is on the mirror's glass: steam, which goes from the edges in and in patches, and runs; your breath, at the bottom;
// frost, that grows in from the frame; water running down. What a finger drew stays clear in the mist and goes with it.

uniform vec2 size = vec2(1292.0, 532.0);
uniform float t = 0.0;
uniform float fog = 0.0;     // is there steam on it (0 to 1, eased)
uniform float left = 1.0;    // how much of its time is left
uniform float since = 0.0;   // seconds since it came
uniform float breath = 0.0;
uniform float white = 0.0;
uniform float wet = 0.0;
uniform sampler2D signs : filter_linear;
uniform sampler2D book : filter_linear;
uniform vec2 book_at = vec2(646.0, 430.0);
uniform vec2 breath_at = vec2(646.0, 420.0);

float hash(vec2 p) { p = fract(p * vec2(123.34, 456.21)); p += dot(p, p + 45.32); return fract(p.x * p.y); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), f.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), f.x), f.y);
}
float fbm(vec2 p) { return noise(p) * .55 + noise(p * 2.1 + 7.0) * .3 + noise(p * 4.3 + 3.0) * .15; }

// plates of ice, each with its needles its own way, feathered off a spine
float frost(vec2 p) {
	vec2 i = floor(p), best = vec2(0.0);
	float d1 = 9.0, d2 = 9.0, turn = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = i + vec2(float(x), float(y));
		vec2 at = c + vec2(hash(c), hash(c + 17.0)) - p;
		float d = dot(at, at);
		if (d < d1) { d2 = d1; d1 = d; best = at; turn = hash(c + 31.0) * 6.283; }
		else if (d < d2) d2 = d;
	}
	vec2 l = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn))) * best;
	float spine = 1.0 - smoothstep(0.0, .035, abs(l.y));
	float barbs = pow(.5 + .5 * sin((l.x - abs(l.y) * 1.2) * 46.0), 3.0) * (1.0 - smoothstep(.1, .75, abs(l.y)));
	return max(spine * .8, barbs * .6) + .5 * (1.0 - smoothstep(0.0, .05, sqrt(d2) - sqrt(d1)));
}

void fragment() {
	vec2 p = UV * size;
	vec2 q = p / 100.0;
	float n = fbm(q * .8 + 3.0);
	float n2 = fbm(q * 2.6 + 9.0);
	float edge = min(min(p.x, size.x - p.x), min(p.y, size.y - p.y)) / size.y * 2.0;
	// the steam: it opens out from the middle, and then goes, the thinnest first
	float m = 0.0;
	if (fog > 0.0) {
		float thick = .22 + .42 * smoothstep(0.0, .8, edge) + .7 * (n - .5) + .16 * (n2 - .5);
		float gone = mix(-.35, .92, pow(1.0 - left, 1.25));
		float far = length((UV - .5) * vec2(1.5, 1.0)) + .25 * (n - .5);
		m = fog * smoothstep(gone, gone + .24, thick) * smoothstep(far - .3, far, since * 1.1 + .02);
		// drops run down, and leave their way clear
		for (int i = 0; i < 16; i++) {
			float h = hash(vec2(float(i), 1.7)), h2 = hash(vec2(float(i), 5.1)), at = 1.2 + 9.0 * h2;
			if (since < at) continue;
			float x = size.x * (float(i) + .15 + .7 * h) / 16.0 + 3.0 * sin(p.y * .03 + h * 20.0);
			float y0 = size.y * (.04 + .55 * hash(vec2(float(i), 9.3)));
			float y1 = y0 + (since - at) * (26.0 + 60.0 * h) * (.75 + .25 * sin(since * 2.0 + h * 9.0));
			float w = 2.6 + 2.6 * h;
			float line = (1.0 - smoothstep(w - 1.8, w, abs(p.x - x))) * step(y0, p.y) * step(p.y, y1);
			line = max(line, 1.0 - smoothstep(w + .8, w + 3.2, length((p - vec2(x, y1)) * vec2(1.0, .7))));
			m *= 1.0 - .62 * line;
		}
	}
	float finger = texture(signs, UV).a;
	vec2 bu = (p - book_at) / 256.0 + .5;
	float open_book = (bu.x > 0.0 && bu.x < 1.0 && bu.y > 0.0 && bu.y < 1.0) ? texture(book, bu).a : 0.0;
	float drawn = max(finger, open_book);
	// your breath: only the book is under it
	vec2 bp = (p - breath_at) / vec2(215.0, 128.0);
	float br = breath * (1.0 - smoothstep(.25, 1.0 + .25 * (n2 - .5), length(bp)));
	if (br > m) { m = br; drawn = open_book; }
	vec3 mist = mix(vec3(.68, .75, .765), vec3(.80, .865, .875), clamp(.5 + (n - .5) * 1.6 - UV.y * .25, 0.0, 1.0));
	vec3 col = mix(mist, vec3(.06, .15, .18), drawn);
	float a = m * mix(.93, .74, drawn);
	// frost, in ferns from the frame
	if (white > 0.0) {
		float ferns = frost(q * .8 + .5 * vec2(n2, n)) * .7 * smoothstep(.35, .6, n) + frost(q * 2.3 + .4 * n2 + 11.0) * .5 * (1.0 - smoothstep(.4, .62, n2)) + .9 * (1.0 - smoothstep(0.0, .5, edge + .5 * (n2 - .5)));
		float f = smoothstep(0.0, .25, white * 1.6 - edge * .9 + .3 * (n - .5));
		col = mix(col, mix(vec3(.74, .85, .92), vec3(.97, 1.0, 1.0), clamp(ferns, 0.0, 1.0)) - .06 * (1.0 - n), f);
		a = mix(a, .9 + .08 * clamp(ferns, 0.0, 1.0), f);
	}
	// water, in sheets
	if (wet > 0.0) {
		float s = noise(vec2(p.x * .05, p.y * .006 - t * 2.4)) * .6 + noise(vec2(p.x * .14 + 5.0, p.y * .012 - t * 3.4)) * .4;
		float w = smoothstep(.52, .78, s) * wet;
		col = mix(col, vec3(.72, .92, 1.0), w * (1.0 - a * .5));
		a = max(a, w * .5);
	}
	COLOR = vec4(col, a);
}

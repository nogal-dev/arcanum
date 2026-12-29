shader_type canvas_item;
render_mode unshaded;
// Magic seen in the world, in flat tones and crisp edges (v0.160, docs/trampas.md; laid by world/orb_fx.gd). Many of them are painted in one go: each square says
// which drawing it is and of which element in its UV (whole numbers, two apart), and how far on it is, its seed and how solid in its colour.
uniform float t = 0.0;
// fire, water, earth, wind, lightning, steel, plant, frost, sand, steam: the lightest, the middle, the darkest, and what a critical wears round it
const vec3 PALE[10] = vec3[10](vec3(1.000, 0.941, 0.722), vec3(0.894, 0.969, 1.000), vec3(0.890, 0.765, 0.569), vec3(1.000, 1.000, 1.000), vec3(1.000, 0.984, 0.839), vec3(0.957, 0.976, 1.000), vec3(0.839, 0.941, 0.549), vec3(1.000, 1.000, 1.000), vec3(0.984, 0.914, 0.741), vec3(1.000, 1.000, 1.000));
const vec3 MID[10] = vec3[10](vec3(1.000, 0.729, 0.271), vec3(0.247, 0.588, 0.918), vec3(0.690, 0.541, 0.341), vec3(0.725, 0.796, 0.827), vec3(1.000, 0.882, 0.290), vec3(0.706, 0.773, 0.839), vec3(0.373, 0.682, 0.227), vec3(0.663, 0.894, 1.000), vec3(0.863, 0.722, 0.467), vec3(0.941, 0.851, 0.835));
const vec3 DARK[10] = vec3[10](vec3(0.941, 0.400, 0.165), vec3(0.122, 0.341, 0.675), vec3(0.427, 0.310, 0.192), vec3(0.514, 0.600, 0.639), vec3(0.910, 0.635, 0.110), vec3(0.416, 0.490, 0.573), vec3(0.173, 0.392, 0.149), vec3(0.310, 0.663, 0.863), vec3(0.647, 0.498, 0.271), vec3(0.788, 0.635, 0.616));
const vec3 RIM[10] = vec3[10](vec3(0.816, 0.125, 0.165), vec3(0.086, 0.251, 0.722), vec3(0.478, 0.290, 0.125), vec3(0.498, 0.812, 0.769), vec3(0.659, 0.486, 1.000), vec3(0.302, 0.435, 0.620), vec3(0.173, 0.541, 0.227), vec3(1.000, 1.000, 1.000), vec3(0.690, 0.478, 0.165), vec3(0.851, 0.439, 0.494));

float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 q) { return n(q) * .55 + n(q * 2.1 + 7.0) * .3 + n(q * 4.3 + 3.0) * .15; }


// fire's own five colours, the same as its icon's
vec4 tones(vec3 edge, float k) {
	if (k > .78) return vec4(1.0, .94, .72, 1.0);
	if (k > .56) return vec4(1.0, .73, .27, 1.0);
	if (k > .34) return vec4(.98, .46, .16, 1.0);
	if (k > .16) return vec4(edge, 1.0);
	if (k > .09) return vec4(.22, .06, .05, .95);
	return vec4(0.0);
}

// the orb of fire, flying to the right with its tail
vec4 flame(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	vec2 c = q - vec2(.55, 0.0);
	float back = max(-c.x, 0.0);
	float wob = (fbm(vec2(q.x * 3.0 + t * 7.0, q.y * 4.0 + seed)) - .5);
	c.y += wob * back * .55;
	float w = .30 * (1.0 - back / 1.5);
	float body = 1.0 - length(vec2(c.x > 0.0 ? c.x : c.x * .22, c.y * (.30 / max(w, .02)))) / .30;
	float eat = fbm(vec2(q.x * 5.0 + t * 11.0, q.y * 7.0)) * back * 1.15;
	return tones(cr, clamp(body * 1.1 - eat, 0.0, 1.0));
}

// its burst: p from 0 to 1
vec4 blast(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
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
	vec4 c = tones(cr, clamp(hot, .10, 1.0));
	if (hot < .16) c = vec4(.17, .13, .13, .62 * (1.0 - p));
	c.a *= on;
	// a flash at the very start
	if (p < .10 && d < r * .9) c = vec4(1.0, .97, .86, 1.0);
	return c;
}

// a small tornado seen from above
vec4 whirl(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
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
		float R = (.05 + .68 * f) * (.86 + .14 * at_ / len) + .012 * sin(a * 3.0 + t * 9.0);
		float th = (.012 + .030 * f) * sin(3.14159 * clamp(at_ / len, 0.0, 1.0));
		float k = step(abs(r - R), th) * step(at_, len);
		if (k > 0.0) c = vec4(mix(vec3(.60, .62, .60), vec3(.97, .99, 1.0), f), .95 - .15 * f);
		else if (r < R && c.a < .30) c = vec4(.80, .86, .88, c.a + .022);
	}
	// the dust it lifts
	float d = length(q), a = atan(q.y, q.x);
	float dust = fbm(vec2(cos(a - t * 2.5), sin(a - t * 2.5)) * 2.2 + d * 3.0 - t);
	if (c.a < .4 && d > .25 && d < .92 && dust > .60) c = vec4(.70, .63, .50, .5);
	return c;
}

// the orb of water
vec4 drop(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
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
	return c;
}

// a sheet of water thrown on from the left edge
vec4 fan(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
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
	return c;
}

// a puff that swells, tears and goes
vec4 puff(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	// a puff in three flat tones: it swells, tears and goes
	// (round lumps of different sizes, each on its own way out)
	float grow = 1.0 - pow(1.0 - clamp(p * 1.7, 0.0, 1.0), 3.0);
	float body = -1.0, high = 0.0, sum = 0.0;
	float grain = (fbm(q * 6.0 + seed) - .5) * .07;
	for (int i = 0; i < 13; i++) {
		float f = float(i);
		float a = f * 2.4 + h(vec2(f, seed)) * 1.1;
		float far = (i == 0 ? 0.0 : .22 + .36 * h(vec2(f, seed + 4.0))) * grow * (1.0 + .25 * p);
		float R = (.20 + .13 * h(vec2(f, seed + 9.0))) * grow * (1.0 - .55 * p * h(vec2(f, seed + 2.0)));
		vec2 v = q - vec2(cos(a), sin(a)) * far;
		float k = R - length(v) + grain;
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
	return c;
}

// the blow of the orb of wind, going to the right
vec4 gust(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
vec4 c = vec4(0.0);
float d = length(q), a = atan(q.y, q.x);
float ahead = .5 + .5 * cos(a);
// a wall of squeezed air goes out in front, and what is left of the blow all round
for (int i = 0; i < 4; i++) {
	float f = float(i);
	float k = clamp(p * 1.5 - f * .13, 0.0, 1.0);
	float R = (1.0 - pow(1.0 - k, 2.6)) * mix(.55, .97, ahead * ahead) * (1.0 - f * .10);
	float gap = i == 0 ? 1.0 : smoothstep(-.35, .5, sin(a * (2.0 + f) + f * 2.3 + seed));
	float th = min(.15, d * .3) * mix(.10, 1.0, ahead * ahead) * gap * (1.0 - k * k) * step(.01, k);
	if (d < R && d > R - th) c = vec4(i == 0 ? ca.rgb : mix(cb.rgb, ca.rgb, .75 - f * .25), .96);
	if (i == 0 && d < R && d > R - .022 && k < .93) c = vec4(cc.rgb, .9 * ahead);
}
return c;
}

// the orb of sand
vec4 grains(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
// loose grains that whirl, and those it drops behind
vec4 c = vec4(0.0);
float d = length(q);
float a = atan(q.y, q.x) + t * 9.0 + d * 3.0;
vec2 w = vec2(cos(a), sin(a)) * d;
float b = fbm(w * 3.2 + seed);
if (d < .40 + (b - .5) * .3) c = b > .56 ? ca : b > .42 ? cb : cc;
for (int i = 0; i < 26; i++) {
	float f = float(i);
	float s1 = h(vec2(f, 2.0)), s2 = h(vec2(f, 5.0));
	vec2 at;
	float r = .035 + .045 * s2;
	if (i < 16) at = vec2(cos(f * 2.4 - t * (9.0 + 4.0 * s1)), sin(f * 2.4 - t * (9.0 + 4.0 * s1))) * (.40 + .22 * s1);
	else { float g = fract(t * 2.4 + s1); at = vec2(-.35 - g * .62, (s2 - .5) * (.5 + .5 * g)); r *= 1.3 - g; }
	if (length(q - at) < r) c = s2 > .6 ? ca : s2 > .25 ? cb : cc;
}
return c;
}

// the orb of steam
vec4 boil(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
// soft lumps that boil, and shreds left behind
vec4 c = vec4(0.0);
float body = -1.0, high = 0.0;
for (int i = 0; i < 9; i++) {
	float f = float(i);
	float g = fract(t * 1.6 + f / 9.0);
	float s1 = h(vec2(f, seed));
	vec2 at = i < 5 ? vec2(cos(f * 1.257 + t * 2.0), sin(f * 1.257 + t * 2.0)) * .22 + vec2(.1, 0.0) : vec2(-.15 - g * .7, (s1 - .5) * .5);
	float r = i < 5 ? .30 + .05 * sin(t * 9.0 + f * 2.0) : .22 * (1.0 - g);
	float k = r - length(q - at);
	if (k > body) { body = k; high = (-(q.y - at.y) - (q.x - at.x) * .5) / max(r, .01); }
}
if (body > 0.0) { c = high > .2 ? ca : high > -.45 ? cb : cc; if (body < .035) c = cc; c.a = .92; }
return c;
}

vec4 cloud(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
// hot steam on the spot: lumps that come up, swell and are gone, one after another. p: how much of its time has passed
float body = -1.0, high = 0.0, sum = 0.0;
float grain = fbm(q * 5.0 + seed) - .5;
for (int i = 0; i < 20; i++) {
	float f = float(i);
	float g = fract(t * .75 + h(vec2(f, seed)));
	float a = f * 2.4 + seed;
	vec2 at = vec2(cos(a), sin(a)) * sqrt((f + .5) / 20.0) * .72 * min(1.0, .4 + p * 5.0) + vec2(.06, -.16) * g;
	float r = (.17 + .12 * h(vec2(f, 3.0))) * sin(3.14159 * pow(g, .6)) * min(1.0, .3 + p * 6.0);
	float k = r - length(q - at) + grain * .06;
	body = max(body, k);
	float w8 = exp(k * 18.0);
	sum += w8;
	high += w8 * (-(q.y - at.y) - (q.x - at.x) * .5) / max(r, .02);
}
vec4 c = vec4(0.0);
high /= sum;
if (body > 0.0) {
	c = high > .25 ? ca : high > -.45 ? cb : cc;
	if (body < .018) c = cc;
	c.a = thick * (1.0 - smoothstep(.75, 1.0, p));
}
return c;
}

vec4 swirl(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
// sand that goes round: no cloud, but grains by the hundred over thin sheets of dust. p: how much of its time has passed
float d = length(q), a = atan(q.y, q.x);
vec4 c = vec4(0.0);
float out_ = .97 * (1.0 - pow(1.0 - clamp(p * 6.0, 0.0, 1.0), 3.0));
float left = 1.0 - smoothstep(.55, 1.0, p);
if (d > out_) return c;
float turn = a + d * 3.6 - t * 3.0;
float sheet = fbm(vec2(cos(turn), sin(turn)) * 1.7 + vec2(d * 2.6, seed));
if (sheet > .50 + d * .10) c = vec4(cb.rgb, .34 * left);
if (sheet > .60 + d * .10) c = vec4(cb.rgb, .60 * left);
for (int j = 0; j < 2; j++) {
	float many = 13.0 + float(j) * 5.0;
	float ring = floor(d * many);
	float n_ = max(3.0, floor(ring * 3.4));
	float s = a / 6.28318 + .5 - t * (.55 - .30 * d) - ring * .137 + float(j) * .31;
	float cell = floor(fract(s) * n_);
	float r1 = h(vec2(cell + float(j) * 40.0, ring + seed)), r2 = h(vec2(ring + 7.0, cell + seed));
	vec2 in_ = vec2((fract(fract(s) * n_) - .5) * 6.28318 * d / n_, (fract(d * many) - .5) / many);
	float size = (.007 + .026 * r2 * r2) * (.5 + .5 * left);
	if (r1 < .55 * left * (1.15 - d * .5) && length(in_ * vec2(.55, 1.0)) < size) c = vec4(r2 > .78 ? ca.rgb : r2 > .34 ? cb.rgb : cc.rgb, 1.0);
}
return c;
}

// (its outline: another one with each seed)
float shore(vec2 dir, float seed) { return .72 + .30 * (n(dir * 1.3 + vec2(seed * 3.1, seed * 5.7)) * .62 + n(dir * 3.1 + vec2(seed * 2.3, 9.0)) * .38); }

// a trap of water: a still puddle. p: how much of it there is; thick: how far its middle has sunk
vec4 pool(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q);
	vec2 dir = q / max(d, .001);
	float R = .94 * p * shore(dir, seed);
	vec4 c = vec4(0.0);
	if (d > R + .03) return c;
	if (d > R) return vec4(.10, .15, .20, .45);
	float in_ = d / max(R, .01);
	c = in_ > .80 ? cb : mix(cb, cc, .55);
	if (in_ < .55) c = cc;
	// (sunk, it is a bowl: darker and darker, and its wall catches the light all round)
	if (thick > .02) {
		if (in_ < .75 * thick + .1) c = vec4(cc.rgb * .72, 1.0);
		if (in_ < .45 * thick) c = vec4(cc.rgb * .45, 1.0);
		if (thick > .25 && abs(in_ - .75 * thick - .1) < .016 + .012 * n(dir * 4.0 + seed)) c = mix(cb, ca, .6);
	}
	// a ripple now and then
	float w = fract(t * .38 + seed);
	if (thick < .02 && p > .9 && abs(in_ - w) < .022 * (1.1 - w) * (.5 + n(dir * 3.0 + seed))) c = mix(cb, ca, .7 - .6 * w);
	if (in_ > .955) c = mix(cb, ca, .7);
	c.a = .9;
	return c;
}

// the water coming back over itself, a wall of it from every side at once: p, from the edge (0) to the middle (1)
vec4 close_(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q);
	vec2 dir = q / max(d, .001);
	float go = p * p * (1.6 - .6 * p);
	float in_ = .97 * (1.0 - go) * (.90 + .20 * n(dir * 3.4 + seed + go * 1.5)) - .06;      // (its front, uneven, but whole)
	float wide = (.05 + .30 * go) * (.7 + .6 * n(dir * 2.6 + seed + 7.0));
	vec4 c = vec4(0.0);
	if (d < in_ || d > in_ + wide) {
		// what it leaves behind it is a film of water, thinner the farther
		float film = 1.0 - smoothstep(0.0, .45, d - in_ - wide);
		if (d > in_ && d < .74 + .20 * n(dir * 3.0 + seed + 3.0) && film * (1.0 - p * .4) > .35 + .4 * n(q * 5.0 + seed)) c = vec4(cb.rgb, .38);
		return c;
	}
	float k = (d - in_) / wide;
	float strand = n(vec2(k * 2.0 - go * 5.0, seed) + dir * 7.0);
	c = k < .26 ? ca : k < .60 ? (strand > .56 ? mix(cb, ca, .5) : cb) : cc;
	if (k > .93) c = vec4(cc.rgb * .7, 1.0);
	c.a = .95;
	return c;
}

// the column of water that shoots up at you, from above: a crown of foam that opens and falls back
vec4 spout(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	q *= 1.5;      // (its square is that much bigger, so that none of it is cut off)
	float d = length(q);
	vec2 dir = q / max(d, .001);
	float up = sin(3.14159 * pow(clamp(p, 0.0, 1.0), .55));
	float r = .20 + .72 * (1.0 - pow(1.0 - clamp(p * 1.7, 0.0, 1.0), 2.6));
	float fing = n(dir * 3.2 + seed) * .62 + n(dir * 6.5 + seed + p * 2.0) * .38;
	float front = r * (.42 + fing * 1.05);
	float hole = (p - .22) * 1.55 * (.7 + .6 * n(dir * 4.0 + seed + 9.0));
	vec4 c = vec4(0.0);
	if (d < front && d > hole) {
		float k = (d - max(hole, 0.0)) / max(front - max(hole, 0.0), .01);
		float strand = fbm(vec2(atan(q.y, q.x) * 6.0, d * 3.0 - p * 7.0) + seed);
		c = k > .80 ? ca : strand > .58 ? mix(cb, ca, .55) : k > .30 ? cb : cc;
		c.a = .95;
		// it comes apart in shreds as it falls, each when its turn comes, and is not simply gone
		if (fbm(q * 3.4 + seed * 1.7) * .75 + k * .30 < (p - .34) * 1.9) c = vec4(0.0);
	}
	// its head, coming up
	float head = .46 * up * (1.0 - smoothstep(.35, .62, p));
	float hd = d + (fbm(q * 5.0 + seed + t * 3.0) - .5) * .18;
	if (hd < head) c = hd < head * .62 ? vec4(1.0) : hd < head * .86 ? ca : cb;
	return c;
}

// a trap of frost sprung: flat ice, with its sheen and its veins. p: how much of the ground it has taken; thick: how whole it still is
vec4 rink(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q), a = atan(q.y, q.x);
	float f = a / 6.28318 * 17.0 + 8.5;
	float i = floor(f), u = fract(f);
	float R = .97 * p * mix(.86 + .14 * h(vec2(i, seed)), .86 + .14 * h(vec2(mod(i + 1.0, 17.0), seed)), u);
	vec4 c = vec4(0.0);
	if (d > R) return c;
	if (thick < 1.0 && fbm(q * 5.0 + seed) > thick * 1.25 - (d / max(R, .01) - .5) * .35) return c;
	c = vec4(mix(cb.rgb, ca.rgb, .35), .86);
	if (fbm(q * 2.3 + seed) > .52) c.rgb = mix(cb.rgb, ca.rgb, .12);
	float s = fract((q.x * .8 + q.y) * 1.15 + fbm(q * 1.4 + seed) * .22 + .1);
	if (s < .085 || (s > .13 && s < .155)) c = vec4(ca.rgb, .95);
	float vein = abs(fbm(q * 2.6 + seed + 20.0) - .47);
	if (vein < .007) c = vec4(mix(cc.rgb, cb.rgb, .25), .95);
	if (d > R - .030) c = ca;
	else if (d > R - .055) c = cc;
	return c;
}

// a trap of sand: a funnel. p: how open; thick: how far round it has turned. It opens turning: the sand begins to go round and sinks in the middle, more and more
vec4 pit(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q), a = atan(q.y, q.x);
	vec4 c = vec4(0.0);
	if (d > .99) return c;
	float in_ = d / .96;
	float turn = a + 2.6 * log(in_ + .06) + thick * 25.13274;
	float arm = fbm(vec2(cos(turn), sin(turn)) * 1.9 + vec2(in_ * 1.6, seed)) + .10 * sin(turn * 3.0);
	// (its arms reach out first, and what is between them follows)
	float R = 1.55 * p * (.45 + .75 * arm);
	float full = .955 * (.95 + .05 * n(q / max(d, .001) * 2.0 + seed));
	if (in_ > min(R, full)) return c;
	float sunk = smoothstep(.15, 1.0, p);
	float deep = mix(.80, in_, sunk) + (arm - .5) * .42;
	c = deep > .74 ? ca : deep > .47 ? cb : deep > .22 ? cc : vec4(cc.rgb * .62, 1.0);
	if (in_ < .10 * sunk) c = vec4(cc.rgb * .34, 1.0);
	float g = h(floor(vec2(cos(turn), sin(turn)) * in_ * 26.0));
	if (g > .90 && in_ > .14) c = g > .96 ? ca : cc;
	c.a = in_ > .93 || R - in_ < .05 ? .55 : .95;
	return c;
}

vec2 rot(vec2 v, float a) { float s = sin(a), c = cos(a); return vec2(v.x * c - v.y * s, v.x * s + v.y * c); }

// the nova of fire: a ring of flames that all lean the same way and go round that way. p: how much of its time has passed; its edge is at .78
vec4 blaze(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q);
	vec2 dir = q / max(d, .001);
	float R = .78 * (1.0 - pow(1.0 - clamp(p / .47, 0.0, 1.0), 1.7));
	float tear = smoothstep(.50, 1.0, p);
	float out_ = d - R;
	vec2 v = rot(dir, -2.4 * p - out_ * 3.4);
	float tong = n(v * 5.2 + seed) * .62 + n(v * 10.5 + seed + 5.0) * .38;
	float high = (.05 + .42 * tong * tong) * min(1.0, .3 + p * 3.0);
	float deep = min(R, (.10 + .13 * n(rot(dir, -2.4 * p + out_ * 2.0) * 4.0 + seed + 2.0)) * min(1.0, .3 + p * 3.0));
	float body = out_ > 0.0 ? 1.0 - out_ / high : 1.0 + out_ / max(deep, .01);
	// it breaks into loose flames
	float eat = (n(v * 3.4 + seed + 11.0) * .7 + n(v * 8.0 + vec2(out_ * 9.0, seed)) * .3) * tear * 1.75;
	return tones(cr, clamp(body * 1.12 - eat, 0.0, 1.0));
}

// the nova of water: a whirlpool with a dry middle. p: how open; thick: how much of it has gone out, by the side its square looks to
vec4 vortex(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q), a = atan(q.y, q.x);
	vec2 dir = q / max(d, .001);
	vec4 c = vec4(0.0);
	vec2 v = rot(dir, -t * 1.6);
	// (what is left of it is what hasn't got round to the way out: a crescent, thinner from its tail)
	float left = 1.0;
	if (thick > 0.0) left = clamp((1.0 - thick * 1.05 - fract(1.0 - a / 6.28318)) * 3.0 + .10, 0.0, 1.0);
	if (left <= 0.0) return c;
	float edge = .90 * p * (.95 + .10 * n(v * 3.2 + seed));
	float hole = .21 * p * (.94 + .12 * n(v * 2.6 + seed + 4.0));
	float mid = .56 * p;
	edge = mix(mid, edge, left); hole = mix(mid, hole, left);
	if (d > edge || d < hole) return c;
	// long threads that go round, wound inward
	vec2 w = rot(dir, -t * 3.4 - 1.7 * log(d + .12));
	float s = n(w * 2.0 + vec2(d * 13.0, seed)) * .55 + n(w * 4.0 + vec2(d * 26.0, seed + 3.0)) * .45;
	c = cb;
	if (s > .61) c = mix(cb, ca, .45);
	if (s > .71) c = ca;
	if (s < .38) c = mix(cb, cc, .6);
	if (s < .28) c = cc;
	if (d < hole + .035 || d > edge - .022) c = cc;
	if (d > edge - .028 - .085 * pow(n(v * 11.0 + seed), 2.0) && d < edge - .018) c = ca;
	c.a = .93;
	return c;
}

// the nova of sand: a wall that turns, with shreds torn off it outward. p: how far out it is (its middle at .82 when 1); thick: how whole
vec4 dune(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q);
	vec2 dir = q / max(d, .001);
	float R = .82 * p;
	float off = d - R;
	vec2 v = rot(dir, -t * 2.2 - off * 5.0);
	float lump = n(v * 4.4 + seed) * .6 + n(v * 9.0 + seed + 4.0) * .4;
	float wide = (.045 + .05 * lump) * min(1.0, thick * 1.4);
	float wisp = off > 0.0 ? (.02 + .34 * pow(n(v * 6.0 + seed + 8.0), 3.0)) : .02 + .10 * pow(n(rot(dir, -t * 1.8 + off * 6.0) * 6.0 + seed), 3.0);
	float k = 1.0 - max(abs(off) - wide, 0.0) / wisp;
	vec4 c = vec4(0.0);
	float eat = n(rot(dir, -t * 3.0) * 7.0 + vec2(d * 14.0, seed));
	if (k <= 0.0 || eat > thick * 1.25) {
		// (loose grains round about)
		vec2 g = rot(q, -t * 2.4) * 46.0;
		if (abs(off) < .13 * thick && h(floor(g) + seed) > .955 && length(fract(g) - .5) < .40) return h(floor(g)) > .5 ? ca : cb;
		return c;
	}
	float band = n(rot(dir, -t * 3.4) * 3.6 + vec2(d * 20.0, seed));
	c = band > .60 ? ca : band > .36 ? cb : cc;
	if (abs(off) > wide) c = k > .5 ? cb : cc;
	c.a = abs(off) > wide ? .85 : .97;
	return c;
}

// the nova of steam: a slow ring of lumps that run into each other. p: how far out (its middle at .84 when 1); thick: how much of it is left
vec4 mist(vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	float d = length(q);
	float R = .84 * p;
	vec4 c = vec4(0.0);
	if (abs(d - R) > .16) return c;
	vec2 dir = q / max(d, .001);
	q += (vec2(n(q * 9.0 + seed + t * .5), n(q * 9.0 + seed + 20.0 - t * .5)) - .5) * .045;
	d = length(q);
	float a = atan(q.y, q.x) / 6.28318 + .5;
	float body = -1.0, high = 0.0, sum = 0.0;
	for (int j = 0; j < 3; j++) {
		float many = 19.0 + float(j) * 8.0;
		float go = (j == 1 ? -t : t) * .30 + float(j) * .4;
		float f = a * many + go;
		for (int k = -1; k <= 1; k++) {
			float i = floor(f) + float(k);
			float id = mod(i - floor(go), many);
			float r1 = h(vec2(id + seed, float(j) + 3.0)), r2 = h(vec2(id, seed + float(j)));
			float at_a = (i + .5 + (r2 - .5) * .5 - go) / many * 6.28318 - 3.14159;
			vec2 at = vec2(cos(at_a), sin(at_a)) * (R + (r1 - .5) * .10);
			float r = (.040 + .040 * r2) * (.85 + .15 * sin(t * 2.5 + id * 2.0)) * min(1.0, .45 + p);
			vec2 v = q - at;
			float b = r - length(v);
			body = max(body, b);
			float w8 = exp(b * 60.0);
			sum += w8;
			high += w8 * (-v.y - v.x * .5) / r;
		}
	}
	high = high / sum + (fbm(q * 7.0 + seed) - .5) * .9;
	// it thins in rags, and gaps open in it
	float eat = n(dir * 3.6 + seed) * .55 + fbm(q * 9.0 + seed - t * .15) * .55;
	if (body > 0.0 && eat > 1.02 - thick * 1.15) {
		c = high > .34 ? ca : high > -.34 ? cb : cc;
		if (body < .006 || eat < 1.045 - thick * 1.15) c = cc;
		c.a = .50 + .42 * thick;
	}
	return c;
}

vec4 paint(int what, vec2 q, float p, float seed, vec4 ca, vec4 cb, vec4 cc, vec3 cr, float thick) {
	if (what == 0) return flame(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 1) return blast(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 2) return whirl(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 3) return drop(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 4) return fan(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 5) return puff(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 6) return gust(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 7) return grains(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 8) return boil(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 9) return cloud(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 10) return swirl(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 11) return pool(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 12) return spout(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 13) return rink(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 14) return pit(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 15) return close_(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 16) return blaze(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 17) return vortex(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 18) return dune(q, p, seed, ca, cb, cc, cr, thick);
	if (what == 19) return mist(q, p, seed, ca, cb, cc, cr, thick);
	return vec4(0.0);
}

void fragment() {
	ivec2 id = ivec2(floor(UV / 2.0));
	vec2 q = (UV - vec2(id) * 2.0 - .5) * 2.0 - 1.0;
	int el = id.y / 2;
	bool crit = id.y - el * 2 == 1;
	vec4 say = COLOR;
	float seed = floor(say.g * 255.0 + .5) * .37;
	vec3 cr = crit ? RIM[el] : vec3(.76, .19, .10);
	vec4 ca = vec4(PALE[el], 1.0), cb = vec4(MID[el], 1.0), cc = vec4(crit ? RIM[el] : DARK[el], 1.0);
	// four looks at each point, so that the edges are clean; and a critical in the air has eight more round it, for a rim that follows its outline
	// (all from one place: written twice, the graphics card takes seconds to get it ready)
	vec2 dx = dFdx(q) * .25, dy = dFdy(q) * .25;
	vec4 c = vec4(0.0);
	bool rim = crit && (id.x == 0 || id.x == 3 || id.x == 7 || id.x == 8);
	for (int i = 0; i < 12; i++) {
		vec2 off;
		if (i < 4) off = dx * (i < 2 ? -1.0 : 1.0) * (i == 0 || i == 3 ? 1.4 : .6) + dy * (i == 0 || i == 2 ? -1.0 : 1.0);
		else {
			if (!rim || c.a > 2.4) break;
			off = vec2(cos(float(i) * .7854), sin(float(i) * .7854)) * .10;
		}
		vec4 s = paint(id.x, q + off, say.r, seed, ca, cb, cc, cr, say.b);
		if (i < 4) c += vec4(s.rgb * s.a, s.a);
		else if (s.a > .4) { c = vec4(RIM[el], 1.0) * 4.0; break; }
	}
	c *= .25;
	c.rgb /= max(c.a, .001);
	if (crit && id.x == 2) c.rgb = mix(c.rgb, RIM[el], .6);
	COLOR = vec4(c.rgb, c.a * say.a);
}

shader_type canvas_item;
// What magic leaves on a solid thing, where it has hit it (hit_marks.gd). The marks are worked out in order, oldest first, so each one
// acts on what was there: water washes soot off, fire melts frost and burns roots, wind blows embers up, sand and water make mud. With a map of faces (R,G: where each looks; B: height, 1 = 2 squares)
// a mark goes round the stone by its faces, and the lights of the game light only the faces that look at them. Without it, it is flat.

const int MAX = 24;
uniform sampler2D faces : filter_linear;
uniform bool has_faces = false;
uniform bool stone = true;         // stone cracks with the heat and chips; wood and cloth only burn
uniform vec2 squares;             // the picture's size, in squares
uniform vec2 corner;              // where its corner is, at rest: a pile of stones shares its marks
uniform int n = 0;
uniform vec4 at[24];              // x, y, height, radius (squares)
uniform vec4 how[24];             // way it came (x, y), kind (HitMarks.KIND), age in seconds
uniform float gone[24];           // 0..1: how far it has faded
uniform float clean = 0.0;        // 1: no mark is seen (just before the thing moves or breaks)

float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
float rough(vec2 p) { return noise(p * 3.0) * .5 + noise(p * 7.0 + 9.0) * .3 + noise(p * 17.0 + 4.0) * .2 - .5; }
// the distance to the nearest edge between the cells of a broken surface
float cells(vec2 p) {
	vec2 g = floor(p), f = fract(p);
	float a = 9.0, b = 9.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = vec2(float(x), float(y));
		float d = length(c + vec2(hash(g + c), hash(g + c + 17.0)) - f);
		if (d < a) { b = a; a = d; } else if (d < b) b = d;
	}
	return b - a;
}

// the same, with who it belongs to
vec2 shards(vec2 p) {
	vec2 g = floor(p), f = fract(p);
	float a = 9.0, b = 9.0, who = 0.0;
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = vec2(float(x), float(y));
		float d = length(c + vec2(hash(g + c), hash(g + c + 17.0)) - f);
		if (d < a) { b = a; a = d; who = hash(g + c + 5.0); } else if (d < b) b = d;
	}
	return vec2(b - a, who);
}
// creepers that leave a point and wave as they go, over `spread` radians round `to`. x: how deep inside a stem (squares; under 0, outside),
// y: the same for its leaves, z: how far along (0..1). leaves: how big
vec3 creep(vec2 q, vec2 to, float seed, float many, float spread, float len, float wide, float leaves) {
	vec3 best = vec3(-1.0, -1.0, 0.0);
	float mid = atan(to.y, to.x);
	for (float i = 0.0; i < many; i++) {
		float h = hash(vec2(seed, i * 7.3)), h2 = hash(vec2(i * 3.1, seed + 3.0));
		float a = mid + ((i + .5 + .7 * (h - .5)) / many - .5) * spread, l = len * (.6 + .5 * h2);
		vec2 dir = vec2(cos(a), sin(a)), off = vec2(-dir.y, dir.x);
		float u = dot(q, dir), f = 9.0 + 5.0 * h, amp = .075 * smoothstep(.0, .25, max(u, 0.0)), bend = (h2 - .5) * 1.1;
		if (u < -.05 || u > l + .08) continue;
		float c = amp * sin(u * f + h * 6.3) + bend * u * u, slope = amp * f * cos(u * f + h * 6.3) + 2.0 * bend * u;
		float v = (dot(q, off) - c) / sqrt(1.0 + slope * slope), t = clamp(u / max(l, .001), 0.0, 1.0);
		float stem = wide * sqrt(max(0.0, 1.0 - t)) - abs(v) - step(l, u) - .03 * step(u, 0.0);
		if (stem > best.x) { best.x = stem; best.z = t; }
		if (leaves > 0.0) for (float k = -1.0; k < 1.5; k++) {
			// one every so often, to each side in turn
			float n_ = floor(u / .12) + k, at_ = (n_ + .5) * .12, turn = mod(n_ + i, 2.0) * 2.0 - 1.0;
			if (at_ < .1 || at_ > l) continue;
			float c2 = .075 * smoothstep(.0, .25, at_) * sin(at_ * f + h * 6.3) + bend * at_ * at_;
			vec2 e = vec2(u - at_ - .022, (dot(q, off) - c2) * turn - .052);
			e = vec2(e.x * .75 + e.y * .66, -e.x * .66 + e.y * .75);
			float big = leaves * smoothstep(.0, .12, l - at_) * (.75 + .5 * hash(vec2(n_, i + seed)));
			best.y = max(best.y, big - length(vec2(e.x * .72, e.y * (1.5 + 6.0 * max(e.x, 0.0)))));
		}
	}
	return best;
}

// jagged branches that leave a point and fork, as a bolt burns them. How deep inside one (squares)
float bolt(vec2 q, float seed, float many, float len, float wide) {
	float best = -1.0;
	for (float i = 0.0; i < many; i++) {
		float h = hash(vec2(seed, i * 5.3)), h2 = hash(vec2(i * 2.7, seed + 8.0)), a = (i + .8 * h) / many * 6.283;
		vec2 dir = vec2(cos(a), sin(a)), off = vec2(-dir.y, dir.x);
		float l = len * (.55 + .5 * h2), u = dot(q, dir), v = dot(q, off);
		if (u < -.03 || u > l) continue;
		float w = wide * (1.0 - .75 * u / l), c = asin(sin(u * 21.0 + h * 6.3)) * .034 + asin(sin(u * 47.0 + h2 * 6.3)) * .012;
		best = max(best, w - abs(v - c) * .8);
		float u2 = u - l * .38;     // its fork
		if (u2 > 0.0) best = max(best, w * .8 - abs(v - c - u2 * (h > .5 ? .75 : -.75)) * .7 - step(l * .75, u));
	}
	return best;
}
// loose bits of rock round a point, with their faces. x: how deep inside one (squares), y: its light, z: how deep inside its shadow
vec3 bits(vec2 q, float seed, float r) {
	const float S = .22;
	vec3 best = vec3(-1.0, .5, -1.0);
	vec2 g = floor(q / S);
	for (int y = -1; y <= 1; y++) for (int x = -1; x <= 1; x++) {
		vec2 c = g + vec2(float(x), float(y));
		float h = hash(c + seed), h2 = hash(c * 1.7 + seed + 3.0);
		vec2 m = (c + .25 + .5 * vec2(h, h2)) * S;
		float near = 1.0 - length(m) / (r * .95);
		if (near < .0 || h2 > .05 + near * .95) continue;
		float size = .024 + .12 * (.2 + .8 * near) * h * h + .025 * near, turn = h * 6.3;
		vec2 e = q - m;
		e *= mat2(vec2(1.0, .35 * (h - .5)), vec2(.5 * (h2 - .2), 1.0 + .5 * h2));
		float a = atan(e.y, e.x) + turn, k = floor(a / 1.257 + .5) * 1.257, d = size - cos(k - a) * length(e);
		if (d > best.x) { best.x = d; best.y = mix(.5 + .5 * dot(vec2(cos(k - turn), sin(k - turn)), vec2(-.5, -.85)), .9, smoothstep(size * .42, size * .5, d)); }
		best.z = max(best.z, size - length(e - vec2(.018, .028)));
	}
	return best;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = corner + UV * squares;
	vec3 look = vec3(0.0, 0.0, 1.0);
	float high = 0.0, face = .5, cover = smoothstep(.5, .9, c.a);   // cover: 0 on its shadow on the ground, which takes no mark
	if (has_faces) {
		vec4 m = texture(faces, UV);
		// where two faces meet the map is a mix of both, which looks nowhere: a mark would leave a dotted line there. Take the one beside it
		vec2 px1 = TEXTURE_PIXEL_SIZE * 1.6;
		vec4 ma = textureLod(faces, UV - px1, 0.0), mb = textureLod(faces, UV + px1, 0.0);
		float da = length(ma.rg - m.rg), db = length(mb.rg - m.rg);
		if (max(da, db) > .03 && min(da, db) > .006) { vec4 near = da < db ? ma : mb; if (near.a > .9) m.rgb = near.rgb; }
		cover = smoothstep(.3, .7, m.a);
		if (m.a > .5) {
			look.xy = m.rg * 2.0 - 1.0;
			look.z = sqrt(max(.02, 1.0 - dot(look.xy, look.xy)));
			high = m.b * 2.0;
			face = sin(m.r * 23.0 + m.g * 31.0) * .5 + .5;
		}
	}
	float ink = smoothstep(.1, .24, dot(c.rgb, vec3(.3, .6, .1)));   // the outline stays dark under the frost
	float soot = 0.0, singe = 0.0, hot = 0.0, ice = 0.0, rime = 0.0, wet = 0.0, edge = 0.0, burn = 0.0, chip = 0.0, spark = 0.0;
	float raw = 0.0, crack = 0.0, cut = 0.0, lip = 0.0, dust = 0.0, mud = 0.0, root = -1.0, moss = 0.0, fog = 0.0, glow_ = 0.0, shore = 0.0, bolt_ = 0.0, dark = 0.0, ember = 0.0, gust = 0.0;
	float splinter = 0.0;
	vec3 rubble = vec3(-1.0, .5, -1.0);
	vec3 chipped = vec3(.0), bark = vec3(0.0);
	for (int i = 0; i < n; i++) {
		vec3 q = vec3(p, high) - at[i].xyz;
		float r = at[i].w, kind = how[i].z, age = how[i].w;
		if (!has_faces) q.z = 0.0;
		vec2 way = how[i].xy;
		float far = kind > 1.5 && kind < 2.5 ? 3.0 : 1.5;
		if (kind < .5) far = 2.2;
		if (abs(q.x) > r * far || abs(q.y) > r * far) continue;
		float side = has_faces ? smoothstep(-.45, .35, dot(look, normalize(vec3(-way, .6)))) : 1.0;  // the faces that saw it come
		vec2 s = p + at[i].xy * 3.7;
		float d = length(q - vec3(way, 0.0) * r * .22) / r;
		float keep = (1.0 - gone[i]) * (1.0 - clean) * cover;
		float l = (1.0 - d + rough(s) * .5 + (face - .5) * .24) * mix(.25, 1.0, side) * keep;
		if (kind < .5) {             // fire: soot in tongues, a brown singe round it, embers while it cools
			l *= smoothstep(-.02, .22, age);
			float k = smoothstep(.1, .15, l) * .42 + smoothstep(.27, .33, l) * .3 + smoothstep(.47, .54, l) * .22;
			soot = max(soot, k);
			singe = max(singe, smoothstep(.05, .09, l));
			float v = cells(s * 7.0);
			float glow = stone ? smoothstep(.12, .03, v) * smoothstep(.3, .6, l) * side + smoothstep(.6, .9, l) * .5
				: smoothstep(.035, .012, abs(l - .46 + .1 * min(age, 2.0) + rough(s * 1.6) * .7)) * smoothstep(.38, .46, noise(s * 9.0)) * 1.2;   // the edge that is still eating its way
			hot = max(hot, glow * exp(-age * 1.1) * step(0.0, age));
			ember = max(ember, glow * (1.0 - smoothstep(5.0, 10.0, age)));   // what a wind can still wake
			float melt = 1.0 - smoothstep(-.3, -.05, 1.0 - d) * smoothstep(.0, .5, age) * (1.0 - clean);   // the heat reaches where the flame does not
			ice *= melt; rime *= melt; wet *= 1.0 - smoothstep(-.1, .2, l); fog *= melt;
			// roots and moss burn, from where it hit outwards
			float eat = smoothstep(.0, .12, age * 1.1 - d * .8) * smoothstep(-1.1, -.9, 1.0 - d) * cover;
			if (root > 0.0 || moss > 0.0) hot = max(hot, eat * (1.0 - smoothstep(.25, .9, age - d * .8)) * smoothstep(.48, .62, noise(s * 9.0 + vec2(0.0, age * 3.0))) * (root > 0.0 ? 1.0 : .6));
			root -= .09 * smoothstep(.15, .8, age * 1.1 - d * .8) * eat; moss *= 1.0 - eat; dark *= 1.0 - .6 * eat;
		} else if (kind < 1.5) {     // frost: plates of ice in the middle, rime in needles round it
			float g = smoothstep(0.0, .35, age);
			float a = atan(q.y, q.x), nd = noise(vec2(cos(a), sin(a)) * 3.4 + at[i].x * 9.0 + 20.0) * .34;
			float k = l - .12 + nd - (1.0 - g) * .8;
			float body = smoothstep(.2, .24, k);
			rime = max(rime, smoothstep(-.02, .01, k) * .5 + smoothstep(.09, .12, k) * .5);
			if (body > ice) { ice = body; edge = smoothstep(.1, .0, cells(s * (stone ? 4.2 : 2.6) + rough(s * 2.0) * .5)) * smoothstep(.2, .55, k); }
			hot *= 1.0 - body;
			wet = max(wet, smoothstep(.1, .2, l / max(keep, .01)) * smoothstep(.0, .3, gone[i]) * (1.0 - smoothstep(.75, 1.0, gone[i])) * .8 * (1.0 - clean));
		} else if (kind < 2.5) {     // lightning: a small deep burn, the stone chipped pale round it, white hot for an instant
			float k = l * step(0.0, age), b = bolt(q.xy, at[i].x * 7.0 + at[i].y, 6.0, r * 1.25, stone ? .03 : .04) - 1.0 + step(.01, keep * step(0.0, age)), br = smoothstep(-.002, .004, b);
			burn = max(burn, max(smoothstep(stone ? .70 : .86, stone ? .75 : .9, k), br) * .92);   // a pit, and the cracks that leave it
			if (stone) chip = max(chip, max(smoothstep(.5, .54, k), smoothstep(-.016, -.012, b))); else splinter = max(splinter, max(smoothstep(.72, .76, k), smoothstep(-.022, -.016, b)) * smoothstep(.3, .6, age));
			float live = (1.0 - smoothstep(.25, .6, age)) * (.65 + .35 * step(.35, hash(vec2(floor(age * 20.0), at[i].x))));
			spark = max(spark, max(smoothstep(stone ? .5 : .7, stone ? .8 : 1.1, k), smoothstep(-.03, .004, b) * .55) * live); bolt_ = max(bolt_, max(smoothstep(stone ? .66 : .84, stone ? .7 : .88, k), br) * live);
			ice *= 1.0 - smoothstep(.1, .3, k);
			// over what is wet it runs all through it
			float run = shards(p * 4.0 + floor(age * 14.0) * 3.1).x;
			spark = max(spark, wet * smoothstep(.09, .03, run) * (1.0 - smoothstep(.25, .9, age)) * step(0.0, age));
		} else if (kind < 3.5) {                     // water: darkens the stone and shines; it carries the soot away with it
			float g = smoothstep(0.0, .3, age);
			float k = (l + .1 * keep) * g + (rough(s * 1.7 - way * age * .12) * .3 - .12 * smoothstep(1.5, .0, age)) * keep, w = smoothstep(.06, .09, k);
			shore = max(shore * (1.0 - w), w * smoothstep(.17, .11, k));
			float done = (1.0 - clamp(d * .9, 0.0, 1.0) + rough(s) * .5) * mix(.5, 1.0, side) * g * cover;
			float wash = smoothstep(.0, .1, done) * smoothstep(.1, .9, age);
			soot *= 1.0 - .95 * wash; singe *= 1.0 - .8 * wash; burn *= 1.0 - .5 * wash; hot *= 1.0 - g * smoothstep(.0, .1, done);
			wet = max(wet, w);
			mud = max(mud, dust * w); dust *= 1.0 - w; fog *= 1.0 - w;
		} else if (kind < 4.5) {     // earth: a blow with rock. The stone breaks off in flat chips, paler inside; wood is dented
			float k = l * step(0.0, age) - .5 * (1.0 - smoothstep(.0, .14, age)), fly = 1.0 - smoothstep(.0, .16, age);
			vec2 c_ = shards(s * 3.6 + rough(s * 1.3) * .8);
			float body = smoothstep(stone ? .27 : .5, stone ? .29 : .52, k + rough(s * 2.0) * .25);
			// and bits of the rock that hit it stay there, jumping out from the blow
			vec3 b = bits((q.xy - way * r * .2) * (1.0 + fly * 1.5), at[i].x + at[i].y * 5.0, r);
			b.xz -= 1.0 - step(.5, cover) * step(0.0, age) * (1.0 - clean);
			if (b.x > rubble.x) rubble.xy = b.xy;
			rubble.z = max(rubble.z, b.z);
			if (body > raw) { chipped = mix(vec3(.62, .57, .49), vec3(.95, .91, .82), c_.y * .8 + .2 * face); crack = smoothstep(.10, .05, c_.x); }
			raw = max(raw, body);
			soot *= 1.0 - body; singe *= 1.0 - body; ice *= 1.0 - body; rime *= 1.0 - body; moss *= 1.0 - body; burn *= 1.0 - .7 * body; dust *= 1.0 - body;
		} else if (kind < 5.5) {     // steel: clean slashes, dark inside, with a bright lip
			vec2 g2 = q.xy - way * r * .1;
			// a long one and a short one across it (three side by side are a claw)
			for (float j = 0.0; j < 1.5; j++) {
				float t = j < .5 ? .5 : -.75, len = r * (j < .5 ? 1.05 : .55);
				vec2 dir = normalize(vec2(way.y + way.x * t, -way.x + way.y * t)), off = vec2(-dir.y, dir.x);
				vec2 g3 = g2 - j * vec2(.10, .04) * r;
				float u = dot(g3, dir) / len, b_ = dot(g3, off) + q.z * .18 - .05 * u * u;
				if (abs(u) > 1.0) continue;
				float w = (.046 - .012 * j) * sqrt(1.0 - u * u) * step(u, age * 16.0 - 1.0 - j * 1.6);
				cut = max(cut, smoothstep(.0, .008, w - abs(b_)) * keep);
				lip = max(lip, smoothstep(.0, .008, w * .8 - abs(b_ - w * .9)) * keep * mix(1.0, .5, smoothstep(.6, 3.0, age)));
				hot = max(hot, smoothstep(.0, .01, w - abs(b_)) * (1.0 - smoothstep(.1, .6, age)) * keep);
			}
		} else if (kind < 6.5) {     // plant: roots that take hold, dry up and leave moss
			float g = smoothstep(0.0, .9, age), dry = gone[i];
			vec2 g2 = q.xy - way * r * .25;
			vec3 k = creep(g2 + way * r * .62, way, at[i].x + at[i].y * 3.0, 5.0, 2.7, r * 1.75 * g * (1.0 - .9 * dry), .026, .046 * (1.0 - smoothstep(.0, .25, dry)));
			k.xy -= (1.0 - step(.5, cover)) + clean;
			if (max(k.x, k.y) > root) {
				root = max(k.x, k.y);
				bark = mix(mix(vec3(.45, .31, .17), vec3(.40, .52, .22), smoothstep(.3, .8, k.z)), vec3(.56, .48, .36), smoothstep(.0, .5, dry));
				if (k.y > k.x) bark = mix(vec3(.36, .58, .22), vec3(.60, .80, .34), step(.012, k.y));
			}
			moss = max(moss, smoothstep(.22, .25, (1.0 - d) * .6 + rough(s * 1.6) * .9 + look.z * .12) * smoothstep(1.0, 4.0, age) * cover * (1.0 - clean));
		} else if (kind < 7.5) {     // sand: it lies on what looks up and in the hollows
			float g = smoothstep(0.0, .25, age);
			float k = (1.0 - d + rough(s) * .5) * cover * (1.0 - clean) * g + (look.z - .8) * .7;
			float body = smoothstep(.2, .23, k) * step(.01, cover * g);
			mud = max(mud, body * smoothstep(.2, .6, wet)); body *= 1.0 - smoothstep(.2, .6, wet);
			dust = max(dust, body * mix(.72, 1.0, smoothstep(.42, .46, k))); hot *= 1.0 - body;
		} else if (kind < 8.5) {     // wind: it takes what is loose, and wakes the embers
			float g = smoothstep(.0, .8, age * 1.6 - (dot(q.xy, way) / r + 1.0) * .4);
			float w = smoothstep(-.25, .05, 1.0 - d + rough(s) * .4) * g * cover;
			dust *= 1.0 - w; soot *= 1.0 - .45 * w; wet *= 1.0 - w; fog *= 1.0 - w;
			hot = max(hot, ember * w * (1.0 - smoothstep(1.2, 2.6, age)) * (.8 + .3 * sin(age * 17.0 + p.x * 9.0)) * 1.3);
			float a = dot(q.xy, way) / r, b = dot(q.xy, vec2(-way.y, way.x)) / r + .12 * sin(a * 4.0 + at[i].x * 5.0);
			float line = smoothstep(.16, .05, abs(fract(b * 2.6 + .3) - .5)) * smoothstep(.55, .0, abs(a - age * 4.2 + 1.3 + .5 * hash(vec2(floor(b * 2.6 + .3), 3.0)))) * smoothstep(1.1, .8, abs(b));
			gust = max(gust, line * cover * (1.0 - smoothstep(.5, .9, age)));
		} else if (kind < 9.5) {     // steam: a warm breath that fogs it, beads, and loosens soot and ice
			float g = smoothstep(0.0, .4, age);
			float k = (1.0 - d * .85 + rough(s * .7 + vec2(age * .1, age * .16)) * .6) * g * keep;
			float body = smoothstep(.1, .16, k) * .6 + smoothstep(.36, .42, k) * .4, done = smoothstep(.1, .3, 1.0 - d * .85) * smoothstep(.2, 1.2, age) * cover;
			soot *= 1.0 - .5 * done; singe *= 1.0 - .5 * done; ice *= 1.0 - done; mud = max(mud, dust * done * .6); dust *= 1.0 - .6 * done; rime *= 1.0 - done;
			fog = max(fog, body); wet = max(wet, smoothstep(.2, .3, 1.0 - d + rough(s) * .4) * g * keep * .25);
		} else if (kind < 10.5) {    // light: the faces keep it for a while, and no darkness stays
			float g = smoothstep(0.0, .25, age);
			float k = (1.0 - d * .9 + rough(s) * .16 + (face - .5) * .26) * mix(.4, 1.0, side) * g * cover * (1.0 - clean) - .1 * smoothstep(.5, 5.0, age) - .9 * gone[i];
			glow_ = max(glow_, smoothstep(.06, .16, k) * .3 + smoothstep(.16, .8, k) * .7);
			float w = smoothstep(-.12, -.06, 1.0 - d) * g * cover;
			dark *= 1.0 - w;
		} else {                     // dark: it dyes the thing, face by face, and draws back to where it hit. What is under it is still seen
			float g = smoothstep(0.0, .6, age);
			// without a map of faces, each piece takes it its own way: cloth, wood and wheel tell by their colour
			float piece = has_faces ? (face - .5) * .46 : (smoothstep(.02, .5, (c.r - c.g) / max(c.r + c.g, .1)) - .5) * -.55;
			float k = ((1.0 - d * .95 + rough(s * .8) * .26 + piece) * mix(.5, 1.0, side) - (1.0 - g) * .9 - gone[i] * .55) * cover * (1.0 - clean);
			float body = (smoothstep(.04, .14, k) * .5 + smoothstep(.16, .30, k) * .25 + smoothstep(.34, .5, k) * .25) * (1.0 - smoothstep(.25, 1.0, gone[i]));
			dark = max(dark, body);
			k -= .06;
			glow_ *= 1.0 - smoothstep(.0, .02, k); hot *= 1.0 - smoothstep(.0, .02, k);
		}
	}
	vec3 o = c.rgb;
	o = mix(o, o * vec3(.72, .55, .40), singe * .75);
	o = mix(o, o * .2 + vec3(.035, .028, .026), soot);
	o = mix(o, mix(o, vec3(.95, .92, .84), .62), chip * smoothstep(.26, .4, dot(c.rgb, vec3(.3, .6, .1))));
	o = mix(o, stone ? chipped * mix(.80, 1.0, smoothstep(.2, .8, dot(c.rgb, vec3(.3, .6, .1)))) : c.rgb * .55, raw * ink);
	o = mix(o, stone ? vec3(.2, .17, .14) : c.rgb * .2, crack * raw * ink);
	o = mix(o, mix(c.rgb, vec3(.93, .74, .47), .72), splinter);
	o = mix(o, c.rgb * .17 + vec3(.03, .025, .025), burn);
	o = mix(o, o * .55, smoothstep(.0, .008, rubble.z));
	o = mix(o, vec3(.11, .09, .08), smoothstep(-.014, -.008, rubble.x));
	o = mix(o, mix(vec3(.37, .34, .30), vec3(.79, .74, .65), step(.35, rubble.y) * .5 + step(.7, rubble.y) * .5), smoothstep(-.001, .004, rubble.x));
	o = mix(o, vec3(.95, .96, .97), lip * (1.0 - cut) * .85);
	o = mix(o, vec3(.10, .09, .10), cut);
	o = mix(o, o * (stone ? vec3(.54, .66, .80) : vec3(.52, .72, .95)) + (stone ? vec3(.0, .014, .04) : vec3(.0, .05, .12)), wet);
	o = mix(o, vec3(.62, .78, .90), shore * ink * (stone ? .4 : .22));
	// wet: darker, with a few thin glints on what looks at the sky (drops all over read as gems)
	float glint = smoothstep(.80, .84, noise(vec2((p.x + p.y) * 2.6 + 2.0, (p.x - p.y) * 15.0))) * (has_faces ? smoothstep(.45, .7, dot(look, normalize(vec3(-.5, -.62, .72)))) : .6);
	o += vec3(.34, .38, .40) * glint * wet * ink;
	float lit = has_faces ? dot(look, normalize(vec3(-.5, -.62, .72))) : .7;
	float tone = dot(c.rgb, vec3(.3, .6, .1)), grain = rough(p * 3.0) + .5;
	o = mix(o, mix(vec3(.60, .46, .27), vec3(.96, .86, .64), smoothstep(.2, .85, tone * .7 + lit * .3)) * (.94 + .1 * smoothstep(.45, .6, grain)), dust * max(ink, .5) * .92);
	o = mix(o, mix(vec3(.25, .17, .10), vec3(.47, .34, .21), smoothstep(.2, .85, tone * .6 + lit * .4)) * (.96 + .08 * smoothstep(.45, .6, grain)) + vec3(.30, .28, .24) * glint, mud * max(ink, .5) * .9);
	o = mix(o, mix(vec3(.20, .30, .11), vec3(.42, .55, .23), smoothstep(.25, .85, tone * .6 + lit * .4)) * (.84 + .3 * smoothstep(.44, .56, rough(p * 2.4) + .5)), moss * ink * .9);
	o = mix(o, vec3(.10, .07, .05), smoothstep(-.022, -.014, root));
	o = mix(o, bark * (.85 + .3 * smoothstep(.008, .022, root)), smoothstep(-.002, .005, root));
	vec3 blue = mix(vec3(.38, .58, .76), vec3(.95, .99, 1.0), smoothstep(.25, .85, tone * .75 + lit * .25));
	o = mix(o, blue, rime * .5 * ink * (1.0 - ice));
	o = mix(o, mix(blue, vec3(1.0), edge * .55), ice * .86 * ink);
	o = mix(o, vec3(.95, .97, .98), fog * .62 * max(ink, .45));
	o = mix(o, o * vec3(.84, .88, .91), fog * smoothstep(.70, .74, noise(p * 15.0)) * .8);
	o = mix(o, vec3(1.0, 1.0, .99), gust * .7);
	float gl = glow_ * (.94 + .06 * sin(TIME * 2.4));   // white inside, gold where it ends
	o = mix(o, mix(vec3(1.0, .74, .26), vec3(1.0, .99, .90), smoothstep(.3, .75, gl)), smoothstep(.0, .55, gl) * .86 * max(ink, .35));
	if (dark > .0) {
		// over whatever it had on: the same light and shade, in dim purple, with a slow smoke going through it
		float t2 = dot(o, vec3(.3, .6, .1)), smoke = noise(p * 3.2 + vec2(TIME * .16, -TIME * .11) + 1.6 * noise(p * 4.0 - TIME * .13));
		float shade = smoothstep(.06, .85, t2 * .9 + lit * .12) * mix(.82, 1.08, smoothstep(.2, .8, smoke));
		vec3 night = mix(vec3(.055, .036, .098), vec3(.32, .24, .45), shade);
		float fold = has_faces ? smoothstep(.10, .5, length(fwidth(look.xy))) : 0.0;      // the edges between its faces catch what little light there is
		night += vec3(.10, .06, .18) * fold * ink * (.5 + .5 * smoke);
		o = mix(o, night, dark * .94);
	}
	COLOR = vec4(o, c.a);
	hot = clamp(hot, 0.0, 1.0);
	COLOR.rgb += (mix(vec3(.85, .2, .03), vec3(1.0, .82, .4), hot) * smoothstep(.0, .5, hot)) * ink + vec3(.30, .45, 1.0) * spark;
	COLOR.rgb = mix(COLOR.rgb, vec3(.97, .99, 1.0), bolt_);
	NORMAL = normalize(vec3(look.xy * .7, look.z + .35));   // softened, or the steep faces nearest a light stay dark
}

shader_type canvas_item;
render_mode unshaded;
// What the auras are made of when it has no body (v0.215, AuraFX.field): `kind` says what; places in squares from its middle (q), `org` where that is in the world.
// Flat tones with clean edges and a dark line round them; `s` its own time, `R` how far it reaches, `k` how much there is of it, `who` the places that matter to each kind.
uniform int kind = 0;
uniform float s = 0.0;
uniform float R = 3.0;
uniform float k = 1.0;
uniform float seed = 0.0;
uniform vec2 org = vec2(0.0);
uniform vec2 mv = vec2(0.0);
uniform vec3 ink = vec3(0.1);
uniform float px = 2.0;
uniform vec4 who[80];
uniform int many = 0;
varying vec2 q;

const float TAU_ = 6.2831853;
float h2(vec2 p) { p = mod(p, 289.0); vec3 a = fract(vec3(p.xyx) * .1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 p) { vec2 i = floor(p), f = p - i; f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float n3(vec2 p) { return .56 * vn(vec2(.79 * p.x - .61 * p.y, .61 * p.x + .79 * p.y) + 50.0) + .29 * vn(1.9 * vec2(.44 * p.x - .9 * p.y, .9 * p.x + .44 * p.y) + vec2(9, 70)) + .15 * vn(4.1 * vec2(.95 * p.x + .3 * p.y, .95 * p.y - .3 * p.x) + vec2(31, 17)); }
float n3(float x, float y) { return n3(vec2(x, y)); }
// noise round a centre with no seam: A, how many strands round it; v, the other way
float pol(vec2 d, float A, float v, float o) { return n3(vec2(d.x * A + v * .83 + o + seed, d.y * A + v * .56 + o * 1.7 + 20.0)); }
float boil(vec2 p, float t, float f) { return .5 * (n3(vec2(p.x * f - t * 1.7, p.y * f + t * 1.5)) + n3(vec2((.9 * p.x + .44 * p.y) * f * 1.15 + t * 1.6 + 9.0, (.9 * p.y - .44 * p.x) * f * 1.15 - t * 1.4 + 4.0))); }
float ss(float a, float b, float x) { return smoothstep(0.0, 1.0, clamp((x - a) / (b - a), 0.0, 1.0)); }
vec3 C(int h) { return vec3(float((h >> 16) & 255), float((h >> 8) & 255), float(h & 255)) / 255.0; }
vec3 st(vec3 a, vec3 b, float at, float v) { float w = max(fwidth(v) * .7, .004); return mix(a, b, smoothstep(at - w, at + w, v)); }
// what is solid: h above 0 is inside, and a dark line goes round it
vec4 solid(vec3 c, float h, float al) {
	float w = max(fwidth(h), .0005);
	float d = h / w;
	float in_ = clamp(d + .5, 0.0, 1.0), out_ = clamp(d + px + .5, 0.0, 1.0);
	return vec4(mix(ink, c, in_), out_ * al);
}
// round heads that bulge, as a cloud's
float heads(vec2 p, float t) {
	vec2 i = floor(p); float m = 0.0;
	for (int a = -1; a < 2; a++) for (int b = -1; b < 2; b++) {
		vec2 c = i + vec2(float(a), float(b)); float h = h2(c + 7.0), g = h2(c + vec2(91, 17));
		vec2 x = c + .5 + .42 * vec2(sin(h * TAU_ + t), cos(g * TAU_ + t * .8)); float r = .55 + .42 * h2(c + vec2(5, 63));
		float d = 1.0 - dot(p - x, p - x) / (r * r); if (d > 0.0) m = max(m, sqrt(d) * r);
	}
	return m;
}

vec4 fire() {
	float r = length(q); vec2 d = q / max(r, 1e-4);
	float lag = dot(d, mv), big = pol(d, 2.0, -s * .9, 0.0), n = pol(d, 3.6, r * 1.15 - s * 2.3, 7.0), m = pol(d, 7.5, r * 2.3 - s * 4.0, 40.0), hb = 0.0;
	for (int i = 0; i < many; i++) { vec2 x = q - who[i].xy; hb += who[i].z * exp(-dot(x, x) / .16); }
	float edge_ = .10 * hb + R * (.84 + .10 * (big - .5) + .49 * (n - .5) + .20 * (m - .5) - .2 * lag) + .03, e = r / max(edge_, .01);
	float bo = boil(vec2(q.x - lag * .2, q.y), s * .8, 1.9);
	float h = .68 * (1.0 - pow(e, 1.7)) + .42 * (n - .5) * min(1.0, e * 1.6) + .34 * (m - .5) * min(1.0, e * 1.4) + .95 * (bo - .5) * ss(0.0, .75, e) + .24 * pow(max(0.0, 1.0 - e / .55), 1.1) + .5 * hb - (1.0 - k) * (.9 + .7 * bo) + .05;
	vec3 c = C(0x6d1a0d); c = st(c, C(0xc93a17), .08, h); c = st(c, C(0xf0662a), .19, h); c = st(c, C(0xff9a2e), .34, h); c = st(c, C(0xffc95c), .5, h); c = st(c, C(0xfff0b0), .68, h);
	return solid(c, min(h, (1.02 - e) * 2.0), 1.0);
}
// what it has gone over, singed: who = [x, y, how far, how much]
vec4 soot() {
	vec2 w = org + q; float e = 1.1 * (n3(w * 1.3) - .5) + .5 * (n3(w * 4.0 + vec2(0, 9)) - .5), M = 0.0;
	for (int i = 0; i < many; i++) M = max(M, who[i].w * ss(0.0, .22, who[i].z - length(q - who[i].xy) + e));
	float n = clamp((n3(w * 1.5 + vec2(7, 0)) * .6 + n3(w * 4.0 + vec2(3, 0)) * .4 - .25) / .5, 0.0, 1.0);
	return vec4(C(0x261a10), .55 * ss(0.0, .45, M * 1.45 - n) * mix(.75, 1.0, n3(w * 3.0)));
}
vec4 lake() {
	float r = length(q); vec2 d = q / max(r, 1e-4), w = org + q;
	float e = r / (R * (.95 + .22 * (pol(d, 1.6, s * .35, 0.0) - .5) + .12 * (pol(d, 4.5, -s * .6, 9.0) - .5)));
	float n = n3(vec2(w.x * 1.3 + s * .25, w.y * 1.3 - s * .18)), lw = abs(n3(vec2(w.x * 2.3 - s * .3, w.y * 2.3 + s * .24)) - .5);
	float h = .16 + .5 * pow(e, 3.2) + .35 * (n - .5) + .34 * smoothstep(.020, .012, lw) * smoothstep(.45, .49, n);
	vec3 c = C(0x123162); c = st(c, C(0x17427f), .25, h); c = st(c, C(0x1f559e), .5, h); c = st(c, C(0x2e70c4), .78, h); c = st(c, C(0x5aa6ee), .95, h);
	float fo = 1.0 - e - .10 * (pol(d, 6.0, s * .9, 4.0) - .38);
	c = mix(c, C(0x5aa6ee), step(fo, .05)); c = mix(c, C(0xd6eeff), max(step(fo, .012), step(fo, .055) * step(.54, pol(d, 9.0, s * 1.3 + r * 3.0, 8.0))));
	return solid(c, (1.0 - e) * R, k);
}
// two pictures of the same wall taken by turns, so that it turns for ever and never winds up; each ring at its own speed
float per(float r) { return TAU_ / mix(mv.x, mv.y, clamp((r - 1.5) / 2.0, 0.0, 1.0)); }
vec4 gale(float open) {
	float r_ = length(q), g = R / 3.5, r = r_ / g - open * .8; vec2 d = q / max(r_, 1e-4); vec4 o = vec4(0.0);
	float a0 = atan(d.y, d.x);
	float gr = pol(d, 2.2, r * 5.0, 3.0); float ga = r > 1.4 ? step(.52, gr) * ss(3.55, 2.8, r) * .28 : 0.0;
	o = vec4(C(0x464224), ga * (1.0 - open));
	for (int i = 0; i < 2; i++) {
		float z = s / 1.1 + float(i) * .5, f = fract(z), sd = floor(z) * 7.3 + float(i) * 40.0, th = -per(clamp(r, 1.5, 3.5)) * (f - .5) * 1.1;
		vec2 x = vec2(d.x * cos(th) - d.y * sin(th), d.x * sin(th) + d.y * cos(th));
		float n = pol(x, 1.5, r * 3.1 + .22 * x.y, mod(sd, 97.0)), m = pol(x, 3.2, r * 6.5, mod(sd, 97.0) + 30.0);
		float e = min(ss(1.2, 1.72, r + .3 * (n - .5)), ss(3.75, 2.85, r + .9 * (n - .5))), h = n * .72 + m * .28 + .10 * (1.0 - clamp((r - 1.5) / 2.0, 0.0, 1.0));
		float a = ss(.50, .53, h), p = ss(.58, .60, h), w = ss(.66, .68, h); vec3 c = mix(mix(C(0x8fa6b0), C(0xb9cbd3), p), C(0xecf5f8), w);
		float al = sin(f * 3.14159) * e * a * mix(.34, .72, p * .6 + w * .4) * (1.0 - open * open);
		o = vec4(mix(o.rgb, c, al / max(al + o.a * (1.0 - al), .001)), al + o.a * (1.0 - al));
	}
	return vec4(o.rgb, o.a * k);
}
vec4 charge() {
	float r = length(q); vec2 d = q / max(r, 1e-4); float e = R * (.95 + .12 * (pol(d, 4.0, s * 1.3, 0.0) - .5)) - r;
	float a = .34 * k * ss(0.0, .35, e), n = n3(vec2(q.x * 1.6 + s * .8, q.y * 1.6 - s * .6)), b = .22 * k * (.85 + .15 * sin(s * 31.0)) * ss(0.0, .25, e) * (.35 + .65 * ss(R * .55, 0.0, e)) * mix(.55, 1.0, ss(.45, .6, n));
	return vec4(mix(C(0x1e1e34), C(0xffe15a), b / max(a + b, .001)), a + b * (1.0 - a));
}
// liquid iron: who = [angle, how hard it reaches there]
float iron_edge(vec2 p) {
	vec2 d = p / max(length(p), 1e-4); float e = R * (.93 + .14 * (pol(d, 2.2, s * .5, 0.0) - .5));
	for (int i = 0; i < many; i++) { float x = acos(clamp(dot(d, vec2(cos(who[i].x), sin(who[i].x))), -1.0, 1.0)); e += .30 * who[i].y * exp(-x * x / .3) - (many > 1 ? .12 : .34) * who[i].y * exp(-(3.1416 - x) * (3.1416 - x) / 1.1); }
	return e - length(p);
}
float lump(vec2 p, float e) {
	float lip = .16 * sqrt(1.0 - pow(1.0 - clamp(e / .3, 0.0, 1.0), 2.0));
	return lip + (.030 * sin(length(p) * 11.0 - s * 11.0) + .10 * n3(vec2(p.x * 2.2 + s * 1.6, p.y * 2.2 - s * 1.1))) * (1.0 - .75 * k) + .05 * n3(vec2(p.x * 1.6 + s * .4, p.y * 1.6));
}
vec4 iron() {
	float e = iron_edge(q), b = lump(q, e), z = .016;
	vec3 n = normalize(vec3(-(lump(q + vec2(z, 0), iron_edge(q + vec2(z, 0))) - b) / z, -(lump(q + vec2(0, z), iron_edge(q + vec2(0, z))) - b) / z, 1.0));
	float L = dot(n, vec3(-.42, -.52, .74));
	vec3 c = L < 0.0 ? C(0x465668) : C(0x1a2029); c = st(c, C(0x3c4856), .86, L); c = st(c, C(0x8fa3b8), .945, L); c = st(c, C(0xeef5fb), .985, L);
	return solid(c, e, 1.0);
}
vec4 spores() {
	float r = length(q), w = (.35 * s - .5 * r) * .35; vec2 x = vec2(q.x * cos(w) - q.y * sin(w), q.x * sin(w) + q.y * cos(w));
	float n = n3(vec2(x.x * 1.15 + s * .25, x.y * 1.15 - s * .2 + 30.0)), m = n3(vec2(x.x * 2.8 - s * .4, x.y * 2.8 + s * .3 + 60.0)), h = n * .68 + m * .34;
	float e = min(ss(R * 1.04, R * .70, r + .5 * (n - .5)), .25 + .75 * ss(.35, 1.1, r)), u = h - .42 - .55 * (1.0 - k), z = ss(.46, .72, h);
	return vec4(mix(C(0x6f9a2c), C(0xd3ec86), z), u > 0.0 ? .62 * e * ss(0.0, .24, u) * mix(.55, 1.0, z) : 0.0);
}
// who: whoever is in it, seen through it
vec4 blizzard() {
	float r = length(q); vec2 d = q / max(r, 1e-4); float t = .13 * r * sin(2.0 * atan(d.y, d.x) + 1.1 + .5 * sin(s * .7)) + .10 * sin(r * 1.5 - s * 1.6);
	vec2 x = vec2(d.x * cos(t) + d.y * sin(t), d.y * cos(t) - d.x * sin(t));
	float n = pol(x, 1.9, r * .75 - s * 2.6, 0.0), m = pol(x, 5.2, r * 1.15 - s * 4.6, 9.0), f = pol(x, 11.0, r * 1.3 - s * 6.0, 21.0), h = n * .52 + m * .36 + f * .16;
	float e = ss(R * 1.06, R * .62, r + 1.0 * (n - .5)), a = ss(.42, .62, h), open = .10 + .90 * ss(.25, 1.1, r);
	for (int i = 0; i < many; i++) open = min(open, .28 + .72 * ss(.2, .6, length(q - who[i].xy)));
	return vec4(mix(C(0xb0d4ee), vec3(1.0), a), k * e * (.14 + .62 * a) * open);
}
vec4 rime() {
	float r = length(q), gone = 1.0 - k; vec2 d = q / max(r, 1e-4), w = org + q;
	float e = R * (.95 + .25 * (pol(d, 3.0, 0.0, 4.0) - .5)) - r + .7 * (n3(w * 2.0) - .5) - gone * (3.1 + 3.4 * (n3(w * 1.9 + vec2(3, 5)) - .35)), n = n3(w * 3.2);
	vec3 c = C(0xbed8ec); c = st(c, C(0xd6eaf8), .45, n); c = st(c, C(0xeef8ff), .55, n);
	return vec4(c, .52 * ss(0.0, .3, e) * mix(.55, 1.0, ss(.3, 1.3, r)) * (n > .30 ? 1.0 : .5) * min(1.0, k * 6.0));
}
// one cloud of all its puffs: who = [x, y, how big, how old (0 to 1)]; mv.x: which colours (0 steam, 1 smoke, 2 earth's dust)
vec4 cloud() {
	float m = -9.0, ag = 0.0; vec2 c = vec2(0.0);
	for (int i = 0; i < many; i++) { vec2 x = q - who[i].xy; float r = who[i].z, l = length(x); if (l > r * 1.5 + .3) continue; float v = (r - l) / r * min(1.0, r * 3.0) - 1.15 * pow(who[i].w, 2.1); if (v > m) { m = v; ag = who[i].w; c = x / r; } }
	if (m < -.8) return vec4(0.0);
	float hd = heads(q * 2.6 + seed, s * 1.3), n = n3(vec2(q.x * 2.2 + s * .5 + seed, q.y * 2.2 - s * .6)), f = n3(vec2(q.x * 6.0 - s, q.y * 6.0 + s));
	float v = m * .9 + .75 * (hd - .45) + .5 * (n - .5) + (.16 + .7 * ag) * (f - .5) - .7 * ag * (1.0 - n); if (v <= 0.0) return vec4(0.0);
	float l = .28 + .5 * hd + .3 * (f - .5) - .24 * c.y - .17 * c.x - .22 * (1.0 - ss(0.0, .25, v)); vec3 o;
	if (mv.x < .5) { o = C(0xbfa9a6); o = st(o, C(0xd3c2bf), .14, l); o = st(o, C(0xe6dbd9), .30, l); o = st(o, C(0xf6f1f0), .48, l); o = st(o, vec3(1.0), .66, l); }
	else if (mv.x < 1.5) { o = C(0x4b4238); o = st(o, C(0x62574a), .30, l); o = st(o, C(0x7d705f), .5, l); }
	else { o = C(0x8f7a54); o = st(o, C(0xb59f74), .30, l); o = st(o, C(0xd2bf95), .5, l); }
	return vec4(o, k * ss(0.0, .07, v) * (1.0 - .55 * ss(.45, 1.0, ag)));
}
// shadow spilt; who = [x, y, how wide]: mouths it swells to hold
vec4 dark() {
	float r = length(q); vec2 d = q / max(r, 1e-4); float e = R * (.86 + .40 * (pol(d, 1.25, s * .30, 3.0) - .42) + .26 * (pol(d, 3.4, -s * .75, 12.0) - .5)) - r;
	for (int i = 0; i < many; i++) { float z = who[i].z - length(q - who[i].xy), h = clamp(.5 + .5 * (z - e) / .35, 0.0, 1.0); e = mix(e, z, h) + .35 * h * (1.0 - h); }
	float n = pol(d, 2.6, r * 1.3 + s * .75, 5.0) * .7 + n3(vec2(q.x * 1.4 + s * .2, q.y * 1.4)) * .3;
	vec3 c = C(0x0e0918); c = st(c, C(0x160d25), .53, n); c = st(c, C(0x201336), .57, n);
	float al = mix(.66, 1.0, ss(.05, 1.0, e)); if (e < .10) { c = C(0x422670); al = 1.0; } if (e < .045) { c = C(0x8c60d6); }
	return solid(c, e, al * k);
}
// bare earth where the ground is loosened
vec4 loose() {
	float r = length(q), shut = 1.0 - k; vec2 d = q / max(r, 1e-4), w = org + q;
	float e = R * (.93 + .2 * (pol(d, 3.0, 0.0, 5.0) - .5)) - r + .5 * (n3(w * 2.6) - .5) - shut * 4.2 * (.55 + .9 * n3(w * 1.7 + vec2(9, 0)));
	return vec4(st(C(0x775a37), C(0x8a6b43), .52, n3(w * 4.0)), .42 * (1.0 - shut * shut) * ss(0.0, .12 + .9 * shut, e));
}

void vertex() { q = VERTEX / 48.0; }
void fragment() {
	vec4 c;
	if (kind == 0) c = fire(); else if (kind == 1) c = soot(); else if (kind == 2) c = lake(); else if (kind == 3) c = gale(seed); else if (kind == 4) c = charge(); else if (kind == 5) c = iron();
	else if (kind == 6) c = spores(); else if (kind == 7) c = blizzard(); else if (kind == 8) c = rime(); else if (kind == 9) c = cloud(); else if (kind == 10) c = dark(); else c = loose();
	COLOR = c;
}

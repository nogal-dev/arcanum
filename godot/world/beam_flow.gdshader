shader_type canvas_item;
render_mode unshaded;
// What pours along a beam (v0.213, BeamFX, laid by OrbFX.flow): UV is where, in squares (along, across); COLOR: which (see `kind`), how long it is, how far along its tail has
// got once let go, and how strong it is. Flat tones with clean edges, boiling as it runs.
uniform float t = 0.0;
varying vec4 say;

float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float w3(vec2 q) { return .58 * n(vec2(.79 * q.x - .61 * q.y, .61 * q.x + .79 * q.y) + 50.0) + .42 * n(1.9 * vec2(.44 * q.x - .9 * q.y, .9 * q.x + .44 * q.y) + 9.0); }

vec4 flow(vec2 q, int kind, float L, float u0, float k) {
	float u = q.x, v = q.y, hw, sp, ku = 1.1, kv = 4.0, rag = .5, add = 0.0, cut = .03, grain = 0.0;
	vec3 a, b, c, d; float ba, bc, bd, al = 1.0;
	if (kind == 0) {         // pollen
		hw = .13 + .045 * u + .05 * sin(u * 2.2 - t * 6.0) * min(1.0, u); sp = 3.6; ku = 1.0; kv = 3.4; rag = 1.1; add = -.12; cut = .08; grain = .30;
		a = vec3(.961, .812, .271); b = vec3(1.0, .878, .4); c = vec3(1.0, .941, .561); d = vec3(1.0, .984, .824); ba = .16; bc = .36; bd = .62;
	} else if (kind == 1) {  // cold air
		hw = .15 + .026 * u; sp = 7.0; kv = 4.4; rag = .9; add = -.05; grain = .10;
		a = vec3(.62, .82, .93); b = vec3(.843, .929, .973); c = vec3(.933, .973, .992); d = vec3(1.0); ba = .16; bc = .38; bd = .62;
	} else if (kind == 2) {  // sand
		hw = .125 + .004 * u; sp = 13.0; ku = .8; kv = 9.0; rag = .5; grain = .55; cut = .05;
		a = vec3(.761, .604, .361); b = vec3(.831, .694, .443); c = vec3(.890, .773, .533); d = vec3(.984, .933, .784); ba = .2; bc = .42; bd = .72;
	} else if (kind == 3) {  // steam, k: its pressure
		hw = mix(.045 + .012 * u, .10 + .085 * min(u, 4.0), k); sp = 9.0 + 5.0 * k; kv = mix(9.0, 3.4, k); rag = .35 + .55 * k;
		a = mix(vec3(.72, .55, .53), vec3(.93, .45, .16), smoothstep(.72, .95, k)); b = vec3(.918, .827, .808); c = vec3(.973, .922, .910); d = vec3(1.0); ba = .13; bc = .36; bd = .58;
	} else if (kind == 4) {  // a ray of sun
		hw = .28 * min(1.0, .35 + u * 1.6) * (.90 + .16 * n(vec2(u * 1.1 - t * .8, v > 0.0 ? 5.0 : 25.0)));
		float e = 1.0 - abs(v) / hw, end = min(smoothstep(0.0, .5, L - u), smoothstep(-.02, .12, u - u0));
		if (e < 0.0 || end <= 0.0) return vec4(0.0);
		float s1 = n(vec2(v * 17.0 + t * .7, 3.0)), s2 = n(vec2(v * 9.0 - t * .5, 9.0));
		vec3 col = e > .62 ? vec3(1.0) : e > .30 ? vec3(1.0, .965, .80) : vec3(1.0, .88, .55);
		return vec4(col, k * end * ((e > .62 ? .44 : e > .30 ? .32 : .17) + .22 * step(.60, s1) + .12 * step(.55, s2)));
	} else {                 // what rushes inside the wind
		hw = .30 + .30 * pow(u / 8.0, .7); hw *= smoothstep(-.1, 1.6, u); sp = 11.0; ku = .55; kv = 7.0; rag = .2; add = -.28; cut = .06; al = .55;
		a = vec3(.83, .89, .91); b = vec3(.91, .95, .96); c = vec3(1.0); d = vec3(1.0); ba = .3; bc = .5; bd = .8;
	}
	float M = max(hw * 1.35, .1);
	float fg = .8 * (w3(vec2(v * 1.12 / M + t * .6, u * .5 - t * sp * .5)) - .35);
	float w = hw * sqrt(clamp((L - u - fg) / .9, 0.0, 1.0)) * (u0 > 0.01 ? sqrt(clamp((u - u0 - fg) / .9, 0.0, 1.0)) : sqrt(clamp((u + .01) / .45, 0.0, 1.0)));
	w *= 1.0 + rag * (w3(vec2(u * 1.9 - t * sp * .9, (v < 0.0 ? 9.0 : 40.0) + t)) - .5);
	float e = 1.0 - abs(v) / max(w, .001);
	if (w < .012 || e < 0.0) return vec4(0.0);
	float hh = .75 * e + 1.25 * (.6 * w3(vec2(u * ku - t * sp * ku, v * kv + 7.0)) + .4 * w3(vec2(u * ku * 2.3 - t * sp * ku * 2.1, v * kv * 2.0 + 30.0)) - .5) + add;
	if (grain > 0.0) { vec2 g = vec2(u - t * sp, v); hh += grain * 1.35 * (.6 * n(vec2(.79 * g.x - .61 * g.y, .61 * g.x + .79 * g.y) * (kind == 2 ? 30.0 : 24.0) + 300.0) + .4 * n(vec2(.44 * g.x + .9 * g.y, .44 * g.y - .9 * g.x) * 43.0 + 90.0) - .5); }
	if (hh < cut) return vec4(0.0);
	if (kind == 0) al = .42 + .58 * clamp(hh * 1.3, 0.0, 1.0);
	if (kind == 1) al = .55 + .4 * clamp(hh, 0.0, 1.0);
	return vec4(hh > bd ? d : hh > bc ? c : hh > ba ? b : a, al);
}

void vertex() { say = COLOR; }
void fragment() {
	vec2 dx = dFdx(UV) * .25, dy = dFdy(UV) * .25;
	vec4 c = vec4(0.0);
	for (int i = 0; i < 4; i++) {
		vec4 s = flow(UV + dx * (i < 2 ? -1.0 : 1.0) + dy * (i == 0 || i == 2 ? -1.0 : 1.0), int(say.r + .5), say.g, say.b, say.a);
		c += vec4(s.rgb * s.a, s.a);
	}
	c *= .25;
	COLOR = vec4(c.rgb / max(c.a, .001), c.a);
}

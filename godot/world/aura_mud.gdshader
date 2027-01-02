shader_type canvas_item;
render_mode unshaded;
// The ground coming apart in plates (v0.215, sand's aura, AuraFX): each plate a mesh of its own, where it lies in the world. VERTEX: its corners when shut, in squares; UV: how far from its rim (0) to its middle (1)
// and how far along it; `mids`: their middles; `layer`: 0 the gap under them all, 1 the shade it throws, 2 its side, 3 its top, with the very picture of the ground that is there. COLOR.g: which plate it is.
uniform int layer = 0;
uniform vec2 path[12];        // where you have been, in squares (the first, where you are)
uniform float much[12];       // and how much each still counts
uniform float t = 0.0;        // since it began
uniform float shut = -1.0;    // since you let go, or -1
uniform float reach = 3.0;
uniform vec2 mids[78];
uniform float stays[78];      // whether each plate comes away
uniform vec4 tile;            // where this picture lies, in squares: x, y, w, h
uniform vec4 straw : source_color = vec4(.84, .73, .45, .5);
varying vec2 was;
varying vec2 now;
varying vec2 mid;
varying float op;
varying float gives;
varying float dry;
float h1(float n) { return fract(sin(n * 91.7 + 11.3) * 4375.5453); }
float h2(vec2 p) { p = mod(p, 289.0); vec3 a = fract(vec3(p.xyx) * .1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
float vn(vec2 p) { vec2 i = floor(p), f = p - i; f = f * f * (3.0 - 2.0 * f); return mix(mix(h2(i), h2(i + vec2(1, 0)), f.x), mix(h2(i + vec2(0, 1)), h2(i + vec2(1, 1)), f.x), f.y); }
float ss(float a, float b, float x) { return smoothstep(0.0, 1.0, clamp((x - a) / (b - a), 0.0, 1.0)); }
// how far the ground gives there: it ends in points, not in a ring
float give(vec2 v) { float n = .5 * (vn(v * 1.9 + 9.0) - .5), b = 0.0; for (int i = 0; i < 12; i++) b = max(b, much[i] * (1.0 - ss(.62 * reach, .98 * reach, distance(v, path[i]) + n))); return b; }
void vertex() {
	vec2 o = MODEL_MATRIX[3].xy / 48.0;
	int i_ = int(COLOR.g * 255.0 + .5);
	was = VERTEX + o; mid = mids[i_] + o;
	float comes = stays[i_];
	float id = h2(floor(mid * 7.0)), far = min(3.0, distance(mid, path[0]));
	float a = smoothstep(.16 + .22 * far, .95 + .22 * far, t), b = shut < 0.0 ? 0.0 : smoothstep(.05 + (3.0 - far) * .24, 1.15 + (3.0 - far) * .24, shut);
	op = a * (1.0 - b) * (mix(.72, 1.06, clamp((t - .9) / 2.6, 0.0, 1.0)) + .05 * sin(t * 2.4 + id * 40.0)) * comes;
	dry = clamp((t - .5 - .22 * far) / 1.8, 0.0, 1.0) * (1.0 - b) * comes;
	gives = give(was);
	float deep = layer == 1 ? .72 : layer == 2 ? .74 : layer == 3 ? 1.0 : 0.0;
	float e = .185 * op * deep * gives * mix(.42, 1.5, ss(.3, .68, vn(was * 1.5 + 21.0))) * (.35 + .65 * ss(.15, .9, distance(was, path[0])));
	float rot = .085 * (id > .5 ? 1.0 : -1.0) * (.45 + .55 * h1(id * 9.0)) * op * deep * gives, da = h1(id * 31.0) * 6.2832;
	vec2 x = (was - mid) * (1.0 - e);
	now = mid + .075 * vec2(cos(da), sin(da)) * op * deep * gives + vec2(x.x - x.y * rot, x.y + x.x * rot);
	VERTEX = (now - o + (layer == 1 ? vec2(.075, .085) * op : vec2(0.0))) * 48.0;
}
void fragment() {
	float rim = UV.x;
	if (layer < 3) {
		// (the gap is only under what has come away, and darker in the middle of each crack)
		float a = smoothstep(.02, .10, gives) * smoothstep(.0, .05, op);
		if (layer == 0) COLOR = vec4(mix(vec3(.05, .027, .012), vec3(.169, .11, .063), clamp(rim * 9.0, 0.0, 1.0)), a);
		else if (layer == 1) COLOR = vec4(.047, .027, .012, .55 * a);
		else COLOR = vec4(mix(vec3(.49, .36, .21), vec3(.16, .10, .05), step(.05, dot(normalize(was - mid), vec2(.64, .77)) - .2)), a);
	} else {
		if (was.x < tile.x || was.y < tile.y || was.x >= tile.x + tile.z || was.y >= tile.y + tile.w) discard;
		vec3 c = texture(TEXTURE, (was - tile.xy) / tile.zw).rgb;
		float pale = straw.a * dry * gives * (1.0 - ss(.5 * reach, 1.02 * reach, distance(was, path[0]))); c = mix(c, straw.rgb, pale);
		// light on the edge that looks up and left, shade on the other, and a dark line round it once it has come away
		float lit = dot(normalize(was - mid), vec2(-.64, -.77)), w = max(fwidth(rim), .002), edge = gives * min(1.0, op * 3.0);
		c = mix(c, lit > .15 ? vec3(1.0, .965, .84) : vec3(.235, .149, .063), .42 * edge * smoothstep(.07, .03, rim) * step(.15, abs(lit)));
		c = mix(c, vec3(.165, .106, .055), clamp(edge * 2.0, 0.0, 1.0) * (1.0 - smoothstep(0.0, w * 1.6, rim - .004)));
		// (first of all a hair of a crack runs out from you, and it is the last thing left)
		float hair = ss(0.0, .35, 3.3 * (1.0 - pow(1.0 - clamp(t / .75, 0.0, 1.0), 3.0)) - distance(was, path[0])) * (shut < 0.0 ? 1.0 : 1.0 - ss(1.3, 2.0, shut)) * min(1.0, gives * 2.2) * COLOR.a;
		c = mix(c, vec3(.29, .196, .098), hair * .8 * (1.0 - smoothstep(0.0, w * 1.5, rim)));
		COLOR = vec4(c, smoothstep(.0, .06, gives));
	}
}

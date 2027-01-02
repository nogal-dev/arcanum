shader_type canvas_item;
// You, carved in ice (v0.215, AuraFX): your own picture in flat facets of four blues, with the edges of the facets lit.
uniform float seed = 0.0;
varying vec4 tint;
float h2(vec2 p) { vec3 a = fract(vec3(p.xyx) * .1031); a += dot(a, a.yzx + 33.33); return fract((a.x + a.y) * a.z); }
void vertex() { tint = COLOR; }
void fragment() {
	vec4 c = texture(TEXTURE, UV);
	vec2 p = UV * 11.0, i = floor(p); float b = 9.0, b2 = 9.0, id = 0.0;
	for (int a = -1; a < 2; a++) for (int e = -1; e < 2; e++) {
		vec2 g = i + vec2(float(a), float(e)); float d = distance(p, g + vec2(h2(g + seed), h2(g + seed + 40.0)));
		if (d < b) { b2 = b; b = d; id = h2(g + seed + 9.0); } else if (d < b2) b2 = d;
	}
	float l = dot(c.rgb, vec3(.3, .59, .11)) / max(c.a, .01), v = l * .75 + .5 * (id - .4) + (b2 - b < .05 ? .5 : 0.0);
	vec3 o = l < .13 ? vec3(.11, .298, .51) : v > .78 ? vec3(1.0) : v > .5 ? vec3(.769, .925, 1.0) : v > .25 ? vec3(.435, .741, .941) : vec3(.227, .525, .784);
	COLOR = vec4(o, c.a * tint.a);
}

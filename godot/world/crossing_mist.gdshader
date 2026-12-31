shader_type canvas_item;
// Steam let over a river or a river of lava: it lies along it and spills over the banks in uneven tongues.
uniform vec2 size;
uniform float half_range = 160.0;
uniform vec2 from;             // where it began, in this node's own units
uniform vec2 way = vec2(0.0, 1.0);      // along the river
uniform float grown = 0.0;
uniform float gone = 0.0;
uniform float thick = 1.0;
uniform vec4 pale : source_color = vec4(.98, .99, 1.0, 1.0);
uniform vec4 dark : source_color = vec4(.80, .835, .88, 1.0);

float h(vec2 q) { return fract(sin(dot(q, vec2(127.1, 311.7))) * 43758.5453); }
float n(vec2 q) {
	vec2 i = floor(q), f = fract(q); f = f * f * (3.0 - 2.0 * f);
	return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y);
}
float fbm(vec2 q) { return n(q) * .55 + n(q * 2.1 + vec2(7.0, 3.0)) * .29 + n(q * 4.3 + vec2(1.0, 9.0)) * .16; }

void fragment() {
	vec2 at = UV * size;
	float d = (texture(TEXTURE, UV).r * 255.0 - 128.0) / 127.0 * half_range / 48.0;
	vec2 p = at / 48.0, l = p - from / 48.0;
	vec2 g = vec2(dot(p, vec2(way.y, -way.x)), dot(p, way));
	float q = fbm(g * .9 + vec2(5.0, -TIME * .2));
	float a = 1.0 - smoothstep(-.35, .25 + 1.76 * q * q, -d);
	float f = smoothstep(-.5, 1.0, grown * 6.8 - length(l) * .9 + 2.2 * (n(g * 1.1) - .5) - .4);
	if (a <= 0.0 || f <= 0.0) discard;
	float w = 1.1 * n(vec2(g.x * .6 + 9.0, g.y * .45 - TIME * .15));
	float v1 = fbm(vec2(g.x * 1.55 - TIME * .1 + w, g.y * .5 - TIME * .32 + w * .6));
	float v2 = fbm(vec2(g.x * 1.35 + TIME * .13 + 20.0 + w, g.y * .42 - TIME * .12 - w * .5));
	float z = (2.1 * max(v1, v2 * .96) + .3 * v1) * mix(1.0, 1.12, thick - 1.0) - 1.06 + .35 * (thick - 1.0) - 1.05 * (1.0 - a) - 1.1 * (1.0 - f) - (.95 + .4 * (thick - 1.0)) * gone * (1.15 - .6 * q);
	float o = .36 * smoothstep(0.0, .26, z) + .18 * smoothstep(.22, .46, z) + .16 * smoothstep(.5, .76, z);
	COLOR = vec4(mix(dark.rgb, pale.rgb, .5 * smoothstep(.22, .46, z) + .5 * smoothstep(.5, .76, z)), min(o * mix(1.0, 1.35, thick - 1.0), 1.0));
}

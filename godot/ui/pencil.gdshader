shader_type canvas_item;
// A picture as a quick pencil sketch, that appears as the pencil goes over it from side to side (0 to 1): first the lines, then the shading.
uniform float done = 1.0;
uniform vec4 lead : source_color = vec4(.23, .17, .13, 1.0);
uniform float rows = 6.0;
uniform vec2 box = vec2(300.0);

float grey(sampler2D tex, vec2 uv) {
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) return 1.6;
	vec4 c = texture(tex, uv);
	return mix(1.6, dot(c.rgb, vec3(.3, .59, .11)), c.a);
}

float grain(vec2 p) { return fract(sin(dot(floor(p), vec2(12.99, 78.23))) * 43758.54); }

// when the pencil comes by here
float order(vec2 uv) {
	float y = clamp(uv.y + (uv.x - .5) * .06, 0.0, .999) * rows;
	float x = mod(floor(y), 2.0) < 1.0 ? uv.x : 1.0 - uv.x;
	return (floor(y) + x) / rows;
}

void fragment() {
	vec2 p = UV * box;
	vec2 uv = UV + vec2(sin(p.y * .11 + p.x * .03), cos(p.x * .09)) * .9 / box;
	vec2 e = 1.3 / box;
	float gx = grey(TEXTURE, uv + vec2(e.x, 0.0)) - grey(TEXTURE, uv - vec2(e.x, 0.0));
	float gy = grey(TEXTURE, uv + vec2(0.0, e.y)) - grey(TEXTURE, uv - vec2(0.0, e.y));
	float line = smoothstep(.12, .6, length(vec2(gx, gy)));
	float dark = 1.0 - min(grey(TEXTURE, uv), 1.0);
	float in_ = texture(TEXTURE, uv).a;
	float a = p.x + p.y * .62 + sin(p.y * .05) * 2.0;
	float hatch = smoothstep(.15, .95, sin(a * 1.05)) * smoothstep(.25, .75, dark);
	float b = p.x * .8 - p.y;
	hatch = max(hatch, smoothstep(.3, 1.0, sin(b * 1.05)) * smoothstep(.7, .92, dark));
	float o = order(UV);
	float lines = smoothstep(o - .02, o + .02, done * 1.55 - .02);
	float shade = smoothstep(o - .02, o + .02, (done - .34) * 1.55);
	float k = max(line * .9 * lines, hatch * .62 * in_ * shade);
	COLOR = vec4(lead.rgb, k * (.72 + .28 * grain(p * .8)) * lead.a);
}

shader_type canvas_item;
// The Saltmarsh's water (v0.122): it covers the ground below its level, clear over the shallows and dark over the channels, with
// a pale line where it ends. ground: the heights, five texels a square (red; knots say how it tells them).
uniform sampler2D ground : filter_linear, repeat_disable;
uniform vec4 told;            // red at each knot
uniform vec4 heights;         // and the height it stands for
uniform vec2 squares;         // the zone's size
uniform float level = 0.16;

float at(vec2 uv) {
	float r = texture(ground, uv).r * 255.0;
	if (r < told.y) return mix(heights.x, heights.y, r / told.y);
	if (r < told.z) return mix(heights.y, heights.z, (r - told.y) / (told.z - told.y));
	return mix(heights.z, heights.w, (r - told.z) / (told.w - told.z));
}
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
// thin bright lines that wander, as light on the bottom of a pool
float gleam(vec2 p) {
	float a = noise(p + vec2(TIME * .19, TIME * .11)), b = noise(p * 1.7 - vec2(TIME * .15, -TIME * .17));
	return pow(1.0 - abs(a + b - 1.0), 14.0);
}

void fragment() {
	vec2 p = UV * squares;
	float g = at(UV);
	// it laps: a little up and down along the shore, each stretch at its own time
	float lap = sin(TIME * 1.1 + noise(p * .35) * 9.0) * .006;
	float d = level + lap - g;
	if (d < 0.0) discard;
	vec3 c = mix(vec3(.47, .71, .69), vec3(.36, .63, .64), smoothstep(0.0, .12, d));
	c = mix(c, vec3(.25, .52, .60), smoothstep(.12, .45, d));
	c = mix(c, vec3(.165, .415, .54), smoothstep(.45, 1.0, d));
	c = mix(c, vec3(.11, .31, .455), smoothstep(1.0, 1.7, d));
	float a = mix(.40, .62, smoothstep(0.0, .12, d));
	a = mix(a, .86, smoothstep(.12, .45, d));
	a = mix(a, .96, smoothstep(.45, 1.0, d));
	float far = smoothstep(.5, 1.3, d);
	c += vec3(.15, .22, .21) * gleam(p * 1.05 + noise(p * .5) * .8) * mix(.8, .10, smoothstep(.1, .7, d)) * smoothstep(.01, .08, d);
	// broad patches of light and dark, so that open water is never one flat colour
	c *= .955 + .09 * noise(p * .16 + vec2(TIME * .02, 0.0)) ;
	// the open sea's swell, long pale lines that come in from the south-east
	float along = dot(p, vec2(.79, .61)) + noise(p * .22) * 3.4;
	float swell = pow(.5 + .5 * sin(along * 1.9 + TIME * .6), 22.0) * smoothstep(.35, .75, noise(p * vec2(.19, .23) + vec2(3.0, TIME * .03)));
	c += vec3(.10, .12, .12) * swell * far;
	// where it ends: foam, and behind it a thinner line that follows it in
	float edge = 1.0 - smoothstep(.0, .016, d);
	float second = exp(-pow((d - .045 - .012 * sin(TIME * .8 + noise(p * .5) * 6.0)) / .006, 2.0)) * smoothstep(.35, .6, noise(p * .9));
	float f = max(edge * (.55 + .35 * noise(p * 4.0)), second * .42);
	c = mix(c, vec3(.93, .96, .93), f);
	COLOR = vec4(c, clamp(a + f * .4, 0.0, 1.0));
}

shader_type canvas_item;
// The sea cave's water (v0.130): over the floor (white in "floor_"), up to where the tide stands. The ground's height is worked out as in Hermit.ground.
uniform sampler2D floor_ : filter_linear, repeat_disable;
uniform vec2 squares;
uniform float level = 0.12;
uniform vec3 pools[4];
uniform vec3 hole;
uniform vec2 slope;
float hash(vec2 p) { return fract(sin(dot(p, vec2(41.3, 289.1))) * 43758.5); }
float noise(vec2 p) {
	vec2 i = floor(p), f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}
void fragment() {
	vec2 p = UV * squares;
	float g = .24 + .05 * (noise(p * .6) - .5);
	for (int i = 0; i < 4; i++) g = mix(.02, g, smoothstep(.62, 1.0, distance(p, pools[i].xy) / pools[i].z + .16 * (noise(p * 1.4) - .5)));
	g = mix(.62, g, smoothstep(.8, 1.35, distance(p, hole.xy) / hole.z));
	g = mix(g, 1.0, smoothstep(slope.x, slope.y, p.y));
	float d = level + sin(TIME * 1.1 + noise(p * .35) * 9.0) * .008 - g;
	float f = texture(floor_, UV).r;
	if (d < 0.0 || f < .3) discard;
	vec3 c = mix(vec3(.26, .56, .56), vec3(.08, .27, .37), smoothstep(0.0, .4, d));
	c += vec3(.16, .26, .24) * pow(1.0 - abs(noise(p + vec2(TIME * .19, TIME * .11)) + noise(p * 1.7 - vec2(TIME * .15, -TIME * .17)) - 1.0), 14.0);
	c = mix(c, vec3(.9, .96, .95), (1.0 - smoothstep(0.0, .02, d)) * .8);
	COLOR = vec4(c, mix(.45, .9, smoothstep(0.0, .3, d)) * smoothstep(.3, .6, f));
}

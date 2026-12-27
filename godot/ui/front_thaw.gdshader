shader_type canvas_item;
// The ice round whoever comes out first (v0.156). mask: r what is left of the ice at each place (1 all, 0 open), g wet. Drawn twice: under them,
// the hollow that has been opened (deep); over them, what still covers them.
uniform sampler2D mask : filter_linear;
uniform sampler2D frost : repeat_enable, filter_linear;
uniform bool deep = false;
uniform float glow = 0.0;
uniform float thick = 1.0;
const vec2 SIZE = vec2(1920.0, 1200.0);

void fragment() {
	vec2 at = UV * SIZE / 1024.0;
	vec3 f = texture(frost, at).rgb;
	float rough = (f.b - .5) * .22 + (f.r - .5) * .14;
	vec4 q = texture(mask, UV);
	float m = q.r + rough * smoothstep(0.0, .3, q.r) * (1.0 - smoothstep(.8, 1.0, q.r));
	if (deep) {
		float o = 1.0 - smoothstep(.10, .22, m);
		float up = texture(mask, UV - vec2(-.004, .022)).r + rough * .6;
		float dn = texture(mask, UV + vec2(-.004, .018)).r + rough * .6;
		vec3 c = mix(vec3(.03, .13, .20), vec3(.08, .27, .36), f.b);
		c = mix(c, vec3(.01, .05, .09), .75 * smoothstep(.1, .6, up));
		c = mix(c, vec3(.45, .74, .84), .55 * smoothstep(.15, .7, dn));
		COLOR = vec4(c + vec3(.1, .2, .24) * glow, o);
	} else {
		float a = smoothstep(.12, .30, m) * mix(.20, .62, smoothstep(.2, 1.0, m)) * thick;
		vec3 c = mix(vec3(.55, .76, .84), vec3(.80, .92, .96), f.b) + f.g * .18;
		float rim = smoothstep(.10, .20, m) * (1.0 - smoothstep(.22, .42, m));
		c = mix(c, vec3(.93, .99, 1.0), rim);
		a = max(a, rim * .85);
		a = max(a, f.g * .4 * smoothstep(.4, .9, m));
		c = mix(c, c * vec3(.62, .82, .92), q.g * .7);
		a = max(a, q.g * .28);
		c += vec3(.10, .20, .24) * glow;
		COLOR = vec4(c, min(.96, a + glow * .12));
	}
}

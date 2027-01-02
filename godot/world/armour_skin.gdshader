shader_type canvas_item;
// Your own picture, worn over you (v0.224): its lights and darks turned into other colours (red-hot, charged, your shadow), or only its head, which goes over whatever you wear.
// It breathes as you do (breathe.gdshader).
uniform float air = 0.0;
uniform float arms = 0.0;
uniform bool head_only = false;
uniform sampler2D heads : filter_linear;      // (tools/carto/heads.py: one a race, men above and women below)
uniform vec2 which = vec2(0.0);
uniform vec3 ramp[5];
uniform int many = 4;
uniform float k = 1.0;
uniform vec4 edge = vec4(0.0);      // (the line round it)
uniform float up = 1.0;             // how much of it has climbed on you, from behind
uniform float s = 0.0;
varying vec4 tint;

void vertex() { tint = COLOR; }

void fragment() {
	vec2 at = UV / TEXTURE_PIXEL_SIZE;
	float robe = smoothstep(11.0, 19.0, length(at - vec2(70.0)));
	vec2 q = at - vec2(70.0, 75.0);
	vec2 off = q * vec2(.070, .115) * air * robe;
	off.y += clamp(q.x / 24.0, -1.0, 1.0) * arms * 2.3 * robe;
	off.y -= air * 1.1 * (1.0 - robe);
	vec2 o = at - off;
	vec4 c = texture(TEXTURE, o * TEXTURE_PIXEL_SIZE);
	if (head_only) {
		c.a *= smoothstep(.35, .65, texture(heads, (o + which * 140.0) / vec2(700.0, 280.0)).r);
	} else {
		float l = dot(c.rgb, vec3(.3, .55, .15)) * float(many - 1);
		int j = min(int(l), many - 2);
		c.rgb = mix(c.rgb, mix(ramp[j], ramp[j + 1], l - float(j)), k);
		if (edge.a > 0.0) {
			float a = 0.0;
			for (int i = 0; i < 8; i++) a = max(a, texture(TEXTURE, (o + vec2(cos(float(i) * .7854), sin(float(i) * .7854)) * 2.6) * TEXTURE_PIXEL_SIZE).a);
			c = vec4(mix(edge.rgb, c.rgb, c.a), max(c.a, a * edge.a));
		}
		if (up < 1.0) c.a *= smoothstep(-2.0, 2.0, o.y - mix(112.0, 20.0, up) + 4.0 * sin(o.x * .16 + s * 4.0) + 2.0 * sin(o.x * .37 - s * 5.0));
	}
	COLOR = c * tint;
}

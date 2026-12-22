shader_type canvas_item;
// Water or lava higher or lower than its shore: up to three layers, each as far out (or in) from the real shore as it says.

uniform vec2 size;
uniform float half_range = 160.0;
uniform vec4 cols[3] : source_color;
uniform float outs[3];
uniform float rough = 6.0;

void fragment() {
	vec2 at = UV * size;
	float d = (texture(TEXTURE, UV).r * 255.0 - 128.0) / 127.0 * half_range;
	vec4 c = vec4(0.0);
	for (int i = 0; i < 3; i++) {
		float k = float(i) * 2.1;
		float edge = rough * sin(at.y * 0.043 + at.x * 0.019 + k) * sin(at.y * 0.017 - at.x * 0.031 + k);
		float a = cols[i].a * smoothstep(-2.5, 2.5, d + outs[i] + edge);
		c = vec4(mix(c.rgb, cols[i].rgb, a / max(a + c.a * (1.0 - a), 0.001)), a + c.a * (1.0 - a));
	}
	COLOR = c;
}

shader_type canvas_item;
// The char a fire leaves on the zone's picture (TroubleFX): inside the building's rect, the roof blackens where the
// noise is under the burn level, with a glowing edge where it is burning now. burn 0 leaves it untouched, about .75
// is badly charred, above 1 burnt through. A soft margin spills a little scorch onto the ground around.

uniform vec2 zsize;          // the picture's size in world units
uniform vec4 rect;           // the building: x, y, width, height
uniform float burn = 0.0;
uniform float glow = 0.0;    // 1 while it burns
uniform sampler2D noise : repeat_enable, filter_linear;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (burn > 0.001) {
		vec2 w = UV * zsize;
		vec2 q = (w - rect.xy) / rect.zw;
		// 1 well inside, falling to 0 a little outside the walls
		float m = clamp(min(min(q.x, 1.0 - q.x), min(q.y, 1.0 - q.y)) * 8.0 + 0.6, 0.0, 1.0);
		if (m > 0.0) {
			float n = texture(noise, w / 300.0).r * 0.8 + texture(noise, w / 90.0).r * 0.2;
			// a small fire only singes: the char starts once it has taken hold
			float lvl = burn * m * 1.15 - 0.2;
			float charred = smoothstep(n - 0.06, n + 0.02, lvl * 0.9);
			vec3 soot = c.rgb * 0.24 + vec3(0.03, 0.022, 0.018);
			c.rgb = mix(c.rgb, soot, charred * 0.94);
			// a lighter brown band ahead of the char: singed, not burnt yet
			float singe = smoothstep(n - 0.2, n - 0.04, lvl * 0.9) * (1.0 - charred);
			c.rgb = mix(c.rgb, c.rgb * vec3(0.62, 0.48, 0.36), singe * 0.7);
			// the burning edge glows
			float edge = (1.0 - smoothstep(0.0, 0.03, abs(lvl * 0.9 - n + 0.02))) * glow;
			c.rgb += vec3(1.0, 0.42, 0.1) * edge * 0.9;
		}
	}
	COLOR = c;
}

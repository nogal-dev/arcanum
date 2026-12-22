shader_type canvas_item;
// The light on a river, lava or chasm that answers your conjuring: it runs along its real shore (the texture holds the
// distance to it, tools/carto/shores.py), on both sides alike, brighter beside you and gone further up and down, with no edge of its own.

uniform vec2 size;
uniform float beside = 0.0;     // how far along its middle line you are
uniform float total = 3000.0;   // the length of that line
uniform float hot = 0.0;       // 0: seen from afar, 1: within reach
uniform float shown = 0.0;     // fades in and out with the ring
uniform float half_range = 160.0;
uniform vec4 gaps[3];          // where something crosses it: x, y, radius

void fragment() {
	vec2 at = UV * size;
	vec4 t = texture(TEXTURE, UV);
	float d = (t.r * 255.0 - 128.0) / 127.0 * half_range;
	// everything goes by the height along it, never by the point itself, so both shores light exactly the same
	float along = t.g * total;
	float far = abs(along - beside);
	float near = 1.0 - smoothstep(150.0, 480.0, far);
	float level = mix(0.16, 0.95, near * hot) * (1.0 - smoothstep(450.0, 820.0, far));
	for (int i = 0; i < 3; i++) level *= gaps[i].z > 0.0 ? smoothstep(gaps[i].z * 0.8, gaps[i].z * 1.25, distance(at, gaps[i].xy)) : 1.0;
	// a slow glint: it starts beside you and runs up and down the shore at the same pace, on both sides at once
	float beat = 0.82 + 0.18 * sin(far * 0.02 - TIME * 2.2);
	float core = exp(-d * d / 12.0);
	float halo = exp(-abs(d) / (d > 0.0 ? 20.0 : 13.0));
	float inside = smoothstep(0.0, 30.0, d) * 0.07;
	vec3 gold = vec3(1.0, 0.8, 0.36);
	float a = clamp(core * 0.95 + halo * 0.8 + inside, 0.0, 1.0);
	COLOR = vec4(mix(gold, vec3(1.0, 0.96, 0.78), core), a * level * beat * shown);
}

shader_type canvas_item;
// Looking through a spyglass (v0.148): a round view, with its edge a little blue and dark all round. k: how far up to your eye it is.
uniform float k = 0.0;
void fragment() {
	vec2 p = (UV - .5) * vec2(SCREEN_PIXEL_SIZE.y / SCREEN_PIXEL_SIZE.x, 1.0);
	float d = length(p);
	float r = mix(1.1, .47, k);
	float out_ = smoothstep(r - .006, r + .006, d);
	float rim = smoothstep(r - .09, r, d) * (1.0 - out_);
	COLOR = vec4(mix(vec3(.09, .14, .2), vec3(.015, .012, .01), out_), max(out_ * .965, rim * .55) * k);
}

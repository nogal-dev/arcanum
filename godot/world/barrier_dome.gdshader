shader_type canvas_item;
// What shuts over you (BarrierFX.dome): a picture that thins round wherever you are, so that you are never lost under it.
// The picture's tint says how: r how much of it is left over you, g and b (in quarters of 240 units) where it begins to thicken and where it is whole, a how solid all of it is.

uniform vec2 you;
varying vec2 at;
varying flat vec4 say;

void vertex() {
	at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	say = COLOR;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float d = distance(at, you);
	COLOR = vec4(c.rgb, c.a * say.a * mix(say.r, 1.0, smoothstep(say.g * 240.0, say.b * 240.0, d)));
}

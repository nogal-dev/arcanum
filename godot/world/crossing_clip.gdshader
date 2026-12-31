shader_type canvas_item;
// What a conjuring leaves on the water, on the lava or in the gap itself: drawn as it comes and cut to their real shape, which the
// texture of the shore knows (tools/carto/shores.py). With a ground of its own, what it draws is only where that ground goes.
uniform sampler2D shore : filter_linear, repeat_disable;
uniform sampler2D ground : filter_linear_mipmap, repeat_enable;
uniform vec2 corner;
uniform vec2 size;
uniform float half_range = 160.0;
uniform float past = 0.0;      // how far beyond the shore it may go
uniform float soft = 1.6;
uniform float patch_size = 0.0;     // the ground's, in units; 0: none
// in the marsh, where the tide really puts the water (marsh_water.gdshader): the heights of its ground and the water's
uniform sampler2D heights_of : filter_linear, repeat_disable;
uniform vec4 told;
uniform vec4 heights;
uniform vec2 zone = vec2(0.0);      // its size, in units; 0: no tide
uniform float level = 0.0;
varying vec2 at;

float height(vec2 uv) {
	float r = texture(heights_of, uv).r * 255.0;
	if (r < told.y) return mix(heights.x, heights.y, r / told.y);
	if (r < told.z) return mix(heights.y, heights.z, (r - told.y) / (told.z - told.y));
	return mix(heights.z, heights.w, (r - told.z) / (told.w - told.z));
}

void vertex() { at = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy; }

void fragment() {
	float d = (texture(shore, (at - corner) / size).r * 255.0 - 128.0) / 127.0 * half_range;
	if (patch_size > 0.0) COLOR.rgb = texture(ground, at / patch_size).rgb * COLOR.rgb;
	COLOR.a *= smoothstep(-past - soft, -past + soft, d);
	if (zone.x > 0.0) COLOR.a *= smoothstep(.0, .02, level - height(at / zone));
}

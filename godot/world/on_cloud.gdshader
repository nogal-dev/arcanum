shader_type canvas_item;
// What falls on the cloud's white sea (v0.148): nothing of it on the ground. It reads the same picture as the cloud.
uniform sampler2D mask : filter_linear, repeat_disable;
uniform vec2 zone;
varying vec2 at;
void vertex() { at = VERTEX; }
void fragment() { COLOR.a *= smoothstep(.1, 1.6, (128.0 - texture(mask, at / zone).g * 255.0) / 25.0); }

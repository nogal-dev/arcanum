shader_type canvas_item;
// A silhouette in one colour: your shadow lying on the ground (v0.224, ArmourFX).
varying vec4 tint;
void vertex() { tint = COLOR; }
void fragment() { COLOR = vec4(tint.rgb, tint.a * smoothstep(.35, .65, texture(TEXTURE, UV).a)); }

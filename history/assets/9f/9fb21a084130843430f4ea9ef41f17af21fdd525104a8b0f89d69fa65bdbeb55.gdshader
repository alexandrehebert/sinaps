shader_type canvas_item;
render_mode unshaded;
#include "res://presentation/snake_skin_palette.gdshaderinc"

uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform sampler2D flow_mask : filter_nearest, repeat_disable;
uniform float tail_join;
uniform vec2 source_anchor;
uniform vec2 source_heading;
varying float material_distance;
varying float skin_row;
varying float dorsal;

void vertex() {
	material_distance = (COLOR.r * 255.0 + COLOR.g * 65280.0) / 16.0;
	skin_row = COLOR.b * 64.0;
	dorsal = COLOR.a;
	COLOR = vec4(1.0);
}

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	float u = (material_distance - tail_join) / float(textureSize(body_image, 0).x);
	vec3 skin = snake_skin_paint(body_image, u, skin_row, dorsal);
	vec2 local = UV * vec2(textureSize(TEXTURE, 0)) - source_anchor;
	float neck = smoothstep(46.0, 48.0, -dot(local, source_heading));
	paint.rgb = mix(paint.rgb, skin, texture(flow_mask, UV).r * neck);
	// The continuous ribbon owns the neck up to the skull. Head-view changes
	// cannot replace those pixels with a differently tessellated copy of the skin.
	// The approved skull reaches 45 px behind its ground anchor. Keep it whole;
	// the path-fitted ribbon supplies every neck pixel behind this rigid face.
	paint.a *= step(-46.0, dot(local, source_heading));
	COLOR = paint;
}

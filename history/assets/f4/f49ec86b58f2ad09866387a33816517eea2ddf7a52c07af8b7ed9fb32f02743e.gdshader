shader_type canvas_item;
render_mode unshaded;
#include "res://presentation/snake_skin_palette.gdshaderinc"

uniform bool tail_piece = false;
uniform float body_width = 249.0;
uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform sampler2D source_image : filter_nearest, repeat_enable;
varying float dorsal;
varying float skin_row;

void vertex() {
	skin_row = COLOR.r * 64.0;
	dorsal = COLOR.g;
	COLOR = vec4(1.0);
}

void fragment() {
	// Silhouette UVs never flip or collapse at a West/vertical transition.
	vec4 silhouette = texture(TEXTURE, UV);
	vec3 paint = snake_skin_paint(source_image, UV.x, skin_row, dorsal);
	if (tail_piece) {
		float along_source = UV.x * 74.0;
		float blend = smoothstep(50.0, 66.0, along_source);
		float body_u = (along_source - 66.0) / body_width;
		paint = mix(paint, snake_skin_paint(body_image, body_u, skin_row, dorsal), blend);
		silhouette.a = mix(silhouette.a, texture(body_image, vec2(body_u, UV.y)).a, step(0.8, blend));
	}
	COLOR = vec4(paint, silhouette.a);
}

shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://presentation/snake_skin_palette.gdshaderinc"

uniform bool tail_piece = false;
uniform float body_width = 249.0;
uniform float rear_join;
uniform float socket_body_distance;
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
	// The body begins inside the repeat so the tail can fade into preceding
	// body columns without crossing the texture wrap at the mesh join.
	float along_source = UV.x * 74.0;
	float body_u = UV.x + 16.0 / body_width;
	if (tail_piece) {
		body_u = (along_source - 50.0) / body_width;
	}
	float dorsal_row = UV.y * 56.0;
	float body_alpha = texture(body_image, vec2(body_u, UV.y)).a;
	vec3 body_paint = snake_skin_paint(body_image, body_u, skin_row, dorsal_row, dorsal);
	if (!tail_piece && rear_join > 0.0) {
		float at = UV.x * body_width - socket_body_distance;
		body_paint = snake_rear_neck_paint(body_paint, rear_join * smoothstep(-22.0, -1.0, at));
	}
	vec4 skin = vec4(body_paint * body_alpha, body_alpha);
	if (tail_piece) {
		float tail_alpha = texture(source_image, UV).a;
		vec3 tail_paint = snake_skin_paint(source_image, UV.x, skin_row, dorsal_row, dorsal);
		vec4 tail = vec4(tail_paint * tail_alpha, tail_alpha);
		skin = mix(tail, skin, smoothstep(50.0, 65.0, along_source));
	}
	COLOR = skin;
}

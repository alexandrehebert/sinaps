shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;
#include "res://presentation/snake_skin_palette.gdshaderinc"

uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform float body_width;
uniform vec2 source_pose_origin;
uniform vec2 source_pose_x;
uniform vec2 source_pose_y;
uniform float rear_join;
uniform float socket_body_distance;

uniform sampler2D neighbor_image : filter_nearest, repeat_disable;
uniform vec2 neighbor_origin;
uniform vec2 neighbor_basis_x;
uniform vec2 neighbor_basis_y;
uniform float view_blend;

vec4 head_pixel(vec4 paint, vec2 uv) {
	float visible = step(0.0, uv.x) * step(0.0, uv.y) * (1.0 - step(1.0, max(uv.x, uv.y)));
	paint.a *= visible;
	return vec4(paint.rgb * paint.a, paint.a);
}

void fragment() {
	// The source alpha follows the skull. The body strip is the only neck.
	vec2 source = UV * vec2(textureSize(TEXTURE, 0));
	vec4 paint = head_pixel(texture(TEXTURE, UV), UV);
	if (view_blend > 0.0) {
		vec2 other = neighbor_origin + source.x * neighbor_basis_x + source.y * neighbor_basis_y;
		vec2 other_uv = other / vec2(textureSize(neighbor_image, 0));
		vec4 next_paint = head_pixel(texture(neighbor_image, other_uv), other_uv);
		paint = mix(paint, next_paint, view_blend);
		float strength = 4.0 * view_blend * (1.0 - view_blend);
		float opacity = mix(paint.a, smoothstep(0.32, 0.75, paint.a), strength);
		paint *= opacity / max(paint.a, 0.00001);
	}
	// Paint across the rear outline only inside the body overlap. Preserve
	// the skull perimeter and let the same scales cross the attachment.
	if (rear_join > 0.0 && paint.a > 0.0) {
		vec2 at = source_pose_origin + source.x * source_pose_x + source.y * source_pose_y;
		float along = 1.0 - smoothstep(-1.0, 7.0, at.x);
		float across = 1.0 - smoothstep(7.0, 13.0, abs(at.y));
		float u = (socket_body_distance + at.x + 16.0) / body_width;
		vec3 neck = snake_skin_paint(body_image, u, 30.0 + at.y, 30.0 + at.y, 1.0);
		neck = snake_rear_neck_paint(neck, rear_join * smoothstep(-22.0, -1.0, at.x));
		paint.rgb = mix(paint.rgb, neck * paint.a, rear_join * along * across);
	}
	COLOR = paint;
}

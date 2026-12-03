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
uniform sampler2D cloth_image : filter_nearest, repeat_disable;
uniform sampler2D neighbor_cloth_image : filter_nearest, repeat_disable;
uniform bool show_bandana = true;
uniform vec2 neighbor_origin;
uniform vec2 neighbor_basis_x;
uniform vec2 neighbor_basis_y;
uniform float view_blend;

vec4 head_pixel(vec4 paint, vec2 uv) {
	float visible = step(0.0, uv.x) * step(0.0, uv.y) * (1.0 - step(1.0, max(uv.x, uv.y)));
	paint.a *= visible;
	return vec4(paint.rgb * paint.a, paint.a);
}

vec4 rear_skin(vec4 paint, vec2 at) {
	// Paint across the rear outline only inside the body overlap. Preserve
	// the skull perimeter and let the same scales cross the attachment.
	if (rear_join > 0.0 && paint.a > 0.0) {
		float along = 1.0 - smoothstep(-1.0, 7.0, at.x);
		float across = 1.0 - smoothstep(7.0, 13.0, abs(at.y));
		float u = (socket_body_distance + at.x + 16.0) / body_width;
		vec3 neck = snake_neck_dorsal_paint(body_image, u, 30.0 + at.y);
		neck = snake_rear_neck_paint(neck, rear_join * smoothstep(-22.0, -1.0, at.x));
		paint.rgb = mix(paint.rgb, neck * paint.a, rear_join * along * across);
	}
	return paint;
}

vec4 dressed_pose(vec4 skin, vec4 cloth) {
	// Split assets retain the master's alpha occlusion. Assemble each pose
	// before blending views: blending the layers independently creates ghosts.
	return show_bandana ? cloth + skin * (1.0 - cloth.a) : skin;
}

void fragment() {
	// Skin and fabric use identical source pixels and the same fitted head
	// transform. The body strip remains the only visible neck surface.
	vec2 source = UV * vec2(textureSize(TEXTURE, 0));
	vec2 at = source_pose_origin + source.x * source_pose_x + source.y * source_pose_y;
	vec4 skin = rear_skin(head_pixel(texture(TEXTURE, UV), UV), at);
	vec4 cloth = head_pixel(texture(cloth_image, UV), UV);
	vec4 paint = dressed_pose(skin, cloth);
	if (view_blend > 0.0) {
		vec2 other = neighbor_origin + source.x * neighbor_basis_x + source.y * neighbor_basis_y;
		vec2 other_uv = other / vec2(textureSize(neighbor_image, 0));
		vec4 next_skin = rear_skin(head_pixel(texture(neighbor_image, other_uv), other_uv), at);
		vec4 next_cloth = head_pixel(texture(neighbor_cloth_image, other_uv), other_uv);
		vec4 next_paint = dressed_pose(next_skin, next_cloth);
		paint = mix(paint, next_paint, view_blend);
		float strength = 4.0 * view_blend * (1.0 - view_blend);
		float opacity = mix(paint.a, smoothstep(0.32, 0.75, paint.a), strength);
		paint *= opacity / max(paint.a, 0.00001);
	}
	COLOR = paint;
}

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
uniform float throat_fit = 0.0;
uniform float throat_edge = 36.0;
uniform vec3 throat_tint = vec3(1.0);
uniform float rim_clip_x = 0.0;
uniform int rim_body_count = 0;
uniform vec4 rim_body_vertex[48];
uniform vec2 rim_body_fit[48];
uniform sampler2D rim_head_image : filter_nearest, repeat_disable;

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

float cross2(vec2 a, vec2 b) {
	return a.x * b.y - a.y * b.x;
}

vec4 body_triangle(vec2 at, int a, int b, int c) {
	vec4 va = rim_body_vertex[a];
	vec4 vb = rim_body_vertex[b];
	vec4 vc = rim_body_vertex[c];
	float area = cross2(vb.xy - va.xy, vc.xy - va.xy);
	if (abs(area) < 0.00001) {
		return vec4(-1.0);
	}
	vec3 weight = vec3(cross2(vb.xy - at, vc.xy - at), cross2(vc.xy - at, va.xy - at), cross2(va.xy - at, vb.xy - at)) / area;
	if (min(weight.x, min(weight.y, weight.z)) < -0.00001) {
		return vec4(-1.0);
	}
	vec2 uv = va.zw * weight.x + vb.zw * weight.y + vc.zw * weight.z;
	vec2 fit = rim_body_fit[a] * weight.x + rim_body_fit[b] * weight.y + rim_body_fit[c] * weight.z;
	return vec4(uv, fit);
}

vec4 body_surface(vec2 at) {
	// Match the mesh's final drawn triangle if covered sections overlap.
	for (int quad = 22; quad >= 0; quad--) {
		int first = quad * 2;
		if (first + 3 >= rim_body_count) {
			continue;
		}
		vec4 sample = body_triangle(at, first + 1, first + 3, first + 2);
		if (sample.x >= 0.0) {
			return sample;
		}
		sample = body_triangle(at, first, first + 1, first + 2);
		if (sample.x >= 0.0) {
			return sample;
		}
	}
	return vec4(-1.0);
}

vec4 internal_throat_rim(vec4 paint, vec2 at, vec2 uv) {
	if (rim_body_count < 4 || throat_fit <= 0.0 || at.x < -20.0 || at.x > 2.0 || paint.a < 0.5 || max(paint.r, max(paint.g, paint.b)) / paint.a > 0.30) {
		return paint;
	}
	vec4 surface = body_surface(at);
	if (surface.x < 0.0) {
		return paint;
	}
	float body_alpha = texture(body_image, vec2(surface.x + 16.0 / body_width, surface.y)).a;
	if (surface.w > 0.0) {
		body_alpha *= max(paint.a, 1.0 - smoothstep(-4.0, 0.0, at.x - rim_clip_x));
	}
	// Preserve alpha exactly; only replace an internal dark rim over the real
	// covered body with that body's moving cream material.
	if (body_alpha <= 0.9) {
		return paint;
	}
	float edge = mix(45.0, throat_edge, surface.z);
	float cream = throat_fit * smoothstep(edge - 0.5, edge + 0.5, surface.y * 56.0);
	vec2 pixel = 1.0 / vec2(textureSize(rim_head_image, 0));
	float nearby_alpha = 1.0;
	for (int dy = -1; dy <= 1; dy++) {
		for (int dx = -1; dx <= 1; dx++) {
			nearby_alpha = min(nearby_alpha, texture(rim_head_image, uv + vec2(float(dx), float(dy)) * pixel * 3.0).a);
		}
	}
	float boundary = 1.0 - smoothstep(0.05, 0.5, nearby_alpha);
	float cream_row = mix(35.5, 41.0, clamp((surface.y * 56.0 - edge) / max(1.0, 44.0 - edge), 0.0, 1.0));
	vec3 cream_paint = texture(body_image, vec2(surface.x + 16.0 / body_width, cream_row / 56.0)).rgb * throat_tint;
	paint.rgb = mix(paint.rgb, cream_paint * paint.a, boundary * smoothstep(0.9, 1.0, cream));
	return paint;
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
	vec4 skin = internal_throat_rim(rear_skin(head_pixel(texture(TEXTURE, UV), UV), at), at, UV);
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

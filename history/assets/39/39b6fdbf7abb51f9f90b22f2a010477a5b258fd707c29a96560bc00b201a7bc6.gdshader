shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D neighbor_image : filter_nearest, repeat_disable;
uniform vec2 source_anchor;
uniform vec2 source_heading;
uniform vec2 neighbor_anchor;
uniform vec2 neighbor_rotation;
uniform float view_blend;
uniform vec2 primary_landmarks[5];
uniform vec2 neighbor_landmarks[5];

vec2 rotate_into(vec2 point, vec2 axis) {
	return point.x * axis + point.y * vec2(-axis.y, axis.x);
}

vec4 face_pixel(vec4 paint, vec2 uv, float along) {
	float visible = step(-46.0, along) *
		step(0.0, uv.x) * step(0.0, uv.y) * (1.0 - step(1.0, max(uv.x, uv.y)));
	paint.a *= visible;
	return vec4(paint.rgb * paint.a, paint.a);
}

void fragment() {
	vec2 source = UV * vec2(textureSize(TEXTURE, 0));
	vec2 local = source - source_anchor;
	float along = dot(local, source_heading);
	vec2 primary_uv = UV;
	vec4 paint;
	if (view_blend > 0.0) {
		vec2 skull = vec2(along, dot(local, vec2(-source_heading.y, source_heading.x)));
		vec2 delta = vec2(0.0);
		float weights = 0.0;
		// Inverse warp both paintings onto the same moving muzzle, sockets,
		// jaw and crown. A pinned neck shares the continuous body attachment.
		for (int i = 0; i < 5; i++) {
			vec2 posed = mix(primary_landmarks[i], neighbor_landmarks[i], view_blend);
			vec2 difference = skull - posed;
			float radius = 0.35 + dot(difference, difference);
			float weight = 1.0 / (radius * radius);
			delta += (neighbor_landmarks[i] - primary_landmarks[i]) * weight;
			weights += weight;
		}
		delta *= smoothstep(-44.0, -29.0, along) / weights;
		vec2 primary = source - rotate_into(delta, source_heading) * view_blend;
		primary_uv = primary / vec2(textureSize(TEXTURE, 0));
		vec2 other = neighbor_anchor + rotate_into(local, neighbor_rotation);
		vec2 neighbor_heading = rotate_into(source_heading, neighbor_rotation);
		other += rotate_into(delta, neighbor_heading) * (1.0 - view_blend);
		vec2 other_uv = other / vec2(textureSize(neighbor_image, 0));
		vec4 next_paint = face_pixel(texture(neighbor_image, other_uv), other_uv, along);
		paint = mix(face_pixel(texture(TEXTURE, primary_uv), primary_uv, along), next_paint, view_blend);
		// Drop the translucent fringe where the two warped contours disagree.
		// The filter fades out at an authored heading.
		float strength = 4.0 * view_blend * (1.0 - view_blend);
		float opacity = mix(paint.a, smoothstep(0.48, 0.86, paint.a), strength);
		paint *= opacity / max(paint.a, 0.00001);
	} else {
		paint = face_pixel(texture(TEXTURE, primary_uv), primary_uv, along);
	}
	COLOR = paint;
}

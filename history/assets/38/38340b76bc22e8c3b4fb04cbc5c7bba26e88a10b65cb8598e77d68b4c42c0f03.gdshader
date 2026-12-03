shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D neighbor_image : filter_nearest, repeat_disable;
uniform vec2 source_anchor;
uniform vec2 source_heading;
uniform vec2 neighbor_anchor;
uniform vec2 neighbor_rotation;
uniform float view_blend;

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
	vec4 paint = face_pixel(texture(TEXTURE, UV), UV, along);
	if (view_blend > 0.0) {
		vec2 across = vec2(-neighbor_rotation.y, neighbor_rotation.x);
		vec2 other = neighbor_anchor + local.x * neighbor_rotation + local.y * across;
		vec2 other_uv = other / vec2(textureSize(neighbor_image, 0));
		vec4 next_paint = face_pixel(texture(neighbor_image, other_uv), other_uv, along);
		paint = mix(paint, next_paint, view_blend);
	}
	COLOR = paint;
}

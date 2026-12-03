shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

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
	vec4 paint = head_pixel(texture(TEXTURE, UV), UV);
	if (view_blend > 0.0) {
		vec2 source = UV * vec2(textureSize(TEXTURE, 0));
		vec2 other = neighbor_origin + source.x * neighbor_basis_x + source.y * neighbor_basis_y;
		vec2 other_uv = other / vec2(textureSize(neighbor_image, 0));
		vec4 next_paint = head_pixel(texture(neighbor_image, other_uv), other_uv);
		paint = mix(paint, next_paint, view_blend);
		float strength = 4.0 * view_blend * (1.0 - view_blend);
		float opacity = mix(paint.a, smoothstep(0.32, 0.75, paint.a), strength);
		paint *= opacity / max(paint.a, 0.00001);
	}
	COLOR = paint;
}

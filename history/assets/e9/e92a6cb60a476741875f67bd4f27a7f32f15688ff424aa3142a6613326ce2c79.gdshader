shader_type canvas_item;
render_mode unshaded, blend_premul_alpha;

uniform sampler2D upper_image : filter_nearest, repeat_disable;
uniform vec2 lower_anchor;
uniform vec2 upper_anchor;
uniform vec2 lower_axis;
uniform vec2 upper_axis;
uniform float direction_blend;
uniform float radius;

vec2 source_pixel(vec2 local, vec2 anchor, vec2 axis) {
	return anchor + axis * local.x + vec2(-axis.y, axis.x) * local.y;
}

vec4 cloth_pixel(vec4 paint, vec2 uv) {
	float inside = step(0.0, uv.x) * step(0.0, uv.y) * (1.0 - step(1.0, max(uv.x, uv.y)));
	paint.a *= inside;
	return vec4(paint.rgb * paint.a, paint.a);
}

void fragment() {
	vec2 local = (UV - vec2(0.5)) * (2.0 * radius);
	vec2 lower_uv = source_pixel(local, lower_anchor, lower_axis) / vec2(textureSize(TEXTURE, 0));
	vec4 paint = cloth_pixel(texture(TEXTURE, lower_uv), lower_uv);
	if (direction_blend > 0.0) {
		vec2 upper_uv = source_pixel(local, upper_anchor, upper_axis) / vec2(textureSize(upper_image, 0));
		vec4 next_paint = cloth_pixel(texture(upper_image, upper_uv), upper_uv);
		paint = mix(paint, next_paint, direction_blend);
		float strength = 4.0 * direction_blend * (1.0 - direction_blend);
		float opacity = mix(paint.a, smoothstep(0.35, 0.78, paint.a), strength);
		paint *= opacity / max(paint.a, 0.00001);
	}
	COLOR = paint;
}

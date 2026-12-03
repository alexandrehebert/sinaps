shader_type canvas_item;
render_mode unshaded;

uniform bool tail_piece = false;
uniform float tail_join = 66.0;
uniform float section_height = 56.0;
uniform float source_anchor = 30.0;
uniform float body_width = 249.0;
uniform sampler2D body_image : filter_nearest, repeat_enable;
varying float dorsal;
varying float profile_side;

void vertex() {
	dorsal = COLOR.r;
	profile_side = COLOR.g * 2.0 - 1.0;
	COLOR = vec4(1.0);
}

void fragment() {
	// A westbound profile also has its cream edge below the scales.
	float side = profile_side < 0.0 ? -1.0 : 1.0;
	float row = source_anchor + (UV.y * section_height - source_anchor) * side;
	float back_row = mix(row, 16.0 + (row - 16.0) * 0.66, dorsal);
	vec4 silhouette = texture(TEXTURE, vec2(UV.x, row / section_height));
	vec4 paint = texture(TEXTURE, vec2(UV.x, back_row / section_height));
	if (tail_piece) {
		float along_source = UV.x * 74.0;
		float blend = smoothstep(50.0, 66.0, along_source);
		float body_u = (along_source - 66.0) / body_width;
		vec4 shared = texture(body_image, vec2(body_u, back_row / section_height));
		paint.rgb = mix(paint.rgb, shared.rgb, blend);
		silhouette.a = mix(silhouette.a, texture(body_image, vec2(body_u, row / section_height)).a, step(0.8, blend));
	}
	COLOR = vec4(paint.rgb, silhouette.a);
}

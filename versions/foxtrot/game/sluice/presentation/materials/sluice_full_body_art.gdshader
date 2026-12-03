shader_type canvas_item;
render_mode unshaded;

uniform sampler2D paint : source_color, filter_nearest, repeat_disable;
uniform sampler2D east_flank : source_color, filter_nearest, repeat_disable;
uniform sampler2D west_flank : source_color, filter_nearest, repeat_disable;

varying float vertical_view;
varying float west_facing;

void vertex() {
	vertical_view = COLOR.r;
	west_facing = COLOR.g;
}

bool is_cream(vec3 rgb) {
	return rgb.r > 0.52 && rgb.g > 0.48 && rgb.b > 0.31 &&
		rgb.r > rgb.g && rgb.r - rgb.g < 0.16 && rgb.g - rgb.b < 0.26;
}

vec4 back_paint(float station, float row) {
	vec4 ink = texture(paint, vec2(station, row));
	if (min(row, 1.0 - row) < 0.30 && is_cream(ink.rgb)) {
		float olive_row = row < 0.5 ? 0.31 : 0.69;
		ink = texture(paint, vec2(station, olive_row));
	}
	return ink;
}

vec4 oriented_paint(vec2 uv) {
	// The lower screen flank is visible in profile, irrespective of head
	// yaw. The band narrows into the actual bend and disappears end-on.
	bool facing_west = west_facing > 0.5;
	vec4 ink = back_paint(uv.x, uv.y);
	float screen_row = facing_west ? 1.0 - uv.y : uv.y;
	float visible_flank = 1.0 - smoothstep(0.46, 0.96, vertical_view);
	float tip = smoothstep(0.025, 0.11, uv.x);
	float cream_width = 0.19 * visible_flank * tip;
	const float OUTER_EDGE = 0.90;
	float inner_edge = OUTER_EDGE - cream_width;
	if (screen_row >= inner_edge && screen_row < OUTER_EDGE && cream_width > 0.0) {
		float band = (screen_row - inner_edge) / cream_width;
		// Sample actual scute colors from the new cardinal artwork. Limit
		// the reference section to the body between the taper and collar.
		if (facing_west) {
			float stripe_u = mix(0.65, 0.88, uv.x);
			ink = texture(west_flank, vec2(stripe_u, mix(0.25, 0.14, band)));
		} else {
			float stripe_u = mix(0.42, 0.88, uv.x);
			ink = texture(east_flank, vec2(stripe_u, mix(0.73, 0.86, band)));
		}
	}
	return ink;
}

void fragment() {
	COLOR = oriented_paint(UV);
}

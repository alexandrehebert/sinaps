shader_type canvas_item;
render_mode unshaded;

uniform bool flip_source_body_paint = false;
uniform bool use_local_body_orientation = false;
uniform bool repeat_body_paint = false;
uniform float body_paint_length = 0.0;
uniform float body_paint_reference_length = 0.0;
uniform float source_body_span : hint_range(1.0, 512.0) = 312.0;
uniform vec2 source_scute_limits = vec2(0.97, 0.77);
uniform float source_flank_width = 36.0;
uniform float profile_jaw = 0.0;
uniform bool show_source_cream = true;
uniform sampler2D source_cream : source_color, filter_nearest, repeat_disable;
uniform sampler2D source_back_paint : source_color, filter_nearest, repeat_disable;

// A complete 49-pixel diamond interval between matching green edges.
const float REPEAT_START = 81.0;
const float REPEAT_WIDTH = 49.0;

varying float vertical_view;
varying float west_facing;

void vertex() {
	vertical_view = COLOR.r;
	west_facing = COLOR.g;
}

vec4 layered_source_paint(vec2 uv) {
	float station = repeat_body_paint ? uv.x : uv.x * source_body_span;
	// Anchor the repeat at the head so the paint moves even when the tail holds still during growth.
	float paint_phase = body_paint_reference_length - body_paint_length;
	float paint_x = repeat_body_paint ? REPEAT_START + mod(station + paint_phase, REPEAT_WIDTH) : station;
	float column = (paint_x + 0.5) / float(textureSize(source_back_paint, 0).x);
	bool flip_flank = use_local_body_orientation ? west_facing > 0.5 : flip_source_body_paint;
	float row = flip_flank ? 1.0 - uv.y : uv.y;
	float cream_top = 1.0 - 8.0 / source_flank_width;
	float cream_bottom = 1.0 - 3.0 / source_flank_width;
	// The belly paint fans out inside the cheek overlap, into the jaw.
	// The five-pixel flank stripe is unchanged before the final collar.
	float collar = repeat_body_paint
		? 1.0 - smoothstep(3.0, 34.0, body_paint_length - station)
		: smoothstep(0.89, 0.99, uv.x);
	float jaw = profile_jaw * collar;
	float jaw_cream_top = cream_top - jaw * 0.15;
	float depth = clamp((1.0 - row) * 4.0, 0.0, 1.0);
	float limit = mix(source_scute_limits.x, source_scute_limits.y, depth);
	if (show_source_cream && row >= jaw_cream_top && row < cream_bottom && vertical_view < limit) {
		float cream_row = (row - jaw_cream_top) / (cream_bottom - jaw_cream_top);
		vec4 cream = texture(source_cream, vec2(column, cream_row));
		if (cream.a >= 0.5) {
			return vec4(cream.rgb, 1.0);
		}
	}

	// Center the diamonds between the upper ink and the cream on the
	// lower flank. Keep the same longitudinal texture phase through bends.
	float side_view = 1.0 - smoothstep(0.45, 0.97, vertical_view);
	float full_flank = smoothstep(20.0, 42.0, station);
	float green_top = 1.5 / source_flank_width;
	float green_center = (green_top + cream_top) * 0.5;
	float back_row = clamp(row + (0.5 - green_center) * side_view * full_flank, 0.0, 1.0);
	if (flip_flank) {
		back_row = 1.0 - back_row;
	}
	return texture(source_back_paint, vec2(column, back_row));
}

void fragment() {
	COLOR = layered_source_paint(UV);
}

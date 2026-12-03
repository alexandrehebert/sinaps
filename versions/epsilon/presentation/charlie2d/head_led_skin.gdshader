shader_type canvas_item;
render_mode unshaded;

#include "res://presentation/charlie2d/charlie_paint_grade.gdshaderinc"

uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform bool front_piece = false;
uniform bool plain_mode = false;
uniform bool paint_grade_enabled = true;
// Travel-distance clock only: pause/seek freeze both geometry and scale pigment.
uniform bool cohesion_enabled = true;
uniform bool organic_enabled = true;
uniform float organic_phase = 0.0;
uniform float organic_gain : hint_range(0.0, 1.0) = 1.0;
uniform float material_period_px = 48.0;
uniform vec2 source_size = vec2(48.0,28.0);
uniform vec2 green_rows = vec2(4.5,23.5);
uniform vec2 cream_rows = vec2(25.5,27.5);
varying float ventral_visibility;
varying float lower_side;
varying float jaw_band;

void vertex() {
	ventral_visibility = COLOR.r;
	lower_side = COLOR.g;
	jaw_band = COLOR.b;
	COLOR = vec4(1.0);
}

bool green_skin(vec3 c) {
	return c.g > c.r * 1.015 && c.g > c.b * 1.10
		&& dot(c,vec3(0.2126,0.7152,0.0722)) > 0.13;
}

void fragment() {
	if (front_piece) {
		vec4 paint = texture(TEXTURE, UV);
		// This preserves the whole authored eye/jaw/neck visibility. The head
		// is never recolored or faded to manufacture perspective at runtime.
		COLOR = plain_mode ? vec4(vec3(0.36, 0.52, 0.27), paint.a) : paint;
	} else {
		float across = clamp(UV.y, 0.0, 1.0);
		// Compatibility can clamp an ImageTexture despite repeat_enable.
		// Wrap every body lookup explicitly; authored front UVs stay untouched.
		float source_u = fract(UV.x);
		float side = mix(1.0 - across, across, step(0.5, lower_side));
		float visible = clamp(ventral_visibility, 0.0, 1.0);
		// Read the original green scale rows once across the body. Mirroring
		// half the profile here invents fern-like chevrons along the back.
		// This unmirrored coordinate stays continuous through vertical turns.
		// Exact gameplay-board crop: exclude the upper floor/outline rows.
		// Runtime supplies row bounds for retained-strip comparisons as needed.
		float back_row = mix(green_rows.x, green_rows.y, across);
		float profile_row = mix(green_rows.x, green_rows.y, side);
		vec3 back = texture(body_image, vec2(source_u, back_row / source_size.y)).rgb;
		vec3 profile = texture(body_image, vec2(source_u, profile_row / source_size.y)).rgb;
		vec3 pigment = mix(back, profile, visible);
		if (cohesion_enabled && organic_enabled && !plain_mode && green_skin(pigment)) {
			// Bounded pigment motion within green scales; the silhouette, cream
			// scutes and dark contour keep their original source sampling.
			float mask = smoothstep(0.06, 0.18, across)
				* (1.0-smoothstep(0.82, 0.94, across));
			float phase = UV.x * material_period_px * 6.2831853 / 168.0 - organic_phase;
			float shift_x = 0.50 * sin(phase + across*2.0) * mask * organic_gain;
			float shift_y = 0.30 * sin(phase*0.73 + 0.8) * mask * organic_gain;
			float shifted_u = fract(UV.x + shift_x / source_size.x);
			vec3 moved_back = texture(body_image, vec2(shifted_u,
				clamp(back_row+shift_y,green_rows.x,green_rows.y)/source_size.y)).rgb;
			vec3 moved_profile = texture(body_image, vec2(shifted_u,
				clamp(profile_row+shift_y,green_rows.x,green_rows.y)/source_size.y)).rgb;
			vec3 moved = mix(moved_back,moved_profile,visible);
			if (green_skin(moved)) pigment=moved;
		}
		// Occlusion narrows the exposed underside instead of carrying a cream
		// stripe along a North/South-facing body. Only a locally registered
		// visible jaw may extend cream slightly into its immediate neck contact.
		float band = clamp(0.24 * visible+jaw_band,0.0,0.50);
		bool cream_scute = band > 0.0001 && side > 1.0 - band;
		if (cream_scute) {
			float ventral = clamp((side - (1.0 - band)) / band, 0.0, 1.0);
			float row = mix(cream_rows.x, cream_rows.y, ventral);
			pigment = texture(body_image, vec2(source_u, row / source_size.y)).rgb;
		}
		if (paint_grade_enabled && !plain_mode) {
			pigment = cream_scute ? grade_cream_scutes(pigment) : grade_green_scales(pigment, 0.066);
		}
		// Volume shading only. The assembled snake receives one shared contour.
		float rim = smoothstep(0.94, 1.0, abs(across - 0.5) * 2.0);
		pigment = mix(pigment, pigment * 0.46, rim);
		if (plain_mode) {
			pigment = mix(vec3(0.36, 0.52, 0.27), vec3(0.15, 0.23, 0.16), rim);
		}
		COLOR = vec4(pigment, 1.0);
	}
}

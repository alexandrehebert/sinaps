shader_type canvas_item;
render_mode unshaded;

uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform bool front_piece = false;
uniform bool plain_mode = false;
varying float ventral_visibility;
varying float lower_side;

void vertex() {
	ventral_visibility = COLOR.r;
	lower_side = COLOR.g;
	COLOR = vec4(1.0);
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
		float back_row = 16.5 + across * 17.0;
		float profile_row = mix(16.5, 33.5, side);
		vec3 back = texture(body_image, vec2(source_u, back_row / 56.0)).rgb;
		vec3 profile = texture(body_image, vec2(source_u, profile_row / 56.0)).rgb;
		vec3 pigment = mix(back, profile, visible);
		// Occlusion narrows the exposed underside instead of carrying a cream
		// stripe along a North/South-facing body. Vertical has exactly zero band.
		float band = 0.24 * visible;
		if (band > 0.0001 && side > 1.0 - band) {
			float ventral = clamp((side - (1.0 - band)) / band, 0.0, 1.0);
			float row = mix(35.5, 41.0, ventral);
			pigment = texture(body_image, vec2(source_u, row / 56.0)).rgb;
		}
		// A restrained outer contour belongs to the tube, not an extra layer.
		float rim = smoothstep(0.94, 1.0, abs(across - 0.5) * 2.0);
		pigment = mix(pigment, pigment * 0.46, rim);
		if (plain_mode) {
			pigment = mix(vec3(0.36, 0.52, 0.27), vec3(0.15, 0.23, 0.16), rim);
		}
		COLOR = vec4(pigment, 1.0);
	}
}

shader_type canvas_item;
render_mode unshaded;

uniform bool plain_mode = false;
// The original artwork is the default. The rejected block/posterized material
// remains in its immutable history; this optional tint never changes sampling.
uniform bool match_body = false;
uniform float body_tint_strength : hint_range(0.0, 0.2) = 0.12;
// Retained for callers of the preceding study. No UV quantization is applied.
uniform float native_pixel_step = 0.0;
uniform float head_scale = 0.75;
uniform vec2 skull_center = vec2(80.0);
uniform vec4 green_ramp[6];

bool skin(vec3 c) {
	return c.g > c.r * 1.015 && c.g > c.b * 1.10;
}

vec3 continuous_body_tint(vec3 pigment) {
	float value = dot(pigment, vec3(0.2126, 0.7152, 0.0722));
	vec3 target = green_ramp[0].rgb;
	for (int i = 0; i < 5; i++) {
		float low = dot(green_ramp[i].rgb, vec3(0.2126, 0.7152, 0.0722));
		float high = dot(green_ramp[i + 1].rgb, vec3(0.2126, 0.7152, 0.0722));
		float weight = clamp((value - low) / max(high - low, 0.0001), 0.0, 1.0);
		if (value >= low) {
			target = mix(green_ramp[i].rgb, green_ramp[i + 1].rgb, weight);
		}
	}
	return mix(pigment, target, clamp(body_tint_strength, 0.0, 0.2));
}

void fragment() {
	// Exactly one original nearest-filtered texel supplies pigment and alpha.
	// No block averaging, palette snapping, contrast expansion or head resampling.
	vec4 original = texture(TEXTURE, UV);
	vec3 pigment = original.rgb;
	if (match_body && !plain_mode && skin(original.rgb)
			&& dot(original.rgb, vec3(0.2126, 0.7152, 0.0722)) > 0.13) {
		// Only an optional weak continuous green tint; amber/cream/ink stay source.
		pigment = continuous_body_tint(original.rgb);
	}
	COLOR = vec4(plain_mode ? vec3(0.36, 0.52, 0.27) : pigment,original.a);
}

// Shared skin sampling for the body and every exposed neck vertex.
vec3 snake_skin_paint(sampler2D painting, float u, float profile_row, float dorsal_row, float dorsal) {
	vec3 profile = texture(painting, vec2(u, profile_row / 56.0)).rgb;
	// The back is symmetric about the spine. Side-view changes happen only when
	// this dorsal view fully conceals the cream belly. Its row follows the strip
	// geometry independently of the side-facing UVs at a heading sign change.
	float back_row = 28.0 - abs(dorsal_row - 30.0) * 0.7;
	vec3 back = texture(painting, vec2(u, back_row / 56.0)).rgb;
	return mix(profile, back, dorsal);
}

vec3 snake_neck_dorsal_paint(sampler2D painting, float u, float dorsal_row) {
	// The neck meets the crown with illuminated scales at the spine and dark
	// flanks at both edges. Mirroring a bright outer rim here creates a pale U.
	float back_row = 20.0 + abs(dorsal_row - 30.0) * 0.75;
	return texture(painting, vec2(u, back_row / 56.0)).rgb;
}

// Ease the body palette into the muted crown colors at the rear attachment.
vec3 snake_rear_neck_paint(vec3 skin, float amount) {
	float value = dot(skin, vec3(0.22, 0.67, 0.11)) * 0.85;
	vec3 olive = vec3(value, value * 1.08, value * 0.65);
	return mix(skin, mix(skin * vec3(1.0, 0.88, 0.84), olive, 0.65), amount);
}

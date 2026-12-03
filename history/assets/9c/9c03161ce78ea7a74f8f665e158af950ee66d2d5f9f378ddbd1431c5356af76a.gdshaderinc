// Shared skin sampling for the body and every exposed neck vertex.
vec3 snake_skin_paint(sampler2D painting, float u, float profile_row, float dorsal) {
	vec3 profile = texture(painting, vec2(u, profile_row / 56.0)).rgb;
	// The back is symmetric about the spine. Side-view changes happen only when
	// this dorsal view fully conceals the cream belly, avoiding a row-flip flash.
	float back_row = 28.0 - abs(profile_row - 30.0) * 0.7;
	vec3 back = texture(painting, vec2(u, back_row / 56.0)).rgb;
	return mix(profile, back, dorsal);
}

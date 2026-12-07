const float SHADOW_CONTACT = 0.44;
const float SHADOW_CAST = 0.30;
const float SHADOW_EDGE = 0.14;

vec2 shadow_pixel_offset(vec2 screen_pixel) {
	// Every sample in a pair of screen rows and columns uses the same texel.
	return vec2(1.0) - mod(floor(screen_pixel), 2.0);
}

float shadow_contour(sampler2D stencil, vec2 uv, vec2 pixel_size, vec4 footprint) {
	float middle = step(0.01, textureLod(stencil, uv + vec2(0.0, 4.0) * pixel_size, 0.0).a);
	float inner = step(0.01, textureLod(stencil, uv + vec2(0.0, 8.0) * pixel_size, 0.0).a);
	// White stencil paint marks contact. Raised parts use the lighter two bands.
	float contact = footprint.r / max(footprint.a, 0.0001);
	float opacity = mix(SHADOW_EDGE, SHADOW_CAST, middle);
	return mix(opacity, SHADOW_CONTACT, inner * contact) * footprint.a;
}

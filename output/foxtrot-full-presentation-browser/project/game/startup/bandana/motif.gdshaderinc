uniform sampler2D motif_atlas : filter_nearest, repeat_disable;
uniform int motif_index = -1;
uniform vec4 motif_ink : source_color = vec4(1.0);

float motif_coverage(vec2 pixel, vec4 region, float slope) {
	if (motif_index < 0 || region.z <= 0.0 || region.w <= 0.0) {
		return 0.0;
	}
	vec2 uv = (pixel - region.xy) / region.zw;
	// Follow the hanging fold and narrow the stitchwork toward the point.
	float across = uv.x - 0.5;
	uv.y -= across * slope - 0.16 * across * across;
	uv.x = 0.5 + across / mix(1.08, 0.88, clamp(uv.y, 0.0, 1.0));
	if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
		return 0.0;
	}
	return texture(motif_atlas, vec2((uv.x + float(motif_index)) * 0.25, uv.y)).a;
}

vec3 stitched_cloth(vec3 cloth, float shade, vec2 pixel, vec4 region, float slope, float coverage) {
	float thread = motif_coverage(pixel, region, slope);
	if (thread <= 0.0) {
		return cloth;
	}
	// Let the lower edge sit in the fabric's shadow and keep its painted grain.
	float upper_thread = motif_coverage(pixel - vec2(0.0, region.w / 24.0), region, slope);
	vec3 pigment = motif_ink.rgb * shade * mix(0.86, 1.0, upper_thread);
	return mix(cloth, pigment, thread * coverage * 0.84);
}

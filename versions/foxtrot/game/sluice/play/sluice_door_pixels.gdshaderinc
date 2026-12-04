// The same board-space grids stay in place as each part of Charlie moves
// through the recess. Blend between grids so changing size never snaps.
vec2 door_pixel_grid(vec2 point, float size) {
	return (floor(point / size) + 0.5) * size;
}

vec2 door_pixel_offset(vec2 point, float depth) {
	float tier = depth * 3.0;
	float size = exp2(floor(tier));
	vec2 near_sample = size <= 1.0 ? point : door_pixel_grid(point, size);
	vec2 far_sample = door_pixel_grid(point, size * 2.0);
	return mix(near_sample, far_sample, smoothstep(0.0, 1.0, fract(tier))) - point;
}

float door_pixel_coverage(vec2 point, float depth, float size) {
	vec2 chunk = floor(point / size);
	float order = fract(sin(dot(chunk, vec2(19.19, 41.27))) * 15731.743);
	float start = mix(0.19, 0.85, order);
	return 1.0 - smoothstep(start, start + 0.16, depth);
}

float door_pixel_fade(vec2 point, float depth) {
	float tier = depth * 3.0;
	float size = exp2(floor(tier));
	float near_coverage = size <= 1.0 ? 1.0 : door_pixel_coverage(point, depth, size);
	float far_coverage = door_pixel_coverage(point, depth, size * 2.0);
	return mix(near_coverage, far_coverage, smoothstep(0.0, 1.0, fract(tier)));
}

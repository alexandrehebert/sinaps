float vortex_shadow_coverage(vec2 point, vec4 centers, float cell_size, float entry_aperture, float exit_aperture) {
	float entry_gap = distance(point, centers.xy) / cell_size;
	float exit_gap = distance(point, centers.zw) / cell_size;
	float entry = mix(1.0, smoothstep(0.26, 1.20, entry_gap), entry_aperture);
	float exit = mix(1.0, smoothstep(0.26, 1.20, exit_gap), exit_aperture);
	return min(entry, exit);
}

vec3 paint_exit_spill(vec3 paint, vec2 board_pixel, vec2 light_center, float strength) {
	vec2 light_pixel = (floor(board_pixel * 0.5) + 0.5) * 2.0;
	vec2 local = (light_pixel - light_center) / vec2(84.0, 57.0);
	float spill = 1.0 - smoothstep(0.08, 1.0, dot(local, local));
	return min(paint + vec3(0.19, 0.105, 0.04) * spill * strength, vec3(1.0));
}

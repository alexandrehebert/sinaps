// Stable chunks in board space let the current tear away whole blocks of paint.
float vortex_pixel_coverage(vec2 board_point, float remaining) {
	if (remaining >= 1.0) {
		return 1.0;
	}
	vec2 block = floor(board_point / 4.0);
	float order = fract(sin(dot(block, vec2(17.13, 41.27))) * 15731.743);
	return step(order + 0.001, remaining);
}

uniform vec4 vortex_head_pull = vec4(0.0);
uniform vec3 vortex_head_opening = vec3(0.0);
uniform float vortex_reassembly = 1.0;
uniform float vortex_rim_weight = 1.0;

float vortex_reassembly_coverage(vec2 sprite_pixel) {
	// Eight-pixel blocks follow the painted face as it grows and turns.
	return vortex_pixel_coverage(sprite_pixel * 0.5, vortex_reassembly);
}

vec2 vortex_head_sample(vec2 board_point) {
	float strength = length(vortex_head_pull.zw);
	if (strength == 0.0) {
		return board_point;
	}
	vec2 axis = vortex_head_pull.zw / strength;
	vec2 offset = board_point - vortex_head_pull.xy;
	float front = max(0.0, dot(offset, axis));
	float dip = smoothstep(0.02, 0.42, vortex_head_opening.z);
	// Sample backward from the pulled cheek and dip its leading edge into the current.
	return board_point - min(front, 44.0) * (axis * strength / (1.0 + strength) + vec2(0.0, 0.32 * dip));
}

float vortex_head_coverage(vec2 board_point) {
	float strength = length(vortex_head_pull.zw);
	if (strength == 0.0) {
		return 1.0;
	}
	vec2 axis = vortex_head_pull.zw / strength;
	vec2 to_core = board_point - vortex_head_opening.xy;
	float front = dot(board_point - vortex_head_pull.xy, axis);
	float distance_to_core = length(to_core);
	float rim = smoothstep(0.0, 14.0, front) * (1.0 - smoothstep(13.0, 27.0, distance_to_core));
	float waterline = mix(52.0, -30.0, smoothstep(0.08, 0.90, vortex_head_opening.z));
	float feather = mix(5.0, 12.0, smoothstep(0.28, 0.60, vortex_head_opening.z));
	float across_core = abs(dot(to_core, vec2(-axis.y, axis.x)));
	float curl = 12.0 * smoothstep(0.34, 0.70, vortex_head_opening.z) * smoothstep(10.0, 40.0, across_core);
	float submerged = smoothstep(0.08, 0.22, vortex_head_opening.z)
		* smoothstep(waterline - feather, waterline + feather, front + curl);
	float remaining = 1.0 - max(rim * min(1.0, strength * 1.65) * vortex_rim_weight, submerged);
	return vortex_pixel_coverage(board_point, remaining);
}

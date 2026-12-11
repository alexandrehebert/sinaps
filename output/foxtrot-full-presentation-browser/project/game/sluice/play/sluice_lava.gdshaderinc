uniform bool animate_lava = false;
uniform sampler2D lava_mask : filter_nearest, repeat_disable;
uniform vec2 lava_origin = vec2(0.0);

// The three centers follow the swirls already painted into the Vortex Riff atlas.
vec3 lava_eddy(float y) {
	if (y < 283.0) {
		return vec3(187.0, 131.0, 1.0);
	}
	if (y < 621.0) {
		return vec3(185.0, 464.0, -1.0);
	}
	return vec3(175.0, 784.0, 1.0);
}

vec3 animated_lava(vec3 paint, vec2 pixel, vec2 painting_size) {
	// Keep opaque terrain separate from the liquid coverage on every renderer.
	float coverage = textureLod(lava_mask, pixel / painting_size, 0.0).r;
	if (coverage == 0.0) {
		return paint;
	}

	vec2 block = floor(pixel * 0.5) * 2.0 + 1.0;
	vec2 local = block - lava_origin;
	float flow_time = mist_time * 0.58;
	float bend = local.y * 0.028 - flow_time * 0.9 + 0.52 * sin(local.x * 0.035 - local.y * 0.009);
	float ripple = local.y * 0.058 + local.x * 0.047 - flow_time * 1.51;
	vec3 eddy = lava_eddy(local.y);
	const vec2 axes = vec2(72.0, 104.0);
	vec2 swirl = (local - eddy.xy) / axes;
	float radius = length(swirl);
	float phase = eddy.z * flow_time * 2.66 - 2.0 * atan(swirl.y, swirl.x + 0.0001)
		+ 3.2 * radius + eddy.y * 0.023;
	float roll = (0.08 + 0.40 * sin(phase)) * (1.0 - smoothstep(0.23, 1.13, radius));
	float current = local.y * 0.052 - flow_time * 3.3
		+ 0.68 * sin(local.x * 0.069 + 0.68 * sin(local.y * 0.019));
	vec2 drift = vec2(4.0 * sin(bend) + 2.4 * sin(current),
		-4.0 + 7.5 * sin(current + 0.73) + 2.0 * sin(ripple));
	drift += swirl.yx * vec2(-axes.x, axes.y) * roll;

	float liquid = smoothstep(0.07, 0.94, coverage);
	vec2 offset = floor(drift * liquid * 0.5 + 0.5) * 2.0;
	vec2 displaced_uv = (block + offset) / painting_size;
	vec3 displaced = textureLod(ground_painting, displaced_uv, 0.0).rgb;
	float displaced_coverage = textureLod(lava_mask, displaced_uv, 0.0).r;
	vec3 surface = mix(paint, displaced, smoothstep(0.11, 0.72, displaced_coverage));
	float heat = smoothstep(0.28, 0.68, surface.r - surface.b);
	float crest = smoothstep(0.18, 0.98, sin(current));
	surface += vec3(0.043, 0.075, 0.019) * heat * crest;
	return mix(paint, surface, liquid);
}

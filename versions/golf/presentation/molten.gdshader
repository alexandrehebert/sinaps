shader_type canvas_item;
render_mode unshaded;

// Board time freezes with reduced motion. One texel represents one cell.
uniform float seconds = 0.0;

float seed(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

void fragment() {
	vec2 p = UV / TEXTURE_PIXEL_SIZE;
	vec2 cell = floor(p);
	vec2 local = fract(p) - 0.5;
	vec2 center = (cell + 0.5) * TEXTURE_PIXEL_SIZE;
	float aa = max(fwidth(p.x), fwidth(p.y));
	if (texture(TEXTURE, center).r < 0.5) {
		discard;
	}

	// Only round exposed banks. Shared edges have no border or color break.
	vec2 step_uv = sign(local) * TEXTURE_PIXEL_SIZE;
	float side = texture(TEXTURE, center + vec2(step_uv.x, 0.0)).r;
	float end = texture(TEXTURE, center + vec2(0.0, step_uv.y)).r;
	float diagonal = texture(TEXTURE, center + step_uv).r;
	vec2 edge = 0.5 - abs(local);
	vec2 bank = edge + vec2(side, end);
	float depth = min(bank.x, bank.y);
	if (side + end < 0.5) {
		depth = min(depth, 0.22 - length(max(vec2(0.22) - edge, vec2(0.0))));
	} else if (side + end > 1.5 && diagonal < 0.5) {
		depth = length(edge);
	}

	// The currents share board coordinates, independent of the follow camera.
	float t = seconds;
	vec2 q = p + 0.19 * sin(p.yx * 3.4 + vec2(0.58, -0.44) * t);
	q += 0.048 * sin(q.yx * 6.1 - t * 0.62);
	float stream = sin(q.y * 4.4 + q.x * 1.5 + 1.2 * sin(q.x * 2.3 - t * 0.48) + t * 0.42);
	float heat = 0.5 + 0.5 * stream;
	heat *= 0.91 + 0.09 * sin(q.x * 3.0 - q.y * 2.6 - t * 0.7);
	float interior = smoothstep(0.0, 0.16, depth);
	vec3 lava = mix(vec3(0.79, 0.09, 0.12), vec3(1.0, 0.23, 0.09), interior);
	lava = mix(lava, vec3(1.0, 0.49, 0.08), smoothstep(0.26, 0.46, heat) * interior);
	lava = mix(lava, vec3(1.0, 0.84, 0.27), smoothstep(0.824, 0.897, heat) * interior);

	float cycle = t * 0.37 + seed(cell) * 7.0;
	float phase = fract(cycle);
	vec2 bubble = vec2(seed(cell + floor(cycle)), seed(cell.yx + 17.0 + floor(cycle))) - 0.5;
	bubble *= 0.58;
	bubble.y -= phase * 0.14;
	float radius = 0.065 * smoothstep(0.18, 0.82, phase);
	float dot_alpha = (1.0 - smoothstep(radius, radius + aa, length(local - bubble))) *
			smoothstep(0.12, 0.35, phase) * (1.0 - smoothstep(0.84, 1.0, phase));
	lava = mix(lava, vec3(1.0, 0.9, 0.4), dot_alpha);
	COLOR = vec4(lava, smoothstep(0.018, 0.018 + aa, depth));
}

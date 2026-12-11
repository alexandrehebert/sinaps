shader_type canvas_item;

uniform float seconds = 0.0;
// Native sprite coordinates of the crest and impact. Both sprites are 240 x 220.
uniform vec2 lip_and_foot = vec2(63.0, 116.0);
uniform float tier_phase = 0.0;

float packet(float cycles) {
	float x = abs(fract(cycles) - 0.5) * 2.0;
	return 1.0 - smoothstep(0.04, 0.65, x);
}

void fragment() {
	vec2 p = floor(UV / TEXTURE_PIXEL_SIZE) + 0.5;
	vec4 paint = texture(TEXTURE, UV);
	float h = p.y - lip_and_foot.x;
	float foot = p.y - lip_and_foot.y;
	float t = seconds + tier_phase;
	// Time of flight from the lip. Equal time intervals spread out as water falls.
	float flight = (sqrt(36.0 * 36.0 + 2.0 * 210.0 * max(h, 0.0)) - 36.0) / 210.0;
	float clock = t - flight;
	// Broad filaments stay coherent across neighbouring pixels. Two scales keep
	// adjacent strands from sending a straight horizontal bar down the curtain.
	float cross_phase = 0.22 * sin(p.x * 0.42) + 0.13 * sin(p.x * 0.81 + tier_phase);
	float thread = packet(clock * 2.10 + cross_phase) * 0.62
		+ packet(clock * 1.19 - cross_phase * 1.7) * 0.38;
	float sheet = smoothstep(-3.0, 5.0, h) * (1.0 - smoothstep(-10.0, 0.0, foot));
	// Carry the authored vertical veins. Borrow only opaque water and retain
	// the original alpha so the spring rock has no moving cutout seams.
	float side = sin(clock * 5.1 + p.x * 0.19) * 1.25;
	vec4 vein = texture(TEXTURE, UV + TEXTURE_PIXEL_SIZE * vec2(side, -2.0 - 3.0 * thread));
	vec3 curtain = mix(paint.rgb, vein.rgb, sheet * vein.a * 0.57);
	curtain *= 1.0 + sheet * (thread - 0.46) * 0.88;
	curtain += vec3(0.09, 0.16, 0.16) * sheet * thread * smoothstep(0.10, 0.44, paint.g);

	float lip = 1.0 - smoothstep(0.0, 7.0, abs(h));
	curtain *= 1.0 + (packet(t * 1.19 + h * -0.10 + cross_phase) - 0.48) * 0.24 * lip;

	// Rings spread from the strike in the shallow perspective of the pools.
	// Break the ring on the far side and let existing foam provide the highlights.
	vec2 basin = p - vec2(110.0, lip_and_foot.y);
	float radius = length(vec2(basin.x, basin.y * 3.0));
	float front = smoothstep(-1.0, 3.0, basin.y);
	float pool = front * (1.0 - smoothstep(25.0, 40.0, radius));
	float wave = packet(radius / 14.0 - t * 1.43 + 0.14 * sin(p.x * 0.25));
	curtain = mix(curtain, curtain * 0.72 + vec3(0.25, 0.34, 0.32) * wave, pool * 0.70);
	float impact = (1.0 - smoothstep(1.5, 9.0, abs(foot))) * (1.0 - front);
	curtain *= 1.0 + impact * 0.19 * (thread - 0.45);
	COLOR = vec4(curtain, paint.a);
}

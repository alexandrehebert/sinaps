shader_type canvas_item;
render_mode unshaded;

uniform vec4 light_color : source_color = vec4(0.37, 0.92, 1.0, 1.0);
uniform float phase_offset = 0.0;
uniform float intensity = 1.0;
uniform float ember_weight = 0.0;

void fragment() {
	// Sample at the centers of the same 1.5-board-pixel grid as the portal sprite.
	const vec2 grid = vec2(72.0, 32.0);
	vec2 tile = (floor(UV * grid) + 0.5 - grid * 0.5) * 1.5;
	tile.y -= 3.0;
	vec2 floor_uv = tile / vec2(49.0, 17.0);
	float radius = length(floor_uv);
	float phase = TIME * 0.84 + phase_offset;

	// The two feet keep lighting the stone between pulses.
	vec2 foot = vec2((abs(tile.x) - 25.0) / 25.0, tile.y / 13.0);
	float spill = 1.0 - smoothstep(0.08, 1.0, length(foot));

	// A short, broken wave expands along the ground and dissolves before it reaches the next row.
	float front = fract(phase);
	float distance_to_wave = abs(radius - mix(0.37, 0.99, front));
	float wave = (1.0 - smoothstep(0.042, 0.21, distance_to_wave))
		* (1.0 - smoothstep(0.90, 1.08, radius));
	float angle = atan(floor_uv.y, floor_uv.x);
	float gaps = smoothstep(-0.20, 0.64, sin(angle * 3.0 + phase * 2.0) + 0.30 * sin(angle * 7.0));
	float envelope = smoothstep(0.0, 0.16, front) * (1.0 - smoothstep(0.63, 1.0, front));
	float ripple = wave * gaps * envelope;

	// Hold each brightness level until the pixels step to the next band.
	float base_light = spill * 0.52;
	float light = (base_light + (1.0 - base_light) * ripple * 0.66) * intensity;
	// A smaller pool of light stays centered on the fracture below the arch.
	vec2 ember = (tile - vec2(0.0, 10.0)) / vec2(25.0, 9.0);
	float ember_spill = 1.0 - smoothstep(0.12, 1.0, length(ember));
	light += ember_spill * (0.25 + 0.08 * sin(TAU * phase)) * ember_weight;
	float stepped_light = floor(light * 10.0 + 0.5) / 10.0;
	COLOR = vec4(light_color.rgb, stepped_light);
}

shader_type canvas_item;
render_mode unshaded;

uniform float mist_time = 0.0;
uniform vec2 board_cells = vec2(8.0);
uniform vec4 board_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool floor_vortices = false;
uniform vec4 vortex_centers = vec4(0.0);
uniform vec2 vortex_phase = vec2(0.0);
uniform vec2 vortex_strength = vec2(0.0);
uniform bool upright_refraction = false;
uniform float refraction_exit_aperture = 1.0;
uniform sampler2D portal_cracks : source_color, filter_nearest, repeat_disable;

// Seam centers measured in board.png. Map each logical tile to its painted span.
const float SEAMS_X[9] = {0.0, 59.5, 122.0, 185.5, 248.5, 311.5, 375.0, 439.5, 495.0};
const float SEAMS_Y[9] = {0.0, 61.5, 127.0, 191.0, 254.5, 319.5, 381.5, 442.5, 495.0};
const vec2 CRACK_OFFSET = vec2(0.0, 15.0);

vec2 vortex_displacement(vec2 tile, vec2 center, float phase, float strength) {
	vec2 offset = tile - center;
	float radius = length(offset);
	float falloff = 1.0 - smoothstep(0.24, 1.38, radius);
	float wave = sin(radius * 12.0 + phase * 2.0);
	float turn = strength * falloff * (0.88 + 0.24 * wave);
	mat2 rotation = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 sample_offset = rotation * offset * (1.0 + falloff * strength * (0.23 + 0.07 * wave));
	return sample_offset - offset;
}

vec2 upright_displacement(vec2 tile, vec2 center, float phase_offset, float aperture) {
	vec2 offset = (tile - center) * 62.0 - vec2(0.0, 3.0);
	vec2 pixel = (floor(offset / 1.5) + 0.5) * 1.5;
	float radius = length(pixel / vec2(56.0, 40.0));
	float edge = 1.0 - smoothstep(0.35, 1.0, radius);
	float phase = TIME * 0.84 + phase_offset;
	float ripple = sin(TAU * (radius - phase));
	// Nudge the painted stone in sprite-pixel steps so the grout stays crisp.
	vec2 displacement = vec2(5.6, 3.6) * (pixel / vec2(56.0, 40.0)) * ripple * edge * aperture;
	return floor(displacement / 1.5 + 0.5) * (1.5 / 62.0);
}

vec4 floor_cracks(vec2 tile, vec2 center, float facing) {
	vec2 pixel = (tile - center) * 62.0 - CRACK_OFFSET;
	pixel.x *= facing;
	vec2 uv = pixel / (vec2(textureSize(portal_cracks, 0)) * 1.5) + 0.5;
	if (all(greaterThanEqual(uv, vec2(0.0))) && all(lessThan(uv, vec2(1.0)))) {
		return texture(portal_cracks, uv);
	}
	return vec4(0.0);
}

void fragment() {
	vec2 board_uv = (UV - board_uv_rect.xy) / board_uv_rect.zw;
	vec2 board_tiles = (1.0 - abs(mod(board_uv, 2.0) - 1.0)) * board_cells;
	if (floor_vortices && all(greaterThanEqual(board_uv, vec2(0.0))) &&
			all(lessThan(board_uv, vec2(1.0)))) {
		vec2 warp = vortex_displacement(board_tiles, vortex_centers.xy, vortex_phase.x, vortex_strength.x)
			+ vortex_displacement(board_tiles, vortex_centers.zw, vortex_phase.y, vortex_strength.y);
		// Snap the offset to native pixels so the painted grout stays sharp.
		board_tiles += floor(warp * 62.0 + 0.5) / 62.0;
	}
	if (upright_refraction) {
		board_tiles += upright_displacement(board_tiles, vortex_centers.xy, 0.0, 1.0)
			+ upright_displacement(board_tiles, vortex_centers.zw, 0.42, refraction_exit_aperture);
	}
	vec2 tiles = 8.0 - abs(mod(board_tiles, 16.0) - 8.0);
	ivec2 cell = clamp(ivec2(floor(tiles)), ivec2(0), ivec2(7));
	vec2 within = tiles - vec2(cell);
	vec2 source = vec2(
		mix(SEAMS_X[cell.x], SEAMS_X[cell.x + 1], within.x),
		mix(SEAMS_Y[cell.y], SEAMS_Y[cell.y + 1], within.y)
	);
	vec4 tile = texture(TEXTURE, source / vec2(textureSize(TEXTURE, 0)));
	float ember = 0.0;
	if (upright_refraction) {
		// Sample the fractures with the same refraction as the surrounding tile paint.
		vec4 blue_cracks = floor_cracks(board_tiles, vortex_centers.xy, 1.0);
		vec4 amber_cracks = floor_cracks(board_tiles, vortex_centers.zw, -1.0);
		tile.rgb = mix(tile.rgb, blue_cracks.rgb, blue_cracks.a);
		tile.rgb = mix(tile.rgb, amber_cracks.rgb, amber_cracks.a);
		// Trace the center of the same painted crack as the orange arch sinks into the floor.
		vec2 crack_pixel = (board_tiles - vortex_centers.zw) * 62.0 - CRACK_OFFSET;
		float near_mouth = 1.0 - smoothstep(0.43, 1.0, length(crack_pixel / vec2(29.0, 13.0)));
		float crack_edge = smoothstep(0.12, 0.73, amber_cracks.a);
		ember = crack_edge * near_mouth * (1.0 - smoothstep(0.0, 0.25, refraction_exit_aperture));
	}
	float light = 1.0 - smoothstep(0.08, 0.78, length((board_uv + vec2(0.05, 0.11)) * vec2(0.85, 1.0)));
	float shade = smoothstep(0.23, 1.0, dot(board_uv, vec2(0.56, 0.44)));
	vec3 floor_color = mix(tile.rgb, tile.rgb * vec3(0.75, 0.77, 1.15), shade);
	floor_color = mix(floor_color, vec3(1.0, 0.87, 0.54), light * 0.27);
	float flicker = 0.93 + 0.06 * sin(TAU * TIME * 0.91);
	floor_color = mix(floor_color, vec3(1.0, 0.72, 0.28), ember * flicker);

	float bottom_center = 0.979 + 0.013 * sin(board_uv.x * 19.0 - mist_time * 0.65);
	float bottom = 1.0 - smoothstep(0.003, 0.025, abs(board_uv.y - bottom_center));
	bottom *= smoothstep(0.42, 0.90, board_uv.x) * (0.72 + 0.28 * sin(board_uv.x * 14.0 - mist_time * 0.44));
	float right_center = 0.995 + 0.009 * sin(board_uv.y * 21.0 + mist_time * 0.52);
	float right = 1.0 - smoothstep(0.002, 0.016, abs(board_uv.x - right_center));
	right *= smoothstep(0.30, 0.92, board_uv.y);
	vec3 mist_color = vec3(0.56, 0.60, 0.79);
	floor_color = mix(floor_color, mist_color, max(bottom * 0.08, right * 0.055));

	vec2 overhang = max(-board_uv, board_uv - 1.0) * board_cells * 62.0;
	float outside = max(overhang.x, overhang.y);
	if (outside > 0.0) {
		// Mirror the source stone across each edge so the grout runs into the surround.
		// Distance to the closest board point rounds the light around corners.
		// The warm upper-left light reaches farther across the surrounding stone.
		vec2 spill_offset = max(overhang, vec2(0.0)) / mix(94.0, 68.0, shade);
		float spill = exp(-dot(spill_offset, spill_offset));
		vec3 cool_stone = mix(floor_color, floor_color.g * vec3(1.13, 0.97, 1.12), 0.50);
		vec3 lit_stone = mix(cool_stone, floor_color, 0.32);
		floor_color = mix(cool_stone * 0.37, lit_stone * mix(0.61, 0.54, shade), spill);

		// A narrow stone inlay marks the boundary over the continuous paving.
		if (outside < 4.0) {
			vec3 lip = mix(vec3(0.52, 0.36, 0.24), vec3(0.73, 0.53, 0.33), light);
			floor_color = outside < 2.0 ? lip * (0.68 + 0.32 * tile.r) : cool_stone * 0.42;
		}
	}
	COLOR = vec4(floor_color, tile.a);
}

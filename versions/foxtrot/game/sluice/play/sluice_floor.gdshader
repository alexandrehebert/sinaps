shader_type canvas_item;
render_mode unshaded;

uniform float mist_time = 0.0;
uniform vec4 board_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);

// Seam centers measured in board.png. Map each logical tile to its painted span.
const float SEAMS_X[9] = {0.0, 59.5, 122.0, 185.5, 248.5, 311.5, 375.0, 439.5, 495.0};
const float SEAMS_Y[9] = {0.0, 61.5, 127.0, 191.0, 254.5, 319.5, 381.5, 442.5, 495.0};

void fragment() {
	vec2 board_uv = (UV - board_uv_rect.xy) / board_uv_rect.zw;
	vec2 tiles = (1.0 - abs(mod(board_uv, 2.0) - 1.0)) * 8.0;
	ivec2 cell = clamp(ivec2(floor(tiles)), ivec2(0), ivec2(7));
	vec2 within = tiles - vec2(cell);
	vec2 source = vec2(
		mix(SEAMS_X[cell.x], SEAMS_X[cell.x + 1], within.x),
		mix(SEAMS_Y[cell.y], SEAMS_Y[cell.y + 1], within.y)
	);
	vec4 tile = texture(TEXTURE, source / vec2(textureSize(TEXTURE, 0)));
	float light = 1.0 - smoothstep(0.08, 0.78, length((board_uv + vec2(0.05, 0.11)) * vec2(0.85, 1.0)));
	float shade = smoothstep(0.23, 1.0, dot(board_uv, vec2(0.56, 0.44)));
	vec3 floor_color = mix(tile.rgb, tile.rgb * vec3(0.75, 0.77, 1.15), shade);
	floor_color = mix(floor_color, vec3(1.0, 0.87, 0.54), light * 0.27);

	float bottom_center = 0.979 + 0.013 * sin(board_uv.x * 19.0 - mist_time * 0.65);
	float bottom = 1.0 - smoothstep(0.003, 0.025, abs(board_uv.y - bottom_center));
	bottom *= smoothstep(0.42, 0.90, board_uv.x) * (0.72 + 0.28 * sin(board_uv.x * 14.0 - mist_time * 0.44));
	float right_center = 0.995 + 0.009 * sin(board_uv.y * 21.0 + mist_time * 0.52);
	float right = 1.0 - smoothstep(0.002, 0.016, abs(board_uv.x - right_center));
	right *= smoothstep(0.30, 0.92, board_uv.y);
	vec3 mist_color = vec3(0.56, 0.60, 0.79);
	floor_color = mix(floor_color, mist_color, max(bottom * 0.08, right * 0.055));

	vec2 overhang = max(-board_uv, board_uv - 1.0) * vec2(textureSize(TEXTURE, 0));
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

shader_type canvas_item;
render_mode unshaded;

uniform float mist_time = 0.0;
uniform float courtyard_fog_seed = 0.0;
uniform vec2 board_cells = vec2(8.0);
uniform vec4 board_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool stepped_arena = false;
uniform vec2 arena_spans[4];
uniform vec2 chasm = vec2(0.0);
uniform bool chasm_within_board = false;
uniform bool floor_vortices = false;
uniform vec4 vortex_centers = vec4(0.0);
uniform vec2 vortex_phase = vec2(0.0);
uniform vec2 vortex_strength = vec2(0.0);
uniform float vortex_exit_aperture = 1.0;
uniform vec2 vortex_direction = vec2(1.0, -1.0);
uniform bool upright_refraction = false;
uniform float refraction_exit_aperture = 1.0;
uniform sampler2D portal_cracks : source_color, filter_nearest, repeat_disable;
uniform sampler2D door_paving : source_color, filter_nearest, repeat_disable;
uniform vec2 door_paving_origin = vec2(-100.0);
uniform bool show_food_tiles = false;
uniform vec2 food_tile_centers[3];
uniform vec4 door_paving_clay : source_color = vec4(0.945098, 0.549020, 0.329412, 1.0);
uniform vec4 floor_light : source_color = vec4(1.0, 0.87, 0.54, 1.0);
uniform vec4 edge_shadow : source_color = vec4(0.52, 0.36, 0.24, 1.0);
uniform vec4 edge_light : source_color = vec4(0.73, 0.53, 0.33, 1.0);
uniform bool has_biome_surround = false;
uniform sampler2D biome_surround : source_color, filter_nearest, repeat_disable;

const vec2 CRACK_OFFSET = vec2(0.0, 15.0);

vec3 food_tile(vec3 clay, vec2 offset) {
	// Cut the corners of the inset and step the bevel in native floor pixels.
	vec2 pixel = abs(floor(offset * 62.0) + 0.5);
	float edge = max(max(pixel.x, pixel.y), (pixel.x + pixel.y + 9.0) * 0.5);
	if (edge >= 29.0) {
		return clay;
	}
	float grain = dot(clay, vec3(0.299, 0.587, 0.114));
	vec3 stone = vec3(0.29, 0.43, 0.39);
	if (edge >= 27.0) {
		stone = vec3(0.24, 0.17, 0.13);
	} else if (edge >= 24.0) {
		stone = offset.y < -0.3 ? vec3(0.77, 0.60, 0.36) : vec3(0.55, 0.36, 0.20);
	} else if (edge >= 22.0) {
		stone = vec3(0.23, 0.30, 0.28);
	} else if (abs(pixel.x - 15.5) + abs(pixel.y - 15.5) < 4.0) {
		stone = vec3(0.64, 0.51, 0.31);
	}
	return stone * (0.7 + grain * 0.48);
}

vec2 vortex_displacement(vec2 tile, vec2 center, float phase, float strength, float direction) {
	vec2 offset = tile - center;
	const float reach = 1.38;
	float radius_squared = dot(offset, offset);
	if (radius_squared >= reach * reach || strength == 0.0) {
		return vec2(0.0);
	}
	float radius = sqrt(radius_squared);
	float flow = strength * direction * (1.0 - smoothstep(0.24, reach, radius));
	float wave = sin(radius * 12.0 + phase * 2.0);
	float turn = flow * (0.88 + 0.24 * wave);
	mat2 rotation = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 sample_offset = rotation * offset * (1.0 + flow * (0.23 + 0.07 * wave));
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

float courtyard_fog(vec2 pixel, float quadrant) {
	float lifetime = 5.6 + quadrant * 0.65;
	float cycle = mist_time / lifetime + 0.20 + quadrant * 0.28;
	float age = fract(cycle);
	// Choose a new arc while the previous cloud is fully transparent.
	float key = courtyard_fog_seed + floor(cycle) * 19.19 + quadrant * 43.53;
	vec3 scatter = fract(sin(key * vec3(1.37, 2.31, 3.61)) * 8192.0);
	float angle = (quadrant + 0.5) * PI * 0.5 + mix(-0.32, 0.32, scatter.x);
	angle += (age - 0.5) * mix(0.62, 0.94, scatter.y);
	vec2 outward = vec2(cos(angle), sin(angle));
	vec2 across = vec2(-outward.y, outward.x);
	vec2 offset = pixel - outward * mix(210.0, 257.0, scatter.z);
	vec2 local = vec2(dot(offset, across), dot(offset, outward));
	local.y += 9.0 * sin(local.x * 0.028 - age * TAU * 1.5);
	vec2 reach = vec2(mix(91.0, 133.0, scatter.y), mix(39.0, 61.0, scatter.x));
	float density = 1.0 - smoothstep(0.10, 1.0, length(local / reach));
	float curls = 0.58 + 0.42 * sin(local.x * 0.038 + local.y * 0.12 - age * TAU * 2.0);
	float fade = smoothstep(0.0, 0.22, age) * (1.0 - smoothstep(0.68, 1.0, age));
	return (floor(density * curls * 9.0) / 9.0) * fade * mix(0.30, 0.48, scatter.z);
}

float chasm_wisps(vec2 pixel, float width, float phase, float layer) {
	// Stagger the ribbons along the ravine and break their edges into hard pixel steps.
	float row_height = mix(112.0, 79.0, layer);
	float row = floor(pixel.y / row_height);
	float scatter = fract(row * 0.618034 + layer * 0.41);
	float travel = phase - scatter * 0.20 - layer * 0.12;
	float center_x = mix(-95.0, width + 95.0, travel);
	float dx = pixel.x - center_x;
	float center_y = (row + 0.30 + 0.37 * scatter) * row_height;
	center_y += sin(pixel.x * 0.041 + row * 2.4) * (3.0 + layer * 3.0) + dx * 0.10;
	float length_mask = 1.0 - smoothstep(12.0, mix(52.0, 88.0, scatter), abs(dx));
	float thickness = mix(8.0, 18.0, scatter) * mix(1.0, 0.65, layer);
	float ribbon = 1.0 - smoothstep(1.0, thickness, abs(pixel.y - center_y));
	return floor(length_mask * ribbon * mix(3.0, 6.0, scatter)) / 6.0;
}

float chasm_dust(vec2 pixel, float phase) {
	// Lift a few grains off the upwind bank before they fade into the gap.
	float row = floor(pixel.y / 27.0);
	float scatter = fract(row * 0.754878);
	float age = (phase - 0.06 - scatter * 0.23) / 0.33;
	vec2 origin = vec2(-6.0 - scatter * 19.0, (row + 0.39 + scatter * 0.28) * 27.0);
	vec2 drift = vec2(age * (49.0 + 42.0 * scatter), -sin(age * PI) * (3.0 + 6.0 * scatter));
	vec2 offset = pixel - floor(origin + drift);
	float grain = step(0.0, offset.x) * (1.0 - step(1.0 + step(0.58, scatter), offset.x));
	grain *= step(0.0, offset.y) * (1.0 - step(1.0, offset.y));
	return grain * smoothstep(0.0, 0.17, age) * (1.0 - smoothstep(0.53, 1.0, age));
}

void fragment() {
	vec2 board_uv = (UV - board_uv_rect.xy) / board_uv_rect.zw;
	vec2 board_tiles = board_uv * board_cells;
	if (floor_vortices && all(greaterThanEqual(board_uv, vec2(0.0))) &&
			all(lessThan(board_uv, vec2(1.0)))) {
		vec2 warp = vortex_displacement(board_tiles, vortex_centers.xy, vortex_phase.x, vortex_strength.x, vortex_direction.x)
			+ vortex_displacement(board_tiles, vortex_centers.zw, vortex_phase.y, vortex_strength.y * vortex_exit_aperture, vortex_direction.y);
		// Snap the offset to native pixels so the painted grout stays sharp.
		board_tiles += floor(warp * 62.0 + 0.5) / 62.0;
	}
	if (upright_refraction) {
		board_tiles += upright_displacement(board_tiles, vortex_centers.xy, 0.0, 1.0)
			+ upright_displacement(board_tiles, vortex_centers.zw, 0.42, refraction_exit_aperture);
	}
	// Each floor texture repeats at the same 62-pixel gameplay pitch.
	vec4 tile = texture(TEXTURE, fract(board_tiles * 62.0 * TEXTURE_PIXEL_SIZE));
	if (show_food_tiles) {
		for (int i = 0; i < 3; i++) {
			tile.rgb = food_tile(tile.rgb, board_tiles - food_tile_centers[i]);
		}
	}
	vec2 paving_uv = (board_tiles - door_paving_origin) / vec2(3.0, 2.0);
	if (all(greaterThanEqual(paving_uv, vec2(0.0))) && all(lessThan(paving_uv, vec2(1.0)))) {
		vec4 paving = texture(door_paving, paving_uv);
		// The inlay changes the local clay's value while keeping its hue and grain.
		tile.rgb *= mix(1.0, paving.r / door_paving_clay.r, paving.a);
	}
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
	floor_color = mix(floor_color, floor_light.rgb, light * 0.27);
	float flicker = 0.93 + 0.06 * sin(TAU * TIME * 0.91);
	floor_color = mix(floor_color, vec3(1.0, 0.72, 0.28), ember * flicker);

	float bottom = 0.0;
	float right = 0.0;
	// Each strip reaches at most its wave amplitude plus the fade width.
	if (board_uv.x > 0.42 && abs(board_uv.y - 0.979) < 0.013 + 0.025) {
		float bottom_center = 0.979 + 0.013 * sin(board_uv.x * 19.0 - mist_time * 0.65);
		bottom = 1.0 - smoothstep(0.003, 0.025, abs(board_uv.y - bottom_center));
		bottom *= smoothstep(0.42, 0.90, board_uv.x) * (0.72 + 0.28 * sin(board_uv.x * 14.0 - mist_time * 0.44));
	}
	if (board_uv.y > 0.30 && abs(board_uv.x - 0.995) < 0.009 + 0.016) {
		float right_center = 0.995 + 0.009 * sin(board_uv.y * 21.0 + mist_time * 0.52);
		right = 1.0 - smoothstep(0.002, 0.016, abs(board_uv.x - right_center));
		right *= smoothstep(0.30, 0.92, board_uv.y);
	}
	vec3 mist_color = vec3(0.56, 0.60, 0.79);
	floor_color = mix(floor_color, mist_color, max(bottom * 0.08, right * 0.055));

	vec2 overhang = max(-board_uv, board_uv - 1.0) * board_cells * 62.0;
	if (stepped_arena) {
		// Use the unwarped grid so the inlay lines up with collision.
		vec2 offset = abs(board_uv - 0.5) * board_cells;
		overhang = max(offset - arena_spans[0] * 0.5, vec2(0.0));
		for (int i = 1; i < 4; i++) {
			vec2 candidate = max(offset - arena_spans[i] * 0.5, vec2(0.0));
			if (dot(candidate, candidate) < dot(overhang, overhang)) {
				overhang = candidate;
			}
		}
		overhang *= 62.0;
	}
	float outside = max(overhang.x, overhang.y);
	if (stepped_arena && outside < 30.0) {
		vec2 pixel = floor((board_uv - 0.5) * board_cells * 31.0) * 2.0;
		// Keep the key-to-door lane and the approach to each portal readable.
		float shoulder = smoothstep(48.0, 105.0, abs(pixel.x)) * smoothstep(60.0, 115.0, abs(pixel.y));
		if (shoulder > 0.0) {
			float quadrant = pixel.y > 0.0 ? step(pixel.x, 0.0) : 2.0 + step(0.0, pixel.x);
			float fade = shoulder * (1.0 - smoothstep(2.0, 30.0, outside));
			floor_color = mix(floor_color, vec3(0.69, 0.71, 0.83), courtyard_fog(pixel, quadrant) * fade);
		}
	}
	if (outside > 0.0) {
		// Distance to the closest board point rounds the light around corners.
		// The warm upper-left light reaches farther across the surrounding stone.
		vec2 spill_offset = max(overhang, vec2(0.0)) / mix(94.0, 68.0, shade);
		float spill = exp(-dot(spill_offset, spill_offset));
		vec3 cool_stone = mix(floor_color, floor_color.g * vec3(1.13, 0.97, 1.12), 0.50);
		vec3 lit_stone = mix(cool_stone, floor_color, 0.32);
		floor_color = mix(cool_stone * 0.37, lit_stone * mix(0.61, 0.54, shade), spill);

		if (has_biome_surround && outside > 12.0) {
			vec2 ground = board_uv * board_cells;
			// The scenery atlas spans four tiles and wraps in board space.
			vec4 detail = textureLod(biome_surround, fract(ground * 0.25), 0.0);
			float approach = 1.0;
			if (ground.y < 0.0) {
				// Leave a clear patch of ground behind and beside the exit.
				approach = smoothstep(1.3, 2.2, abs(ground.x - door_paving_origin.x - 1.5));
			}
			float reveal = smoothstep(12.0, 33.0, outside) * approach * detail.a;
			floor_color = mix(floor_color, detail.rgb * mix(0.52, 0.84, spill), reveal);
		}

		// A narrow stone inlay marks the boundary over the continuous paving.
		if (outside < 4.0) {
			vec3 lip = mix(edge_shadow.rgb, edge_light.rgb, light);
			floor_color = outside < 2.0 ? lip * (0.68 + 0.32 * tile.r) : cool_stone * 0.42;
		}
	}
	float world_x = board_uv.x * board_cells.x;
	if (world_x > chasm.x && world_x < chasm.y &&
			(!chasm_within_board || (board_uv.y >= 0.0 && board_uv.y < 1.0))) {
		float bank_distance = min(world_x - chasm.x, chasm.y - world_x) * 62.0;
		float fog = 0.5 + 0.5 * sin(board_uv.y * 112.0 + world_x * 2.7 + mist_time);
		vec3 water = mix(vec3(0.025, 0.045, 0.075), vec3(0.065, 0.12, 0.16), fog);
		floor_color = mix(water, floor_color * vec3(0.23, 0.36, 0.40), exp(-bank_distance / 12.0));
		if (bank_distance < 3.0) {
			floor_color = tile.rgb * vec3(0.75, 0.51, 0.34);
		}
	}
	// The gust uses the same paused game clock as the existing floor mist.
	float gust_time = mod(mist_time + 5.4, 7.8);
	float from_west_bank = (world_x - chasm.x) * 62.0;
	float chasm_width = (chasm.y - chasm.x) * 62.0;
	if (chasm_width > 0.0 && from_west_bank >= -26.0 && from_west_bank < chasm_width &&
			board_uv.y >= 0.0 && board_uv.y < 1.0 && gust_time < 3.5) {
		float phase = gust_time / 2.15;
		vec2 pixel = vec2(from_west_bank, board_uv.y * board_cells.y * 62.0);
		if (from_west_bank > 3.0 && from_west_bank < chasm_width - 3.0) {
			vec2 fog_pixel = floor(pixel / 2.0) * 2.0;
			float bank_fade = smoothstep(3.0, 23.0, min(from_west_bank, chasm_width - from_west_bank));
			float mist_fade = bank_fade * (1.0 - smoothstep(2.65, 3.5, gust_time));
			float deep = chasm_wisps(fog_pixel, chasm_width, phase * 0.84, 1.0);
			float front = chasm_wisps(fog_pixel, chasm_width, phase, 0.0);
			floor_color = mix(floor_color, vec3(0.27, 0.35, 0.45), deep * mist_fade * 0.42);
			floor_color = mix(floor_color, vec3(0.43, 0.45, 0.55), front * mist_fade * 0.43);
		}
		if (from_west_bank < 90.0 && phase < 0.62) {
			float dust = chasm_dust(floor(pixel), phase);
			floor_color = mix(floor_color, vec3(0.83, 0.57, 0.34), dust * 0.67);
		}
	}
	COLOR = vec4(floor_color, tile.a);
}

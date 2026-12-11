shader_type canvas_item;
render_mode unshaded;

#include "res://game/sluice/play/sluice_exit_spill.gdshaderinc"

// Keep custom textures within units 1–8 on 16-unit Compatibility renderers.
// The canvas renderer can bind its specular and normal textures at units 9 and 10.
uniform float mist_time = 0.0;
uniform bool ambient_motion = true;
uniform float courtyard_fog_seed = 0.0;
uniform vec2 board_cells = vec2(8.0);
uniform vec4 board_uv_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform bool use_ground_painting = false;
uniform bool has_floor_channel = false;
// Whole-map painting, local channel, or repeating biome surround.
uniform sampler2D ground_painting : source_color, filter_nearest, repeat_disable;
// Painted terrain uses the exterior here. Tiled terrain uses the rim strip.
uniform sampler2D biome_edge_texture : source_color, filter_nearest, repeat_disable;
uniform vec2 ground_painting_origin = vec2(0.0);
uniform float painted_ground_overhang_shade = 0.18;
uniform vec4 ground_painting_backdrop : source_color = vec4(0.089, 0.078, 0.060, 1.0);
uniform float ground_painting_edge_fade = 36.0;
uniform bool use_repeatable_floor = false;
uniform bool stepped_arena = false;
uniform vec2 arena_spans[4];
uniform vec2 chasm = vec2(0.0);
uniform bool chasm_within_board = false;
uniform bool upright_refraction = false;
uniform vec4 upright_centers = vec4(0.0);
uniform float refraction_exit_aperture = 1.0;
uniform sampler2D portal_cracks : source_color, filter_nearest, repeat_disable;
uniform bool show_exit_arrow = false;
uniform float exit_light_strength = 0.0;
uniform vec2 exit_light_center = vec2(0.0);
uniform sampler2D exit_arrow_mask : filter_nearest, repeat_disable;
uniform vec2 exit_arrow_center = vec2(0.0);
// Painted terrain uses the forage stones here. Tiled terrain uses door paving.
uniform sampler2D floor_detail_texture : source_color, filter_nearest, repeat_disable;
uniform vec2 door_paving_origin = vec2(-100.0);
uniform bool show_forage_stones = false;
uniform vec3 forage_stones[3];
uniform vec4 autumn_altars[3]; // Contact in the scenery atlas, then region size.
uniform vec4 door_paving_clay : source_color = vec4(0.945098, 0.549020, 0.329412, 1.0);
uniform vec4 floor_light : source_color = vec4(1.0, 0.87, 0.54, 1.0);
uniform vec4 edge_shadow : source_color = vec4(0.52, 0.36, 0.24, 1.0);
uniform vec4 edge_light : source_color = vec4(0.73, 0.53, 0.33, 1.0);
uniform bool has_biome_surround = false;
uniform bool has_biome_rim = false;
uniform bool has_court_edge_paint = false;
uniform sampler2D court_edge_paint : source_color, filter_nearest, repeat_disable;
uniform bool has_vortex_surface = false;
uniform bool vortex_surface_curls = true;
uniform bool vortex_black_hole = false;
uniform bool vortex_crown_lensing = false;
uniform float vortex_ground_shade = 0.0;
uniform sampler2D vortex_surface : source_color, filter_nearest, repeat_disable;
uniform vec4 vortex_surface_centers = vec4(0.0);
uniform vec2 vortex_surface_phase = vec2(0.0);
uniform float vortex_entry_aperture = 1.0;
uniform float vortex_surface_aperture = 1.0;

#include "res://game/sluice/play/sluice_lava.gdshaderinc"
#include "res://game/sluice/play/sluice_vortex_crown.gdshaderinc"

const vec2 CRACK_OFFSET = vec2(0.0, 15.0);

vec3 painted_exterior(vec2 ground) {
	// Eight cells of artwork stay anchored to the map as the camera moves.
	return textureLod(ground_painting, fract(ground / 8.0), 0.0).rgb;
}

vec4 painted_rim(vec2 ground, vec2 edge, float distance_to_edge) {
	// Sample the same strip along horizontal and vertical sides, with its top facing out.
	float along = edge.x > edge.y ? ground.y : ground.x;
	float across = (14.0 - distance_to_edge) / 24.0;
	return textureLod(biome_edge_texture, vec2(fract(along / 4.0), across), 0.0);
}

vec4 vortex_cel(vec2 local, float frame, float mouth, float frames) {
	vec2 uv = (local + 0.5 + vec2(frame, mouth)) / vec2(frames, 2.0);
	return textureLod(vortex_surface, uv, 0.0);
}

vec3 painted_vortex(vec3 floor_color, vec2 offset, float phase, float aperture, float mouth) {
	vec2 atlas_size = vec2(textureSize(vortex_surface, 0));
	float size = atlas_size.y * 0.5;
	// Every sample in a two-pixel terrain block follows the same painted fold.
	vec2 block = floor(offset * 0.5) * 2.0 + 1.0;
	vec2 local = block / size;
	if (max(abs(local.x), abs(local.y)) >= 0.5) {
		return floor_color;
	}
	float frames = atlas_size.x / size;
	float frame = floor(aperture * (frames - 1.0) + 0.5);
	if (vortex_surface_curls && frame == frames - 1.0) {
		// Animate the innermost folds while the painted edges stay registered to the terrain.
		float radius = length(block);
		float turn = 0.22 * sin(phase - radius * 0.14) * (1.0 - smoothstep(6.0, 32.0, radius));
		mat2 curl = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
		local = curl * local;
	}
	vec4 paint = vortex_cel(local, frame, mouth, frames);
	if (vortex_black_hole) {
		// Keep the mouth crisp and progressively blend the painted surround into the floor.
		paint.a *= 1.0 - smoothstep(18.0, size * 0.5, length(block));
	}
	return mix(floor_color, paint.rgb, paint.a);
}

vec3 paint_floor_vortices(vec3 ground_color, vec2 pixel) {
	if (!has_vortex_surface) {
		return ground_color;
	}
	vec2 blue_offset = pixel - vortex_surface_centers.xy;
	vec2 amber_offset = pixel - vortex_surface_centers.zw;
	if (vortex_crown_lensing) {
		// Color the ground before compositing the painted rings or rendering actors.
		vec2 blue = (floor(blue_offset * 0.5) * 2.0 + 1.0) / 62.0;
		vec2 amber = (floor(amber_offset * 0.5) * 2.0 + 1.0) / 62.0;
		vec2 radii = vec2(length(blue), length(amber));
		vec2 light = vec2(vortex_crown_weight(blue, radii.x, vortex_surface_phase.x),
			vortex_crown_weight(amber, radii.y, vortex_surface_phase.y));
		light *= 1.0 - smoothstep(vec2(0.29), vec2(1.50), radii);
		ground_color = mix(ground_color, vec3(0.38, 0.64, 1.0), 0.15 * light.x);
		ground_color = mix(ground_color, vec3(1.0, 0.58, 0.32), 0.15 * light.y);
	}
	if (vortex_ground_shade > 0.0) {
		// Shade the floor under the paint, before the screen lens bends both together.
		vec2 radii = vec2(length(blue_offset), length(amber_offset)) / 62.0;
		vec2 shade = 1.0 - smoothstep(vec2(0.0), vec2(1.50), radii);
		shade.y *= mix(0.74, 1.0, vortex_surface_aperture);
		ground_color *= 1.0 - vortex_ground_shade * max(shade.x, shade.y);
	}
	ground_color = painted_vortex(ground_color, blue_offset,
		vortex_surface_phase.x, vortex_entry_aperture, 0.0);
	return painted_vortex(ground_color, amber_offset,
		vortex_surface_phase.y, vortex_surface_aperture, 1.0);
}

vec3 paint_forage_stones(vec3 ground, vec2 board_tiles) {
	vec2 atlas_size = vec2(textureSize(floor_detail_texture, 0));
	// Square atlas cels can extend beyond a gameplay tile at native pixel scale.
	float cel_size = atlas_size.y;
	for (int i = 0; i < 3; i++) {
		vec3 stone = forage_stones[i];
		vec2 offset = (board_tiles - stone.xy) * 62.0;
		vec4 altar = autumn_altars[int(stone.z)];
		if (altar.z > 0.0) {
			if (all(lessThan(abs(offset), altar.zw * 0.5))) {
				vec2 uv = (altar.xy + offset) / vec2(textureSize(ground_painting, 0));
				vec4 slab = textureLod(ground_painting, uv, 0.0);
				ground = mix(ground, slab.rgb, slab.a);
			}
			continue;
		}
		vec2 pixel = offset + cel_size * 0.5;
		if (all(greaterThanEqual(pixel, vec2(0.0))) && all(lessThan(pixel, vec2(cel_size)))) {
			vec2 atlas_pixel = pixel + vec2(stone.z * cel_size, 0.0);
			vec4 paint = texture(floor_detail_texture, atlas_pixel / atlas_size);
			ground = mix(ground, paint.rgb, paint.a);
		}
	}
	return ground;
}

vec2 upright_displacement(vec2 tile, vec2 center, float phase_offset, float aperture) {
	vec2 offset = (tile - center) * 62.0 - vec2(0.0, 3.0);
	vec2 pixel = floor(offset) + 0.5;
	float radius = length(pixel / vec2(56.0, 40.0));
	float edge = 1.0 - smoothstep(0.35, 1.0, radius);
	float phase = TIME * 0.84 + phase_offset;
	float ripple = sin(TAU * (radius - phase));
	// Nudge the painted stone in sprite-pixel steps so the grout stays crisp.
	vec2 displacement = vec2(5.6, 3.6) * (pixel / vec2(56.0, 40.0)) * ripple * edge * aperture;
	return floor(displacement + 0.5) / 62.0;
}

vec4 floor_cracks(vec2 tile, vec2 center, float facing) {
	vec2 pixel = (tile - center) * 62.0 - CRACK_OFFSET;
	pixel.x *= facing;
	vec2 uv = pixel / vec2(textureSize(portal_cracks, 0)) + 0.5;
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

vec2 floor_tile_coords(vec2 board_uv) {
	vec2 board_tiles = board_uv * board_cells;
	if (upright_refraction) {
		board_tiles += upright_displacement(board_tiles, upright_centers.xy, 0.0, 1.0)
			+ upright_displacement(board_tiles, upright_centers.zw, 0.42, refraction_exit_aperture);
	}
	return board_tiles;
}

vec3 shade_biome_fracture(vec3 floor_color, vec4 crack) {
	// The painted core and bevel supply relief while the floor supplies the material.
	float bevel = smoothstep(0.24, 0.62, crack.r);
	vec3 cut = floor_color * 0.52;
	vec3 lip = mix(floor_color, vec3(1.0), 0.16);
	return mix(floor_color, mix(cut, lip, bevel), crack.a);
}

vec4 paint_upright_fractures(vec3 paint, vec2 board_tiles) {
	float ember = 0.0;
	if (upright_refraction) {
		// Sample the fractures with the same refraction as the surrounding tile paint.
		vec4 blue_cracks = floor_cracks(board_tiles, upright_centers.xy, 1.0);
		vec4 amber_cracks = floor_cracks(board_tiles, upright_centers.zw, -1.0);
		if (has_biome_surround) {
			paint = shade_biome_fracture(paint, blue_cracks);
			paint = shade_biome_fracture(paint, amber_cracks);
		} else {
			paint = mix(paint, blue_cracks.rgb, blue_cracks.a);
			paint = mix(paint, amber_cracks.rgb, amber_cracks.a);
		}
		// Trace the center of the same painted crack as the orange arch sinks into the floor.
		vec2 crack_pixel = (board_tiles - upright_centers.zw) * 62.0 - CRACK_OFFSET;
		float near_mouth = 1.0 - smoothstep(0.43, 1.0, length(crack_pixel / vec2(29.0, 13.0)));
		float crack_edge = smoothstep(0.12, 0.73, amber_cracks.a);
		ember = crack_edge * near_mouth * (1.0 - smoothstep(0.0, 0.25, refraction_exit_aperture));
	}
	return vec4(paint, ember);
}

vec4 tiled_floor(vec2 board_uv, vec2 board_tiles, vec4 tile) {
	vec2 ground = board_uv * board_cells;
	tile.rgb = paint_floor_vortices(tile.rgb, ground * 62.0);
	vec2 paving_uv = (board_tiles - door_paving_origin) / vec2(3.0, 2.0);
	if (all(greaterThanEqual(paving_uv, vec2(0.0))) && all(lessThan(paving_uv, vec2(1.0)))) {
		vec4 paving = texture(floor_detail_texture, paving_uv);
		// The inlay changes the local clay's value while keeping its hue and grain.
		tile.rgb *= mix(1.0, paving.r / door_paving_clay.r, paving.a);
	}
	vec4 fractures = paint_upright_fractures(tile.rgb, board_tiles);
	tile.rgb = fractures.rgb;
	float light = 1.0 - smoothstep(0.08, 0.78, length((board_uv + vec2(0.05, 0.11)) * vec2(0.85, 1.0)));
	float shade = smoothstep(0.23, 1.0, dot(board_uv, vec2(0.56, 0.44)));
	// The biome paintings carry their own palette and shading.
	vec3 shadow_tint = has_biome_surround ? vec3(0.88) : vec3(0.75, 0.77, 1.15);
	float light_strength = has_biome_surround ? 0.10 : 0.27;
	vec3 floor_color = mix(tile.rgb, tile.rgb * shadow_tint, shade);
	floor_color = mix(floor_color, floor_light.rgb, light * light_strength);
	float flicker = 0.93 + 0.06 * sin(TAU * TIME * 0.91);
	floor_color = mix(floor_color, vec3(1.0, 0.72, 0.28), fractures.a * flicker);

	float bottom = 0.0;
	float right = 0.0;
	// Each strip reaches at most its wave amplitude plus the fade width.
	if (ambient_motion && board_uv.x > 0.42 && abs(board_uv.y - 0.979) < 0.013 + 0.025) {
		float bottom_center = 0.979 + 0.013 * sin(board_uv.x * 19.0 - mist_time * 0.65);
		bottom = 1.0 - smoothstep(0.003, 0.025, abs(board_uv.y - bottom_center));
		bottom *= smoothstep(0.42, 0.90, board_uv.x) * (0.72 + 0.28 * sin(board_uv.x * 14.0 - mist_time * 0.44));
	}
	if (ambient_motion && board_uv.y > 0.30 && abs(board_uv.x - 0.995) < 0.009 + 0.016) {
		float right_center = 0.995 + 0.009 * sin(board_uv.y * 21.0 + mist_time * 0.52);
		right = 1.0 - smoothstep(0.002, 0.016, abs(board_uv.x - right_center));
		right *= smoothstep(0.30, 0.92, board_uv.y);
	}
	vec3 mist_color = vec3(0.56, 0.60, 0.79);
	floor_color = mix(floor_color, mist_color, max(bottom * 0.08, right * 0.055));

	vec2 edge = max(-ground, ground - board_cells);
	vec2 overhang = edge * 62.0;
	if (stepped_arena) {
		vec2 offset = abs(ground - board_cells * 0.5);
		edge = offset - arena_spans[0] * 0.5;
		overhang = max(edge, vec2(0.0));
		for (int i = 1; i < 4; i++) {
			vec2 span_edge = offset - arena_spans[i] * 0.5;
			if (has_biome_surround && max(span_edge.x, span_edge.y) < max(edge.x, edge.y)) {
				edge = span_edge;
			}
			vec2 candidate = max(span_edge, vec2(0.0));
			if (dot(candidate, candidate) < dot(overhang, overhang)) {
				overhang = candidate;
			}
		}
		overhang *= 62.0;
	}
	float outside = max(overhang.x, overhang.y);
	if (ambient_motion && stepped_arena && outside < 30.0) {
		vec2 pixel = floor((board_uv - 0.5) * board_cells * 31.0) * 2.0;
		// Keep the key-to-door lane and the approach to each portal readable.
		float shoulder = smoothstep(48.0, 105.0, abs(pixel.x)) * smoothstep(60.0, 115.0, abs(pixel.y));
		if (shoulder > 0.0) {
			float quadrant = pixel.y > 0.0 ? step(pixel.x, 0.0) : 2.0 + step(0.0, pixel.x);
			float fade = shoulder * (1.0 - smoothstep(2.0, 30.0, outside));
			floor_color = mix(floor_color, vec3(0.69, 0.71, 0.83), courtyard_fog(pixel, quadrant) * fade);
		}
	}
	float world_x = ground.x;
	bool in_board_height = ground.y >= 0.0 && ground.y < board_cells.y;
	bool in_chasm = world_x > chasm.x && world_x < chasm.y &&
			(!chasm_within_board || in_board_height);
	if (has_biome_surround && outside > 0.0 && !in_chasm) {
		floor_color = painted_exterior(ground) * 0.83;
	} else if (!has_biome_surround && outside > 0.0) {
		// Distance to the closest board point rounds the light around corners.
		// The warm upper-left light reaches farther across the surrounding stone.
		vec2 spill_offset = max(overhang, vec2(0.0)) / mix(94.0, 68.0, shade);
		float spill = exp(-dot(spill_offset, spill_offset));
		vec3 cool_stone = mix(floor_color, floor_color.g * vec3(1.13, 0.97, 1.12), 0.50);
		vec3 lit_stone = mix(cool_stone, floor_color, 0.32);
		floor_color = mix(cool_stone * 0.37, lit_stone * mix(0.61, 0.54, shade), spill);

		// A narrow stone inlay marks the boundary over the continuous paving.
		if (outside < 4.0) {
			vec3 lip = mix(edge_shadow.rgb, edge_light.rgb, light);
			floor_color = outside < 2.0 ? lip * (0.68 + 0.32 * tile.r) : cool_stone * 0.42;
		}
	}
	if (in_chasm) {
		float bank_distance = min(world_x - chasm.x, chasm.y - world_x) * 62.0;
		float fog = ambient_motion ? 0.5 + 0.5 * sin(board_uv.y * 112.0 + world_x * 2.7 + mist_time) : 0.5;
		vec3 water = mix(vec3(0.025, 0.045, 0.075), vec3(0.065, 0.12, 0.16), fog);
		if (has_biome_surround) {
			vec3 deep_terrain = painted_exterior(ground) * vec3(0.28, 0.35, 0.45);
			floor_color = deep_terrain + water * 0.16;
		} else if (bank_distance < 3.0) {
			floor_color = tile.rgb * vec3(0.75, 0.51, 0.34);
		} else {
			floor_color = mix(water, floor_color * vec3(0.23, 0.36, 0.40), exp(-bank_distance / 12.0));
		}
	}
	if (has_biome_rim) {
		if (chasm.y > chasm.x) {
			edge.x = max(edge.x, min(world_x - chasm.x, chasm.y - world_x));
		}
		float rim_distance = max(edge.x, edge.y) * 62.0;
		if (rim_distance > -10.0 && rim_distance < 14.0) {
			vec4 rim = painted_rim(ground, edge, rim_distance);
			vec2 threshold = abs(ground - door_paving_origin - vec2(1.5, 1.0));
			float clearance = smoothstep(0.40, 0.62, threshold.x);
			clearance = max(clearance, step(0.28, threshold.y));
			floor_color = mix(floor_color, rim.rgb, rim.a * clearance * 0.68);
		}
	}
	// The gust uses the same paused game clock as the existing floor mist.
	float gust_time = mod(mist_time + 5.4, 7.8);
	float from_west_bank = (world_x - chasm.x) * 62.0;
	float chasm_width = (chasm.y - chasm.x) * 62.0;
	if (ambient_motion && chasm_width > 0.0 && from_west_bank >= -26.0 && from_west_bank < chasm_width &&
			in_board_height && gust_time < 3.5) {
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
	return vec4(floor_color, tile.a);
}

uniform vec2 autumn_size = vec2(0.0);
uniform vec2 soil_tiles[4];
vec2 soil_uv(vec2 pixel) {
	vec2 p = mod(floor(pixel), 512.0);
	ivec2 quadrant = ivec2(p / 256.0);
	vec2 origin = soil_tiles[quadrant.x + 2 * quadrant.y];
	return (origin + mod(p, 256.0) + 0.5) / vec2(textureSize(ground_painting, 0));
}
// Sample in board pixels before altar, portal, arrow and exit illumination.
uniform bool key_light_enabled = false;
uniform vec2 key_light_center = vec2(0.0);

vec3 illuminate_key_soil(vec3 soil, vec2 ground) {
	vec2 offset = (ground - key_light_center) / vec2(104.0, 48.0);
	float falloff = 1.0 - smoothstep(0.0, 1.0, length(offset));
	// Modulate the soil itself. Keep dark crevices and roll off bright grains.
	vec3 gain = vec3(0.76, 0.91, 0.14) * falloff * (0.7 + 0.3 * falloff);
	return soil * (1.0 + gain) / (1.0 + gain * soil * soil);
}

uniform float autumn_clock = -1.0;
vec3 autumn_clouds(vec3 soil, vec2 ground) {
	if (autumn_clock < 0.0) {
		return soil;
	}
	// Two irregular cloud banks cross the dark soil. Keep highlights warm
	// in the moving gaps and leave gameplay cues and the threshold clear.
	vec2 p = ground - vec2(86.0, 16.0) * autumn_clock;
	float front = cos(p.x * 0.008 + p.y * 0.003 + sin(p.y * 0.015) * 0.78);
	float broken = sin(p.y * 0.014 - p.x * 0.006) * 0.52
		+ cos(p.x * 0.023 + p.y * 0.017) * 0.28
		+ sin(p.y * 0.038 - p.x * 0.016) * 0.12;
	float cover = smoothstep(-0.20, 0.72, front + broken);
	float clear_sill = smoothstep(82.0, 151.0, length(ground - exit_light_center));
	vec3 light = mix(vec3(1.07, 1.055, 1.035), vec3(0.68, 0.72, 0.79), cover * 0.85);
	return soil * mix(vec3(1.0), light, clear_sill);
}

vec4 painted_ground(vec2 board_uv) {
	vec2 board_size = board_cells * 62.0;
	vec2 ground = board_uv * board_size;
	vec2 painting_size = autumn_size.x > 0.0 ? autumn_size : vec2(textureSize(ground_painting, 0));
	vec2 board_tiles = floor_tile_coords(board_uv);
	vec2 pixel = board_tiles * 62.0 - ground_painting_origin;
	vec2 margin = min(pixel, painting_size - pixel);
	float edge_distance = min(margin.x, margin.y);
	float fade = smoothstep(0.0, ground_painting_edge_fade, edge_distance);
	vec3 exterior = ground_painting_backdrop.rgb;
	if (fade < 1.0 && has_biome_surround) {
		// Repeat in board space so the texture stays fixed to the map as the camera moves.
		exterior = textureLod(biome_edge_texture, fract(ground / (8.0 * 62.0)), 0.0).rgb * 0.83;
	}
	if (edge_distance <= 0.0) {
		return vec4(exterior, 1.0);
	}
	vec4 ground_paint = textureLod(ground_painting, autumn_size.x > 0.0 ? soil_uv(pixel) : pixel / painting_size, 0.0);
	vec3 paint = autumn_clouds(ground_paint.rgb, ground);
	if (key_light_enabled) {
		paint = illuminate_key_soil(paint, ground);
	}
	if (show_forage_stones) {
		paint = paint_forage_stones(paint, board_tiles);
	}
	if (animate_lava) {
		paint = animated_lava(paint, pixel, painting_size);
	}
	paint = paint_floor_vortices(paint, ground);
	vec4 fractures = paint_upright_fractures(paint, board_tiles);
	float flicker = 0.93 + 0.06 * sin(TAU * TIME * 0.91);
	paint = mix(fractures.rgb, vec3(1.0, 0.72, 0.28), fractures.a * flicker);

	// Ease into shadow past the collision boundary without outlining the board.
	vec2 overhang = max(-ground, ground - board_size);
	float shade = smoothstep(0.0, 62.0, max(overhang.x, overhang.y));
	paint *= 1.0 - painted_ground_overhang_shade * shade;
	return vec4(mix(exterior, paint, fade), 1.0);
}

vec4 repeatable_ground(vec2 board_uv, vec4 tile) {
	vec2 ground = board_uv * board_cells * 62.0;
	vec3 paint = tile.rgb;
	if (has_floor_channel) {
		// The channel continues through the camera's north and south edges.
		vec2 size = vec2(textureSize(ground_painting, 0));
		vec2 uv = (ground - ground_painting_origin) / size;
		if (uv.x >= 0.0 && uv.x < 1.0) {
			uv.y = 1.0 - abs(mod(uv.y, 2.0) - 1.0);
			vec4 channel = textureLod(ground_painting, uv, 0.0);
			paint = mix(paint, channel.rgb, channel.a);
		}
	}
	if (show_forage_stones) {
		paint = paint_forage_stones(paint, ground / 62.0);
	}
	return vec4(paint_floor_vortices(paint, ground), 1.0);
}

vec3 paint_exit_arrow(vec3 floor_color, vec2 board_pixel) {
	vec2 paint_size = vec2(textureSize(exit_arrow_mask, 0));
	vec2 uv = (board_pixel - exit_arrow_center) / paint_size + 0.5;
	if (any(lessThan(uv, vec2(0.0))) || any(greaterThanEqual(uv, vec2(1.0)))) {
		return floor_color;
	}
	float coverage = textureLod(exit_arrow_mask, uv, 0.0).a;
	vec2 step = vec2(0.0, 2.0 / paint_size.y);
	float above = textureLod(exit_arrow_mask, uv - step, 0.0).a;
	float below = textureLod(exit_arrow_mask, uv + step, 0.0).a;
	// Shade the local material and keep the floor's hue and texture through the mark.
	float relief = (above - below) * 0.16;
	float peak = max(max(floor_color.r, floor_color.g), floor_color.b);
	float headroom = 1.0 / max(peak, 0.001) - 1.0;
	float light = min(0.36 + relief, max(0.0, headroom));
	return floor_color * (1.0 + coverage * light);
}

void fragment() {
	vec2 board_uv = (UV - board_uv_rect.xy) / board_uv_rect.zw;
	if (use_ground_painting) {
		COLOR = painted_ground(board_uv);
	} else {
		vec2 board_tiles = floor_tile_coords(board_uv);
		// Each floor texture repeats at the same 62-pixel gameplay pitch.
		vec4 tile = texture(TEXTURE, fract(board_tiles * 62.0 * TEXTURE_PIXEL_SIZE));
		COLOR = use_repeatable_floor ? repeatable_ground(board_uv, tile) : tiled_floor(board_uv, board_tiles, tile);
	}
	if (has_court_edge_paint) {
		// The transparent edge painting is centered on the court at native scale.
		vec2 paint_size = vec2(textureSize(court_edge_paint, 0));
		vec2 paint_uv = (board_uv - 0.5) * (board_cells * 62.0) / paint_size + 0.5;
		vec4 paint = texture(court_edge_paint, paint_uv);
		COLOR.rgb = mix(COLOR.rgb, paint.rgb, paint.a);
	}
	vec2 board_pixel = board_uv * board_cells * 62.0;
	if (show_exit_arrow) {
		COLOR.rgb = paint_exit_arrow(COLOR.rgb, board_pixel);
	}
	if (exit_light_strength > 0.0) {
		COLOR.rgb = paint_exit_spill(COLOR.rgb, board_pixel, exit_light_center, exit_light_strength);
	}
}

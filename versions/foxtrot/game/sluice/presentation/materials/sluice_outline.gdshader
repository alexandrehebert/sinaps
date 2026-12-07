shader_type canvas_item;
render_mode unshaded;

#include "res://game/sluice/play/sluice_portal_cover.gdshaderinc"
#include "res://game/sluice/play/sluice_prop_cover.gdshaderinc"
#include "res://game/sluice/play/sluice_foreground_cover.gdshaderinc"
#include "res://game/sluice/play/sluice_vortex_pixels.gdshaderinc"
#include "res://game/sluice/play/sluice_vortex_shadow_fade.gdshaderinc"
#include "res://game/sluice/play/sluice_shadow_bands.gdshaderinc"

uniform sampler2D group_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 ink : source_color = vec4(0.0784, 0.0941, 0.0549, 1.0);
uniform bool source_body_ink = false;
uniform bool source_single_inner_top_row = false;
uniform bool keep_thin_paint = false;
uniform vec4 clip_rect = vec4(0.0);
uniform bool mask_with_head = false;
uniform bool draw_outline = true;
uniform float vortex_shadow_cell_size = 0.0;
uniform float vortex_shadow_exit_aperture = 1.0;
uniform float vortex_shadow_entry_aperture = 1.0;
uniform bool grayscale = false;
uniform bool soft_portal_edges = false;
uniform vec2 vortex_ink_fade = vec2(0.0);
uniform sampler2D head_mask : filter_nearest, repeat_disable;
uniform vec2 head_origin = vec2(0.0);
uniform vec4 head_inverse_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec3 portal_bend = vec3(0.0);
uniform vec4 portal_fade = vec4(0.0);
uniform vec3 portal_rim = vec3(0.0);
uniform vec2 portal_rim_contacts = vec2(0.0);
uniform float portal_floor_ink = 0.0;
uniform bool portal_cover_group = false;
uniform float side_intake_mask = 0.0;
uniform bool clip_prop_rim = false;
uniform bool clip_forage_portals = false;
uniform bool clip_props_at_head = false;
uniform float head_ground_y;
varying vec2 group_position;
uniform vec4 inner_body_ink : source_color = vec4(0.1176, 0.1333, 0.0980, 1.0);
uniform vec4 outer_body_ink : source_color = vec4(0.0745, 0.0824, 0.0627, 1.0);

float coverage(vec2 uv) {
	return step(soft_portal_edges ? 0.02 : 0.5, textureLod(group_texture, uv, 0.0).a);
}

bool near_paint(vec2 uv, vec2 pixel_size) {
	for (int y = -4; y <= 4; y++) {
		for (int x = -4; x <= 4; x++) {
			if (x * x + y * y <= 16
				&& coverage(uv + vec2(float(x), float(y)) * pixel_size) > 0.0) {
				return true;
			}
		}
	}
	return false;
}

void vertex() {
	group_position = VERTEX;
}

float portal_fade_bounds(float across, float depth) {
	return (1.0 - smoothstep(39.0, 49.0, across)) * (1.0 - smoothstep(76.0, 94.0, depth));
}

void fragment() {
	// Cut the finished silhouette so none of its outline reappears on the foreground.
	if (behind_foreground(group_position)) {
		discard;
	}
	if (clip_forage_portals && inside_forage_portal(group_position)) {
		discard;
	}
	if (mask_with_head) {
		mat2 inverse_basis = mat2(head_inverse_basis.xy, head_inverse_basis.zw);
		vec2 head_pixel = inverse_basis * (vortex_head_sample(group_position) - head_origin);
		vec2 head_uv = portal_bent_pixel(head_pixel, portal_bend) / vec2(textureSize(head_mask, 0));
		// Clip the finished bandana, including its ink, where the head
		// sits in front. The visible bandana edge still covers the body.
		if (all(greaterThanEqual(head_uv, vec2(0.0))) && all(lessThan(head_uv, vec2(1.0)))
			&& texture(head_mask, head_uv).a >= 0.5 && vortex_head_coverage(group_position) > 0.0
			&& vortex_reassembly_coverage(head_pixel) > 0.0) {
			discard;
		}
	}
	if (clip_rect.z > clip_rect.x && (any(lessThan(FRAGCOORD.xy, clip_rect.xy))
		|| any(greaterThanEqual(FRAGCOORD.xy, clip_rect.zw)))) {
		discard;
	}
	vec4 painted = textureLod(group_texture, SCREEN_UV, 0.0);
	// A cutout in the paint must not leave the group's outside ink on the prop.
	if (clip_prop_rim && painted.a < 0.0001
		&& (behind_board_prop(group_position, -1.0) || behind_scenery(group_position, head_ground_y)
			|| behind_glacier_portal(group_position, head_ground_y))) {
		discard;
	}
	if (clip_props_at_head && behind_board_prop(group_position, head_ground_y)) {
		discard;
	}
	float painted_threshold = soft_portal_edges ? 0.02 : 0.5;
	vec4 group_modulate = COLOR;
	vec2 x = vec2(SCREEN_PIXEL_SIZE.x, 0.0);
	vec2 y = vec2(0.0, SCREEN_PIXEL_SIZE.y);
	vec4 edges = vec4(coverage(SCREEN_UV - x), coverage(SCREEN_UV + x),
		coverage(SCREEN_UV - y), coverage(SCREEN_UV + y));
	float adjacent = dot(edges, vec4(1.0));
	// Ink one pixel on either side of the combined silhouette. Overlapping
	// head and body pixels belong to the interior, so they share one rim.
	if (!draw_outline) {
		vec2 uv = SCREEN_UV + shadow_pixel_offset(FRAGCOORD.xy) * SCREEN_PIXEL_SIZE;
		painted = textureLod(group_texture, uv, 0.0);
		COLOR.a *= shadow_contour(group_texture, uv, SCREEN_PIXEL_SIZE, painted);
		// Fade the composited footprint so the overlapping head and body share one shadow.
		if (vortex_shadow_cell_size > 0.0) {
			COLOR.a *= vortex_shadow_coverage(group_position, forage_portal_centers,
				vortex_shadow_cell_size, vortex_shadow_entry_aperture, vortex_shadow_exit_aperture);
		}
	} else if (source_body_ink) {
		// The source body has a dark outside edge and a warmer ink row
		// beside its paint. Keep that thickness in screen pixels at bends.
		float outer = coverage(SCREEN_UV - x * 2.0) + coverage(SCREEN_UV + x * 2.0)
			+ coverage(SCREEN_UV - y * 2.0) + coverage(SCREEN_UV + y * 2.0)
			+ coverage(SCREEN_UV - x - y) + coverage(SCREEN_UV + x - y)
			+ coverage(SCREEN_UV - x + y) + coverage(SCREEN_UV + x + y);
		// On a flat upper flank, preserve the first painted row when
		// the native reference uses a single interior ink row.
		bool keep_top_paint = source_single_inner_top_row && adjacent == 4.0 && outer == 7.0
			&& coverage(SCREEN_UV - y * 2.0) < 0.5;
		if (keep_thin_paint) {
			// Carry both ink bands outside narrow shapes so their paint survives.
			if (painted.a >= painted_threshold) {
				COLOR *= vec4(painted.rgb / painted.a, painted.a);
			} else if (adjacent + outer > 0.0) {
				COLOR *= inner_body_ink;
			} else if (near_paint(SCREEN_UV, SCREEN_PIXEL_SIZE)) {
				COLOR *= outer_body_ink;
			} else {
				COLOR = vec4(0.0);
			}
		} else if (painted.a < painted_threshold && adjacent + outer > 0.0) {
			COLOR *= outer_body_ink;
		} else if (painted.a >= painted_threshold && adjacent + outer < 12.0 && !keep_top_paint) {
			COLOR *= inner_body_ink;
		} else {
			COLOR *= vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
		}
		// Preserve the narrow ember highlights and put the ink outside their silhouette.
		vec2 to_exit = abs(group_position - portal_rim.yz);
		if (portal_floor_ink > 0.0 && to_exit.x < 35.0 && to_exit.y < 40.0) {
			vec4 floor_paint = vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
			if (painted.a < painted_threshold && adjacent + outer > 0.0) {
				floor_paint = outer_body_ink;
			}
			COLOR = mix(COLOR, floor_paint * group_modulate, portal_floor_ink);
		}
	} else if (painted.a >= painted_threshold ? adjacent < 4.0 : adjacent > 0.0) {
		COLOR *= ink;
	} else {
		COLOR *= vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
	}
	// The ink follows the translucency of the painted silhouette as it sinks.
	if (soft_portal_edges && draw_outline && COLOR.a > painted.a) {
		float ink_alpha = painted.a;
		if (painted.a < painted_threshold) {
			for (int dy = -2; dy <= 2; dy++) {
				for (int dx = -2; dx <= 2; dx++) {
					if (abs(dx) + abs(dy) <= 2) {
						ink_alpha = max(ink_alpha, textureLod(group_texture,
							SCREEN_UV + vec2(float(dx), float(dy)) * SCREEN_PIXEL_SIZE, 0.0).a);
					}
				}
			}
		}
		COLOR.a = min(COLOR.a, ink_alpha * group_modulate.a);
	}
	if (max(vortex_ink_fade.x, vortex_ink_fade.y) > 0.0 || vortex_head_opening.z > 0.0
		|| (vortex_reassembly > 0.0 && vortex_reassembly < 1.0)) {
		// Keep ink off the dissolving coil even after the head moves to the other mouth.
		vec2 gaps = vec2(distance(group_position, forage_portal_centers.xy),
			distance(group_position, forage_portal_centers.zw));
		vec2 mouth_fade = vortex_ink_fade * (1.0 - smoothstep(32.0, 74.0, gaps));
		float near_head = 1.0 - smoothstep(44.0, 64.0, distance(group_position, vortex_head_pull.xy));
		float intake_blocks = smoothstep(0.12, 0.35, vortex_head_opening.z);
		float exit_blocks = smoothstep(0.0, 0.12, vortex_reassembly) * (1.0 - smoothstep(0.98, 1.0, vortex_reassembly));
		float fade = max(max(mouth_fade.x, mouth_fade.y), near_head * max(intake_blocks, exit_blocks));
		vec4 uninked = vec4(painted.rgb / max(painted.a, 0.0001), painted.a) * group_modulate;
		COLOR = mix(COLOR, uninked, fade);
	}
	if (max(portal_rim_contacts.x, portal_rim_contacts.y) > 0.0) {
		// Break the ink across the opening itself. The uprights and both
		// foreground curls keep their dark perimeter.
		vec2 from_center = abs(vec2(group_position.x) - portal_rim.xy);
		bool entry = from_center.x < from_center.y;
		float contact = entry ? portal_rim_contacts.x : portal_rim_contacts.y;
		float y_at_mouth = group_position.y - portal_rim.z;
		float lower_lip = smoothstep(-32.0, -23.0, y_at_mouth) * (1.0 - smoothstep(2.0, 7.0, y_at_mouth));
		float parted = contact * lower_lip * (1.0 - smoothstep(15.0, 25.0, min(from_center.x, from_center.y)));
		vec4 uninked = vec4(painted.rgb / max(painted.a, 0.0001), painted.a) * group_modulate;
		COLOR = mix(COLOR, uninked, parted);
	}
	if (grayscale) {
		float shade = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
		COLOR.rgb = vec3(shade);
	}
	if (portal_fade.w > 0.0) {
		// Keep the snake opaque at the painted feet. Start the dissolve
		// above them so their bright edges cannot show through the face.
		float entry_distance = abs(group_position.x - portal_fade.x);
		float exit_distance = abs(group_position.x - portal_fade.y);
		float across = min(entry_distance, exit_distance);
		float depth = portal_fade.z - group_position.y;
		float inside = portal_fade_bounds(across, depth);
		float dissolve = inside * smoothstep(22.0, portal_fade.w * 0.90, depth);
		float blur = inside * (1.0 - smoothstep(19.0, 33.0, across)) * smoothstep(2.0, 28.0, depth);
		if (draw_outline && blur > 0.0) {
			// Blur the premultiplied paint so transparent pixels do not leave a pale fringe.
			vec4 blurred = painted * 4.0;
			blurred += (textureLod(group_texture, SCREEN_UV - x * 2.0, 0.0)
				+ textureLod(group_texture, SCREEN_UV + x * 2.0, 0.0)
				+ textureLod(group_texture, SCREEN_UV - y * 2.0, 0.0)
				+ textureLod(group_texture, SCREEN_UV + y * 2.0, 0.0)) * 2.0;
			blurred += textureLod(group_texture, SCREEN_UV + (x + y) * 2.0, 0.0)
				+ textureLod(group_texture, SCREEN_UV - (x + y) * 2.0, 0.0)
				+ textureLod(group_texture, SCREEN_UV + (x - y) * 2.0, 0.0)
				+ textureLod(group_texture, SCREEN_UV - (x - y) * 2.0, 0.0);
			blurred /= 16.0;
			vec4 soft_paint = vec4(blurred.rgb / max(blurred.a, 0.0001), blurred.a);
			COLOR = mix(COLOR, soft_paint * group_modulate, blur * 0.88);
		}
		vec3 energy = entry_distance < exit_distance ? vec3(0.29, 0.66, 1.0) : vec3(1.0, 0.53, 0.20);
		float value = max(COLOR.r, max(COLOR.g, COLOR.b));
		COLOR.rgb = mix(COLOR.rgb, energy * value, 0.55 * dissolve);
		COLOR.a *= 1.0 - dissolve;
	}
	if (portal_cover_group) {
		COLOR.a *= 1.0 - portal_cover(group_position, draw_outline);
	}
	if (door_front_weight > 0.0 && door_covers_point(group_position)) {
		COLOR.a *= 1.0 - door_front_weight;
	}
	if (side_intake_mask > 0.0 && portal_blue_rect.z > 0.0) {
		vec2 pixel_size = 1.0 / vec2(textureSize(portal_blue_shape, 0));
		float foot_y = portal_blue_rect.y + 101.0 * pixel_size.y * portal_blue_rect.w;
		float across = abs(group_position.x - portal_fade.x);
		float depth = portal_fade.z - group_position.y;
		float mask = side_intake_mask * smoothstep(19.0, 49.0, foot_y - group_position.y);
		mask *= portal_fade_bounds(across, depth);
		if (mask > 0.0) {
			// Contain the finished silhouette and blur inside the animated arch.
			float opening = 0.0;
			if (inside_portal_bounds(portal_blue_rect, group_position)) {
				vec2 uv = (group_position - portal_blue_rect.xy) / portal_blue_rect.zw;
				uv = portal_paint_uv(uv, pixel_size, TAU * TIME / 3.0);
				vec2 pixel_x = vec2(pixel_size.x, 0.0);
				vec2 pixel_y = vec2(0.0, pixel_size.y);
				float edge = min(min(texture(portal_blue_shape, uv - pixel_x).a,
					texture(portal_blue_shape, uv + pixel_x).a),
					min(texture(portal_blue_shape, uv - pixel_y).a, texture(portal_blue_shape, uv + pixel_y).a));
				opening = smoothstep(0.53, 0.90, min(texture(portal_blue_shape, uv).a, edge));
			}
			COLOR.a *= mix(1.0, opening, mask);
		}
	}
}

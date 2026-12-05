#include "res://game/sluice/play/sluice_forage_cells.gdshaderinc"

uniform sampler2D forage_shape : filter_nearest, repeat_disable;
uniform sampler2D fixed_prop_shapes : filter_nearest, repeat_disable;
uniform sampler2D door_shape : filter_nearest, repeat_disable;
uniform vec4 key_shape_region;
uniform vec4 door_frame_shape_region;
uniform vec4 forage_bounds = vec4(0.0);
uniform vec4 forage_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 forage_uv_origin = vec2(0.0);
uniform vec4 key_bounds = vec4(0.0);
uniform vec4 key_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 key_uv_origin = vec2(0.0);
uniform vec4 door_bounds = vec4(0.0);
uniform vec4 door_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 door_uv_origin = vec2(0.0);
uniform vec4 door_frame_bounds = vec4(0.0);
uniform vec4 door_frame_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 door_frame_uv_origin = vec2(0.0);
// Atlas origin and size in texture pixels for the current forage animation cel.
uniform vec4 forage_region = vec4(0.0);
uniform vec2 placed_forage_cel_size = vec2(0.0);
uniform vec3 placed_forage[3];
// The ground contact of each prop, in the same coordinates as the snake rail.
uniform float forage_ground_y;
uniform float key_ground_y;
uniform float door_ground_y;
uniform float door_frame_ground_y;
uniform float door_front_weight = 0.0;

bool inside_prop(vec2 point, vec4 bounds) {
	return bounds.z > 0.0 && all(greaterThanEqual(point, bounds.xy))
		&& all(lessThan(point, bounds.xy + bounds.zw));
}

vec2 prop_uv(vec2 point, vec4 basis, vec2 origin) {
	return mat2(basis.xy, basis.zw) * point + origin;
}

bool uv_inside_prop(vec2 uv) {
	return all(greaterThanEqual(uv, vec2(0.0))) && all(lessThan(uv, vec2(1.0)));
}

bool forage_painted(vec2 cel_pixel, vec4 region) {
	if (any(lessThan(cel_pixel, vec2(0.0))) || any(greaterThanEqual(cel_pixel, region.zw))) {
		return false;
	}
	vec2 uv = (region.xy + cel_pixel) / vec2(textureSize(forage_shape, 0));
	return texture(forage_shape, uv).a >= 0.5;
}

bool forage_outline_covers(vec2 pixel, vec4 region) {
	return forage_painted(pixel, region) || forage_painted(pixel + vec2(1.0, 0.0), region)
		|| forage_painted(pixel - vec2(1.0, 0.0), region) || forage_painted(pixel + vec2(0.0, 1.0), region)
		|| forage_painted(pixel - vec2(0.0, 1.0), region);
}

bool forage_covers(vec2 point) {
	// Include the same cardinal edge pixels as the forage outline.
	if (forage_bounds.z <= 0.0 || inside_forage_portal(point) || !inside_prop(point, forage_bounds + vec4(-1.0, -1.0, 2.0, 2.0))) {
		return false;
	}
	vec2 pixel = prop_uv(point, forage_uv_basis, forage_uv_origin) * forage_region.zw;
	return forage_outline_covers(pixel, forage_region);
}

bool door_covers_point(vec2 point) {
	if (!inside_prop(point, door_bounds)) {
		return false;
	}
	vec2 uv = prop_uv(point, door_uv_basis, door_uv_origin);
	return uv_inside_prop(uv) && texture(door_shape, uv).a >= 0.5;
}

bool behind_board_prop(vec2 point, float ground_y) {
	if (ground_y < forage_ground_y && forage_covers(point)) {
		return true;
	}
	if (placed_forage_cel_size.x > 0.0) {
		for (int i = 0; i < 3; i++) {
			vec3 placement = placed_forage[i];
			if (placement.z >= 0.0 && ground_y < placement.y) {
				vec2 pixel = point - placement.xy + placed_forage_cel_size * 0.5;
				vec2 atlas_origin = vec2(mod(placement.z, 4.0), floor(placement.z / 4.0)) * placed_forage_cel_size;
				if (forage_outline_covers(pixel, vec4(atlas_origin, placed_forage_cel_size))) {
					return true;
				}
			}
		}
	}
	if (ground_y < key_ground_y && inside_prop(point, key_bounds)) {
		vec2 uv = prop_uv(point, key_uv_basis, key_uv_origin);
		if (uv_inside_prop(uv) && texture(fixed_prop_shapes, key_shape_region.xy + uv * key_shape_region.zw).a >= 0.5) {
			return true;
		}
	}
	if (ground_y < door_frame_ground_y && inside_prop(point, door_frame_bounds)) {
		vec2 uv = prop_uv(point, door_frame_uv_basis, door_frame_uv_origin);
		if (uv_inside_prop(uv) && texture(fixed_prop_shapes, door_frame_shape_region.xy + uv * door_frame_shape_region.zw).a >= 0.5) {
			return true;
		}
	}
	return ground_y < door_ground_y && door_covers_point(point);
}

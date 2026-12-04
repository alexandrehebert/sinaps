#include "res://game/sluice/play/sluice_forage_cells.gdshaderinc"

uniform sampler2D forage_shape : filter_nearest, repeat_disable;
uniform sampler2D key_shape : filter_nearest, repeat_disable;
uniform sampler2D door_shape : filter_nearest, repeat_disable;
uniform vec4 forage_bounds = vec4(0.0);
uniform vec4 forage_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 forage_uv_origin = vec2(0.0);
uniform vec4 key_bounds = vec4(0.0);
uniform vec4 key_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 key_uv_origin = vec2(0.0);
uniform vec4 door_bounds = vec4(0.0);
uniform vec4 door_uv_basis = vec4(1.0, 0.0, 0.0, 1.0);
uniform vec2 door_uv_origin = vec2(0.0);
// Atlas origin and size in texture pixels for the current forage animation cel.
uniform vec4 forage_region = vec4(0.0);
// The ground contact of each prop, in the same coordinates as the snake rail.
uniform float forage_ground_y;
uniform float key_ground_y;
uniform float door_ground_y;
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

bool forage_painted(vec2 cel_pixel) {
	if (any(lessThan(cel_pixel, vec2(0.0))) || any(greaterThanEqual(cel_pixel, forage_region.zw))) {
		return false;
	}
	vec2 uv = (forage_region.xy + cel_pixel) / vec2(textureSize(forage_shape, 0));
	return texture(forage_shape, uv).a >= 0.5;
}

bool forage_covers(vec2 point) {
	// Include the same cardinal edge pixels as the forage outline.
	if (forage_bounds.z <= 0.0 || inside_forage_portal(point) || !inside_prop(point, forage_bounds + vec4(-1.0, -1.0, 2.0, 2.0))) {
		return false;
	}
	vec2 pixel = prop_uv(point, forage_uv_basis, forage_uv_origin) * forage_region.zw;
	return forage_painted(pixel) || forage_painted(pixel + vec2(1.0, 0.0))
		|| forage_painted(pixel - vec2(1.0, 0.0)) || forage_painted(pixel + vec2(0.0, 1.0))
		|| forage_painted(pixel - vec2(0.0, 1.0));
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
	if (ground_y < key_ground_y && inside_prop(point, key_bounds)) {
		vec2 uv = prop_uv(point, key_uv_basis, key_uv_origin);
		if (uv_inside_prop(uv) && texture(key_shape, uv).a >= 0.5) {
			return true;
		}
	}
	return ground_y < door_ground_y && door_covers_point(point);
}

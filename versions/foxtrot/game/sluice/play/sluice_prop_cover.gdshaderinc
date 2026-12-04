uniform sampler2D forage_shape : filter_nearest, repeat_disable;
uniform sampler2D key_shape : filter_nearest, repeat_disable;
uniform sampler2D door_shape : filter_nearest, repeat_disable;
uniform vec4 forage_bounds = vec4(0.0);
uniform vec4 key_bounds = vec4(0.0);
uniform vec4 door_bounds = vec4(0.0);
// Atlas origin and size in texture pixels for the current forage animation cel.
uniform vec4 forage_region = vec4(0.0);
// The ground contact of each prop, in the same coordinates as the snake rail.
uniform float forage_ground_y;
uniform float key_ground_y;
uniform float door_ground_y;

bool inside_prop(vec2 point, vec4 bounds) {
	return bounds.z > 0.0 && all(greaterThanEqual(point, bounds.xy))
		&& all(lessThan(point, bounds.xy + bounds.zw));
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
	if (forage_bounds.z <= 0.0 || !inside_prop(point, forage_bounds + vec4(-1.0, -1.0, 2.0, 2.0))) {
		return false;
	}
	vec2 pixel = point - forage_bounds.xy;
	return forage_painted(pixel) || forage_painted(pixel + vec2(1.0, 0.0))
		|| forage_painted(pixel - vec2(1.0, 0.0)) || forage_painted(pixel + vec2(0.0, 1.0))
		|| forage_painted(pixel - vec2(0.0, 1.0));
}

bool behind_board_prop(vec2 point, float ground_y) {
	if (ground_y < forage_ground_y && forage_covers(point)) {
		return true;
	}
	if (ground_y < key_ground_y && inside_prop(point, key_bounds)
		&& texture(key_shape, (point - key_bounds.xy) / key_bounds.zw).a >= 0.5) {
		return true;
	}
	return ground_y < door_ground_y && inside_prop(point, door_bounds)
		&& texture(door_shape, (point - door_bounds.xy) / door_bounds.zw).a >= 0.5;
}

uniform sampler2D portal_blue_shape : filter_nearest, repeat_disable;
uniform sampler2D portal_orange_shape : filter_nearest, repeat_disable;
uniform sampler2D portal_orange_next : filter_nearest, repeat_disable;
// Blend weight, height ratios for the two drawings, and depth of the lower drawing.
uniform vec4 portal_orange_blend = vec4(0.0, 1.0, 1.0, 1.0);
uniform vec4 portal_blue_rect = vec4(0.0);
uniform vec4 portal_orange_rect = vec4(0.0);

vec2 portal_paint_uv(vec2 uv, vec2 pixel_size, float phase) {
	// Let the painted rim ripple above the threshold and keep its lower lip planted.
	float free_ribbon = 1.0 - smoothstep(0.58, 0.80, uv.y);
	float wave = phase + TAU * (1.4 * uv.y - 0.25 * uv.x);
	vec2 offset_pixels = vec2(3.375 * sin(wave), 1.875 * sin(wave + uv.x * 3.0));
	return uv + offset_pixels * pixel_size * free_ribbon;
}

vec2 portal_frame_uv(vec2 uv, vec2 pixel_size, float height_ratio) {
	// Register both drawings to the same ground contact and interpolated height.
	float pivot = 152.0 * pixel_size.y;
	uv.y = pivot + (uv.y - pivot) * height_ratio;
	return uv;
}

vec2 portal_bent_pixel(vec2 pixel, vec3 bend) {
	// Sample downward to pull the muzzle upward. The neck socket stays planted.
	float front = smoothstep(0.0, 40.0, (pixel.x - bend.x) * bend.y);
	return pixel + vec2(0.0, bend.z * front * front);
}

bool inside_portal_bounds(vec4 bounds, vec2 point) {
	return bounds.z > 0.0 && all(greaterThanEqual(point, bounds.xy)) &&
			all(lessThan(point, bounds.xy + bounds.zw));
}

float portal_veil(sampler2D art, vec2 uv, vec2 pixel_size, bool transmit) {
	vec4 paint = texture(art, uv);
	float cover = smoothstep(0.15, 0.49, paint.a);
	float light = max(paint.r, max(paint.g, paint.b));
	if (transmit && cover > 0.0 && light < 0.86) {
		// The inner current transmits the snake. Keep the silhouette and bright bands opaque.
		vec2 x = vec2(3.0 * pixel_size.x, 0.0);
		vec2 y = vec2(0.0, 3.0 * pixel_size.y);
		float inside = min(min(texture(art, uv - x).a, texture(art, uv + x).a),
			min(texture(art, uv - y).a, texture(art, uv + y).a));
		cover *= 1.0 - 0.46 * smoothstep(0.55, 0.9, inside) * (1.0 - smoothstep(0.46, 0.86, light));
	}
	return cover;
}

float portal_cover(vec2 point, bool transmit) {
	float blue = 0.0;
	float orange = 0.0;
	if (inside_portal_bounds(portal_blue_rect, point)) {
		vec2 uv = (point - portal_blue_rect.xy) / portal_blue_rect.zw;
		vec2 pixel_size = 1.0 / vec2(textureSize(portal_blue_shape, 0));
		blue = portal_veil(portal_blue_shape, portal_paint_uv(uv, pixel_size, TAU * TIME / 3.0),
			pixel_size, transmit);
	}
	if (inside_portal_bounds(portal_orange_rect, point)) {
		vec2 uv = (point - portal_orange_rect.xy) / portal_orange_rect.zw;
		vec2 pixel_size = 1.0 / vec2(textureSize(portal_orange_shape, 0));
		uv = portal_paint_uv(uv, pixel_size, TAU * TIME / 4.0 + 1.8);
		vec4 blend = portal_orange_blend;
		if (blend.w > 0.0) {
			orange = portal_veil(portal_orange_shape, portal_frame_uv(uv, pixel_size, blend.y),
				pixel_size, transmit);
		}
		if (blend.x > 0.0) {
			float upper = portal_veil(portal_orange_next, portal_frame_uv(uv, pixel_size, blend.z),
				pixel_size, transmit);
			orange = mix(orange, upper, blend.x);
		}
	}
	return max(blue, orange);
}

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D group_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 ink : source_color = vec4(0.0784, 0.0941, 0.0549, 1.0);
uniform bool source_body_ink = false;
uniform bool source_single_inner_top_row = false;
uniform bool keep_thin_paint = false;
uniform vec4 clip_rect = vec4(0.0);
uniform bool mask_with_head = false;
uniform bool draw_outline = true;
uniform bool grayscale = false;
uniform sampler2D head_mask : filter_nearest, repeat_disable;
uniform vec2 head_origin = vec2(0.0);
varying vec2 group_position;
uniform vec4 inner_body_ink : source_color = vec4(0.1176, 0.1333, 0.0980, 1.0);
uniform vec4 outer_body_ink : source_color = vec4(0.0745, 0.0824, 0.0627, 1.0);

float coverage(vec2 uv) {
	return step(0.5, textureLod(group_texture, uv, 0.0).a);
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

void fragment() {
	if (mask_with_head) {
		vec2 head_uv = (group_position - head_origin) / vec2(textureSize(head_mask, 0));
		// Clip the finished bandana, including its ink, where the head
		// sits in front. The visible bandana edge still covers the body.
		if (all(greaterThanEqual(head_uv, vec2(0.0))) && all(lessThan(head_uv, vec2(1.0)))
			&& texture(head_mask, head_uv).a >= 0.5) {
			discard;
		}
	}
	if (clip_rect.z > clip_rect.x && (any(lessThan(FRAGCOORD.xy, clip_rect.xy))
		|| any(greaterThanEqual(FRAGCOORD.xy, clip_rect.zw)))) {
		discard;
	}
	vec4 painted = textureLod(group_texture, SCREEN_UV, 0.0);
	vec2 x = vec2(SCREEN_PIXEL_SIZE.x, 0.0);
	vec2 y = vec2(0.0, SCREEN_PIXEL_SIZE.y);
	vec4 edges = vec4(coverage(SCREEN_UV - x), coverage(SCREEN_UV + x),
		coverage(SCREEN_UV - y), coverage(SCREEN_UV + y));
	float adjacent = dot(edges, vec4(1.0));
	// Ink one pixel on either side of the combined silhouette. Overlapping
	// head and body pixels belong to the interior, so they share one rim.
	if (!draw_outline) {
		COLOR *= vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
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
			if (painted.a >= 0.5) {
				COLOR *= vec4(painted.rgb / painted.a, painted.a);
			} else if (adjacent + outer > 0.0) {
				COLOR *= inner_body_ink;
			} else if (near_paint(SCREEN_UV, SCREEN_PIXEL_SIZE)) {
				COLOR *= outer_body_ink;
			} else {
				COLOR = vec4(0.0);
			}
		} else if (painted.a < 0.5 && adjacent + outer > 0.0) {
			COLOR *= outer_body_ink;
		} else if (painted.a >= 0.5 && adjacent + outer < 12.0 && !keep_top_paint) {
			COLOR *= inner_body_ink;
		} else {
			COLOR *= vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
		}
	} else if (painted.a >= 0.5 ? adjacent < 4.0 : adjacent > 0.0) {
		COLOR *= ink;
	} else {
		COLOR *= vec4(painted.rgb / max(painted.a, 0.0001), painted.a);
	}
	if (grayscale) {
		float shade = dot(COLOR.rgb, vec3(0.2126, 0.7152, 0.0722));
		COLOR.rgb = vec3(shade);
	}
}

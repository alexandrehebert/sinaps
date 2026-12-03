shader_type canvas_item;
render_mode unshaded;

uniform sampler2D group_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec4 ink : source_color = vec4(0.0784, 0.0941, 0.0549, 1.0);
uniform bool source_body_ink = false;
uniform bool source_single_inner_top_row = false;
uniform vec4 inner_body_ink : source_color = vec4(0.1176, 0.1333, 0.0980, 1.0);
uniform vec4 outer_body_ink : source_color = vec4(0.0745, 0.0824, 0.0627, 1.0);

float coverage(vec2 uv) {
	return step(0.5, textureLod(group_texture, uv, 0.0).a);
}

void fragment() {
	vec4 painted = textureLod(group_texture, SCREEN_UV, 0.0);
	vec2 x = vec2(SCREEN_PIXEL_SIZE.x, 0.0);
	vec2 y = vec2(0.0, SCREEN_PIXEL_SIZE.y);
	vec4 edges = vec4(coverage(SCREEN_UV - x), coverage(SCREEN_UV + x),
		coverage(SCREEN_UV - y), coverage(SCREEN_UV + y));
	float adjacent = dot(edges, vec4(1.0));
	// Ink one pixel on either side of the combined silhouette. Overlapping
	// head and body pixels belong to the interior, so they share one rim.
	if (source_body_ink) {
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
		if (painted.a < 0.5 && adjacent + outer > 0.0) {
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
}

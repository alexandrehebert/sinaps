shader_type canvas_item;
render_mode unshaded;

// CanvasGroup supplies the assembled head/body/tail, without floor or guides.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform bool contour_enabled = true;
// Bound by the rig from the exact constants used by food silhouette_ink().
uniform vec4 contour_ink : source_color = vec4(0.1294118,0.0784314,0.1490196,1.0);
uniform float alpha_cutoff = 0.55;
uniform float side_opacity = 0.60;
uniform float lower_opacity = 0.84;

// Keep darker painted ink and retain the hue of brighter edge pixels.
const float MAX_EDGE_BRIGHTNESS = 0.12;
const vec3 BRIGHTNESS_WEIGHTS = vec3(0.2126, 0.7152, 0.0722);

void fragment() {
	vec4 paint = textureLod(screen_texture, SCREEN_UV, 0.0);
	// CanvasGroup's backbuffer is premultiplied; recover the source pigment.
	if (paint.a > 0.0001) paint.rgb /= paint.a;
	if (contour_enabled) {
		vec2 dx = vec2(SCREEN_PIXEL_SIZE.x, 0.0);
		vec2 dy = vec2(0.0, SCREEN_PIXEL_SIZE.y);
		bool above = textureLod(screen_texture, SCREEN_UV - dy, 0.0).a >= alpha_cutoff;
		bool below = textureLod(screen_texture, SCREEN_UV + dy, 0.0).a >= alpha_cutoff;
		bool left = textureLod(screen_texture, SCREEN_UV - dx, 0.0).a >= alpha_cutoff;
		bool right = textureLod(screen_texture, SCREEN_UV + dx, 0.0).a >= alpha_cutoff;
		if (paint.a < alpha_cutoff) {
			// Use food ink directly on the outer ring. Drop low-alpha fringe
			// elsewhere so pale paint cannot show over or beyond the stroke.
			float ink_alpha = above ? lower_opacity : (below || left || right ? side_opacity : 0.0);
			paint = vec4(contour_ink.rgb, ink_alpha);
		} else if (!(above && below && left && right)) {
			// One dark painted pixel just inside the silhouette gives the
			// stroke the weight of the fruit's existing painted edge.
			float brightness = dot(paint.rgb, BRIGHTNESS_WEIGHTS);
			if (brightness > MAX_EDGE_BRIGHTNESS) paint.rgb *= MAX_EDGE_BRIGHTNESS / brightness;
			paint.a = 1.0;
		}
	}
	COLOR *= paint;
}

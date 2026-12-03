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

void fragment() {
	vec4 paint = textureLod(screen_texture,SCREEN_UV,0.0);
	// CanvasGroup's backbuffer is premultiplied; recover the source pigment.
	if (paint.a>0.0001) paint.rgb/=paint.a;
	if (contour_enabled && paint.a<alpha_cutoff) {
		vec2 dx=vec2(SCREEN_PIXEL_SIZE.x,0.0);
		vec2 dy=vec2(0.0,SCREEN_PIXEL_SIZE.y);
		float ink_alpha=0.0;
		if (textureLod(screen_texture,SCREEN_UV-dy,0.0).a>=alpha_cutoff) ink_alpha=lower_opacity;
		if (textureLod(screen_texture,SCREEN_UV+dy,0.0).a>=alpha_cutoff
			|| textureLod(screen_texture,SCREEN_UV-dx,0.0).a>=alpha_cutoff
			|| textureLod(screen_texture,SCREEN_UV+dx,0.0).a>=alpha_cutoff) {
			ink_alpha=max(ink_alpha,side_opacity);
		}
		// The food draws this outer ink behind its original paint. Composite
		// in the same order, including partially transparent authored fringes.
		float alpha=paint.a+ink_alpha*(1.0-paint.a);
		if (alpha>0.0001) paint.rgb=(paint.rgb*paint.a+contour_ink.rgb*ink_alpha*(1.0-paint.a))/alpha;
		paint.a=alpha;
	}
	COLOR*=paint;
}

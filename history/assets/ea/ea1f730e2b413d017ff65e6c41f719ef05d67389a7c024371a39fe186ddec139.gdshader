shader_type canvas_item;
render_mode unshaded;

// CanvasGroup supplies the assembled head/body/tail, without floor or guides.
uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform bool contour_enabled = true;
uniform vec3 contour_ink : source_color = vec3(0.065,0.105,0.080);

void fragment() {
	vec4 paint = textureLod(screen_texture,SCREEN_UV,0.0);
	// CanvasGroup's backbuffer is premultiplied; recover the source pigment.
	if (paint.a>0.0001) paint.rgb/=paint.a;
	if (contour_enabled && paint.a>0.0) {
		vec2 dx=vec2(SCREEN_PIXEL_SIZE.x,0.0);
		vec2 dy=vec2(0.0,SCREEN_PIXEL_SIZE.y);
		float neighbor=min(
			min(textureLod(screen_texture,SCREEN_UV-dx,0.0).a,
				textureLod(screen_texture,SCREEN_UV+dx,0.0).a),
			min(textureLod(screen_texture,SCREEN_UV-dy,0.0).a,
				textureLod(screen_texture,SCREEN_UV+dy,0.0).a));
		// One native pixel inside the complete silhouette, including muzzle,
		// jaw, crown and rounded tail cap. Covered joins cannot create a ring.
		paint.rgb=mix(paint.rgb,contour_ink,1.0-neighbor);
	}
	COLOR*=paint;
}

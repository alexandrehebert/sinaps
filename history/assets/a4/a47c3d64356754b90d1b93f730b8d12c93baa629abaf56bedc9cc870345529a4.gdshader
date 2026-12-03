shader_type canvas_item;
render_mode unshaded;

varying float back_visibility;
varying float neck_blend;
varying float remaining;
uniform bool tail_piece = false;
uniform float section_height = 1.0;
uniform float dorsal_start_row;
uniform float tail_width;
uniform float tail_blend_start;
uniform float tail_join;
uniform float body_width;
uniform sampler2D body_image : filter_nearest, repeat_enable;

void vertex() {
	back_visibility = COLOR.r;
	neck_blend = COLOR.g;
	remaining = COLOR.b;
	COLOR = vec4(1.0);
}

void fragment() {
	vec4 profile = texture(TEXTURE, UV);
	// Keep the silhouette alpha while exposing the painted dorsal rows on vertical sections.
	float dorsal_row = mix(UV.y, (dorsal_start_row + (UV.y * section_height - dorsal_start_row) * 0.66) / section_height, back_visibility);
	vec4 paint = texture(TEXTURE, vec2(UV.x, dorsal_row));
	if (tail_piece) {
		float along = UV.x * tail_width;
		float join_blend = smoothstep(tail_blend_start, tail_join, along);
		vec2 shared_uv = vec2((along - tail_join) / body_width, UV.y);
		vec4 shared = texture(body_image, vec2(shared_uv.x, dorsal_row));
		paint.rgb = mix(paint.rgb, shared.rgb, join_blend);
		profile.a = mix(profile.a, texture(body_image, shared_uv).a, step(0.8, join_blend));
	} else {
		vec2 neck_uv = vec2(1.0 - remaining, UV.y);
		// Retain the authored neck silhouette without locking its scales to the head.
		profile.a = mix(profile.a, texture(TEXTURE, neck_uv).a, step(0.8, neck_blend));
	}
	COLOR = vec4(paint.rgb, profile.a);
}

uniform sampler2D foreground_cover : filter_nearest, repeat_disable;
uniform vec4 foreground_cover_bounds = vec4(0.0);
uniform sampler2D foreground_frames : filter_nearest, repeat_disable;
uniform vec2 foreground_frame_size;
uniform int foreground_frame_count = 0;
// Sprite location in board pixels, followed by the active frame's atlas location.
uniform vec4 foreground_frame_rects[10];

bool behind_foreground(vec2 point) {
	vec2 offset = point - foreground_cover_bounds.xy;
	vec2 size = foreground_cover_bounds.zw;
	if (any(lessThan(offset, vec2(0.0))) || any(greaterThanEqual(offset, size))) {
		return false;
	}
	for (int i = 0; i < foreground_frame_count; i++) {
		vec4 frame = foreground_frame_rects[i];
		vec2 local = point - frame.xy;
		if (all(greaterThanEqual(local, vec2(0.0))) && all(lessThan(local, foreground_frame_size))) {
			vec2 atlas_size = vec2(textureSize(foreground_frames, 0));
			float depth = texture(foreground_frames, (frame.zw + local) / atlas_size).a;
			if (depth > 0.0) {
				return depth > 0.5;
			}
		}
	}
	return texture(foreground_cover, offset / size).a >= 0.5;
}

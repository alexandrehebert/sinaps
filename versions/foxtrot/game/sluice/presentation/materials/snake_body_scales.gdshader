shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scales : source_color, filter_nearest, repeat_enable;
uniform bool fit_bends = false;
uniform float outline_pixels = 0.0;

varying float vertical_view;
varying float west_facing;

void vertex() {
	vertical_view = COLOR.r;
	west_facing = COLOR.g;
}

void fragment() {
	float v = clamp(UV.y, 0.0, 0.999);
	// The white belly rolls out of view as the spine points down the screen.
	// Keep the two outer ink rows, even where only the green back is visible.
	float back_v = min(v * 30.0 / 28.0 * 22.0 / 30.0, 21.0 / 30.0);
	if (v >= 28.0 / 30.0) {
		back_v = v;
	}
	// The cross-section reverses in profile while the belly still faces down screen.
	float profile_v = mix(v, min(1.0 - v, 0.999), step(0.5, west_facing));
	if (fit_bends) {
		const float belly = 22.0 / 30.0;
		const float outline = 28.0 / 30.0;
		const float scale_center = 10.0 / 30.0;
		// Squeeze the painted belly toward the outline as the flank turns
		// away. Every remaining belly pixel samples the original paint.
		float belly_edge = mix(belly, outline, smoothstep(0.65, 0.99, vertical_view));
		if (profile_v >= belly_edge && profile_v < outline) {
			float belly_v = mix(belly, outline, (profile_v - belly_edge) / (outline - belly_edge));
			COLOR = texture(scales, vec2(UV.x, belly_v));
		} else {
			float flank_v = profile_v;
			if (profile_v > scale_center && profile_v < belly_edge) {
				float flank_fraction = (profile_v - scale_center) / (belly_edge - scale_center);
				flank_v = min(mix(scale_center, belly, flank_fraction), 21.99 / 30.0);
			}
			vec4 flank = texture(scales, vec2(UV.x, flank_v));
			vec4 back = texture(scales, vec2(UV.x, back_v));
			COLOR = mix(flank, back, smoothstep(0.96, 0.995, vertical_view));
		}
	} else {
		float row = mix(profile_v, back_v, smoothstep(0.3, 0.95, vertical_view));
		COLOR = texture(scales, vec2(UV.x, row));
	}
	// Measure across the mesh in viewport pixels so the rim keeps its
	// weight as the flank turns and the neck tapers.
	float uv_per_pixel = length(vec2(dFdx(UV.y), dFdy(UV.y)));
	float rim = min(UV.y, 1.0 - UV.y);
	if (outline_pixels > 0.0 && rim < outline_pixels * uv_per_pixel) {
		COLOR.rgb = min(COLOR.rgb, vec3(20.0, 24.0, 14.0) / 255.0);
	}

}

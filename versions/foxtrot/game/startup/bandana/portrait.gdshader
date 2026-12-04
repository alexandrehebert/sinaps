shader_type canvas_item;
render_mode unshaded;

#include "res://game/startup/bandana/motif.gdshaderinc"

uniform bool original_cloth = true;
uniform vec4 dye_color : source_color = vec4(1.0);

// Outline of the cloth in the Sluice menu painting, relative to its cloth crop.
const vec2 CLOTH_ORIGIN = vec2(762.0, 1002.0);
const vec2 CLOTH_BOUNDS = vec2(176.0, 150.0);
const vec2 CLOTH_OUTLINE[20] = {
	vec2(17, 16), vec2(29, 14), vec2(37, 17), vec2(42, 14),
	vec2(67, 31), vec2(92, 42), vec2(118, 48), vec2(155, 53),
	vec2(160, 57), vec2(145, 75), vec2(90, 139), vec2(83, 138),
	vec2(61, 101), vec2(50, 78), vec2(42, 50), vec2(36, 48),
	vec2(27, 53), vec2(17, 51), vec2(22, 40), vec2(29, 34)
};

bool is_cloth(vec2 point) {
	if (any(lessThan(point, vec2(0.0))) || any(greaterThanEqual(point, CLOTH_BOUNDS))) {
		return false;
	}
	bool inside = false;
	vec2 previous = CLOTH_OUTLINE[19];
	for (int i = 0; i < 20; i++) {
		vec2 next = CLOTH_OUTLINE[i];
		if ((previous.y > point.y) != (next.y > point.y)) {
			float edge_x = mix(previous.x, next.x, (point.y - previous.y) / (next.y - previous.y));
			if (point.x < edge_x) {
				inside = !inside;
			}
		}
		previous = next;
	}
	return inside;
}

void fragment() {
	vec2 pixel = vec2(222.0, 505.0) + UV * vec2(976.0, 704.0);
	vec3 paint = texture(TEXTURE, pixel * TEXTURE_PIXEL_SIZE).rgb;
	if (is_cloth(pixel - CLOTH_ORIGIN)) {
		// Preserve the dark ink and the painted folds within the cloth outline.
		float coverage = smoothstep(0.25, 0.49, paint.r) * smoothstep(0.16, 0.31, paint.r - paint.b);
		coverage *= smoothstep(0.46, 0.58, paint.g / max(paint.r, 0.01));
		float shade = dot(paint, vec3(0.32, 0.6, 0.08)) / 0.69;
		if (!original_cloth) {
			paint = mix(paint, dye_color.rgb * shade, coverage);
		}
		paint = stitched_cloth(paint, shade, pixel - CLOTH_ORIGIN,
			vec4(61.0, 69.0, 58.0, 40.0), -0.20, coverage);
	}
	COLOR = vec4(paint, 1.0);
}

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D bandana_shades : filter_nearest, repeat_disable;
uniform vec4 bandana_color : source_color = vec4(0.88, 0.57, 0.22, 1.0);
const vec4 INK = vec4(0.0745, 0.0824, 0.0627, 1.0);
const int OUTLINE_WIDTH = 3;

float coverage(sampler2D paint, vec2 point) {
	if (any(lessThan(point, vec2(0.0))) || any(greaterThanEqual(point, vec2(1.0)))) {
		return 0.0;
	}
	return texture(paint, point).a;
}

bool is_outline(sampler2D paint, vec2 uv, vec2 texel, int radius) {
	// Measure in native pixels so the reach is independent of edge angle.
	for (int y = -radius; y <= radius; y++) {
		for (int x = -radius; x <= radius; x++) {
			if (x * x + y * y <= radius * radius
				&& coverage(paint, uv + vec2(float(x), float(y)) * texel) < 0.5) {
				return true;
			}
		}
	}
	return false;
}

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	if (paint.a < 0.5) {
		COLOR = vec4(0.0);
	} else {
		vec4 cloth = texture(bandana_shades, UV);
		vec3 fill = cloth.a > 0.5 ? bandana_color.rgb * (cloth.r * 255.0 / 128.0) : paint.rgb;
		// The optional mask overrides rim coverage for an authored cloth edge.
		// Otherwise the same native outline follows the entire silhouette.
		bool edge = cloth.g > 0.5 ? cloth.b > 0.5
			: is_outline(TEXTURE, UV, TEXTURE_PIXEL_SIZE, OUTLINE_WIDTH);
		if (edge) {
			COLOR = INK;
		} else {
			COLOR = vec4(fill, 1.0);
		}
	}
}

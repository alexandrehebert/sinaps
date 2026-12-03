shader_type canvas_item;
render_mode unshaded;

uniform sampler2D bandana_shades : filter_nearest, repeat_disable;
uniform vec4 bandana_color : source_color = vec4(0.88, 0.57, 0.22, 1.0);
uniform bool ink_skin = false;
uniform vec2 cloth_tip = vec2(0.0);
uniform vec2 cloth_flutter = vec2(0.0);
const vec4 SKIN_INK = vec4(0.1176, 0.1333, 0.0980, 1.0);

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
	vec2 paint_uv = UV;
	if (!ink_skin && cloth_flutter != vec2(0.0)) {
		vec2 from_tip = UV / TEXTURE_PIXEL_SIZE - cloth_tip;
		float flex = smoothstep(-28.0, -2.0, from_tip.y);
		flex *= 1.0 - smoothstep(10.0, 24.0, abs(from_tip.x));
		paint_uv -= cloth_flutter * flex * TEXTURE_PIXEL_SIZE;
	}
	vec4 paint = texture(TEXTURE, paint_uv);
	if (paint.a < 0.5) {
		COLOR = vec4(0.0);
	} else if (ink_skin) {
		// Ink the head before it covers the body in the shared silhouette.
		COLOR = is_outline(TEXTURE, UV, TEXTURE_PIXEL_SIZE, 2) ? SKIN_INK : paint;
	} else {
		vec4 cloth = texture(bandana_shades, paint_uv);
		vec3 fill = cloth.a > 0.5 ? bandana_color.rgb * (cloth.r * 255.0 / 128.0) : paint.rgb;
		COLOR = vec4(fill, 1.0);
	}
}

shader_type canvas_item;
render_mode unshaded;

#include "res://game/startup/bandana/motif.gdshaderinc"
#include "res://game/sluice/play/sluice_portal_cover.gdshaderinc"
#include "res://game/sluice/play/sluice_prop_cover.gdshaderinc"

uniform vec4 motif_rect;
uniform float motif_slope = 0.0;
uniform sampler2D bandana_shades : filter_nearest, repeat_disable;
uniform vec4 bandana_color : source_color = vec4(0.88, 0.57, 0.22, 1.0);
uniform bool ink_skin = false;
uniform bool raw_skin = false;
uniform float portal_opacity = 1.0;
uniform vec2 cloth_tip = vec2(0.0);
uniform vec2 cloth_flutter = vec2(0.0);
uniform float portal_clip_top = 0.0;
uniform vec2 portal_mouth = vec2(0.0);
uniform vec3 portal_bend = vec3(0.0);
uniform bool behind_portal = false;
uniform float head_ground_y;
uniform vec4 portal_sprite_transform = vec4(0.0, 0.0, 1.0, 1.0);
const vec4 SKIN_INK = vec4(0.1176, 0.1333, 0.0980, 1.0);

void fragment() {
	vec2 pixel = UV / TEXTURE_PIXEL_SIZE;
	vec2 board_point = portal_sprite_transform.xy + pixel * portal_sprite_transform.zw;
	if (pixel.y < portal_clip_top || behind_board_prop(board_point, head_ground_y)) {
		discard;
	}
	vec2 paint_uv = portal_bent_pixel(pixel, portal_bend) * TEXTURE_PIXEL_SIZE;
	if (!ink_skin && cloth_flutter != vec2(0.0)) {
		vec2 from_tip = UV / TEXTURE_PIXEL_SIZE - cloth_tip;
		float flex = smoothstep(-28.0, -2.0, from_tip.y);
		flex *= 1.0 - smoothstep(10.0, 24.0, abs(from_tip.x));
		paint_uv -= cloth_flutter * flex * TEXTURE_PIXEL_SIZE;
	}
	vec4 paint = texture(TEXTURE, paint_uv);
	if (raw_skin) {
		COLOR = paint;
	} else if (paint.a < 0.5) {
		COLOR = vec4(0.0);
	} else if (ink_skin) {
		// Ink the head before it covers the body in the shared silhouette.
		bool edge = false;
		// Measure in native pixels so the reach is independent of edge angle.
		for (int y = -2; y <= 2 && !edge; y++) {
			for (int x = -2; x <= 2; x++) {
				if (x * x + y * y <= 4) {
					vec2 point = portal_bent_pixel(pixel + vec2(float(x), float(y)), portal_bend) * TEXTURE_PIXEL_SIZE;
					edge = any(lessThan(point, vec2(0.0))) || any(greaterThanEqual(point, vec2(1.0))) ||
						texture(TEXTURE, point).a < 0.5;
					if (edge) {
						break;
					}
				}
			}
		}
		COLOR = edge ? SKIN_INK : paint;
	} else {
		vec4 cloth = texture(bandana_shades, paint_uv);
		vec3 fill = paint.rgb;
		if (cloth.a > 0.5) {
			float shade = cloth.r * 255.0 / 128.0;
			fill = stitched_cloth(bandana_color.rgb * shade, shade,
				paint_uv / TEXTURE_PIXEL_SIZE, motif_rect, motif_slope, 1.0);
		}
		COLOR = vec4(fill, 1.0);
	}
	// Keep the face continuous at the feet. Only pixels already inside the
	// mouth recede toward the middle of the painted energy.
	float depth = portal_mouth.y - pixel.y;
	if (depth > 0.0) {
		float inset = smoothstep(0.0, 37.0, depth);
		float width = mix(47.0, 20.0, inset);
		float edge = smoothstep(width - 5.0, width, abs(pixel.x - portal_mouth.x));
		COLOR.a *= 1.0 - edge;
	}
	if (behind_portal) {
		COLOR.a *= 1.0 - portal_cover(board_point, true);
	}
	COLOR.a *= portal_opacity;
}

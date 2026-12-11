shader_type canvas_item;
render_mode unshaded;

#include "res://game/sluice/play/sluice_shadow_bands.gdshaderinc"

uniform sampler2D footprint_texture : hint_screen_texture, repeat_disable, filter_nearest;

void fragment() {
	vec2 offset = shadow_pixel_offset(FRAGCOORD.xy);
	vec2 uv = SCREEN_UV + offset * SCREEN_PIXEL_SIZE;
	vec4 footprint = textureLod(footprint_texture, uv, 0.0);
	COLOR.a *= shadow_contour(footprint_texture, uv, SCREEN_PIXEL_SIZE, footprint);
}

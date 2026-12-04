shader_type canvas_item;
render_mode unshaded;

#include "res://game/sluice/play/sluice_vortex_pixels.gdshaderinc"

uniform bool vortex_pixels = false;
uniform vec2 vortex_shadow_offset = vec2(0.0);
varying vec2 board_point;

void vertex() {
	board_point = VERTEX;
}

void fragment() {
	if (vortex_pixels) {
		COLOR.a = vortex_pixel_coverage(board_point, COLOR.a);
	}
	COLOR.a *= vortex_head_coverage(board_point + vortex_shadow_offset);
}

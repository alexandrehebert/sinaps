shader_type canvas_item;
render_mode unshaded;

#include "res://game/sluice/play/sluice_forage_cells.gdshaderinc"

uniform vec2 sprite_origin;
uniform vec4 sprite_basis;
varying vec2 board_point;

void vertex() {
	board_point = sprite_origin + mat2(sprite_basis.xy, sprite_basis.zw) * VERTEX;
}

void fragment() {
	if (inside_forage_portal(board_point)) {
		discard;
	}
}

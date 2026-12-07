shader_type canvas_item;
render_mode unshaded;

#include "res://game/sluice/play/sluice_forage_cells.gdshaderinc"
#include "res://game/sluice/play/sluice_vortex_shadow_fade.gdshaderinc"

uniform vec2 sprite_origin;
uniform vec4 sprite_basis;
uniform float vortex_shadow_cell_size = 0.0;
uniform float vortex_shadow_exit_aperture = 1.0;
uniform float vortex_shadow_entry_aperture = 1.0;
varying vec2 board_point;

void vertex() {
	board_point = sprite_origin + mat2(sprite_basis.xy, sprite_basis.zw) * VERTEX;
}

void fragment() {
	if (inside_forage_portal(board_point)) {
		discard;
	}
	if (vortex_shadow_cell_size > 0.0) {
		COLOR.a *= vortex_shadow_coverage(board_point, forage_portal_centers,
			vortex_shadow_cell_size, vortex_shadow_entry_aperture, vortex_shadow_exit_aperture);
	}
}

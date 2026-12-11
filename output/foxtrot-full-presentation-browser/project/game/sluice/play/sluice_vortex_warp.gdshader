shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D board_texture : hint_screen_texture, filter_nearest, repeat_disable;
uniform vec4 warp_rect = vec4(0.0, 0.0, 1.0, 1.0);
uniform vec2 board_origin = vec2(0.0);
uniform float cell_size = 62.0;
uniform vec4 vortex_centers = vec4(0.0);
uniform vec2 vortex_phase = vec2(0.0);
uniform vec2 vortex_strength = vec2(0.0);
uniform float vortex_exit_aperture = 1.0;
uniform float vortex_entry_aperture = 1.0;
uniform vec2 vortex_direction = vec2(1.0, -1.0);
uniform bool has_painted_vortices = false;
uniform bool vortex_black_hole = false;
uniform bool vortex_crown_lensing = false;
uniform bool split_amber_warp = false;
uniform bool terrain_only = false;
uniform float vortex_reach = 1.20;

#include "res://game/sluice/play/sluice_vortex_crown.gdshaderinc"

vec2 vortex_displacement(vec2 tile, vec2 center, float phase, float strength, float direction) {
	vec2 offset = tile - center;
	float radius_squared = dot(offset, offset);
	if (radius_squared >= vortex_reach * vortex_reach || strength == 0.0) {
		return vec2(0.0);
	}
	float radius = sqrt(radius_squared);
	float flow = strength * (1.0 - smoothstep(0.16, vortex_reach, radius));
	float wave = sin(radius * 12.0 + phase * 2.0);
	float core_twist = 1.50 * (1.0 - smoothstep(0.08, 0.72, radius));
	float turn = flow * direction * (0.85 + core_twist + 0.19 * wave);
	float radial_pull = 0.16 * direction + 0.04 * wave;
	if (vortex_black_hole) {
		// The screen sample bends the colored ring and the ice together.
		float lens = 1.0 - smoothstep(0.18, 1.24, radius);
		float shoulder = 1.0 - smoothstep(0.42, vortex_reach, radius);
		float uneven_pull = dot(offset / max(radius, 0.001), vec2(cos(phase), sin(phase)));
		turn = flow * direction * (0.54 + 1.42 * core_twist + 1.05 * shoulder + 0.28 * wave);
		radial_pull = (0.35 + 0.19 * uneven_pull) * lens + 0.055 * wave;
		if (vortex_crown_lensing) {
			float crown = vortex_crown_weight(offset, radius, phase);
			turn += strength * direction * 0.52 * crown;
			radial_pull += 0.12 * crown;
		}
	}
	mat2 rotation = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 sample_offset = rotation * offset * (1.0 + flow * radial_pull);
	return sample_offset - offset;
}

void fragment() {
	vec2 ground = (warp_rect.xy + UV * warp_rect.zw - board_origin) / cell_size;
	vec2 strength = vortex_strength;
	vec2 aperture = vec2(vortex_entry_aperture, vortex_exit_aperture);
	if (vortex_black_hole) {
		strength = max(vec2(0.46), strength);
		if (split_amber_warp) {
			// Apply the stronger part of the sealed lens before the actors are drawn.
			float actor_weight = mix(0.25, 1.0, smoothstep(0.0, 1.0, aperture.y));
			strength *= terrain_only ? vec2(0.0, 1.0 - actor_weight) : vec2(1.0, actor_weight);
		}
	} else {
		// The floor already animates its paint. Keep the screen warp for traversal.
		if (has_painted_vortices) {
			strength = max(strength - vec2(0.30), vec2(0.0));
		}
		strength *= aperture;
	}
	vec2 warp = vortex_displacement(ground, vortex_centers.xy, vortex_phase.x,
		strength.x, vortex_direction.x)
		+ vortex_displacement(ground, vortex_centers.zw, vortex_phase.y,
			strength.y, vortex_direction.y);

	// Snap in game pixels before scaling to the viewport's screen texture.
	vec2 warp_pixels = floor(warp * cell_size + 0.5);
	vec2 screen_uv_per_pixel = SCREEN_PIXEL_SIZE / (vec2(dFdx(UV.x), dFdy(UV.y)) * warp_rect.zw);
	// The undistorted world is already visible between the two lenses.
	if (warp_pixels == vec2(0.0)) {
		discard;
	}
	COLOR = textureLod(board_texture, SCREEN_UV + warp_pixels * screen_uv_per_pixel, 0.0);
}

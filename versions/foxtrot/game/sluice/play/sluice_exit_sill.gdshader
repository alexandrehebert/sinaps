shader_type canvas_item;

#include "res://game/sluice/play/sluice_exit_spill.gdshaderinc"

uniform vec2 door_ground;
uniform vec2 exit_light_center;
uniform float exit_light_strength = 0.0;

varying vec2 door_pixel;

void vertex() {
	door_pixel = VERTEX;
}

void fragment() {
	if (exit_light_strength > 0.0) {
		// The flat apron starts below the shutter and widens between the stone feet.
		float width = mix(31.0, 56.0, smoothstep(0.0, 16.0, door_pixel.y));
		float apron = smoothstep(-1.0, 11.0, door_pixel.y);
		apron *= 1.0 - smoothstep(width - 8.0, width, abs(door_pixel.x));
		COLOR.rgb = paint_exit_spill(COLOR.rgb, door_ground + door_pixel,
			exit_light_center, exit_light_strength * apron);
	}
}

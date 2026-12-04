shader_type canvas_item;

#include "res://game/sluice/play/sluice_portal_cover.gdshaderinc"

uniform float cycle_seconds = 3.0;
uniform float phase_offset = 0.0;
uniform bool foreground_layer = false;
uniform float mouth_contact = 0.0;
uniform vec4 crossing_light : source_color = vec4(0.34, 0.72, 1.0, 1.0);
uniform float crossing_progress = 0.0;
uniform bool exit_wave = false;

void fragment() {
	float phase = TAU * TIME / cycle_seconds + phase_offset;
	float wave = phase + TAU * (1.4 * UV.y - 0.25 * UV.x);
	vec2 paint_uv = portal_paint_uv(UV, TEXTURE_PIXEL_SIZE, phase);
	vec4 blend = portal_orange_blend;
	vec4 energy = texture(TEXTURE, portal_frame_uv(paint_uv, TEXTURE_PIXEL_SIZE, blend.y));
	if (blend.x > 0.0) {
		vec4 next = texture(portal_orange_next, portal_frame_uv(paint_uv, TEXTURE_PIXEL_SIZE, blend.z));
		energy.rgb = mix(energy.rgb * energy.a, next.rgb * next.a, blend.x);
		energy.a = mix(energy.a, next.a, blend.x);
		energy.rgb /= max(energy.a, 0.0001);
	}

	// Two pulses travel up through the bright painted bands and preserve the dark aperture.
	float strength = max(energy.r, max(energy.g, energy.b));
	float light = pow(0.5 + 0.5 * cos(2.0 * wave), 4.0);
	energy.rgb *= 0.91 + 0.34 * light * smoothstep(0.25, 0.80, strength);

	float pulse = 0.0;
	if (crossing_progress > 0.0 && crossing_progress < 1.0) {
		vec2 pixel = (floor(UV / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
		// Blue gathers toward the center as it climbs. Amber fans out toward the lip.
		float flow = exit_wave ? crossing_progress : 1.0 - crossing_progress;
		float across = abs(pixel.x - 0.5);
		float crest = mix(0.30, 0.86, flow) - 0.85 * across * across;
		float width = mix(0.09, 0.30, flow);
		float band = 1.0 - smoothstep(0.018, 0.12, abs(pixel.y - crest));
		float spread = 1.0 - smoothstep(width * 0.55, width, across);
		float envelope = smoothstep(0.0, 0.16, crossing_progress)
			* (1.0 - smoothstep(0.72, 1.0, crossing_progress));
		pulse = band * spread * envelope;
		energy.rgb = mix(energy.rgb, mix(crossing_light.rgb, vec3(1.0), 0.38), pulse * 0.76);
	}
	if (foreground_layer) {
		float across = UV.x - 0.5;
		// Keep the crossing ribbon inside the aperture, above the painted curls.
		float arc = 0.66 + 0.04 * sin(phase) + 0.24 * across + 0.55 * across * across;
		float sweep = 1.0 - smoothstep(0.006, 0.029, abs(UV.y - arc));
		sweep *= 1.0 - smoothstep(0.13, 0.23, abs(across));
		sweep *= 1.0 - smoothstep(0.74, 0.78, UV.y);
		energy.rgb = mix(energy.rgb, crossing_light.rgb, sweep * 0.80);
		energy.a *= mouth_contact * sweep * (0.68 + 0.24 * pulse);
	} else {
		float lip = smoothstep(0.73, 0.80, UV.y) * (1.0 - smoothstep(0.88, 0.92, UV.y));
		lip *= 1.0 - smoothstep(0.12, 0.24, abs(UV.x - 0.5));
		energy.a *= 1.0 - 0.72 * mouth_contact * lip;
	}
	COLOR = energy;
}

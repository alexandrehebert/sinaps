shader_type canvas_item;

#include "res://game/sluice/play/sluice_portal_cover.gdshaderinc"
#include "res://game/sluice/play/sluice_prop_cover.gdshaderinc"

uniform float cycle_seconds = 3.0;
uniform float phase_offset = 0.0;
uniform bool foreground_layer = false;
uniform float mouth_contact = 0.0;
uniform vec4 crossing_light : source_color = vec4(0.34, 0.72, 1.0, 1.0);
uniform float crossing_progress = 0.0;
uniform bool exit_wave = false;
uniform bool floor_ember = false;
uniform sampler2D reflected_face : source_color, filter_nearest, repeat_disable;
uniform float reflection_progress = 0.0;
uniform vec4 foreground_transform = vec4(0.0, 0.0, 1.0, 1.0);
varying vec2 foreground_position;

void vertex() {
	foreground_position = VERTEX * foreground_transform.zw + foreground_transform.xy;
}

vec4 stretched_reflection(vec2 portal_pixel, float progress) {
	vec2 pixel_size = 1.0 / vec2(textureSize(reflected_face, 0));
	vec2 offset = portal_pixel - vec2(34.0, mix(47.0, 27.0, progress));
	// Carry a narrow, stretched glimpse up the opening with the current.
	offset.x -= 0.34 * offset.y;
	vec2 stretch = mix(vec2(0.40, 0.57), vec2(0.30, 0.89), progress);
	vec2 uv = (offset / stretch + vec2(54.0, 64.0)) * pixel_size;
	vec4 center = texture(reflected_face, uv);
	vec4 west = texture(reflected_face, uv - vec2(2.0 * pixel_size.x, 0.0));
	vec4 east = texture(reflected_face, uv + vec2(2.0 * pixel_size.x, 0.0));
	vec4 north = texture(reflected_face, uv - vec2(0.0, 2.0 * pixel_size.y));
	vec4 south = texture(reflected_face, uv + vec2(0.0, 2.0 * pixel_size.y));
	float coverage = 2.0 * center.a + west.a + east.a + north.a + south.a;
	vec3 paint = (2.0 * center.rgb * center.a + west.rgb * west.a + east.rgb * east.a
		+ north.rgb * north.a + south.rgb * south.a) / max(coverage, 0.0001);
	vec3 tint = exit_wave ? crossing_light.rgb : vec3(0.35, 0.58, 0.85);
	return vec4(mix(paint, tint * (0.36 + 0.64 * paint.g), 0.34), coverage / 6.0);
}

void fragment() {
	float phase = TAU * TIME / cycle_seconds + phase_offset;
	float wave = phase + TAU * (1.4 * UV.y - 0.25 * UV.x);
	vec2 paint_uv = portal_paint_uv(UV, TEXTURE_PIXEL_SIZE, phase);
	vec4 blend = portal_orange_blend;
	vec4 energy = texture(TEXTURE, portal_frame_uv(paint_uv, TEXTURE_PIXEL_SIZE, blend.y));
	if (floor_ember) {
		energy.a = 0.0;
	}
	if (blend.x > 0.0) {
		vec4 next = texture(portal_orange_next, portal_frame_uv(paint_uv, TEXTURE_PIXEL_SIZE, blend.z));
		energy.rgb = mix(energy.rgb * energy.a, next.rgb * next.a, blend.x);
		energy.a = mix(energy.a, next.a, blend.x);
		energy.rgb /= max(energy.a, 0.0001);
	}

	// Two pulses travel up through the bright painted bands and preserve the dark aperture.
	float strength = max(energy.r, max(energy.g, energy.b));
	if (!foreground_layer && reflection_progress > 0.0 && energy.a > 0.65) {
		float rise = smoothstep(0.0, 0.59, reflection_progress);
		vec4 face = stretched_reflection(paint_uv / TEXTURE_PIXEL_SIZE, exit_wave ? 1.0 - rise : rise);
		// Let the dark interior show the reflection through the bright ribbons.
		float recess = 1.0 - smoothstep(0.44, 0.79, strength);
		float flash = smoothstep(0.0, 0.22, reflection_progress)
			* (1.0 - smoothstep(0.48, 1.0, reflection_progress));
		energy.rgb = mix(energy.rgb, face.rgb, face.a * recess * flash * 0.82);
	}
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
		// Carry the pulse along the bright painted ribbons so the dark opening stays clear.
		float ribbon = smoothstep(0.54, 0.90, strength);
		pulse = band * spread * envelope * ribbon;
		energy.rgb *= 1.0 + pulse * 0.46;
	}
	if (foreground_layer) {
		if (forage_covers(foreground_position)) {
			discard;
		}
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

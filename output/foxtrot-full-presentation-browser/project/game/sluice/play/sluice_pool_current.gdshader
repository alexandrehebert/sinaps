shader_type canvas_item;
render_mode unshaded;

uniform float flow_phase = 0.0;
uniform float phase_offset = 0.0;
uniform float contact = 0.0;
uniform float core_expansion = 0.0;
uniform float aperture = 1.0;
// Matches SluiceBiome.VortexArt.
const int SNOW = 1;
const int SAND = 2;
const int VOLCANIC = 3;
uniform int vortex_art = 0;
uniform vec4 core_color : source_color = vec4(0.24, 0.42, 0.56, 1.0);

float pixel_grain(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.55);
}

vec4 storm_current(vec2 wind, vec2 centered) {
	float reach = length(wind);
	float angle = atan(wind.y, wind.x + 0.00001);
	float spiral = angle * 3.0 + log(max(reach, 0.035)) * 7.5;
	float arc = 0.5 + 0.5 * cos(spiral);
	float core = 1.0 - smoothstep(0.065, 0.19, reach);
	float outer = 1.0 - smoothstep(0.30, 0.46, reach);
	float powder = pixel_grain(floor(wind * 68.0));
	// Diffuse snowbanks trail behind narrower white wind ribbons.
	float bank = smoothstep(0.18, 0.64, arc) * outer;
	float ribbon = smoothstep(0.58, 0.97, arc) * outer * smoothstep(0.06, 0.16, reach);
	float flurry_band = smoothstep(0.22, 0.33, reach) * (1.0 - smoothstep(0.42, 0.49, reach));
	float flakes = step(0.91, powder) * flurry_band * (0.43 + 0.57 * arc);
	float alpha = max(core * 0.93, max(bank * mix(0.64, 0.82, powder), flakes));
	vec3 ice = mix(core_color.rgb, vec3(0.58, 0.77, 0.87), bank * (1.0 - core * 0.74));
	vec3 color = mix(ice, vec3(0.97, 0.99, 1.0), max(ribbon * 0.96, flakes));

	// A closed outlet leaves powdered frost at the threshold.
	float rime_radius = length(centered / vec2(1.0, 0.74));
	float frost = smoothstep(0.12, 0.17, rime_radius)
		* (1.0 - smoothstep(0.19, 0.25, rime_radius));
	float crust = pixel_grain(floor(centered * 82.0));
	alpha *= smoothstep(0.0, 0.45, aperture);
	frost *= mix(0.36, 0.81, crust) * (1.0 - aperture) * (1.0 - alpha);
	vec3 rime = mix(core_color.rgb, vec3(0.86, 0.94, 0.98), 0.64 + 0.36 * crust);
	return vec4((color * alpha + rime * frost) / max(alpha + frost, 0.001), alpha + frost);
}

vec4 sand_current(vec2 wind, vec2 centered) {
	// Long dune-colored ribbons peel away from a small, dusty hollow.
	vec2 drift = wind * vec2(0.91, 1.15);
	float reach = length(drift);
	float angle = atan(drift.y, drift.x + 0.00001);
	float coil = 0.5 + 0.5 * cos(2.0 * angle + 7.0 * log(max(reach, 0.04)));
	float fade = 1.0 - smoothstep(0.29, 0.49, reach);
	float grain = pixel_grain(floor(drift * 79.0));
	float ribbon = smoothstep(0.17, 0.75, coil) * fade;
	float crest = smoothstep(0.62, 0.96, coil) * fade;
	float grit = step(0.89, grain) * smoothstep(0.20, 0.34, reach) * fade;
	float hollow = 1.0 - smoothstep(0.065, 0.17, reach);
	vec3 clay = mix(core_color.rgb, vec3(0.67, 0.42, 0.25), ribbon * (1.0 - hollow));
	vec3 dust = mix(clay, vec3(0.91, 0.74, 0.48), max(crest, grit) * (0.82 + grain * 0.18));
	float alpha = max(max(ribbon * 0.88, grit), hollow * 0.95) * smoothstep(0.0, 0.45, aperture);

	float resting_radius = length(centered / vec2(1.0, 0.64));
	float ring = smoothstep(0.12, 0.17, resting_radius) * (1.0 - smoothstep(0.22, 0.28, resting_radius));
	float grains = pixel_grain(floor(centered * 83.0));
	float settled = ring * mix(0.29, 0.65, grains) * (1.0 - aperture) * (1.0 - alpha);
	vec3 bank = mix(vec3(0.58, 0.35, 0.20), vec3(0.85, 0.66, 0.39), grains);
	return vec4((dust * alpha + bank * settled) / max(alpha + settled, 0.001), alpha + settled);
}

vec4 molten_current(vec2 wind, vec2 centered) {
	// A ragged basalt collar surrounds bright channels flowing into the vent.
	float reach = length(wind);
	float angle = atan(wind.y, wind.x + 0.00001);
	float grain = pixel_grain(floor(wind * 28.0));
	float sector = TAU * floor(angle * 24.0 / TAU) / 24.0;
	float chipped = reach + 0.033 * sin(sector * 7.0) + 0.018 * sin(sector * 11.0);
	float rim = step(0.27, chipped) * (1.0 - step(0.41, chipped));
	float face = 1.0 - step(0.35, chipped);
	float angle_ripple = sin(angle * 9.0) * 0.21;
	float seams = 0.5 + 0.5 * cos(angle * 3.0 + 6.8 * log(max(reach, 0.055)) + angle_ripple);
	float channel = smoothstep(0.45, 0.83, seams) * (1.0 - smoothstep(0.30, 0.39, chipped));
	channel *= smoothstep(0.04, 0.13, reach);
	float lip = (1.0 - smoothstep(0.014, 0.028, abs(chipped - 0.286))) * (0.46 + grain * 0.35);
	float heat = max(channel, lip) * (0.85 + contact * 0.15);
	float spark = step(0.973, pixel_grain(floor(wind * 77.0))) * rim;
	vec3 rock = mix(vec3(0.13, 0.085, 0.12), vec3(0.37, 0.26, 0.29), rim * (0.40 + 0.55 * grain));
	vec3 lava = mix(core_color.rgb, vec3(1.0, 0.93, 0.74), smoothstep(0.68, 0.99, max(heat, spark)));
	vec3 color = mix(rock, lava, max(heat, spark));
	float alpha = max(face, rim) * smoothstep(0.0, 0.45, aperture);

	float scar = length(centered / vec2(1.0, 0.71));
	float crust = pixel_grain(floor(centered * 47.0));
	float cooling = step(0.12, scar) * (1.0 - step(0.23 + crust * 0.035, scar))
		* (1.0 - aperture) * (1.0 - alpha) * 0.86;
	vec3 rockfall = mix(vec3(0.22, 0.16, 0.20), core_color.rgb, step(0.87, crust) * 0.74);
	return vec4((color * alpha + rockfall * cooling) / max(alpha + cooling, 0.001), alpha + cooling);
}

void fragment() {
	// Sample the painted sprite at native pixels. Aperture changes stay centered.
	vec2 pixel = (floor(UV / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
	vec2 centered = pixel - 0.5;
	vec2 flow = centered / mix(0.22, 1.0, aperture);
	float radius = length(flow);
	// Widen the central opening while the ends of the spiral keep their reach.
	float swell = core_expansion * (1.0 - smoothstep(0.13, 0.43, radius));
	flow *= 1.0 - 0.51 * swell;
	// The signed phase carries the arm ripples inward or outward.
	float radial_wave = cos(radius * 29.0 + flow_phase * 2.0);
	float twist = (0.10 + 0.16 * contact) * radial_wave * smoothstep(0.0, 0.32, radius);
	float turn = flow_phase + phase_offset + twist;
	mat2 rotation = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 wind = rotation * flow;
	if (vortex_art == SNOW) {
		COLOR = storm_current(wind, centered);
	} else if (vortex_art == SAND) {
		COLOR = sand_current(wind, centered);
	} else if (vortex_art == VOLCANIC) {
		COLOR = molten_current(wind, centered);
	} else {
		vec2 paint_uv = wind + 0.5;
		vec2 texel = TEXTURE_PIXEL_SIZE;
		float inside = float(all(greaterThanEqual(paint_uv, vec2(0.0))) && all(lessThan(paint_uv, vec2(1.0))));
		vec4 paint = texture(TEXTURE, clamp(paint_uv, vec2(0.0), vec2(1.0)));
		float brightness = max(paint.r, max(paint.g, paint.b));
		float saturation = brightness - min(paint.r, min(paint.g, paint.b));

		// The brighter bands flare along the arms on contact.
		float edge = smoothstep(0.16, 0.41, radius);
		float energy = edge * smoothstep(0.24, 0.60, brightness) * smoothstep(0.10, 0.28, saturation);
		float angle = atan(centered.y, centered.x + 0.00001);
		float phase = angle * 2.0 + radius * 22.0 + flow_phase * 2.0 + phase_offset;
		float ribbon = 0.5 + 0.5 * cos(phase);
		float pulse = smoothstep(0.28, 0.96, ribbon);
		paint.rgb = mix(paint.rgb, paint.rgb * (0.80 + 0.36 * pulse), energy);
		paint.rgb = mix(paint.rgb, vec3(1.0, 0.94, 0.82), energy * (0.13 * pulse + 0.26 * contact));
		// Keep the same hard pixel silhouette used by Foxtrot's painted actors.
		float surrounding = min(
			min(texture(TEXTURE, paint_uv + vec2(texel.x, 0.0)).a,
				texture(TEXTURE, paint_uv - vec2(texel.x, 0.0)).a),
			min(texture(TEXTURE, paint_uv + vec2(0.0, texel.y)).a,
				texture(TEXTURE, paint_uv - vec2(0.0, texel.y)).a));
		if (surrounding < 0.5) {
			paint.rgb = vec3(0.105, 0.071, 0.077);
		} else {
			// Group highlights into solid color steps after animating the paint.
			float value = max(paint.r, max(paint.g, paint.b));
			float luma_step = floor(value * 10.0 + 0.5) / 10.0;
			paint.rgb *= luma_step / max(value, 0.001);
		}
		float opening = inside * step(0.5, paint.a) * smoothstep(0.0, 0.45, aperture);

		if (aperture == 1.0) {
			COLOR = vec4(paint.rgb, opening);
		} else {
			// Keep the outer arms as a scorched ring with a few warm flecks.
			vec2 scar_offset = centered / vec2(0.53, 0.42);
			float scar_radius = length(scar_offset);
			vec4 scar = texture(TEXTURE, clamp(scar_offset + 0.5, vec2(0.0), vec2(1.0)));
			float glow = smoothstep(0.43, 0.83, scar.r);
			float ring = step(0.21, scar_radius) * (1.0 - step(0.49, scar_radius));
			float embers = scar.a * ring * mix(0.58, 0.92, glow) * (1.0 - aperture) * (1.0 - opening);
			float alpha = opening + embers;
			vec3 ember_color = mix(vec3(0.20, 0.095, 0.09), vec3(0.95, 0.52, 0.22), glow);
			COLOR = vec4((paint.rgb * opening + ember_color * embers) / max(alpha, 0.001), alpha);
		}
	}
}

shader_type canvas_item;
render_mode unshaded;

uniform float pool_time = 0.0;
uniform float flow_phase = 0.0;
uniform float phase_offset = 0.0;
uniform float contact = 0.0;
uniform float aperture = 1.0;
uniform float core_expansion = 0.0;

void fragment() {
	// Sample the painted sprite at native pixels. Aperture changes stay centered.
	vec2 pixel = (floor(UV / TEXTURE_PIXEL_SIZE) + 0.5) * TEXTURE_PIXEL_SIZE;
	vec2 centered = pixel - 0.5;
	vec2 flow = centered / mix(0.19, 1.0, aperture);
	float radius = length(flow);
	// Widen the central opening while the ends of the spiral keep their reach.
	float swell = core_expansion * (1.0 - smoothstep(0.13, 0.43, radius));
	flow *= 1.0 - 0.51 * swell;
	// Rotate the whole silhouette. A radial wave bends the individual arms
	// into the well as the active current speeds up during a crossing.
	float inward_wave = cos(radius * 29.0 + flow_phase * 2.0);
	float twist = (0.10 + 0.16 * contact) * inward_wave * smoothstep(0.0, 0.32, radius);
	float turn = flow_phase + phase_offset + twist;
	mat2 rotation = mat2(vec2(cos(turn), sin(turn)), vec2(-sin(turn), cos(turn)));
	vec2 paint_uv = rotation * flow + 0.5;
	if (any(lessThan(paint_uv, vec2(0.0))) || any(greaterThanEqual(paint_uv, vec2(1.0)))) {
		discard;
	}
	vec4 paint = texture(TEXTURE, paint_uv);
	float brightness = max(paint.r, max(paint.g, paint.b));
	float saturation = brightness - min(paint.r, min(paint.g, paint.b));

	// The brighter bands flare along the arms on contact.
	float edge = smoothstep(0.16, 0.41, radius);
	float energy = edge * smoothstep(0.24, 0.60, brightness) * smoothstep(0.10, 0.28, saturation);
	float angle = atan(centered.y, centered.x + 0.00001);
	float phase = angle * 2.0 - pool_time + phase_offset;
	float ribbon = 0.5 + 0.5 * cos(phase);
	float pulse = smoothstep(0.28, 0.96, ribbon);
	paint.rgb = mix(paint.rgb, paint.rgb * (0.80 + 0.36 * pulse), energy);
	paint.rgb = mix(paint.rgb, vec3(1.0, 0.94, 0.82), energy * (0.13 * pulse + 0.26 * contact));
	// Keep the same hard pixel silhouette used by Foxtrot's painted actors.
	vec2 texel = TEXTURE_PIXEL_SIZE;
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
	COLOR = vec4(paint.rgb, step(0.5, paint.a));
}

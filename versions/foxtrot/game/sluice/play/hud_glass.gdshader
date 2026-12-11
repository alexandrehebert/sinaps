shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scenery : hint_screen_texture, repeat_disable, filter_linear;
uniform vec2 extent;
uniform float radius;
uniform bool stick;
uniform bool idle;
uniform vec2 grip;

void fragment() {
	vec2 p = (UV * 2.0 - 1.0) * extent;
	vec2 q = abs(p) - extent + radius;
	float edge = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	float aa = max(length(dFdx(p)) * 1.45, 0.001);
	float mask = 1.0 - smoothstep(-1.4 * aa, 0.0, edge);
	// A small, bounded blur avoids building full-screen mipmaps on mobile.
	vec2 step_uv = SCREEN_PIXEL_SIZE * 3.25;
	vec3 backdrop = vec3(0.0);
	for (int y = -2; y <= 2; y++) {
		for (int x = -2; x <= 2; x++) {
			float weight = float((3 - abs(x)) * (3 - abs(y)));
			backdrop += texture(scenery, SCREEN_UV + vec2(float(x), float(y)) * step_uv).rgb * weight;
		}
	}
	vec3 ivory = vec3(1.0, 0.89, 0.72);
	vec3 glass = mix(backdrop / 81.0, vec3(0.105, 0.056, 0.047), stick ? 0.39 : 0.54);
	glass += ivory * (0.035 - 0.035 * p.y / extent.y);
	float rim = smoothstep(-2.85 * aa, -1.15 * aa, edge);
	glass = mix(glass, ivory, rim * (stick ? 0.94 : 0.68));
	if (stick) {
		vec2 local = (p - grip) / (radius * 0.355);
		float d = length(local);
		float feather = 1.4 * aa / (radius * 0.355);
		float shadow = 1.0 - smoothstep(0.75, 1.52, length(local - vec2(0.0, 0.19)));
		glass *= 1.0 - 0.46 * shadow;
		vec3 pearl = mix(vec3(0.82, 0.61, 0.44), ivory, clamp(0.56 - local.y * 0.55, 0.0, 1.0));
		pearl += 0.14 * smoothstep(0.78, 1.0, d) * max(0.0, -local.y);
		glass = mix(glass, pearl, 1.0 - smoothstep(1.0 - feather, 1.0, d));
	}
	COLOR = vec4(glass, mask * (idle ? 0.64 : 1.0));
}

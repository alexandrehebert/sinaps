shader_type canvas_item;
render_mode unshaded;

uniform sampler2D vapor : filter_linear, repeat_enable;
uniform float seconds = 0.0;

void fragment() {
	// Work in native pixels. The feathered banks keep mist below the rock lips.
	vec2 p = floor(UV * vec2(134.0, 1498.0));
	float center = 64.0 + 7.0 * sin(p.y * 0.019) + 4.0 * sin(p.y * 0.043);
	float bank = 1.0 - smoothstep(20.0, 62.0, abs(p.x - center));
	float phase = mod(seconds, 16.0) / 16.0;
	vec2 drift = vec2(p.x / 122.0, p.y / 154.0 - phase);
	float curl = texture(vapor, vec2(p.x / 210.0, p.y / 217.0 + phase)).r;
	float folds = texture(vapor, drift + vec2(0.32 * curl, 0.17 * curl)).r;
	float wisps = texture(vapor, vec2(p.x / 66.0, p.y / 81.0 - 2.0 * phase) + 0.19 * folds).r;
	float lit = smoothstep(0.30, 0.72, folds * 0.76 + wisps * 0.24);
	vec3 tint = mix(vec3(0.23, 0.17, 0.39), vec3(0.84, 0.74, 0.96), lit);
	COLOR = vec4(tint, bank * (0.25 + 0.50 * lit));
}

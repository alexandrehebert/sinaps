shader_type canvas_item;

uniform float weights[7];
uniform vec4 base : source_color;

float glow(vec2 p) {
	return exp(-5.0 * dot(p, p));
}

void fragment() {
	vec2 p = UV * vec2(1.0, 1.2);
	// Two broad pools of light, falling back to the board color below the cards.
	vec3 left = weights[0] * vec3(0.055, 0.046, 0.030)
		+ weights[1] * vec3(0.22, 0.075, 0.035)
		+ weights[2] * vec3(0.025, 0.13, 0.09)
		+ weights[3] * vec3(0.0, 0.095, 0.16)
		+ weights[4] * vec3(0.0, 0.19, 0.18)
		+ weights[5] * vec3(0.13, 0.10, 0.25)
		+ weights[6] * vec3(0.26, 0.06, 0.02);
	vec3 right = weights[0] * vec3(0.012, 0.010, 0.006)
		+ weights[1] * vec3(0.12, 0.03, 0.16)
		+ weights[2] * vec3(0.12, 0.09, 0.015)
		+ weights[3] * vec3(0.085, 0.045, 0.17)
		+ weights[4] * vec3(0.18, 0.035, 0.12)
		+ weights[5] * vec3(0.02, 0.22, 0.28)
		+ weights[6] * vec3(0.16, 0.02, 0.08);
	vec3 sky = base.rgb + weights[0] * vec3(0.13333, 0.13725, 0.12549);
	sky += left * glow(p) + right * glow(p - vec2(1.0, 0.14));
	sky += weights[0] * vec3(0.106, 0.086, 0.060) * glow(p - vec2(0.52, 0.38));
	COLOR = vec4(sky, 1.0);
}

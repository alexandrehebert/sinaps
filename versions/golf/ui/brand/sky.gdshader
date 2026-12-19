shader_type canvas_item;

uniform vec4 weights;
uniform vec4 base : source_color;

float glow(vec2 p) {
	return exp(-5.0 * dot(p, p));
}

void fragment() {
	vec2 p = UV * vec2(1.0, 1.2);
	// Two broad pools of light, falling back to the board color below the cards.
	vec3 left = weights.x * vec3(0.055, 0.046, 0.030)
		+ weights.y * vec3(0.065, 0.085, 0.115)
		+ weights.z * vec3(0.025, 0.13, 0.09)
		+ weights.w * vec3(0.0, 0.095, 0.16);
	vec3 right = weights.x * vec3(0.012, 0.010, 0.006)
		+ weights.y * vec3(0.09, 0.07, 0.045)
		+ weights.z * vec3(0.12, 0.09, 0.015)
		+ weights.w * vec3(0.085, 0.045, 0.17);
	vec3 sky = base.rgb + weights.x * vec3(0.13333, 0.13725, 0.12549);
	sky += left * glow(p) + right * glow(p - vec2(1.0, 0.14));
	sky += weights.x * vec3(0.106, 0.086, 0.060) * glow(p - vec2(0.52, 0.38));
	COLOR = vec4(sky, 1.0);
}

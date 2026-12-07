// Follow the two curved ribbons from the painted crown out across the ice.
float vortex_crown_weight(vec2 offset, float radius, float phase) {
	if (radius <= 0.45 || radius >= 1.82) {
		return 0.0;
	}
	float sweep = -0.35 + 2.2 * (radius - 0.55) + 0.12 * sin(phase * 2.0);
	vec2 axis = vec2(cos(sweep), sin(sweep));
	float alignment = abs(dot(offset / radius, axis));
	float falloff = smoothstep(0.45, 0.78, radius) * (1.0 - smoothstep(1.12, 1.82, radius));
	return smoothstep(0.52, 0.98, alignment) * falloff;
}

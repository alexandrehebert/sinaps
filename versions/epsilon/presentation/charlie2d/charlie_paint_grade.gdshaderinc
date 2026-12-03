// Display-referred brightness of the original Twilight Forest sprite.
const vec3 PAINT_LUMA = vec3(0.2126, 0.7152, 0.0722);

vec3 grade_green_scales(vec3 pigment, float strength) {
	float value = dot(pigment, PAINT_LUMA);
	float green = smoothstep(-0.015, 0.025, pigment.g - pigment.r)
		* smoothstep(0.025, 0.11, pigment.g - pigment.b);
	// Deepen shaded scales and midtones, with a smooth roll-off into highlights.
	float weight = smoothstep(0.10, 0.27, value) * (1.0 - smoothstep(0.48, 0.76, value));
	return pigment * (1.0 - strength * green * weight / max(value, 0.001));
}

vec3 grade_cream_scutes(vec3 pigment) {
	float value = dot(pigment, PAINT_LUMA);
	float weight = smoothstep(0.32, 0.58, value) * (1.0 - smoothstep(0.68, 0.91, value));
	return pigment * (1.0 - 0.057 * weight / max(value, 0.001));
}

vec3 grade_cream_jaw(vec3 pigment, float lower_face) {
	float value = dot(pigment, PAINT_LUMA);
	// Warm, fairly neutral pigment on the lower face. The amber iris and
	// catchlights fall outside this range, as does dark mouth ink.
	float warmth = (pigment.r - pigment.g) / max(pigment.r, 0.001);
	float blue_ratio = pigment.b / max(pigment.r, 0.001);
	float cream = smoothstep(0.045, 0.095, warmth)
		* smoothstep(0.38, 0.53, blue_ratio)
		* smoothstep(0.025, 0.075, pigment.g - pigment.b);
	float weight = smoothstep(0.34, 0.59, value) * (1.0 - smoothstep(0.82, 0.95, value));
	return clamp(pigment + vec3(0.100, 0.045, -0.025) * cream * weight * lower_face,
		vec3(0.0), vec3(1.0));
}

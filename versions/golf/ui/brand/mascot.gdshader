shader_type canvas_item;

// Fade the studio backdrop into the same navy as the Web loader.
uniform vec4 backdrop : source_color;
uniform vec4 mint : source_color;
void fragment() {
	vec4 art = texture(TEXTURE, UV);
	// Shift the studio green toward the gameplay mint. Blue light and navy
	// shadows have no green excess, so their color stays unchanged.
	vec3 studio = vec3(125.0, 228.0, 177.0) / 255.0;
	float weight = max(art.g - art.b, 0.0) / (studio.g - studio.b);
	art.rgb += (mint.rgb - studio) * weight;
	float r = length((UV - vec2(0.5, 0.41)) / vec2(0.5, 0.49));
	COLOR = vec4(max(art.rgb, backdrop.rgb), 1.0 - smoothstep(0.65, 1.0, r));
}

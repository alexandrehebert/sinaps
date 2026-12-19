shader_type canvas_item;

// Fade the studio backdrop into the same navy as the Web loader.
uniform vec4 backdrop : source_color;
void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float r = length((UV - vec2(0.5, 0.41)) / vec2(0.5, 0.49));
	COLOR = vec4(max(art.rgb, backdrop.rgb), 1.0 - smoothstep(0.65, 1.0, r));
}

shader_type canvas_item;

// Preserve the studio highlights while blending the dark halo into the biome.
uniform vec4 studio_background : source_color;
uniform vec4 backdrop : source_color;
uniform vec4 snake_color : source_color;
void fragment() {
	vec4 art = texture(TEXTURE, UV);
	float halo = 1.0 - smoothstep(0.12, 0.42, max(art.g, art.r));
	vec3 studio = vec3(125.0, 228.0, 177.0) / 255.0;
	float weight = max(art.g - art.b, 0.0) / (studio.g - studio.b);
	art.rgb += (snake_color.rgb - studio) * weight;
	art.rgb += halo * (backdrop.rgb - studio_background.rgb);
	float r = length((UV - vec2(0.5, 0.41)) / vec2(0.5, 0.49));
	COLOR = vec4(max(art.rgb, backdrop.rgb), 1.0 - smoothstep(0.65, 1.0, r));
}

shader_type canvas_item;
render_mode blend_premul_alpha;

// Order matches PALETTES in landing.gd.
uniform float weights[7];
uniform vec4 default_background : source_color;
uniform vec4 default_snake : source_color;
uniform vec4 default_shade : source_color;
uniform vec4 forest_background : source_color;
uniform vec4 forest_snake : source_color;
uniform vec4 forest_shade : source_color;
uniform vec4 circuit_background : source_color;
uniform vec4 circuit_snake : source_color;

uniform vec4 reef_background : source_color;
uniform vec4 reef_snake : source_color;
uniform vec4 reef_shade : source_color;
uniform vec4 glacier_background : source_color;
uniform vec4 glacier_snake : source_color;
uniform vec4 glacier_shade : source_color;
uniform vec4 volcano_background : source_color;
uniform vec4 volcano_snake : source_color;
uniform vec4 volcano_shade : source_color;


vec3 recolor(float light, vec3 backdrop, vec3 shade, vec3 snake) {
	vec3 art = mix(backdrop, shade, 0.06 * smoothstep(0.08, 0.125, light));
	art = mix(art, shade, clamp((light - 0.125) / 0.375, 0.0, 1.0));
	art = mix(art, snake, clamp((light - 0.5) * 4.0, 0.0, 1.0));
	return max(backdrop, mix(art, vec3(1.0), clamp((light - 0.75) * 4.0, 0.0, 1.0)));
}

void fragment() {
	vec3 source = texture(TEXTURE, UV).rgb;
	float light = dot(source, vec3(0.2126, 0.7152, 0.0722));
	vec3 neutral = mix(vec3(34.,35.,32.), vec3(90.,105.,60.), smoothstep(0.11,0.43,light));
	neutral = mix(neutral, vec3(181.,203.,144.), smoothstep(0.33,0.80,light));
	neutral = mix(neutral, vec3(255.,245.,217.), smoothstep(0.78,1.02,light)) / 255.0;

	// Circuit keeps the original cyan studio rim and blue reflected light.
	vec3 studio = vec3(125.0, 228.0, 177.0) / 255.0;
	float green = max(source.g - source.b, 0.0) / (studio.g - studio.b);
	vec3 electric = max(circuit_background.rgb, source + (circuit_snake.rgb - studio) * green);

	float alpha = weights[0] * smoothstep(0.115, 0.27, light);
	vec3 art = alpha * neutral
		+ weights[1] * recolor(light, default_background.rgb, default_shade.rgb, default_snake.rgb)
		+ weights[2] * recolor(light, forest_background.rgb, forest_shade.rgb, forest_snake.rgb)
		+ weights[3] * electric
		+ weights[4] * recolor(light, reef_background.rgb, reef_shade.rgb, reef_snake.rgb)
		+ weights[5] * recolor(light, glacier_background.rgb, glacier_shade.rgb, glacier_snake.rgb)
		+ weights[6] * recolor(light, volcano_background.rgb, volcano_shade.rgb, volcano_snake.rgb);
	float r = length((UV - vec2(0.5, 0.41)) / vec2(0.5, 0.49));
	COLOR = vec4(art, alpha + 1.0 - weights[0]) * (1.0 - smoothstep(0.65, 1.0, r)) * smoothstep(0.0, 0.075, UV.y);
}

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D board : hint_screen_texture, repeat_disable, filter_linear_mipmap;

varying float lod;

void vertex() {
	lod = log2(max(1.0, 12.0 * length(MODEL_MATRIX[0].xy)));
}

void fragment() {
	// Sample a blurred mip of the board before the sharp controls are drawn.
	vec3 scene = textureLod(board, SCREEN_UV, lod).rgb;
	float edge = smoothstep(0.12, 0.55, distance(UV, vec2(0.5)));
	COLOR = vec4(mix(scene, COLOR.rgb, mix(0.94, 0.80, edge)), 1.0);
}

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform sampler2D skin_mask : filter_nearest, repeat_disable;
uniform float body_phase = 0.0;

void fragment() {
	vec4 fitted = texture(TEXTURE, UV);
	float skin = texture(skin_mask, UV).r;
	float local_x = floor(UV.x * float(textureSize(TEXTURE, 0).x)) + 0.5;
	float body_width = float(textureSize(body_image, 0).x);
	vec4 moving_skin = texture(body_image, vec2(body_phase + local_x / body_width, UV.y));
	// Only the exposed skin behind the cloth uses the body's material coordinates.
	// Keep the original silhouette, outline, head and every bandana pixel.
	fitted.rgb = mix(fitted.rgb, moving_skin.rgb, skin * step(0.6, moving_skin.a));
	COLOR = fitted;
}

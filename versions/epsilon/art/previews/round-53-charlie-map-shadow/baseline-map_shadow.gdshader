shader_type canvas_item;
render_mode unshaded;

uniform vec3 shadow_tint = vec3(0.0862745, 0.0588235, 0.1333333);
uniform float shadow_alpha = 0.46;
uniform bool textured = false;

void fragment() {
	float mask = 1.0;
	if (textured) mask = step(0.60, texture(TEXTURE, UV).a);
	COLOR = vec4(shadow_tint, shadow_alpha * mask);
}

shader_type canvas_item;
render_mode unshaded;

uniform vec4 shadow_color : source_color;

void fragment() {
	COLOR = vec4(shadow_color.rgb, texture(TEXTURE, UV).a * shadow_color.a);
}

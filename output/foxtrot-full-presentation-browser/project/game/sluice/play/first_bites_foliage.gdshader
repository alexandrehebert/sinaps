shader_type canvas_item;
render_mode unshaded;

void fragment() {
	// Both packed depth values are opaque replacements in the foliage pass.
	COLOR.a = sign(COLOR.a);
}

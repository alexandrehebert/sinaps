shader_type canvas_item;
render_mode unshaded;

// The original folds are retained. A native-pixel plum hem delineates the
// wrap against skin, where the whole-snake outer contour cannot add ink.
uniform vec4 hem_ink : source_color = vec4(0.1294118,0.0784314,0.1490196,0.84);
uniform vec2 hem_uv = vec2(0.10,0.0333333);
void fragment() {
	vec4 paint=texture(TEXTURE,UV);
	vec2 edge=min(UV,vec2(1.0)-UV);
	if (edge.x<hem_uv.x || edge.y<hem_uv.y) {
		paint.rgb=mix(paint.rgb,hem_ink.rgb,hem_ink.a);
	}
	COLOR*=paint;
}

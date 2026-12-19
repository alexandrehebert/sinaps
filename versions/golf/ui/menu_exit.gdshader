shader_type canvas_item;
render_mode unshaded;

// Ease the old lettering out of focus before the next page becomes readable.
uniform vec2 travel;
uniform float progress;

void fragment() {
	vec2 center = (UV-.5)*(1.-.04*progress)+.5 + travel*progress;
	vec2 radius = TEXTURE_PIXEL_SIZE * (3.0*progress);
	vec3 color = vec3(0.);
	for (int i = 0; i < 12; i++) {
		float angle = float(i)*2.399963;
		vec2 tap = vec2(cos(angle),sin(angle)) * sqrt(float(i)/12.);
		color += texture(TEXTURE,center+tap*radius).rgb;
	}
	COLOR = vec4(color/12.,1.-progress);
}

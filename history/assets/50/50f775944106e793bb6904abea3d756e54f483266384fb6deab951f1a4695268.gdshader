shader_type canvas_item;
render_mode unshaded;
uniform bool plain_mode = false;
uniform bool match_body = true;
uniform float native_pixel_step = 2.0;
uniform float head_scale = 0.75;
uniform vec2 skull_center = vec2(80.0);
uniform vec4 green_ramp[6];

bool skin(vec3 c) {
	return c.g > c.r * 1.015 && c.g > c.b * 1.10;
}
void fragment() {
	vec4 original = texture(TEXTURE, UV);
	vec3 pigment = original.rgb;
	if (match_body && !plain_mode) {
		// Quantize pigment on a skull-local grid, not the moving screen grid.
		// Original alpha preserves exact silhouette and existing attachment coverage.
		vec2 source_pixel = UV / TEXTURE_PIXEL_SIZE;
		float step_px = native_pixel_step / head_scale;
		vec2 center = (floor((source_pixel-skull_center)/step_px)+0.5)*step_px+skull_center;
		vec3 sum = vec3(0.0);
		float weight = 0.0;
		for (int y=-1; y<=1; y++) {
			for (int x=-1; x<=1; x++) {
				vec4 p = texture(TEXTURE,(center+vec2(float(x),float(y))*step_px/3.0)*TEXTURE_PIXEL_SIZE);
				// Avoid dragging the cream jaw or amber eye into the green crown.
				if (skin(p.rgb) && p.a>0.8) { sum+=p.rgb; weight+=1.0; }
			}
		}
		// Protect amber, cream and dark eye/mouth ink with their original pixels.
		if (skin(original.rgb) && dot(original.rgb,vec3(0.2126,0.7152,0.0722))>0.13 && weight>0.0) {
			vec3 sample_color = sum/weight;
			float value = dot(sample_color,vec3(0.2126,0.7152,0.0722));
			// The body has wider dark/light scale separation than the muted skull.
			value = clamp((value-0.38)*1.35+0.41,0.0,1.0);
			// Share body pigment, keeping the existing light/dark shape information.
			float best_error = 100.0;
			for (int i=0;i<6;i++) {
				float candidate = dot(green_ramp[i].rgb,vec3(0.2126,0.7152,0.0722));
				float difference = abs(value-candidate);
				if (difference<best_error) { best_error=difference; pigment=green_ramp[i].rgb; }
			}
		}
	}
	COLOR = vec4(plain_mode ? vec3(0.36,0.52,0.27) : pigment,original.a);
}

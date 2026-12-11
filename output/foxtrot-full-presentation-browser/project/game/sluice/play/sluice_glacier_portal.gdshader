shader_type canvas_item;
render_mode unshaded;

uniform sampler2D apertures : filter_nearest, repeat_disable;
uniform vec4 tint : source_color;
uniform float opening = 0.0;
uniform float flow = 0.0;
uniform float glint = 0.0;
uniform float contact = 0.0;

void fragment() {
	vec4 paint = COLOR;
	float aperture = texture(apertures, UV).r;
	vec2 p = floor(vec2(fract(UV.x * 2.0), UV.y) * vec2(82.0, 104.0)) / vec2(82.0, 104.0);
	// The fins stay in place. Frost grows across the mouth from the jambs.
	float center = 0.51 - 0.06 * (p.y - 0.7);
	float width = 0.035 + opening * 0.27;
	float jagged = 0.012 * sin(p.y * 123.0) + 0.008 * sin(p.y * 201.0);
	float seam = width + jagged - abs(p.x - center);
	float visible_mouth = smoothstep(-0.014, 0.012, seam) * smoothstep(0.02, 0.12, opening);
	vec3 frost = mix(vec3(0.30, 0.45, 0.61), vec3(0.57, 0.72, 0.83),
		step(0.0, p.x - center + 0.065 * sin(p.y * 13.0)));
	frost += vec3(0.12, 0.16, 0.19) * (1.0 - smoothstep(0.0, 0.027, abs(seam)))
		* sin(opening * 3.14159);

	// The painted ribbon supplies the light still. A traveling second
	// highlight speeds across it during approach and passage.
	float diagonal = p.y + p.x * 0.41 + 0.052 * sin(p.x * 6.0);
	float crest = 0.89 + 0.10 * sin(flow * 1.0 + p.x * 2.0);
	float sweep = 1.0 - smoothstep(0.012, 0.052, abs(diagonal - crest));
	float pulse = 0.86 + 0.14 * sin(flow + p.y * 7.0);
	vec3 energy = paint.rgb * pulse + tint.rgb * sweep * (0.19 + contact * 0.25);

	float shine_line = p.y + p.x * 0.46 - (0.3 + 0.68 * (0.5 + 0.5 * sin(glint)));
	float shine = (1.0 - smoothstep(0.0, 0.027, abs(shine_line))) * 0.12;
	vec3 frame = paint.rgb * (1.0 + shine);
	COLOR = vec4(mix(frame, mix(frost, energy, visible_mouth), aperture), paint.a);
}

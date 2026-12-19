shader_type canvas_item;
render_mode blend_premul_alpha;

// Order matches PALETTES in landing.gd.
uniform float weights[7];
// Translation in artwork pixels, head tilt in radians, eyelid closure.
uniform vec4 pose;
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
	const vec2 size = vec2(1448.,1086.);
	vec2 p = UV*size;
	// Keep the bottom coil planted. The neck carries the rigid head.
	float neck = 1. - smoothstep(300., 540., p.y);
	float head = neck * smoothstep(485., 740., p.x);
	p -= pose.xy * vec2(head, neck);
	vec2 pivot = vec2(860.,200.);
	vec2 arm = p-pivot;
	p += head * (vec2(arm.y,-arm.x)*sin(pose.z) + arm*(cos(pose.z)-1.));
	vec3 source = texture(TEXTURE, p/size).rgb;
	if (pose.w > 0. && p.y < 270. && p.y > 135. && p.x > 780. && p.x < 980.) {
		// Follow the tilt of each eye. Blend skin sampled above and below the eye
		// over the iris, leaving a curved lid line at the end of the blink.
		bool left_eye = p.x < 884.;
		vec2 center = left_eye ? vec2(825.,224.) : vec2(942.,184.);
		float radius = left_eye ? 31. : 25.;
		vec2 offset = p - center;
		vec2 q = vec2(.95*offset.x-.31*offset.y, .31*offset.x+.95*offset.y);
		float x = q.x / radius;
		float lid = q.y - 5.0*(1.0-x*x);
		float coverage = smoothstep(0., 3., abs(lid)-mix(40., 1.8, pose.w));
		coverage *= 1. - smoothstep(1.0,1.22,length(vec2(x,q.y/33.)));
		vec2 axis = vec2(.31,.95)*41.;
		vec2 sample_at = center + vec2(.95,-.31)*q.x;
		vec3 top = textureLod(TEXTURE,(sample_at-axis)/size,0.).rgb;
		vec3 bottom = textureLod(TEXTURE,(sample_at+axis)/size,0.).rgb;
		source = mix(source,mix(top,bottom,clamp(.5+q.y/82.,0.,1.)),coverage);
	}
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
	// Remove the studio backdrop while keeping the dark eyes opaque through blinks.
	float eye = min(distance(p,vec2(825.,224.)),distance(p,vec2(942.,184.)));
	float silhouette = max(1.-smoothstep(41.,51.,eye),smoothstep(.145,.245,light));
	COLOR = silhouette * vec4(art, alpha + 1.0 - weights[0]) * (1.0 - smoothstep(0.65, 1.0, r)) * smoothstep(0.0, 0.075, UV.y);
}

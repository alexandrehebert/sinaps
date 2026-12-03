shader_type canvas_item;
render_mode unshaded;

uniform vec2 head_anchor;
uniform bool shadows_enabled = true;
uniform sampler2D snake_image : filter_nearest, repeat_disable;

float silhouette(vec2 point, vec2 size) {
	if (any(lessThan(point, vec2(0.0))) || any(greaterThanEqual(point, size))) return 0.0;
	return step(0.6, texture(snake_image, point / size).a);
}

void fragment() {
	vec2 size = vec2(textureSize(snake_image, 0));
	vec4 snake = texture(TEXTURE, UV);
	vec2 point = floor(UV * size / 3.0) * 3.0 + vec2(1.5);
	// Height is local to the head, while the cast always points south in world space.
	float height = 1.0 - smoothstep(22.0, 64.0, distance(point, head_anchor));
	float cast = 0.0;
	for (int row = 0; row < 5; row++) {
		for (int side = -1; side <= 1; side++) {
			vec2 source = point - vec2(float(side) * 3.0, mix(3.0, 10.0, height) + float(row) * 2.0);
			float opacity = mix(0.65, 0.46, height) * (1.0 - float(row) * 0.19) * (side == 0 ? 1.0 : 0.54);
			cast = max(cast, silhouette(source, size) * opacity);
		}
	}
	float alpha = cast >= 0.73 ? 0.82 : cast >= 0.555 ? 0.65 : cast >= 0.38 ? 0.46 : cast >= 0.23 ? 0.30 : cast >= 0.08 ? 0.16 : 0.0;
	alpha *= shadows_enabled ? 1.0 : 0.0;
	float combined = snake.a + alpha * (1.0 - snake.a);
	vec3 rgb = (snake.rgb * snake.a + vec3(0.0862745, 0.0588235, 0.1333333) * alpha * (1.0 - snake.a)) / max(combined, 0.00001);
	COLOR = vec4(rgb, combined);
}

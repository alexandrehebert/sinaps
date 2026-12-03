shader_type canvas_item;
render_mode unshaded;

uniform vec2 head_anchor;
uniform bool shadows_enabled = true;
uniform vec3 shadow_tint = vec3(0.0862745, 0.0588235, 0.1333333);
uniform sampler2D snake_image : filter_nearest, repeat_disable;

float silhouette(vec2 point, vec2 board_size) {
	if (point.x < 0.0 || point.y < 0.0 || point.x >= board_size.x || point.y >= board_size.y) {
		return 0.0;
	}
	return step(0.6, texture(snake_image, point / board_size).a);
}

void fragment() {
	vec2 board_size = vec2(textureSize(snake_image, 0));
	vec4 snake = texture(TEXTURE, UV);
	vec2 point = floor(UV * board_size / 3.0) * 3.0 + vec2(1.5);
	float height = smoothstep(head_anchor.x - 56.0, head_anchor.x - 20.0, point.x);
	float offset = mix(3.0, 13.0, height);
	float cast = 0.0;
	for (int row = 0; row < 5; row++) {
		float fade = 1.0 - float(row) * 0.19;
		for (int side = -1; side <= 1; side++) {
			vec2 source = point - vec2(float(side) * 3.0, offset + float(row) * 2.0);
			float core = mix(0.65, 0.46, height);
			float shoulder = side == 0 ? 1.0 : 0.54;
			cast = max(cast, silhouette(source, board_size) * core * fade * shoulder);
		}
	}
	float alpha = 0.0;
	if (cast >= 0.73) {
		alpha = 0.82;
	} else if (cast >= 0.555) {
		alpha = 0.65;
	} else if (cast >= 0.38) {
		alpha = 0.46;
	} else if (cast >= 0.23) {
		alpha = 0.30;
	} else if (cast >= 0.08) {
		alpha = 0.16;
	}
	alpha *= shadows_enabled ? 1.0 : 0.0;
	float combined = snake.a + alpha * (1.0 - snake.a);
	vec3 rgb = (snake.rgb * snake.a + shadow_tint * alpha * (1.0 - snake.a)) / max(combined, 0.00001);
	COLOR = vec4(rgb, combined);
}

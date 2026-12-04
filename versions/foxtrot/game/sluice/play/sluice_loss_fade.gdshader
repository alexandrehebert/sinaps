shader_type canvas_item;
render_mode unshaded, blend_disabled;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform sampler2D body_distance : repeat_disable, filter_linear;
uniform vec2 view_size = vec2(1.0);
uniform vec2 mask_origin = vec2(0.0);
uniform vec2 mask_size = vec2(1.0);
uniform float fade : hint_range(0.0, 1.0) = 0.0;

vec3 pixelated(vec2 pixel, float size) {
	vec2 center = (floor(pixel / size) + 0.5) * size;
	return texture(screen_texture, center / view_size).rgb;
}

void fragment() {
	vec4 scene = texture(screen_texture, SCREEN_UV);
	vec2 pixel = SCREEN_UV * view_size;
	float distance_to_body = texture(body_distance, (pixel - mask_origin) / mask_size).r * 340.0;
	float falloff = smoothstep(32.0, 208.0, distance_to_body) * fade;
	float medium = smoothstep(68.0, 150.0, distance_to_body) * fade;
	float coarse = smoothstep(145.0, 260.0, distance_to_body) * fade;
	vec3 paint = mix(scene.rgb, pixelated(pixel, 4.0), medium);
	paint = mix(paint, pixelated(pixel, 8.0), coarse);
	float luminance = dot(paint, vec3(0.2126, 0.7152, 0.0722));
	paint = mix(paint, vec3(luminance), mix(0.68, 0.94, falloff) * fade);
	COLOR = vec4(paint * mix(1.0, 0.43, falloff), scene.a);
}

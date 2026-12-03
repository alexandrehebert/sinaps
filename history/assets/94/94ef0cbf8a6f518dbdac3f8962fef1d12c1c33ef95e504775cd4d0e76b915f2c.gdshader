shader_type canvas_item;
render_mode unshaded;

uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform sampler2D skin_mask : filter_nearest, repeat_disable;
uniform vec2 source_anchor;
uniform vec2 source_heading = vec2(1.0, 0.0);
uniform float body_length;
uniform float tail_join;
uniform float neck_compression = 1.0;
uniform float socket_across = 0.0;
uniform float source_neck_distance = 1.0;
uniform float socket_width = 30.0;
uniform float dorsal = 0.0;
uniform float profile_side = 1.0;

void fragment() {
	vec4 paint = texture(TEXTURE, UV);
	vec2 point = UV * vec2(textureSize(TEXTURE, 0)) - source_anchor;
	vec2 normal = vec2(-source_heading.y, source_heading.x);
	float source_along = dot(point, source_heading);
	float along = source_along * neck_compression;
	float across = (dot(point, normal) - socket_across * clamp(-source_along / source_neck_distance, 0.0, 1.0)) * profile_side;
	across *= mix(1.0, 30.0 / socket_width, smoothstep(0.0, 1.0, clamp(-source_along / source_neck_distance, 0.0, 1.0)));
	float row = 30.0 + across;
	row = mix(row, 16.0 + (row - 16.0) * 0.66, dorsal);
	vec2 body_uv = vec2((body_length + along - tail_join) / float(textureSize(body_image, 0).x), row / 56.0);
	vec4 skin = texture(body_image, body_uv);
	paint.rgb = mix(paint.rgb, skin.rgb, texture(skin_mask, UV).r * step(0.6, skin.a));
	COLOR = paint;
}

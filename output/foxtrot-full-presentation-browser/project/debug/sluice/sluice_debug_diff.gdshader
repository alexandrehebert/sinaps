shader_type canvas_item;
render_mode unshaded;

uniform sampler2D live_texture : filter_nearest, repeat_disable;
uniform vec2 live_origin;
uniform vec2 live_span;
uniform float gain = 3.0;

void fragment() {
	vec3 actual = texture(live_texture, live_origin + UV * live_span).rgb;
	vec3 expected = texture(TEXTURE, UV).rgb;
	vec3 delta = abs(actual - expected);
	float amount = min(1.0, gain * max(max(delta.r, delta.g), delta.b));
	COLOR = vec4(mix(vec3(0.075, 0.088, 0.105), vec3(1.0, 0.62, 0.37), amount), 1.0);
}

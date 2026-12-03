shader_type canvas_item;
render_mode unshaded;

uniform sampler2D paint : source_color, filter_nearest, repeat_disable;
uniform bool head_layer = false;
uniform int first_key;
uniform int last_key;
uniform float phase;
uniform vec2 first_shift;
uniform vec2 last_shift;

varying vec2 local_pixel;

const vec2 CELL = vec2(112.0, 104.0);
const vec2 ORIGIN = vec2(-44.0, -8.0);
const vec2 ATLAS = vec2(784.0, 160.0);

void vertex() {
	local_pixel = VERTEX;
}

vec4 head_paint(int key, vec2 shift) {
	vec2 pixel = local_pixel + shift - ORIGIN;
	if (any(lessThan(pixel, vec2(0.0))) || any(greaterThanEqual(pixel, CELL))) {
		return vec4(0.0);
	}
	return texture(paint, (pixel + vec2(float(key) * CELL.x, 0.0)) / ATLAS);
}

vec3 belly_paint(int key, vec2 uv) {
	vec2 pixel = clamp(uv * ATLAS, vec2(0.0), vec2(494.99, 7.99));
	return texture(paint, (pixel + vec2(0.0, CELL.y + float(key) * 8.0)) / ATLAS).rgb;
}

void fragment() {
	if (head_layer) {
		vec4 first = head_paint(first_key, first_shift);
		vec4 last = head_paint(last_key, last_shift);
		if (mix(first.a, last.a, phase) <= 0.5) {
			discard;
		}
		vec3 rgb = mix(first.rgb, last.rgb, phase);
		if (first.a <= 0.5) {
			rgb = last.rgb;
		} else if (last.a <= 0.5) {
			rgb = first.rgb;
		}
		COLOR = vec4(rgb, 1.0);
	} else {
		COLOR = vec4(mix(belly_paint(first_key, UV), belly_paint(last_key, UV), phase), 1.0);
	}
}

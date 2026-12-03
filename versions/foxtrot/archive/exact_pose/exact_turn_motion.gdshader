shader_type canvas_item;
render_mode unshaded;

uniform sampler2D exact_floor : source_color, filter_nearest, repeat_disable;
uniform vec2 floor_slot;
uniform sampler2D before_body : source_color, filter_nearest, repeat_disable;
uniform sampler2D after_body : source_color, filter_nearest, repeat_disable;
uniform sampler2D before_head : source_color, filter_nearest, repeat_disable;
uniform sampler2D after_head : source_color, filter_nearest, repeat_disable;
uniform vec2 before_pins[17];
uniform vec2 after_pins[17];
uniform float phase = 0.0;

const float EDGE = 495.0;

vec2 flow_at(vec2 pixel, int first, int last, vec2 translation) {
	vec2 offset = vec2(0.0);
	float sum = 0.0;
	for (int i = first; i < last; i++) {
		vec2 travel = after_pins[i] - before_pins[i];
		vec2 anchor = before_pins[i] + travel * phase;
		vec2 d = pixel - anchor;
		float radius = dot(d, d) + 10.0;
		float weight = 1.0 / (radius * radius);
		offset += (travel - translation) * weight;
		sum += weight;
	}
	return translation + offset / max(sum, 0.0000000001);
}

vec4 paint_at(sampler2D paint, vec2 pixel) {
	vec2 uv = pixel / EDGE;
	if (min(uv.x, uv.y) < 0.0 || max(uv.x, uv.y) > 1.0) {
		return vec4(0.0);
	}
	return texture(paint, uv);
}

vec4 match_paint(vec4 before, vec4 after, float weight) {
	// Keep the bitmap silhouette solid. Blending across two distinct alpha
	// edges can leave a second, translucent head or bandana beside the first.
	if (before.a != after.a) {
		return weight < 0.5 ? before : after;
	}
	return mix(before, after, weight);
}

void fragment() {
	vec2 pixel = UV * EDGE;
	vec2 body_flow = flow_at(pixel, 0, 10, vec2(0.0));
	vec2 translation = after_pins[10] - before_pins[10];
	vec2 head_flow = flow_at(pixel, 9, 17, translation);
	float blend_weight = smoothstep(0.16, 0.84, phase);
	vec4 body = match_paint(
		paint_at(before_body, pixel - body_flow * phase),
		paint_at(after_body, pixel + body_flow * (1.0 - phase)), blend_weight);
	vec4 head = match_paint(
		paint_at(before_head, pixel - head_flow * phase),
		paint_at(after_head, pixel + head_flow * (1.0 - phase)), blend_weight);
	vec3 floor_color = texture(TEXTURE, UV).rgb;
	if (pixel.x < 48.0 && pixel.y > 430.0) {
		floor_color = texture(exact_floor, (UV + floor_slot) / vec2(3.0, 2.0)).rgb;
	}
	COLOR = vec4(mix(mix(floor_color, body.rgb, body.a), head.rgb, head.a), 1.0);
}

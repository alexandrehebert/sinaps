shader_type canvas_item;
render_mode unshaded;

uniform vec2 extent;
uniform float radius;
uniform bool stick;
uniform bool idle;
uniform vec2 grip;

void fragment() {
	vec2 p = floor((UV * 2.0 - 1.0) * extent);
	vec2 q = abs(p) - extent + radius;
	float edge = length(max(q, vec2(0.0))) + min(max(q.x, q.y), 0.0) - radius;
	if (edge >= 0.0) {
		discard;
	}
	vec4 fill = vec4(0.23, 0.11, 0.12, stick ? 0.49 : 0.87);
	if (edge >= -2.0) {
		fill = vec4(0.92, 0.73, 0.53, idle ? 0.65 : 0.91);
	}
	if (stick && distance(p, grip) <= radius * 0.33) {
		fill = vec4(0.96, 0.72, 0.50, idle ? 0.68 : 0.92);
	}
	COLOR = fill;
}

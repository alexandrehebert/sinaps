shader_type canvas_item;
uniform float seconds = 0.0;
uniform sampler2D stream : source_color, repeat_enable, filter_nearest;
uniform sampler2D painted_flow : filter_nearest, repeat_disable;
// The bank profile only controls depth shading.
uniform sampler2D banks : filter_linear, repeat_disable;
uniform vec2 channel_range;
uniform vec2 stone_center;
uniform vec2 stone_radius;
uniform vec2 landing;
varying vec2 local;

void vertex() {
	local = VERTEX;
}

float wake(vec2 p, float t) {
	vec2 q = (p - stone_center) / stone_radius;
	float rim = abs(length(q) - 1.03);
	float bow = (1.0 - smoothstep(0.045, 0.13, rim)) * smoothstep(-0.05, 0.55, -q.y);
	float d = max(0.0, q.y);
	float side = sign(q.x);
	float edge = 1.01 + 0.15 * sin(d * 2.1 + side * 0.6) - 0.12 * d;
	float trail = 1.0 - smoothstep(0.035, 0.12, abs(abs(q.x) - edge));
	float breaks = smoothstep(-0.55, 0.58, sin(d * 4.3 - t * 3.2 + side * 1.7));
	return max(bow * 0.57, trail * breaks * smoothstep(-0.18, 0.25, q.y)
		* (1.0 - smoothstep(0.5, 3.3 + 0.45 * side, d)));
}

void fragment() {
	vec2 p = floor(local);
	float row = clamp((p.y - channel_range.x) / channel_range.y, 0.0, 1.0);
	vec3 section = texture(banks, vec2((row * 255.0 + 0.5) / 256.0, 0.5)).rgb;
	section.xy = section.xy * vec2(512.0, 255.0) - vec2(256.0, 0.0);
	float u = clamp((p.x - section.x) / max(1.0, section.y), 0.0, 1.0);
	float mid = 1.0 - abs(2.0 * u - 1.0);
	vec3 bed = texture(stream, (p + vec2(85.0, 0.0)) / vec2(170.0, 256.0)).rgb;
	vec3 water = mix(vec3(0.014, 0.19, 0.225), bed * 1.23, 0.48)
		* mix(0.69, 1.04, smoothstep(0.02, 0.68, mid));
	// Sample the exact row used by the painted bed, including its repeated tiles.
	float row_in_tile = mod(p.y, 256.0);
	vec3 trace = texture(painted_flow, vec2((row_in_tile + 0.5) / 256.0, 0.5)).rgb;
	float along = floor(p.y / 256.0) + dot(trace.gb, vec2(65280.0, 255.0)) / 65535.0;
	float lateral = p.x + 85.0 - round(trace.r * 255.0);
	// Pigment supplies the shape of the reflections. A travelling pool of light
	// reveals those brush marks in order, including the near-horizontal turns.
	float pigment = smoothstep(0.14, 0.43, bed.g);
	float crest = 1.0 - smoothstep(1.0, 10.5, abs(lateral));
	float shoulder = 1.0 - smoothstep(1.0, 15.0, abs(lateral - 7.0));
	float broad = 0.5 + 0.5 * cos(6.283185 * (along * 5.0 - seconds * 0.48));
	float tip = pow(0.5 + 0.5 * cos(6.283185 * (along * 9.0 - seconds * 0.864 + 0.19)), 4.0);
	float light = pigment * (crest * broad * broad * 0.65 + shoulder * tip * 0.36);
	vec2 pool = p - landing;
	float outwash = exp(-abs(pool.x) / 22.0) * (1.0 - smoothstep(0.0, 58.0, pool.y))
		* smoothstep(-5.0, 1.0, pool.y);
	vec3 reflected = mix(water, bed * 1.32 + vec3(0.12, 0.19, 0.16),
		clamp(light * (1.05 + outwash * 0.32), 0.0, 1.0));
	// Let a few pixels of the soil show through the shallow edge.
	float depth_from_bank = max(0.0, min(p.x - section.x, section.x + section.y - p.x));
	float depth_opacity = mix(0.58, 1.0, smoothstep(0.0, 4.5, depth_from_bank));
	// Broken reflections pick up the lips of protruding stones.
	float rim = 1.0 - smoothstep(0.7, 2.1, abs(depth_from_bank - 2.6));
	float glint = smoothstep(0.37, 0.84, sin(p.y * 0.12 + p.x * 0.075 + sin(seconds * 1.5) * 0.25));
	reflected = mix(reflected, vec3(0.30, 0.56, 0.53), rim * glint * 0.45);
	COLOR = vec4(mix(reflected, vec3(0.52, 0.77, 0.75), wake(p, seconds) * 0.76), depth_opacity);
}

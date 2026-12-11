shader_type canvas_item;
render_mode unshaded;
uniform float seconds = 0.0;
uniform float reach = 2.0;
uniform float fixed_from = 0.78;
uniform float phase = 0.0;
uniform vec4 region;
varying float displacement;
varying vec2 local;
varying vec4 tint;
const float PAD = 11.0;
void vertex() {
	tint = COLOR;
	float wave = seconds * 2.25 - phase;
	float gust = pow(max(0.0, cos(seconds * 0.95 - phase * 0.68 - 0.5)), 6.0);
	displacement = seconds < 0.0 ? 0.0 : reach * (0.53 * sin(wave) + 0.18 * sin(wave * 1.73) + 0.82 * gust);
	local = UV / TEXTURE_PIXEL_SIZE - region.xy;
	float pad = (step(region.z * 0.5, local.x) * 2.0 - 1.0) * PAD;
	VERTEX.x += pad;
	local.x += pad;
}
void fragment() {
	float flex = 1.0 - smoothstep(0.14, fixed_from, local.y / region.w);
	vec2 p = floor(local - vec2(round(displacement * flex),0.0));
	if (p.x < 0.0 || p.x >= region.z || p.y < 0.0 || p.y >= region.w) discard;
	COLOR = texture(TEXTURE, (region.xy + p + 0.5) * TEXTURE_PIXEL_SIZE) * tint;
}

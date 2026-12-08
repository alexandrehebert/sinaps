shader_type canvas_item;
render_mode unshaded;

uniform float wind_time = 0.0;
instance uniform float wind_phase = 0.0;

const float PADDING = 4.0;
varying vec4 sprite_tint;

void vertex() {
	sprite_tint = COLOR;
	VERTEX.x += (UV.x * 2.0 - 1.0) * PADDING;
}

void fragment() {
	float width = 1.0 / TEXTURE_PIXEL_SIZE.x;
	float flex = 1.0 - smoothstep(0.0, 0.81, UV.y);
	float breeze = 0.72 * sin(wind_time * 1.6 + wind_phase);
	breeze += 0.28 * sin(wind_time * 2.7 + wind_phase * 1.4);
	float bend = round(PADDING * flex * flex * breeze);
	float x = (UV.x * (width + PADDING * 2.0) - PADDING - bend) / width;
	if (x < 0.0 || x >= 1.0) {
		discard;
	}
	COLOR = sprite_tint * texture(TEXTURE, vec2(x, UV.y));
}

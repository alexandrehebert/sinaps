shader_type canvas_item;
render_mode unshaded;

void fragment() {
    vec4 paint = texture(TEXTURE, UV);
    float edge = max(max(texture(TEXTURE, UV + vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a,
            texture(TEXTURE, UV - vec2(TEXTURE_PIXEL_SIZE.x, 0.0)).a),
            max(texture(TEXTURE, UV + vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a,
            texture(TEXTURE, UV - vec2(0.0, TEXTURE_PIXEL_SIZE.y)).a));
    COLOR = paint.a > 0.5 ? paint : vec4(0.06, 0.125, 0.15, edge);
}

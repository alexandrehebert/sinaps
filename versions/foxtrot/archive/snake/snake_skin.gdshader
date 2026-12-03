shader_type canvas_item;
render_mode unshaded;

uniform sampler2D scale_paint : source_color, filter_nearest, repeat_enable;

varying vec2 belly_width;

void vertex() {
    belly_width = COLOR.rg;
}

void fragment() {
    vec2 atlas_size = vec2(textureSize(scale_paint, 0));
    float side = (UV.y - 0.5) * 2.0;
    float visible_belly = side < 0.0 ? belly_width.x : belly_width.y;
    float green_edge = 1.0 - visible_belly;
    float texel_y;
    float shade = 1.0;
    if (abs(side) > green_edge && visible_belly > 0.025) {
        float across_scutes = (abs(side) - green_edge) / visible_belly;
        texel_y = 13.0 + floor(clamp(across_scutes, 0.0, 0.99) * (atlas_size.y - 13.0));
    } else {
        texel_y = floor(clamp(abs(side + 0.08), 0.0, 0.99) * 13.0);
        if (abs(side) > 0.88) {
            shade = 0.84;
        }
    }
    vec2 paint_uv = (vec2(floor(UV.x), texel_y) + vec2(0.5)) / atlas_size;
    COLOR = vec4(texture(scale_paint, paint_uv).rgb * shade, 1.0);
}

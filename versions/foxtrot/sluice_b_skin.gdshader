shader_type canvas_item;
render_mode unshaded;

uniform sampler2D body_paint : source_color, filter_nearest, repeat_enable;
varying vec2 belly_width;

void vertex() {
    belly_width = COLOR.rg;
}

void fragment() {
    vec2 atlas_size = vec2(textureSize(body_paint, 0));
    float dorsal_rows = atlas_size.y - 2.0;
    float side = UV.y * 2.0 - 1.0;
    float visible_belly = side < 0.0 ? belly_width.x : belly_width.y;
    float green_edge = 1.0 - visible_belly;
    float texel_y;
    if (abs(side) > green_edge && visible_belly > 0.025) {
        float scute = (abs(side) - green_edge) / visible_belly;
        texel_y = dorsal_rows + floor(clamp(scute, 0.0, 0.99) * 2.0);
    } else {
        // Keep the center of the painted diamonds on the spine through turns.
        float crown = (side / green_edge + 1.0) * 0.5;
        texel_y = floor(clamp(crown, 0.0, 0.99) * dorsal_rows);
    }
    vec2 uv = (vec2(floor(UV.x), texel_y) + 0.5) / atlas_size;
    COLOR = vec4(texture(body_paint, uv).rgb, 1.0);
}

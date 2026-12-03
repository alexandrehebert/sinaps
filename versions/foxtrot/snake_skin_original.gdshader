shader_type canvas_item;
render_mode unshaded;

varying vec3 strip_material;

void vertex() {
    // Width of the cream bands at each edge, plus the actual half width.
    strip_material = COLOR.rgb;
}

void fragment() {
    float width = max(2.0, strip_material.b * 9.0);
    float cross_px = floor((UV.y - 0.5) * (width * 2.0));
    float edge_px = (UV.y - 0.5) * 2.0;
    float arclength_px = floor(UV.x);
    float near_width = edge_px < 0.0 ? strip_material.r : strip_material.g;
    float cream_limit = 1.0 - near_width;
    bool cream = abs(edge_px) > cream_limit && near_width > 0.025;
    vec3 pixel;
    if (cream) {
        float scute = mod(arclength_px, 6.0);
        pixel = vec3(0.74, 0.59, 0.41);
        if (abs(edge_px) < cream_limit + near_width * 0.68) {
            pixel = scute < 1.0 ? vec3(0.73, 0.55, 0.37) : vec3(0.91, 0.77, 0.55);
        }
        if (scute > 1.0 && scute < 5.0 && abs(edge_px) < cream_limit + near_width * 0.29) {
            pixel = vec3(0.96, 0.83, 0.62);
        }
    } else {
        float row_wave = floor(sin(arclength_px * 0.16) + 0.5);
        float row = floor((cross_px + row_wave) / 4.0);
        float local_y = mod(cross_px + row_wave, 4.0);
        float stagger = mod(row, 2.0) * 3.0 + floor(sin(row * 2.1) + 0.5);
        float local_x = mod(arclength_px + stagger, 6.0);
        float tile = floor((arclength_px + stagger) / 6.0);
        float tile_seed = mod(tile * tile + row * 3.0 + tile, 11.0);
        float arc = abs(edge_px + (strip_material.g - strip_material.r) * 0.7);
        pixel = vec3(0.18, 0.43, 0.36);
        if (arc > 0.65) {
            pixel = vec3(0.15, 0.34, 0.31);
        }
        float cluster = abs(local_x - 2.5) + abs(local_y - 1.0) * 1.25;
        if (cluster < 3.75) {
            pixel += vec3(0.06, 0.12, 0.075);
        }
        if (cluster < 1.75 && arc < 0.76) {
            pixel += tile_seed < 6.0 ? vec3(0.17, 0.14, 0.035) : vec3(0.08, 0.12, 0.075);
        }
        if (local_y == 0.0 && local_x > 1.0 && local_x < 4.0 && arc < 0.62 && tile_seed < 6.0) {
            pixel = tile_seed < 3.0 ? vec3(0.67, 0.79, 0.47) : vec3(0.48, 0.70, 0.48);
        }
    }
    COLOR = vec4(pixel, 1.0);
}

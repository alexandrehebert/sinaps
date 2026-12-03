shader_type canvas_item;
render_mode unshaded;

varying vec3 strip_material;

void vertex() {
    strip_material = COLOR.rgb;
}

void fragment() {
    float edge = UV.y * 2.0 - 1.0;
    float belly_width = edge < 0.0 ? strip_material.r : strip_material.g;
    float rim = abs(edge);
    float length_pixel = floor(-UV.x);
    float cross_pixel = floor(edge * max(1.0, strip_material.b * 9.0));
    vec3 paint = vec3(0.27, 0.45, 0.13);
    if (rim > 0.70) {
        paint = vec3(0.18, 0.32, 0.11);
    } else if (rim > 0.41) {
        paint = vec3(0.22, 0.40, 0.13);
    }
    float band = mod(length_pixel + 5.0, 14.0);
    float diamond = abs(band - 6.0) + abs(cross_pixel) * 1.25;
    if (diamond < 5.6) {
        paint = diamond < 3.0 ? vec3(0.72, 0.65, 0.21) : vec3(0.53, 0.53, 0.15);
        if (cross_pixel == -1.0 && band > 3.0 && band < 7.0) {
            paint = vec3(0.78, 0.70, 0.25);
        }
    } else if (rim < 0.7 && mod(length_pixel + cross_pixel * 3.0, 7.0) < 1.0) {
        paint += vec3(0.06, 0.07, 0.02);
    }
    if (rim > 1.0 - belly_width && belly_width > 0.05) {
        float joint = step(1.0, mod(length_pixel, 5.0));
        paint = mix(vec3(0.69, 0.66, 0.49), vec3(0.95, 0.92, 0.79), joint);
    }
    COLOR = vec4(paint, 1.0);
}

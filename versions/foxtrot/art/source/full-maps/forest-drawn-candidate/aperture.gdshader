shader_type canvas_item;
uniform sampler2D aperture : filter_nearest, repeat_disable;
uniform vec2 aperture_size;
uniform vec2 piece_size;
uniform vec2 local_origin;
uniform float displacement = 0.0;
void fragment() {
    vec2 p = (local_origin + UV * piece_size + vec2(displacement, 0.0)) / aperture_size;
    if (any(lessThan(p, vec2(0.0))) || any(greaterThanEqual(p, vec2(1.0)))) discard;
    COLOR.a *= texture(aperture, p).a;
}

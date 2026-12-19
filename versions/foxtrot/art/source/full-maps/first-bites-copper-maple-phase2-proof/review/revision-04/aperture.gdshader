shader_type canvas_item;
uniform sampler2D opening_mask : filter_nearest, repeat_disable;
uniform vec2 opening_size;
uniform vec2 part_size;
uniform vec2 relative_origin;
uniform float travel = 0.0;
void fragment() {
    vec2 at = (UV * part_size + relative_origin + vec2(travel, 0.0)) / opening_size;
    if (any(lessThan(at, vec2(0.0))) || any(greaterThanEqual(at, vec2(1.0)))) discard;
    COLOR.a *= texture(opening_mask, at).a;
}

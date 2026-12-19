shader_type canvas_item;
uniform float clock = 0.0;
uniform float amplitude = 2.0;
void vertex() {
    VERTEX.x += (UV.x * 2.0 - 1.0) * 4.0;
}
void fragment() {
    float w = 1.0 / TEXTURE_PIXEL_SIZE.x;
    float bend = round(amplitude * (1.0-smoothstep(0.0,0.76,UV.y)) * sin(clock));
    float x = (UV.x*(w+8.0)-4.0-bend)/w;
    if (x<0.0 || x>=1.0) discard;
    COLOR = texture(TEXTURE,vec2(x,UV.y));
}

shader_type canvas_item;
uniform float offset_px=0.0;
void fragment(){
    float aperture=texture(TEXTURE,UV).a;
    vec2 src=UV-vec2(offset_px*TEXTURE_PIXEL_SIZE.x,0.0);
    if(src.x<0.0||src.x>=1.0) discard;
    COLOR=texture(TEXTURE,src);
    COLOR.a*=aperture;
}

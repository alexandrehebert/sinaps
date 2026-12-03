shader_type canvas_item;
render_mode unshaded;
void fragment(){
 vec4 source=texture(TEXTURE,UV);
 bool skin=source.g>source.r*1.015 && source.g>source.b*1.10;
 float luma=dot(source.rgb,vec3(0.2126,0.7152,0.0722));
 bool protect=source.a>0.85 && (!skin || luma<=0.13);
 COLOR=vec4(1.0,0.0,0.0,protect?1.0:0.0);
}

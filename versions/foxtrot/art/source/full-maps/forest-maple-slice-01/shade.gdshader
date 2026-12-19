shader_type canvas_item;
uniform bool woodland=false;
uniform vec2 radii=vec2(1.0);
varying vec2 local_pixel;
void vertex(){ local_pixel=VERTEX; }
void fragment(){
    float a=0.0;
    if(woodland){
        float f=clamp((187.0-local_pixel.y)/48.0,0.0,1.0);
        a=.90*f*f*(3.0-2.0*f);
        COLOR=vec4(.188,.078,.078,a);
    }else{
        float r=length(local_pixel/radii);
        a=.34*(1.0-smoothstep(.29,1.0,r));
        COLOR=vec4(.157,.051,.035,a);
    }
}

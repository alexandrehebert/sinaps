shader_type spatial;
render_mode unshaded, specular_disabled;

// Original painted pixels supply scale shapes, highlights and belly scutes.
// UV.x stays tail-relative on the body and head-relative on the fixed skull.
uniform bool plain_mode = false;
uniform float head_start = 6.0;
uniform float head_length = 1.333333;
uniform float head_view_side = 1.0;
uniform sampler2D body_paint : source_color, filter_nearest, repeat_disable;
uniform sampler2D head_paint : source_color, filter_nearest, repeat_disable;
uniform sampler2D head_bounds : filter_nearest, repeat_disable;
uniform float body_width = 249.0;
uniform vec4 head_rect = vec4(51.0,54.0,64.0,43.0);

vec3 body_color(float along, float v) {
 float x = mod(along * 48.0 + 16.0, body_width);
 // Lift the authored ventral scutes onto the visible lower flank. The
 // dorsal seam samples the same row on both sides of the cylindrical wrap.
 float arc = acos(clamp(1.0-2.0*v,-1.0,1.0))/6.283185307;
 float row = arc<0.16 ? mix(20.0,35.0,arc/0.16) : mix(36.0,40.0,clamp((arc-0.16)/0.34,0.0,1.0));
 return texture(body_paint,vec2((x+0.5)/body_width,row/56.0)).rgb;
}

void fragment() {
 float v = 0.5 - 0.5*cos(UV.y*6.283185307);
 float head_u = UV.x-head_start;
 vec3 paint = body_color(UV.x,v);
 if(head_u >= 0.0){
  float x = clamp(head_u/head_length,0.0,1.0);
  vec2 bounds = texture(head_bounds,vec2(x,0.5)).rg;
  float arc = acos(clamp(1.0-2.0*v,-1.0,1.0))/6.283185307;
  float inset = min(8.0,(bounds.y-bounds.x)*float(textureSize(head_paint,0).y)*0.25);
  float crown_y = bounds.x+inset/float(textureSize(head_paint,0).y);
  // Invert the fixed-camera profile projection rather than stretching
  // the eye and muzzle down an arbitrary angular ramp.
  float projected = (-0.33*0.5105*cos(UV.y*6.283185307)+0.46*0.8599*abs(sin(UV.y*6.283185307)))/0.430;
  float y = mix(bounds.x,bounds.y,clamp(0.5+0.5*projected,0.0,1.0));
  vec2 size = vec2(textureSize(head_paint,0));
  vec2 sample_uv = vec2(head_rect.x+x*(head_rect.z-1.0)+0.5,y*size.y+0.5)/size;
  vec4 skull = texture(head_paint,sample_uv);
  vec3 color = skull.a>0.5 ? skull.rgb : body_color(UV.x,v);
  // The source is a one-eye profile painting, not a symmetric UV atlas.
  // Continue the painted crown over the away-facing side rather than
  // duplicating a second profile eye above the crown. This is continuous
  // camera-relative illustration projection, not a frame/heading switch.
  float far_side = smoothstep(0.05,0.25,-sin(UV.y*6.283185307)*head_view_side);
  float crown_profile = mix(0.08,0.36,clamp(-sin(UV.y*6.283185307)*head_view_side,0.0,1.0));
  float crown_row = mix(bounds.x,bounds.y,crown_profile);
  vec3 crown = texture(head_paint,vec2(sample_uv.x,crown_row+0.5/size.y)).rgb;
  color = mix(color,crown,far_side);
  paint = mix(paint,color,smoothstep(0.0,0.13,head_u));
 }
 ALBEDO = plain_mode ? vec3(0.40,0.47,0.34) : paint;
 ROUGHNESS=1.0;
}

shader_type canvas_item;
render_mode unshaded;

uniform sampler2D mask_image : filter_nearest, repeat_disable;
uniform vec3 shadow_tint = vec3(0.0862745,0.0588235,0.1333333);
uniform float contact_opacity = 0.82;
uniform float cast_opacity = 0.65;
uniform float shadow_pixel = 3.0;
uniform float shadow_levels[6] = {0.0,0.16,0.30,0.46,0.65,0.82};
uniform vec2 head_floor_center;
uniform float head_lift = 6.0;

vec2 coverage(vec2 p) {
	if (p.x<0.0 || p.y<0.0 || p.x>1.0 || p.y>1.0) return vec2(0.0);
	return texture(mask_image,p).rg;
}

float floor_alpha(vec2 uv, vec2 pixel) {
	vec2 center=coverage(uv);
	// Tight, one-pixel contact supports the grounded body. Its red mask fades
	// out along the actual elevated neck instead of casting a second black neck.
	float contact=center.r*0.5;
	contact+=(coverage(uv+vec2(pixel.x,0.0)).r+coverage(uv-vec2(pixel.x,0.0)).r
		+coverage(uv+vec2(0.0,pixel.y)).r+coverage(uv-vec2(0.0,pixel.y)).r)*0.125;
	float near_head=1.0-smoothstep(18.0,45.0,distance(uv/pixel,head_floor_center));
	float radius=1.25+near_head*(0.65+clamp(head_lift,0.0,12.0)*0.08);
	vec2 step_px=pixel*radius;
	float cast=center.g*4.0;
	cast+=(coverage(uv+vec2(step_px.x,0.0)).g+coverage(uv-vec2(step_px.x,0.0)).g
		+coverage(uv+vec2(0.0,step_px.y)).g+coverage(uv-vec2(0.0,step_px.y)).g)*2.0;
	cast+=coverage(uv+step_px).g+coverage(uv-step_px).g
		+coverage(uv+vec2(step_px.x,-step_px.y)).g+coverage(uv+vec2(-step_px.x,step_px.y)).g;
	cast/=16.0;
	// Contact and cast are alternatives in one bounded floor field. Neither
	// head/body overlaps nor the penumbra taps can accumulate extra opacity.
	return clamp(max(contact*contact_opacity,cast*cast_opacity),0.0,contact_opacity);
}

void fragment() {
	vec2 pixel=TEXTURE_PIXEL_SIZE;
	vec2 block=floor(UV/pixel/shadow_pixel)*shadow_pixel;
	float strongest=0.0;
	float total=0.0;
	// Same 3x3 coverage/strongest blend and palette thresholds as ArenaRaster.
	for (int y=0;y<3;y++) {
		for (int x=0;x<3;x++) {
			float a=floor_alpha((block+vec2(float(x),float(y))+0.5)*pixel,pixel);
			total+=a;
			strongest=max(strongest,a);
		}
	}
	float strength=mix(total/9.0,strongest,0.24);
	float alpha=0.0;
	for (int i=1;i<6;i++) {
		if (strength>=(shadow_levels[i]+shadow_levels[i-1])*0.5) alpha=shadow_levels[i];
	}
	COLOR=vec4(shadow_tint,alpha);
}

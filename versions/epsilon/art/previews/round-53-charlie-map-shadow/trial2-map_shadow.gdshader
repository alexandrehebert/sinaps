shader_type canvas_item;
render_mode unshaded;

uniform vec3 shadow_tint = vec3(0.0862745,0.0588235,0.1333333);
uniform float contact_opacity = 0.32;
uniform float cast_opacity = 0.23;
uniform vec2 head_floor_center;
uniform float head_lift = 6.0;

vec2 coverage(sampler2D mask_image, vec2 p) {
	if (p.x<0.0 || p.y<0.0 || p.x>1.0 || p.y>1.0) return vec2(0.0);
	return texture(mask_image,p).rg;
}

void fragment() {
	vec2 pixel=TEXTURE_PIXEL_SIZE;
	vec2 center=coverage(TEXTURE,UV);
	// Tight, one-pixel contact supports the grounded body. Its red mask fades
	// out along the actual elevated neck instead of casting a second black neck.
	float contact=center.r*0.5;
	contact+=(coverage(TEXTURE,UV+vec2(pixel.x,0.0)).r+coverage(TEXTURE,UV-vec2(pixel.x,0.0)).r
		+coverage(TEXTURE,UV+vec2(0.0,pixel.y)).r+coverage(TEXTURE,UV-vec2(0.0,pixel.y)).r)*0.125;
	float near_head=1.0-smoothstep(18.0,45.0,distance(UV/pixel,head_floor_center));
	float radius=1.25+near_head*(0.65+clamp(head_lift,0.0,12.0)*0.08);
	vec2 step_px=pixel*radius;
	float cast=center.g*4.0;
	cast+=(coverage(TEXTURE,UV+vec2(step_px.x,0.0)).g+coverage(TEXTURE,UV-vec2(step_px.x,0.0)).g
		+coverage(TEXTURE,UV+vec2(0.0,step_px.y)).g+coverage(TEXTURE,UV-vec2(0.0,step_px.y)).g)*2.0;
	cast+=coverage(TEXTURE,UV+step_px).g+coverage(TEXTURE,UV-step_px).g
		+coverage(TEXTURE,UV+vec2(step_px.x,-step_px.y)).g+coverage(TEXTURE,UV+vec2(-step_px.x,step_px.y)).g;
	cast/=16.0;
	// Contact and cast are alternatives in one bounded floor field. Neither
	// head/body overlaps nor the penumbra taps can accumulate extra opacity.
	float alpha=clamp(max(contact*contact_opacity,cast*cast_opacity),0.0,contact_opacity);
	COLOR=vec4(shadow_tint,alpha);
}

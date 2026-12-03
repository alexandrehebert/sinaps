shader_type canvas_item;
render_mode unshaded;

#include "res://presentation/charlie2d/charlie_paint_grade.gdshaderinc"

uniform bool plain_mode = false;
uniform bool paint_grade_enabled = true;
uniform bool seamless_join = true;
uniform int join_section_count = 0;
uniform vec4 join_sections[34];

float cross2(vec2 a, vec2 b) { return a.x*b.y-a.y*b.x; }
bool in_triangle(vec2 p, vec2 a, vec2 b, vec2 c) {
	float area = cross2(b-a,c-a);
	if (abs(area)<0.00001) return false;
	float u = cross2(b-p,c-p)/area;
	float v = cross2(c-p,a-p)/area;
	return u>=0.0 && v>=0.0 && u+v<=1.0;
}
float body_overlap(vec2 point) {
	float coverage=0.0;
	for (int i=1;i<34;i++) {
		if(i>=join_section_count) break;
		vec4 a=join_sections[i-1];
		vec4 b=join_sections[i];
		if(in_triangle(point,a.xy,b.xy,a.zw) || in_triangle(point,a.zw,b.xy,b.zw)) {
			vec2 center=(a.xy+a.zw+b.xy+b.zw)*0.25;
			vec2 normal=normalize(a.zw+b.zw-a.xy-b.xy);
			float half_width=length(a.zw+b.zw-a.xy-b.xy)*0.25;
			coverage=max(coverage,smoothstep(0.0,1.0,half_width-abs(dot(point-center,normal))));
		}
	}
	return coverage;
}
uniform vec3 view_green_gain = vec3(1.0);
// The original artwork is the default. The rejected block/posterized material
// remains in its immutable history; this optional tint never changes sampling.
uniform bool match_body = false;
uniform bool cohesion_enabled = true;
uniform sampler2D body_image : filter_nearest, repeat_enable;
uniform float body_length_px = 144.0;
uniform float body_half_width = 13.0;
uniform float body_repeat_px = 48.0;
uniform float body_tint_strength : hint_range(0.0, 0.2) = 0.12;
// Retained for callers of the preceding study. No UV quantization is applied.
uniform float native_pixel_step = 0.0;
uniform float head_scale = 0.75;
uniform vec2 skull_center = vec2(80.0);
uniform vec4 green_ramp[6];
// Subpixel crown-only elasticity. Original alpha and facial features stay fixed.
uniform bool organic_enabled = true;
uniform float turn_flex = 0.0;
uniform float organic_phase = 0.0;
uniform vec2 head_forward = vec2(1.0,0.0);
uniform vec2 skull_half_size = vec2(32.0,22.0);

bool skin(vec3 c) {
	return c.g > c.r * 1.015 && c.g > c.b * 1.10;
}

vec3 continuous_body_tint(vec3 pigment) {
	float value = dot(pigment, vec3(0.2126, 0.7152, 0.0722));
	vec3 target = green_ramp[0].rgb;
	for (int i = 0; i < 5; i++) {
		float low = dot(green_ramp[i].rgb, vec3(0.2126, 0.7152, 0.0722));
		float high = dot(green_ramp[i + 1].rgb, vec3(0.2126, 0.7152, 0.0722));
		float weight = clamp((value - low) / max(high - low, 0.0001), 0.0, 1.0);
		if (value >= low) {
			target = mix(green_ramp[i].rgb, green_ramp[i + 1].rgb, weight);
		}
	}
	return mix(pigment, target, clamp(body_tint_strength, 0.0, 0.2));
}

void fragment() {
	// The original nearest-filtered texel anchors the exposed silhouette/face.
	// A bounded crown-only offset adds elasticity without changing the face.
	// Only the covered posterior outline is removed at the end of this shader.
	vec4 original = texture(TEXTURE, UV);
	vec3 pigment = original.rgb;
	if (organic_enabled && !plain_mode && skin(original.rgb)
			&& dot(original.rgb,vec3(0.2126,0.7152,0.0722))>0.13) {
		vec2 p = UV / TEXTURE_PIXEL_SIZE;
		vec2 relative = (p-skull_center)/max(skull_half_size,vec2(1.0));
		float crown = (1.0-smoothstep(-0.65,0.20,relative.y))
			*(1.0-smoothstep(0.55,0.95,abs(relative.x)));
		float along = clamp(dot(p-skull_center,head_forward)/max(skull_half_size.x,skull_half_size.y),-1.0,1.0);
		// Subtle crown elasticity, driven solely by travelled distance.
		float elastic = turn_flex * (0.85+0.15*sin(organic_phase)) + 0.15*sin(organic_phase);
		vec2 shifted_uv = UV+head_forward*along*crown*elastic*0.60*TEXTURE_PIXEL_SIZE;
		vec4 shifted = texture(TEXTURE,shifted_uv);
		if (shifted.a>0.85 && skin(shifted.rgb)
				&& dot(shifted.rgb,vec3(0.2126,0.7152,0.0722))>0.13) pigment=shifted.rgb;
	}
	// Continuous per-view green correction toward the gameplay head paint.
	// No palette snapping, alpha change or recoloring of eyes/jaw/dark ink.
	if (!plain_mode && skin(original.rgb)
			&& dot(original.rgb,vec3(0.2126,0.7152,0.0722))>0.13) {
		pigment=clamp(pigment*view_green_gain,vec3(0.0),vec3(1.0));
	}
	// Carry the adjacent body scales into a small feathered rear-skull region.
	// Alpha, amber eyes, cream jaw and dark facial ink remain original.
	if (cohesion_enabled && !plain_mode && skin(original.rgb)
			&& dot(original.rgb,vec3(0.2126,0.7152,0.0722))>0.13) {
		vec2 point = (UV/TEXTURE_PIXEL_SIZE-skull_center)*head_scale;
		vec2 normal = vec2(-head_forward.y,head_forward.x);
		float forward = dot(point,head_forward);
		float lateral = dot(point,normal);
		float half_axis = max(abs(head_forward.x)*skull_half_size.x+abs(head_forward.y)*skull_half_size.y,1.0)*head_scale;
		float rear = 1.0-smoothstep(-half_axis*0.85,-half_axis*0.25,forward);
		float across = clamp(0.5+lateral/(body_half_width*2.0),0.0,1.0);
		float source_u = fract((body_length_px+forward)/body_repeat_px);
		vec3 body_pigment = texture(body_image,vec2(source_u,(4.5+across*19.0)/28.0)).rgb;
		pigment = mix(pigment,body_pigment,rear*0.65);
	}
	if (match_body && !plain_mode && skin(original.rgb)
			&& dot(original.rgb, vec3(0.2126, 0.7152, 0.0722)) > 0.13) {
		// Only an optional weak continuous green tint; amber/cream/ink stay source.
		pigment = continuous_body_tint(pigment);
	}
	if (paint_grade_enabled && !plain_mode) {
		float face_y = (UV.y / TEXTURE_PIXEL_SIZE.y - skull_center.y) / max(skull_half_size.y, 1.0);
		pigment = grade_green_scales(pigment, 0.086);
		pigment = grade_cream_jaw(pigment, smoothstep(-0.02, 0.20, face_y));
	}
	float alpha=original.a;
	if (seamless_join && !plain_mode) {
		vec2 point=(UV/TEXTURE_PIXEL_SIZE-skull_center)*head_scale;
		float half_axis=max(dot(abs(head_forward),skull_half_size),1.0)*head_scale;
		float posterior=1.0-smoothstep(-half_axis*0.80,-half_axis*0.12,dot(point,head_forward));
		// Reveal the real underlying ribbon, including its cream edge. Remove
		// only an internal posterior outline; outside the mesh alpha is original.
		if (posterior>0.0 && original.a>0.0) alpha*=1.0-posterior*body_overlap(point);
	}
	COLOR = vec4(plain_mode ? vec3(0.36, 0.52, 0.27) : pigment,alpha);
}

shader_type canvas_item;

uniform float weights[7];
uniform vec4 base : source_color;

// Six square sets in landing.gd palette order, excluding the neutral tint.
uniform sampler2D worlds : source_color, filter_linear;
uniform int home_world;
uniform bool side_by_side;
uniform bool show_mascot;
uniform vec2 anchor;
uniform vec2 extent;

float pool(vec2 uv, vec2 center, vec2 radius) {
	vec2 d = (uv-center)/radius;
	return exp(-dot(d,d));
}

vec3 stage_color(int index, vec2 uv) {
	vec2 cell = vec2(float(index % 3),float(index / 3));
	// Inset the sample to keep adjacent illustrations out of the edges.
	return texture(worlds,(cell+clamp(uv,.009,.991))/vec2(3.,2.)).rgb;
}

vec3 scenery(vec2 uv) {
	vec3 color = vec3(0.);
	if (weights[0] > 0.) {
		// The initial sage palette previews the next campaign without selecting it.
		vec3 scene = stage_color(home_world,uv);
		float light = dot(scene,vec3(.2126,.7152,.0722));
		color = weights[0]*mix(light*vec3(.93,1.05,.78),scene,.22);
	}
	// Reuse the tab slide weights, including interrupted transitions.
	for (int i=0; i<6; i++) {
		if (weights[i+1] > 0.) {
			color += weights[i+1]*stage_color(i,uv);
		}
	}
	return color;
}

void fragment() {
	vec3 left = weights[0] * vec3(0.055, 0.046, 0.030)
		+ weights[1] * vec3(0.22, 0.075, 0.035)
		+ weights[2] * vec3(0.025, 0.13, 0.09)
		+ weights[3] * vec3(0.0, 0.095, 0.16)
		+ weights[4] * vec3(0.0, 0.19, 0.18)
		+ weights[5] * vec3(0.13, 0.10, 0.25)
		+ weights[6] * vec3(0.26, 0.06, 0.02);
	vec3 right = weights[0] * vec3(0.012, 0.010, 0.006)
		+ weights[1] * vec3(0.12, 0.03, 0.16)
		+ weights[2] * vec3(0.12, 0.09, 0.015)
		+ weights[3] * vec3(0.085, 0.045, 0.17)
		+ weights[4] * vec3(0.18, 0.035, 0.12)
		+ weights[5] * vec3(0.02, 0.22, 0.28)
		+ weights[6] * vec3(0.16, 0.02, 0.08);
	// Shape the key light and grounding shadow around the scaled mascot.
	vec2 local = (UV-anchor)/extent;
	float key = pool(local,vec2(-.10,-.31),vec2(.48,.53));
	float ambient = pool(local,vec2(-.06,-.07),vec2(.73,.68));
	float floor_light = float(show_mascot) * pool(local,vec2(0.,.182),vec2(.46,.052));
	float shadow = float(show_mascot) * pool(local,vec2(0.,.18),vec2(.30,.021));
	vec3 neutral = vec3(.047,.063,.056) + vec3(.075,.088,.060)*ambient
		+ vec3(.16,.18,.10)*key + vec3(.08,.091,.045)*floor_light;
	vec3 tinted = base.rgb*(.78+.22*ambient)+left*(.72*key+.32*ambient)+right*(.26*ambient+.24*floor_light);
	vec3 sky = (weights[0]*neutral+tinted)*(1.-.49*shadow);
	if (show_mascot) {
		// The plinth sits 85% down each illustration. Align it with the lower coil.
		float floor_y = anchor.y + .17*extent.y;
		float width = side_by_side ? 2.09*anchor.x : 1.;
		vec2 uv = vec2(.5+(UV.x-anchor.x)/max(.01,width),.85*UV.y/max(.01,floor_y));
		float opacity = .92*(1.-smoothstep(.85,.997,uv.y));
		if (side_by_side) {
			opacity *= 1.-smoothstep(.40,.555,UV.x);
		}
		if (opacity > 0.) {
			float depth = 1.-.35*pool(local,vec2(0.,-.1),vec2(.33,.31));
			sky = mix(sky,scenery(uv)*depth*(1.-.83*shadow),opacity);
		}
	}
	sky += .021*(fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))-.5);
	COLOR = vec4(sky, 1.0);
}

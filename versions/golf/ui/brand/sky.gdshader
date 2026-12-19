shader_type canvas_item;

uniform float weights[7];
uniform vec4 base : source_color;

// Six square sets in landing.gd palette order, excluding the neutral tint.
uniform sampler2D worlds : source_color, filter_linear;
uniform int home_world;
uniform bool side_by_side;
uniform bool portrait;
uniform bool show_mascot;
uniform vec2 anchor;
uniform vec2 extent;
// Home clock and fade-in strength. Both are zero with reduced motion.
uniform vec2 idle;

float pool(vec2 uv, vec2 center, vec2 radius) {
	vec2 d = (uv-center)/radius;
	return exp(-dot(d,d));
}

vec3 sample_world(int index, vec2 uv) {
	vec2 cell = vec2(float(index % 3),float(index / 3));
	// Inset the sample to keep adjacent illustrations out of the edges.
	return texture(worlds,(cell+clamp(uv,.009,.991))/vec2(3.,2.)).rgb;
}

// Keep motion in each illustration's coordinates, above the stone platform.
vec3 stage_color(int index, vec2 uv) {
	float t = idle.x;
	float amount = idle.y*(1.-smoothstep(.76,.84,uv.y));
	if (amount <= 0.) {
		return sample_world(index,uv);
	}
	vec2 p = uv;
	float x = uv.x;
	float y = uv.y;
	if (index == 1) {
		// Fireflies move in the gap between the trunks.
		float gap = smoothstep(.16,.21,x)*(1.-smoothstep(.78,.83,x))
			*smoothstep(.26,.32,y)*(1.-smoothstep(.46,.51,y));
		p += amount*gap*vec2(.009*sin(t+19.*y),.014*sin(.83*t+24.*x));
	} else if (index == 3) {
		// A passing current bends the tips of the kelp above the coral.
		float tips = smoothstep(.15,.23,y)*(1.-smoothstep(.35,.47,y));
		p.x += amount*tips*.009*sin(1.3*t+10.*y+5.*x);
	} else if (index == 4) {
		// Limit the moving aurora to the sky above the mountain silhouettes.
		float sky = smoothstep(.16,.24,x)*(1.-smoothstep(.92,.98,x))
			*(1.-smoothstep(.22,.31,y));
		p.y += amount*sky*.016*sin(.65*t+10.*x);
	}
	vec3 c = sample_world(index,p);
	vec3 light;
	if (index == 0) {
		float stars = (1.-smoothstep(.19,.23,y))*smoothstep(.22,.64,c.r);
		float sun = pool(uv,vec2(.55,.48),vec2(.25,.13));
		light = c*stars*(.42*sin(1.7*t+42.*x+17.*y)-.15)
			+ vec3(.09,.052,.025)*sun*sin(.72*t);
	} else if (index == 1) {
		float gold = smoothstep(.56,.93,c.r);
		float beam = pool(uv,vec2(.63-.49*y+.035*sin(t*.55),.22),vec2(.085,.29));
		light = c*gold*.24*sin(2.*t+20.*x)+vec3(.09,.087,.033)*beam;
	} else if (index == 2) {
		// Send a pulse down the cyan traces without lighting the buildings.
		float wire = smoothstep(.3,.72,c.g-c.r);
		float pulse = pow(.5+.5*cos(17.*y+4.*x-2.7*t),6.);
		light = wire*(vec3(.55,.31,.22)*pulse-.16*c);
	} else if (index == 3) {
		float rays = sin(29.*(x-.5)/(y+.45)+1.4*t+sin(7.*x-t));
		light = c*(.13*rays+.08*sin(48.*y+1.6*t))*exp(-3.2*y);
	} else if (index == 4) {
		float green = smoothstep(.10,.43,c.g-c.r)*(1.-smoothstep(.22,.32,y));
		float ice = smoothstep(.4,.8,c.b)*smoothstep(.32,.44,y);
		light = c*(green*.24*sin(.85*t+12.*x)+ice*.12*sin(16.*x+7.*y-t));
	} else {
		float lava = smoothstep(.48,.86,c.r-c.b);
		float flow = sin(38.*y-3.1*t+3.*sin(12.*x));
		float vent = pool(uv,vec2(.735,.19),vec2(.115,.09));
		light = vec3(.11,.18,.045)*lava*flow+vec3(.14,.07,.012)*vent*sin(2.4*t);
	}
	return c + amount*light;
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
	vec2 drift = idle.y*vec2(.065*sin(idle.x*.31),.035*sin(idle.x*.47));
	float key = pool(local-drift,vec2(-.10,-.31),vec2(.48,.53));
	float ambient = pool(local+drift*.5,vec2(-.06,-.07),vec2(.73,.68));
	float floor_light = float(show_mascot) * pool(local,vec2(0.,.182),vec2(.46,.052));
	float shadow = float(show_mascot) * pool(local,vec2(0.,.18),vec2(.30,.021));
	vec3 neutral = vec3(.047,.063,.056) + vec3(.075,.088,.060)*ambient
		+ vec3(.16,.18,.10)*key + vec3(.08,.091,.045)*floor_light;
	vec3 tinted = base.rgb*(.78+.22*ambient)+left*(.72*key+.32*ambient)+right*(.26*ambient+.24*floor_light);
	vec3 sky = (weights[0]*neutral+tinted)*(1.-.49*shadow);
	if (show_mascot) {
		// The plinth sits 85% down each illustration. Align it with the lower coil.
		float floor_y = anchor.y + .17*extent.y;
		// Preserve square pixels. In portrait, cover the width including
		// the atlas inset, cropping excess sky above the plinth.
		vec2 size = (floor_y/.85)*vec2(extent.x/extent.y,1.);
		float center = anchor.x;
		if (side_by_side) {
			center = min(anchor.x,max(.218,size.x*.48));
			size *= max(1.,2.08*center/size.x);
		} else if (portrait) {
			size *= max(1.,1.04/size.x);
		}
		vec2 uv = vec2(.5,.85)+(UV-vec2(center,floor_y))/size;
		// Follow the plinth's arc below the coil. Only inset layouts
		// need a lateral fade where the illustration meets the sky.
		float rim = length(vec2(.8*(uv.x-.5),uv.y));
		float opacity = .92*(1.-smoothstep(.85,.997,rim));
		if (side_by_side) {
			// Frame the controls with the far edge of the same landscape.
			float right = .98-(1.-UV.x)/size.x;
			float fade = smoothstep(.34,.62,UV.x);
			float opening = smoothstep(.7,.86,uv.y) + 1.-smoothstep(.12,.29,uv.y);
			opacity *= (1.-fade)*(1.-smoothstep(.60,.80,uv.x-.17*opening));
			float edge = smoothstep(.64,.99,right)*smoothstep(.80,1.,UV.x);
			if (edge > 0.) {
				sky = mix(sky,scenery(vec2(right,uv.y)),.68*edge*(1.-smoothstep(.78,.97,uv.y)));
			}
		} else if (!portrait) {
			float side = length(vec2(uv.x-.5,.44*(uv.y-.46)));
			opacity *= 1.-smoothstep(.40,.49,side);
		}
		if (opacity > 0.) {
			float depth = 1.-.35*pool(local,vec2(0.,-.1),vec2(.33,.31));
			sky = mix(sky,scenery(uv)*depth*(1.-.83*shadow),opacity);
		}
	}
	sky += .021*(fract(52.982*fract(dot(FRAGCOORD.xy,vec2(.06711056,.00583715))))-.5);
	COLOR = vec4(sky, 1.0);
}

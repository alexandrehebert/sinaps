shader_type canvas_item;
render_mode unshaded;

uniform vec2 origin;
uniform vec2 play_y;
uniform float unit;
uniform vec2 cells;
uniform vec3 ground : source_color;
uniform vec3 grid : source_color;
uniform vec3 rim : source_color;
uniform vec3 ink : source_color;
uniform sampler2D walls : source_color, filter_linear_mipmap, repeat_disable;
uniform bool has_walls;

void fragment() {
	// All geometry uses the same cell coordinates as the playable board.
	vec2 p = (FRAGCOORD.xy - origin) / unit;
	vec2 edge = abs(p - cells * .5) - cells * .5;
	float d = max(edge.x, edge.y);
	float outside = length(max(edge, vec2(0.)));
	float shade = smoothstep(.22, .96, length((UV - .5) * vec2(1.62, 1.)));
	float fog = smoothstep(-.1, 5.4, outside);
	vec3 color = mix(ground, ink, clamp(.12*shade + .29*smoothstep(-.012,.025,d) + .64*fog, 0., 1.));

	// Keep the level title and footer clear of the decorative maze.
	// The camera may pan horizontally on phones. Fade relative to the HUD,
	// independently of how far the playfield extends past the screen.
	float clearance = min(FRAGCOORD.y-play_y.x, play_y.y-FRAGCOORD.y);
	float ui = 1. - smoothstep(-.63, .28, clearance/unit);
	float quiet = 1. - ui * (.86 - .32*smoothstep(.15,.48,abs(UV.x-.5)));
	float point = 1. - smoothstep(.021, .036, length(fract(p + .5) - .5));
	color = mix(color, grid, point * (1.-fog*.79) * quiet);
	if (has_walls) {
		vec2 padding = vec2(6.);
		vec4 wall = texture(walls, (p + padding) / (cells + 2.*padding));
		float opacity = mix(.47, 0., smoothstep(0., 5.35, outside)) * quiet;
		color = mix(color, wall.rgb, wall.a * mix(1., opacity, smoothstep(-.02,.02,d)));
	}
	// The hairline, ticks and corners mark the exact collision boundary.
	float corner = 1. - smoothstep(.32,.33,abs(edge.x-edge.y));
	float guide = 1. - smoothstep(.002,max(.016,1.1/unit),abs(d));
	color = mix(color, rim, guide*.72);
	color = mix(color, mix(rim,vec3(1.),.24), corner*(1.-smoothstep(.022,.035,abs(d))));
	float tick = 1. - smoothstep(.005,.014,abs(fract((edge.x>edge.y?p.y:p.x)+.5)-.5));
	color = mix(color,rim,tick*(1.-smoothstep(.04,.06,abs(d)))*.8);
	// Dim anything clipped by the follow camera so the header stays legible.
	color = mix(color, ink, ui * .62);
	color *= 1.-.4*smoothstep(.31,.55,abs(UV.y-.5));
	COLOR = vec4(color,1.);
}

shader_type spatial;
render_mode diffuse_lambert, specular_disabled;

// UV.x is material distance in 48 px cell units, independent of mesh length.
// UV.y wraps from dorsal (0/1), through flank (.25), to belly (.5).
uniform bool plain_mode = false;
uniform bool head_surface = false;
// Root updates this to the current visible body length (cell units). The
// skull's UV phase is then independent of a growth hold at the tail.
uniform float head_start = 6.0;
uniform vec4 skin_tint : source_color = vec4(0.34, 0.41, 0.29, 1.0);

float plate_hash(vec2 cell) {
	return fract(sin(dot(cell, vec2(127.1, 311.7))) * 43758.5453);
}

vec3 scale_paint(float along, float around, float density) {
	float rows = 10.0;
	vec2 grid = vec2(along * density, around * rows);
	vec2 base = floor(grid);
	float nearest = 100.0;
	float second = 100.0;
	vec2 cell = vec2(0.0);
	vec2 p = vec2(0.0);
	// Staggered shield cells use their nearest shared edge, avoiding the old
	// black rectangular grid. Even row count makes the dorsal wrap periodic.
	for (int iy = -1; iy <= 1; iy++) {
		float row = base.y + float(iy);
		float stagger = mod(row, 2.0) * 0.5;
		float column = floor(grid.x - stagger);
		for (int ix = -1; ix <= 1; ix++) {
			vec2 id = vec2(column + float(ix), mod(row, rows));
			// Small deterministic offsets break the tiled honeycomb while keeping
			// the wrap and tail/head material coordinates exactly repeatable.
			vec2 jitter = vec2(plate_hash(id), plate_hash(id + vec2(41.0, 17.0))) - 0.5;
			vec2 candidate = vec2(column + float(ix) + stagger + 0.5, row + 0.5) + jitter * 0.16;
			vec2 offset = grid - candidate;
			float distance = length(offset * vec2(1.0, 0.92));
			if (distance < nearest) {
				second = nearest;
				nearest = distance;
				p = offset * 2.0;
				cell = vec2(column + float(ix), mod(row, rows));
			} else {
				second = min(second, distance);
			}
		}
	}
	float outline = 1.0 - smoothstep(0.012, 0.065, second - nearest);
	float variation = plate_hash(cell) - 0.5;
	// Broad patches span several scales, rather than coloring every cell as
	// an isolated bead. The angular functions close at the dorsal UV seam.
	float patch = 0.5 + 0.5 * sin(along * 1.75 + sin(around * 6.2831853) * 1.15);
	float cool = 0.5 + 0.5 * cos(along * 1.12 - around * 6.2831853);
	vec3 green = skin_tint.rgb * (1.0 + variation * 0.07);
	green *= mix(vec3(0.96, 0.99, 0.96), vec3(1.04, 1.04, 0.96), patch);
	green = mix(green, green * vec3(0.87, 1.01, 1.17), cool * 0.30);
	float dome = 1.0 - smoothstep(0.10, 0.78, nearest);
	vec3 plate = green * (0.98 + dome * 0.07);
	// Only selected edges carry a stronger mark; the remaining scale joins
	// are quiet enough to merge into painted groups at the native game size.
	float edge_weight = mix(0.16, 0.32, plate_hash(cell + vec2(9.0, 3.0)));
	plate = mix(plate, green * vec3(0.67, 0.73, 0.73), outline * edge_weight);
	float rim = (1.0 - smoothstep(0.10, 0.30, abs(p.y + 0.43)))
		* (1.0 - smoothstep(0.45, 0.90, abs(p.x)));
	plate += vec3(0.007, 0.010, 0.007) * rim * (1.0 - outline);

	// Ventral plates are broad transverse scutes rather than dorsal scales.
	float belly = smoothstep(0.32, 0.37, around)
		* (1.0 - smoothstep(0.63, 0.68, around));
	float scute = abs(fract(along * 6.0) * 2.0 - 1.0);
	float scute_edge = smoothstep(0.80, 0.96, scute);
	vec3 cream = mix(vec3(0.72, 0.66, 0.48), vec3(0.51, 0.47, 0.34), scute_edge * 0.27);
	cream *= 0.96 + 0.04 * sin(around * 3.14159265);
	return mix(plate, cream, belly);
}

void fragment() {
	float around = fract(UV.y);
	float head_u = UV.x - head_start;
	vec3 paint;
	// The collar spans relative distance -.32..-.08. Keep the existing body
	// phase untouched behind -.28, and finish the transition beneath its front
	// edge. Bare mode exposes a short soft anatomical shoulder transition.
	if (head_u <= -0.28) {
		paint = scale_paint(UV.x, around, head_surface ? 2.8 : 4.6);
	} else if (head_u >= -0.08) {
		paint = scale_paint(head_u, around, 2.8);
	} else {
		vec3 body = scale_paint(UV.x, around, head_surface ? 2.8 : 4.6);
		vec3 skull = scale_paint(head_u, around, 2.8);
		paint = mix(body, skull, smoothstep(-0.28, -0.08, head_u));
	}
	ALBEDO = plain_mode ? vec3(0.40, 0.47, 0.34) : paint;
	ROUGHNESS = 1.0;
}

void light() {
	// Quantized diffuse light keeps the volume readable without a plastic shine.
	float facing = max(dot(NORMAL, LIGHT), 0.0);
	float band = 0.28 + 0.24 * smoothstep(0.18, 0.24, facing)
		+ 0.28 * smoothstep(0.50, 0.56, facing) + 0.20 * smoothstep(0.80, 0.86, facing);
	DIFFUSE_LIGHT += ALBEDO * LIGHT_COLOR * ATTENUATION * band / 3.14159265;
}

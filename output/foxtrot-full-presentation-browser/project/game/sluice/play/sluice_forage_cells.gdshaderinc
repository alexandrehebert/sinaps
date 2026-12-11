uniform vec4 forage_portal_centers = vec4(-10000.0);
uniform float forage_portal_half_cell = 0.0;

bool inside_forage_portal(vec2 point) {
	vec2 blue = point - forage_portal_centers.xy;
	vec2 amber = point - forage_portal_centers.zw;
	vec2 lo = vec2(-forage_portal_half_cell);
	vec2 hi = vec2(forage_portal_half_cell);
	return (all(greaterThanEqual(blue, lo)) && all(lessThan(blue, hi)))
		|| (all(greaterThanEqual(amber, lo)) && all(lessThan(amber, hi)));
}

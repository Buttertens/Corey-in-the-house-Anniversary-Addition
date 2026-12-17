shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 hull_dark : source_color = vec3(0.045, 0.042, 0.065);
uniform vec3 hull_trim : source_color = vec3(0.11, 0.095, 0.14);
uniform vec3 window_warm : source_color = vec3(1.0, 0.58, 0.18);
uniform vec3 window_cool : source_color = vec3(0.28, 0.62, 1.0);
uniform float window_density = 10.0;
uniform float storm_mix : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 74.7);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 grid = UV * vec2(window_density, window_density * 2.4);
	vec2 cell = floor(grid);
	vec2 f = fract(grid);

	// Structural rib bands every few rows
	float rib = step(0.92, fract(UV.y * 6.0));

	// Window panes
	float wx = step(0.28, f.x) * step(f.x, 0.72);
	float wy = step(0.22, f.y) * step(f.y, 0.78);
	float pane = wx * wy * (1.0 - rib);

	float rnd = hash21(cell);
	float lit = step(0.76, rnd);
	float flicker = 0.75 + 0.25 * sin(TIME * (2.0 + rnd * 5.0) + rnd * 20.0);

	vec3 win_col = mix(window_warm, window_cool, step(0.55, hash21(cell + 19.3)) * 0.5 + storm_mix * 0.5);
	float height_grad = clamp(UV.y, 0.0, 1.0);

	ALBEDO = mix(hull_dark * (0.55 + 0.45 * height_grad), hull_trim, rib);
	ROUGHNESS = mix(0.72, 0.12, pane);
	METALLIC = mix(0.25, 0.85, rib);
	EMISSION = win_col * pane * lit * flicker * (1.35 + storm_mix * 0.75);
}

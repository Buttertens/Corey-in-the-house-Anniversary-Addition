shader_type spatial;
render_mode unshaded, cull_disabled;

float hash(float n) { return fract(sin(n) * 43758.5453); }
float hash2(vec2 p) { return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	vec3 sky = mix(vec3(0.09, 0.1, 0.22), vec3(0.01, 0.02, 0.07), uv.y);
	vec2 sp = floor(uv * vec2(220.0, 120.0));
	float star = step(0.994, hash2(sp)) * (0.5 + 0.5 * sin(TIME * 2.0 + sp.x * 3.0)) * smoothstep(0.35, 0.8, uv.y);
	sky += vec3(star);
	float cols = 70.0;
	float cx = floor(uv.x * cols);
	float h = 0.10 + 0.28 * pow(hash(cx * 3.7), 1.4);
	float tower_hw = 0.028 * (1.0 - uv.y / 0.82);
	float burj = step(abs(uv.x - 0.74), max(tower_hw, 0.0)) * step(uv.y, 0.82);
	float mask = max(step(uv.y, h), burj);
	vec3 col = sky;
	if (mask > 0.5) {
		col = vec3(0.015, 0.02, 0.04);
		vec2 wcell = floor(vec2(uv.x * cols * 3.0, uv.y * 90.0));
		float lit = step(0.62, hash2(wcell + cx)) * step(0.4, fract(uv.x * cols * 3.0)) * step(0.35, fract(uv.y * 90.0));
		float twinkle = 0.75 + 0.25 * sin(TIME * 0.8 + wcell.x);
		col += mix(vec3(1.0, 0.8, 0.4), vec3(0.6, 0.8, 1.0), hash2(wcell)) * lit * 0.9 * twinkle;
		col += vec3(1.0, 0.8, 0.45) * burj * 0.25 * step(0.5, fract(uv.y * 40.0));
	}
	col += vec3(0.25, 0.15, 0.3) * smoothstep(0.35, 0.0, uv.y) * 0.5;
	ALBEDO = col;
}

shader_type spatial;
render_mode unshaded;

float hash(float n) { return fract(sin(n) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	float row = floor(uv.y * 2.0);
	float speed = row < 0.5 ? 2.2 : -3.1;
	float x = uv.x * 46.0 + TIME * speed;
	float cell = floor(x);
	vec2 f = vec2(fract(x), fract(uv.y * 2.0));
	float up = step(0.45, hash(cell + row * 17.0));
	vec2 gp = floor(vec2(f.x * 4.0, f.y * 5.0));
	float glyph = step(0.12, f.x) * step(f.x, 0.88) * step(0.18, f.y) * step(f.y, 0.82) * step(0.38, hash(cell * 3.7 + gp.x * 7.0 + gp.y * 13.0));
	vec3 col = mix(vec3(1.0, 0.2, 0.2), vec3(0.2, 1.0, 0.45), up);
	ALBEDO = vec3(0.005, 0.01, 0.02) + col * glyph * 1.8;
}

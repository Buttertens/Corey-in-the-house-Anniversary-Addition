shader_type spatial;
render_mode unshaded;

uniform float seed = 0.0;
uniform vec3 up_col = vec3(0.1, 1.0, 0.4);
uniform vec3 down_col = vec3(1.0, 0.2, 0.2);

float hash(float n) { return fract(sin(n) * 43758.5453); }

void fragment() {
	vec2 uv = UV;
	float t = TIME * 0.7 + seed * 10.0;
	vec3 c = vec3(0.01, 0.04, 0.03);
	c += vec3(0.0, 0.1, 0.05) * (step(0.96, fract(uv.x * 14.0)) + step(0.96, fract(uv.y * 8.0)));
	float y = 0.58 + 0.16 * sin(uv.x * 9.0 + t) + 0.08 * sin(uv.x * 23.0 - t * 1.7 + seed * 6.0);
	c += up_col * smoothstep(0.03, 0.0, abs(uv.y - y));
	float cx = floor(uv.x * 18.0 + t * 1.5);
	float cy = 0.18 + 0.12 * hash(cx + seed * 31.0);
	float body = step(abs(uv.y - 0.2), cy * 0.5) * step(0.12, fract(uv.x * 18.0 + t * 1.5)) * step(fract(uv.x * 18.0 + t * 1.5), 0.88);
	c += mix(down_col, up_col, step(0.5, hash(cx + seed * 7.0))) * body * 0.9 * step(uv.y, 0.4);
	c *= 0.82 + 0.18 * sin(uv.y * 220.0);
	ALBEDO = c * 1.6;
}

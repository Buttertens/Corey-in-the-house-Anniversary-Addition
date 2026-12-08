shader_type spatial;
render_mode cull_disabled, depth_draw_never;

float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float blur(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}

void fragment() {
	float n = blur(vec2(UV.x * 9.0, UV.y * 2.2 - TIME * 3.4)) * 0.6 + blur(vec2(UV.x * 22.0, UV.y * 5.0 - TIME * 5.0)) * 0.4;
	float edge = smoothstep(0.0, 0.16, min(UV.x, 1.0 - UV.x) + (n - 0.5) * 0.14);
	ALBEDO = mix(vec3(0.09, 0.17, 0.05), vec3(0.55, 0.66, 0.4), smoothstep(0.52, 0.85, n + UV.y * 0.15));
	ALPHA = edge * (0.55 + n * 0.45) * smoothstep(0.0, 0.06, UV.y);
	ROUGHNESS = 0.12;
	SPECULAR = 0.7;
}
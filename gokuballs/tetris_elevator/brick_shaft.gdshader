shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 brick_color_a : source_color = vec3(0.32, 0.11, 0.08);
uniform vec3 brick_color_b : source_color = vec3(0.18, 0.06, 0.05);
uniform vec3 mortar_color : source_color = vec3(0.08, 0.075, 0.085);
uniform float brick_scale = 3.5;
uniform float scroll_offset = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV * vec2(brick_scale * 2.5, brick_scale * 9.0);
	uv.y += scroll_offset * 0.65;
	float row = floor(uv.y);
	uv.x += step(1.0, mod(row, 2.0)) * 0.5;
	vec2 cell = floor(uv);
	vec2 f = fract(uv);

	float h = hash21(cell);
	vec2 mortar_w = vec2(0.04, 0.08);
	float mask_x = smoothstep(mortar_w.x, mortar_w.x + 0.02, f.x) * smoothstep(mortar_w.x, mortar_w.x + 0.02, 1.0 - f.x);
	float mask_y = smoothstep(mortar_w.y, mortar_w.y + 0.02, f.y) * smoothstep(mortar_w.y, mortar_w.y + 0.02, 1.0 - f.y);
	float brick_mask = mask_x * mask_y;

	vec3 b_col = mix(brick_color_a, brick_color_b, h);
	float grain = hash21(floor(uv * 24.0)) * 0.06;
	b_col = max(vec3(0.02), b_col - grain);

	ALBEDO = mix(mortar_color, b_col, brick_mask);
	ROUGHNESS = mix(0.95, 0.72 + h * 0.18, brick_mask);
	METALLIC = 0.04;
}

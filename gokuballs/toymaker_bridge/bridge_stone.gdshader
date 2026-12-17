shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 stone_dark : source_color = vec3(0.055, 0.05, 0.075);
uniform vec3 stone_light : source_color = vec3(0.12, 0.105, 0.15);
uniform float wetness : hint_range(0.0, 1.0) = 0.0;
uniform float tile_scale = 8.5;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV * vec2(tile_scale, tile_scale * 4.8);
	vec2 cell = floor(uv);
	vec2 f = fract(uv);
	float h = hash21(cell);

	float edge = smoothstep(0.03, 0.06, f.x) * smoothstep(0.03, 0.06, 1.0 - f.x)
	           * smoothstep(0.03, 0.06, f.y) * smoothstep(0.03, 0.06, 1.0 - f.y);

	vec3 col = mix(stone_dark, stone_light, h);
	col = mix(col * 0.45, col, edge);

	float puddle = smoothstep(0.4, 0.74, hash21(cell * 0.7 + vec2(3.1, 7.2))) * wetness;
	float ripple = sin(length(f - 0.5) * 38.0 - TIME * 9.5 + h * 6.28) * 0.5 + 0.5;
	ripple *= puddle * 0.2;

	ALBEDO = mix(col, col * 0.32, puddle);
	ROUGHNESS = mix(0.82, 0.04 + ripple, puddle);
	METALLIC = mix(0.08, 0.35, puddle);
	SPECULAR = mix(0.45, 0.98, wetness);
}

shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 void_deep : source_color = vec3(0.012, 0.012, 0.025);
uniform vec3 void_glow : source_color = vec3(0.14, 0.08, 0.28);
uniform float storm_intensity : hint_range(0.0, 2.0) = 0.2;

float hash21(vec2 p) {
	p = fract(p * vec2(419.2, 371.9));
	p += dot(p, p + 19.7);
	return fract(p.x * p.y);
}

void fragment() {
	vec2 uv = UV * 14.0;
	float w1 = sin(uv.x * 1.3 + TIME * 0.9) * cos(uv.y * 1.4 - TIME * 0.7);
	float w2 = sin((uv.x + uv.y) * 2.1 - TIME * 1.4);
	float swirl = clamp((w1 + w2) * 0.25 + 0.5, 0.0, 1.0);

	ALBEDO = mix(void_deep, void_glow * 0.4, swirl);
	ROUGHNESS = 0.08;
	METALLIC = 0.6;
	EMISSION = void_glow * pow(swirl, 3.0) * (0.4 + storm_intensity);
}

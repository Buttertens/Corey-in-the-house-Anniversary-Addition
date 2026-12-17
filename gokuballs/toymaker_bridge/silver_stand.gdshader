shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 base_color : source_color = vec3(0.75, 0.8, 0.9);
uniform vec3 rim_color : source_color = vec3(0.35, 0.72, 1.0);
uniform float rim_power = 2.4;
uniform float energy = 2.4;

void fragment() {
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), rim_power);
	float pulse = 0.8 + 0.2 * sin(TIME * 5.5 + VERTEX.y * 4.0);
	float band = smoothstep(0.85, 1.0, sin(VERTEX.y * 12.0 - TIME * 6.0));
	ALBEDO = base_color;
	METALLIC = 0.98;
	ROUGHNESS = 0.08;
	EMISSION = rim_color * (fresnel * energy * pulse + band * 0.45);
}

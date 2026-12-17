shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 base_metal : source_color = vec3(0.06, 0.07, 0.12);
uniform vec3 streak_color : source_color = vec3(0.25, 0.85, 1.0);
uniform float motion_speed : hint_range(-12.0, 12.0) = 0.0;

void fragment() {
	float rib = step(0.88, fract(UV.y * 18.0));
	float streak_wave = sin(UV.x * 26.0) * cos(UV.y * 8.0 + TIME * motion_speed * 2.2);
	float streak = smoothstep(0.68, 0.96, streak_wave) * clamp(abs(motion_speed) * 0.25, 0.0, 1.0);

	ALBEDO = mix(base_metal, base_metal * 1.8, rib);
	METALLIC = 0.85;
	ROUGHNESS = 0.25;
	EMISSION = streak_color * (rib * 0.22 + streak * 2.8);
}

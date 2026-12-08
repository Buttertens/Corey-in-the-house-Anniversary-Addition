shader_type spatial;

// Colors
uniform vec4 base_color : source_color = vec4(0.05, 0.25, 0.05, 1.0);
uniform vec4 goop_vein_color : source_color = vec4(0.2, 1.0, 0.1, 1.0);
uniform float glow_strength : hint_range(0.0, 10.0) = 3.5;

// Movement & Distortion
uniform sampler2D noise_tex1 : repeat_enable;
uniform sampler2D noise_tex2 : repeat_enable;
uniform float speed : hint_range(0.0, 1.0) = 0.04;
uniform float wave_height : hint_range(0.0, 1.0) = 0.08;
uniform float viscosity_scale : hint_range(0.1, 5.0) = 1.5;

void vertex() {
	// Slow, thick bubbling motion on the mesh vertices
	vec2 uv1 = UV * viscosity_scale + vec2(TIME * speed, TIME * speed * 0.5);
	float height = texture(noise_tex1, uv1).r;
	VERTEX.y += (height - 0.5) * wave_height;
}

void fragment() {
	// Scroll two noise layers in opposite directions to create swirling sludge
	vec2 uv1 = UV * viscosity_scale + vec2(TIME * speed, TIME * speed * 0.7);
	vec2 uv2 = UV * (viscosity_scale * 0.8) - vec2(TIME * speed * 0.6, TIME * speed * 0.4);
	
	float n1 = texture(noise_tex1, uv1).r;
	float n2 = texture(noise_tex2, uv2).r;
	
	// Combine noises and sharpen the veins using smoothstep
	float sludge_pattern = smoothstep(0.35, 0.65, (n1 + n2) * 0.5);
	
	// Mix dark base sludge with bright toxic veins
	vec3 final_color = mix(base_color.rgb, goop_vein_color.rgb, sludge_pattern);
	
	ALBEDO = final_color;
	
	// Make the goop look wet and thick
	ROUGHNESS = 0.15;
	METALLIC = 0.1;
	
	// Drive the neon glow primarily through the bright veins
	EMISSION = goop_vein_color.rgb * sludge_pattern * glow_strength;
}

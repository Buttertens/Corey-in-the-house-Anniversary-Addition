shader_type spatial;
render_mode shadows_disabled, fog_disabled;

void fragment() {
	float along = UV.y;
	float scuff = 0.93 + 0.07 * sin(UV.x * 88.0 + along * 5.0);
	float crimp = smoothstep(0.035, 0.02, abs(along - 0.415));
	float lead = step(along, 0.012);
	vec3 bounce = normalize((INV_VIEW_MATRIX * vec4(reflect(-normalize(VIEW), normalize(NORMAL)), 0.0)).xyz);
	float sky = smoothstep(-0.1, 0.95, bounce.y);
	float strip = smoothstep(0.16, 0.0, abs(bounce.y - 0.3));
	vec3 copper = vec3(0.4, 0.19, 0.085) * scuff * (0.16 + 1.0 * sky * sky);
	copper += vec3(0.6, 0.38, 0.24) * strip * 0.45;
	copper *= 1.0 - crimp * (0.6 + 0.2 * sin(UV.x * 150.0));
	ALBEDO = mix(copper, vec3(0.1, 0.1, 0.11), lead);
	METALLIC = 0.3;
	ROUGHNESS = mix(0.2, 0.6, max(lead, crimp));
	SPECULAR = 0.7;
}

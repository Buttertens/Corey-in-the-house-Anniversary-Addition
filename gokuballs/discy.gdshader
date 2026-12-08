shader_type spatial;
render_mode cull_disabled, shadows_disabled, fog_disabled;

varying vec3 offy;

void vertex() {
	offy = (MODEL_MATRIX * vec4(VERTEX, 0.0)).xyz;
}

void fragment() {
	if (!FRONT_FACING) {
		NORMAL = -NORMAL;
	}
	float r = UV.x;
	float a = atan(offy.z, offy.x);
	float wedge = pow(abs(cos(a - 0.7)), 18.0) + 0.5 * pow(abs(cos(a + 0.9)), 30.0);
	vec3 rain = 0.5 + 0.5 * cos(6.2832 * (r * 1.3 + vec3(0.0, 0.33, 0.67)));
	vec3 tin = vec3(0.17, 0.18, 0.2) + rain * rain * wedge * 0.55;
	float hub = 1.0 - smoothstep(0.24, 0.26, r);
	float lip = smoothstep(0.96, 0.98, r);
	ALBEDO = mix(tin, vec3(0.26, 0.26, 0.27), max(hub, lip));
	ROUGHNESS = 0.25;
	SPECULAR = 0.4;
}
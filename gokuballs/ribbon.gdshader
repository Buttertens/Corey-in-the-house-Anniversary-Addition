shader_type spatial;
render_mode cull_disabled, specular_schlick_ggx;

uniform vec3 blue : source_color = vec3(0.25, 0.55, 0.95);
uniform float ribbonlong = 6.0;

float star(vec2 p, float r) {
	float a = atan(p.x, p.y);
	float k = 6.2831853 / 5.0;
	a = abs(mod(a + k * 0.5, k) - k * 0.5);
	vec2 q = length(p) * vec2(sin(a), cos(a));
	vec2 tip = vec2(0.0, r);
	vec2 dent = r * 0.42 * vec2(sin(k * 0.5), cos(k * 0.5));
	vec2 e = dent - tip;
	vec2 d = q - tip;
	return e.x * d.y - e.y * d.x;
}

void fragment() {
	float along = UV.y * ribbonlong * 2.2;
	vec2 c = vec2((UV.x - 0.5) * 1.1, fract(along) - 0.5);
	c.x += mod(floor(along), 2.0) < 0.5 ? 0.16 : -0.16;
	float s = star(c, 0.3);
	float rib = 0.9 + 0.1 * sin(UV.x * 60.0);
	ALBEDO = mix(vec3(1.0), blue * rib, smoothstep(-0.004, 0.004, s));
	EMISSION = ALBEDO * 0.45;
	ROUGHNESS = 0.6;
	NORMAL = FRONT_FACING ? NORMAL : -NORMAL;
}
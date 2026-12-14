shader_type spatial;
render_mode blend_add, unshaded, depth_draw_never, cull_back;

uniform vec4 rim_col : source_color = vec4(1.0, 0.85, 0.4, 1.0);
uniform float rim_power = 3.0;
uniform float strength = 0.9;
uniform float flash = 0.0;

void fragment() {
	float f = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), rim_power);
	vec3 c = rim_col.rgb * f * strength + vec3(flash * 0.8);
	ALBEDO = c;
	ALPHA = clamp(max(f * strength, flash), 0.0, 1.0);
}

shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled;

uniform vec3 hot : source_color = vec3(1.0, 0.85, 0.4);
uniform vec3 cold : source_color = vec3(0.2, 0.5, 1.0);
uniform float oomph = 1.0;

void fragment() {
	float edge = pow(UV.x, 3.0);
	float tail = pow(1.0 - UV.y, 1.6);
	ALBEDO = mix(vec3(0.62, 0.6, 0.57), hot, 0.25);
	ALPHA = clamp(tail * edge * (0.22 + oomph * 0.2), 0.0, 0.4);
}
shader_type spatial;

uniform vec4 gold : source_color = vec4(1.0, 0.78, 0.25, 1.0);

void fragment() {
	float d = length(UV - vec2(0.5));
	float ring = smoothstep(0.1, 0.0, abs(fract(d * 9.0 - TIME * 0.35) - 0.5) - 0.38);
	float scan = 0.5 + 0.5 * sin(UV.y * 80.0 - TIME * 4.0);
	float fres = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	ALBEDO = gold.rgb * 0.35;
	METALLIC = 0.9;
	ROUGHNESS = 0.25;
	EMISSION = gold.rgb * (0.35 + ring * 1.4 + fres * 1.6 + scan * 0.08);
}

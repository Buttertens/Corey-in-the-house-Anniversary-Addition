shader_type canvas_item;

uniform vec4 gold : source_color = vec4(0.88, 0.7, 0.38, 1.0);
uniform vec4 shade : source_color = vec4(0.42, 0.29, 0.11, 1.0);
uniform float folds = 18.0;

void fragment() {
	vec2 uv = UV;
	uv.x += sin(TIME * 1.3 + uv.y * 3.0) * 0.006 * uv.y + sin(TIME * 2.7 + uv.x * 9.0) * 0.002;
	float scallop = fract(uv.x * 5.0);
	float valance = 0.07 + 0.06 * sin(scallop * 3.14159);
	vec3 col;
	if (uv.y < valance) {
		float drape = sin((uv.y / valance) * 3.14159 * 4.0 + sin(scallop * 3.14159) * 2.0) * 0.5 + 0.5;
		col = mix(shade.rgb, gold.rgb, 0.35 + drape * 0.65);
		col = mix(col, vec3(0.95, 0.82, 0.45), smoothstep(valance - 0.01, valance, uv.y) * 0.8);
	} else {
		float wave = sin(uv.x * folds * 6.2831 + sin(uv.y * 3.0 + uv.x * 4.0) * 0.8);
		float light = pow(wave * 0.5 + 0.5, 0.8);
		col = mix(shade.rgb, gold.rgb, light);
		col += vec3(0.12, 0.1, 0.05) * pow(max(wave, 0.0), 12.0);
		float weave = sin(uv.y * 900.0) * sin(uv.x * 700.0) * 0.03;
		col += weave;
		col *= mix(0.75, 1.0, smoothstep(valance, valance + 0.08, uv.y));
	}
	float tasselrow = step(abs(uv.y - valance - 0.012), 0.012) * step(0.5, fract(uv.x * 60.0));
	col = mix(col, vec3(0.97, 0.85, 0.5), tasselrow * 0.7);
	COLOR = vec4(col, 1.0);
}

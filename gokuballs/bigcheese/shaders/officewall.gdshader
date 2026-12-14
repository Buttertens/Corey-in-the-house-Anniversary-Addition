shader_type spatial;

uniform vec4 paper_a : source_color = vec4(0.42, 0.45, 0.55, 1.0);
uniform vec4 paper_b : source_color = vec4(0.36, 0.39, 0.49, 1.0);
uniform vec4 wood : source_color = vec4(0.24, 0.15, 0.09, 1.0);
uniform vec4 trim : source_color = vec4(0.85, 0.68, 0.25, 1.0);
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float h = wp.x + wp.z;
	vec3 c = mix(paper_a.rgb, paper_b.rgb, step(0.5, fract(h * 0.8)));
	c *= 0.95 + 0.05 * hash(vec2(floor(h * 40.0), floor(wp.y * 40.0)));
	float rough = 0.85;
	float metal = 0.0;
	if (wp.y < 2.4) {
		vec2 pan = vec2(fract(h * 0.45), fract(wp.y * 0.7));
		float inset = step(0.06, pan.x) * step(pan.x, 0.94) * step(0.08, pan.y) * step(pan.y, 0.92);
		c = wood.rgb * mix(0.65, 1.0, inset);
		rough = 0.5;
	}
	if (abs(wp.y - 2.45) < 0.07) {
		c = trim.rgb;
		metal = 0.8;
		rough = 0.3;
	}
	if (wp.y < 0.3) {
		c = vec3(0.07, 0.05, 0.04);
	}
	ALBEDO = c;
	ROUGHNESS = rough;
	METALLIC = metal;
}

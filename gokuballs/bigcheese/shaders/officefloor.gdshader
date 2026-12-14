shader_type spatial;

uniform vec4 col_a : source_color = vec4(0.17, 0.18, 0.23, 1.0);
uniform vec4 col_b : source_color = vec4(0.12, 0.13, 0.17, 1.0);
uniform float tile_size = 2.0;
uniform float gloss : hint_range(0.0, 1.0) = 0.55;
varying vec3 wp;

float hash(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(hash(i), hash(i + vec2(1.0, 0.0)), u.x), mix(hash(i + vec2(0.0, 1.0)), hash(i + vec2(1.0, 1.0)), u.x), u.y);
}

void vertex() {
	wp = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 g = wp.xz / tile_size;
	vec2 id = floor(g);
	vec2 f = fract(g);
	float chk = mod(id.x + id.y, 2.0);
	vec3 c = mix(col_a.rgb, col_b.rgb, chk) * (0.88 + 0.24 * hash(id));
	float e = 0.025;
	float seam = smoothstep(0.0, e, f.x) * smoothstep(0.0, e, f.y) * smoothstep(0.0, e, 1.0 - f.x) * smoothstep(0.0, e, 1.0 - f.y);
	c *= mix(0.35, 1.0, seam);
	c += (vnoise(wp.xz * 40.0) - 0.5) * 0.03;
	float wear = vnoise(wp.xz * 0.45);
	ALBEDO = c;
	ROUGHNESS = mix(0.32, 0.7, wear) * (1.0 - gloss * 0.25);
	METALLIC = 0.15;
	SPECULAR = 0.7;
}

shader_type spatial;
render_mode unshaded;

uniform vec4 glow_col : source_color = vec4(0.75, 0.82, 1.0, 1.0);
uniform float brightness = 1.4;
varying vec3 lp;

float hash3(vec3 p) { return fract(sin(dot(p, vec3(127.1, 311.7, 74.7))) * 43758.5453); }
float noise3(vec3 p) {
	vec3 i = floor(p);
	vec3 f = fract(p);
	vec3 u = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash3(i), hash3(i + vec3(1, 0, 0)), u.x), mix(hash3(i + vec3(0, 1, 0)), hash3(i + vec3(1, 1, 0)), u.x), u.y),
		mix(mix(hash3(i + vec3(0, 0, 1)), hash3(i + vec3(1, 0, 1)), u.x), mix(hash3(i + vec3(0, 1, 1)), hash3(i + vec3(1, 1, 1)), u.x), u.y), u.z);
}

void vertex() {
	lp = VERTEX;
}

void fragment() {
	vec3 n = normalize(lp);
	float m = noise3(n * 4.0) * 0.55 + noise3(n * 11.0) * 0.3 + noise3(n * 30.0) * 0.15;
	float crater = smoothstep(0.55, 0.6, noise3(n * 7.0 + 3.0)) * 0.25;
	vec3 col = mix(vec3(0.52, 0.55, 0.64), vec3(1.0, 1.0, 0.94), m) - crater;
	float rim = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 2.0);
	ALBEDO = col * brightness + glow_col.rgb * rim * 0.6;
}

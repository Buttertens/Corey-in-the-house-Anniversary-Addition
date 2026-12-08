shader_type spatial;

uniform vec3 brickpaint : source_color = vec3(0.23, 0.19, 0.15);
uniform vec3 slimepaint : source_color = vec3(0.12, 0.2, 0.05);
uniform float wetline = 2.2;
varying vec3 wpos;

float dice(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

float blur(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(dice(i), dice(i + vec2(1.0, 0.0)), f.x), mix(dice(i + vec2(0.0, 1.0)), dice(i + vec2(1.0, 1.0)), f.x), f.y);
}

float lumpy(vec2 p) {
	return blur(p) * 0.5 + blur(p * 2.1 + 7.0) * 0.3 + blur(p * 4.7 + 3.0) * 0.2;
}

float bricky(vec2 uv, out vec2 id) {
	vec2 q = uv / vec2(0.82, 0.3);
	q.x += mod(floor(q.y), 2.0) * 0.5;
	id = floor(q);
	vec2 f = fract(q);
	vec2 e = min(f, 1.0 - f) * vec2(0.82, 0.3);
	float d = min(e.x, e.y) + (blur(uv * 9.0) - 0.5) * 0.018;
	return smoothstep(0.012, 0.045, d);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 id;
	float b = bricky(UV, id);
	float e = 0.012;
	vec2 junk;
	float bx = bricky(UV + vec2(e, 0.0), junk);
	float by = bricky(UV + vec2(0.0, e), junk);
	float r = dice(id);
	vec3 c = brickpaint * (0.6 + 0.75 * r) * mix(vec3(1.0), vec3(1.25, 0.9, 0.75), step(0.8, dice(id + 5.0)));
	c = mix(vec3(0.09, 0.088, 0.075), c, b);
	c *= 0.55 + 0.7 * lumpy(UV * 1.7);
	float drip = lumpy(vec2(UV.x * 2.6, UV.y * 0.35));
	float slime = smoothstep(wetline + 1.6, wetline - 1.4, wpos.y + (drip - 0.5) * 5.0);
	slime = max(slime, smoothstep(0.62, 0.78, drip) * 0.75);
	c = mix(c, slimepaint * (0.5 + lumpy(UV * 6.0)), slime * 0.75);
	ALBEDO = c;
	ROUGHNESS = mix(0.82, 0.18, slime);
	SPECULAR = mix(0.3, 0.6, slime);
	NORMAL_MAP = vec3(0.5 + (b - bx) * 0.38 + (blur(UV * 14.0) - 0.5) * 0.12, 0.5 - (b - by) * 0.38 + (blur(UV * 14.0 + 9.0) - 0.5) * 0.12, 1.0);
	NORMAL_MAP_DEPTH = 1.1;
	AO = 0.4 + 0.6 * b;
}
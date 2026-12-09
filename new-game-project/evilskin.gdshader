shader_type spatial;
render_mode unshaded, cull_back, depth_draw_never, shadows_disabled;

uniform vec4 paint : source_color = vec4(0.9, 0.0, 0.05, 1.0);
uniform float nasty = 0.0;
uniform float whiteout = 0.0;
uniform float blackout = 0.0;

varying vec3 wherey;

float hash(vec3 p) {
	p = fract(p * 0.3183099 + 0.1);
	p *= 17.0;
	return fract(p.x * p.y * p.z * (p.x + p.y + p.z));
}

float noise(vec3 x) {
	vec3 i = floor(x);
	vec3 f = fract(x);
	f = f * f * (3.0 - 2.0 * f);
	return mix(mix(mix(hash(i), hash(i + vec3(1, 0, 0)), f.x), mix(hash(i + vec3(0, 1, 0)), hash(i + vec3(1, 1, 0)), f.x), f.y), mix(mix(hash(i + vec3(0, 0, 1)), hash(i + vec3(1, 0, 1)), f.x), mix(hash(i + vec3(0, 1, 1)), hash(i + vec3(1, 1, 1)), f.x), f.y), f.z);
}

void vertex() {
	wherey = VERTEX;
	float slab = floor(VERTEX.y * 5.0 + TIME * 13.0);
	float jump = step(0.82, hash(vec3(slab, floor(TIME * 17.0), 3.0))) * nasty;
	VERTEX.x += (hash(vec3(slab, floor(TIME * 21.0), 1.0)) - 0.5) * jump * 0.7;
	VERTEX += NORMAL * (0.006 + nasty * 0.02 * noise(VERTEX * 6.0 + TIME * 3.0));
}

void fragment() {
	float v = noise(wherey * 4.0 + vec3(0.0, -TIME * 0.8, 0.0)) * 0.65 + noise(wherey * 11.0 + TIME) * 0.35;
	float vein = 1.0 - smoothstep(0.0, 0.07, abs(v - 0.5));
	float rim = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.5);
	vec3 col = paint.rgb * (vein * 3.0 + rim * 2.6);
	float a = clamp(vein * 0.95 + rim * 0.9 + 0.35, 0.0, 1.0) * nasty;
	col = mix(col, vec3(0.0), blackout * (1.0 - rim));
	a = max(a, blackout);
	ALBEDO = mix(col, vec3(1.7), whiteout);
	ALPHA = max(a, whiteout);
}